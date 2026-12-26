unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ComCtrls,
  SynEdit, SynMemo, SynEditTypes, SynEditHighlighter, SynHighlighterPython,
  SynEditSearch;

type
  TForm1 = class(TForm)
    LabelEditor: TLabel;
    SynMemo1: TSynMemo;
    LabelSearch: TLabel;
    LabelPattern: TLabel;
    EditSearch: TEdit;
    CheckBoxSensitive: TCheckBox;
    CheckBoxWhole: TCheckBox;
    BtnFind: TButton;
    BtnReplaceAll: TButton;
    BtnSetBookmarks: TButton;
    BtnGotoBookmark: TButton;
    BtnClearBookmarks: TButton;
    LabelLog: TLabel;
    MemoLog: TMemo;
    LabelHint: TLabel;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure SynMemo1Change(Sender: TObject);
    procedure SynMemo1StatusChange(Sender: TObject; Changes: TSynStatusChanges);
    procedure BtnFindClick(Sender: TObject);
    procedure BtnReplaceAllClick(Sender: TObject);
    procedure BtnSetBookmarksClick(Sender: TObject);
    procedure BtnGotoBookmarkClick(Sender: TObject);
    procedure BtnClearBookmarksClick(Sender: TObject);
  private
    FReady: Boolean;
    FPythonSyn: TSynPythonSyn;
    FSearcher: TSynEditSearch;
    FMatchCount: Integer;
    FMatchIndex: Integer;
    procedure LogMsg(const AMsg: string);
    procedure RefreshSearchResults(AUpdateLog: Boolean);
    procedure FindNextMatch;
    procedure ReplaceAllUpper;
    procedure SetBookmarks;
    procedure GotoMark(ABookMark: Integer);
    procedure ClearBookmarks;
    procedure ApplyState(AState: Integer);
    function SelectedState: Integer;
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

function TForm1.SelectedState: Integer;
var
  i: Integer;
  s: string;
begin
  Result := 1;
  for i := 1 to ParamCount do
  begin
    s := ParamStr(i);
    if Copy(s, 1, 8) = '--state=' then
      Result := StrToIntDef(Copy(s, 9, MaxInt), 1);
  end;
end;

procedure TForm1.LogMsg(const AMsg: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + AMsg);
end;

procedure TForm1.RefreshSearchResults(AUpdateLog: Boolean);
var
  i: Integer;
begin
  FSearcher.Pattern := EditSearch.Text;
  FSearcher.Sensitive := CheckBoxSensitive.Checked;
  FSearcher.Whole := CheckBoxWhole.Checked;
  FMatchCount := FSearcher.FindAll(SynMemo1.Lines.Text);
  FMatchIndex := 0;
  if AUpdateLog then
    LogMsg('TSynEditSearch.FindAll("' + EditSearch.Text + '") = ' +
      IntToStr(FMatchCount) + ' 处（Sensitive=' +
      BoolToStr(CheckBoxSensitive.Checked, True) + ', Whole=' +
      BoolToStr(CheckBoxWhole.Checked, True) + '）');
end;

procedure TForm1.FindNextMatch;
var
  StartPos, Len: Integer;
begin
  if EditSearch.Text = '' then
  begin
    LogMsg('查找内容为空，已忽略');
    Exit;
  end;
  RefreshSearchResults(True);
  if FMatchCount = 0 then
  begin
    SynMemo1.SelStart := 0;
    SynMemo1.SelEnd := 0;
    StatusBar1.Panels[1].Text := '未找到匹配项';
    Exit;
  end;
  StartPos := FSearcher.Results[FMatchIndex];
  Len := FSearcher.ResultLengths[FMatchIndex];
  SynMemo1.SelStart := StartPos;
  SynMemo1.SelEnd := StartPos + Len;
  SynMemo1.SetFocus;
  LogMsg('选中第 ' + IntToStr(FMatchIndex + 1) + '/' + IntToStr(FMatchCount) +
    ' 处：Start=' + IntToStr(StartPos) + ', Len=' + IntToStr(Len));
  StatusBar1.Panels[1].Text := '匹配 ' + IntToStr(FMatchIndex + 1) + '/' +
    IntToStr(FMatchCount) + '  Start=' + IntToStr(StartPos) + ' Len=' + IntToStr(Len);
  FMatchIndex := (FMatchIndex + 1) mod FMatchCount;
end;

procedure TForm1.ReplaceAllUpper;
var
  Buf, Repl: string;
  i, StartPos, Len, Total: Integer;
begin
  if EditSearch.Text = '' then
  begin
    LogMsg('替换内容为空，已忽略');
    Exit;
  end;
  RefreshSearchResults(False);
  if FMatchCount = 0 then
  begin
    LogMsg('全部替换：未找到 "' + EditSearch.Text + '"');
    Exit;
  end;
  Total := FMatchCount;
  Repl := AnsiUpperCase(EditSearch.Text);
  Buf := SynMemo1.Lines.Text;
  for i := Total - 1 downto 0 do
  begin
    StartPos := FSearcher.Results[i];
    Len := FSearcher.ResultLengths[i];
    Delete(Buf, StartPos, Len);
    Insert(Repl, Buf, StartPos);
  end;
  FReady := False;
  try
    SynMemo1.Lines.Text := Buf;
  finally
    FReady := True;
  end;
  LogMsg('全部替换完成：' + IntToStr(Total) + ' 处 "' + EditSearch.Text +
    '" → "' + Repl + '"');
  StatusBar1.Panels[1].Text := '已替换 ' + IntToStr(Total) + ' 处为 ' + Repl;
end;

procedure TForm1.SetBookmarks;
begin
  ClearBookmarks;
  SynMemo1.SetBookMark(0, 1, 3);
  SynMemo1.SetBookMark(1, 1, 8);
  LogMsg('SetBookMark(0, 1, 3) / SetBookMark(1, 1, 8) 已设置（IsBookmark0=' +
    BoolToStr(SynMemo1.IsBookmark(0), True) + ', IsBookmark1=' +
    BoolToStr(SynMemo1.IsBookmark(1), True) + '）');
  StatusBar1.Panels[1].Text := '书签 0=第3行，书签 1=第8行';
end;

procedure TForm1.GotoMark(ABookMark: Integer);
begin
  SynMemo1.GotoBookMark(ABookMark);
  SynMemo1.SetFocus;
  LogMsg('GotoBookMark(' + IntToStr(ABookMark) + ')：CaretX=' +
    IntToStr(SynMemo1.CaretX) + ', CaretY=' + IntToStr(SynMemo1.CaretY));
  StatusBar1.Panels[1].Text := '书签 ' + IntToStr(ABookMark) + ' → 第 ' +
    IntToStr(SynMemo1.CaretY) + ' 行';
end;

procedure TForm1.ClearBookmarks;
begin
  SynMemo1.ClearBookMark(0);
  SynMemo1.ClearBookMark(1);
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  FReady := False;
  try
    if AState = 2 then
    begin
      EditSearch.Text := 'sample';
      CheckBoxSensitive.Checked := False;
      CheckBoxWhole.Checked := True;
      FindNextMatch;
      LogMsg('状态 2：TSynEditSearch 搜索并选中首个匹配');
    end
    else if AState = 3 then
    begin
      EditSearch.Text := 'sample';
      CheckBoxSensitive.Checked := False;
      CheckBoxWhole.Checked := True;
      ReplaceAllUpper;
      SetBookmarks;
      GotoMark(1);
      LogMsg('状态 3：全部替换 + 设置书签 + 跳转书签 1 完成');
    end
    else
    begin
      StatusBar1.Panels[0].Text := '行数：' + IntToStr(SynMemo1.Lines.Count);
      StatusBar1.Panels[1].Text := '状态 1：SynMemo 就绪（Python 语法高亮）';
      LogMsg('12_SynEditAdvEx 启动：TSynPythonSyn + TSynEditSearch');
      LogMsg('样本代码行数=' + IntToStr(SynMemo1.Lines.Count) +
        '；默认书签 GlyphsVisible=' +
        BoolToStr(SynMemo1.BookMarkOptions.GlyphsVisible, True));
    end;
  finally
    FReady := True;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FReady := False;
  FMatchCount := 0;
  FMatchIndex := 0;
  MemoLog.Lines.Clear;
  FPythonSyn := TSynPythonSyn.Create(Self);
  SynMemo1.Highlighter := FPythonSyn;
  SynMemo1.BookMarkOptions.GlyphsVisible := True;
  FSearcher := TSynEditSearch.Create;
  LogMsg('SynEdit 搜索器与高亮器初始化完成');
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  ApplyState(SelectedState);
end;

procedure TForm1.SynMemo1Change(Sender: TObject);
begin
  if not FReady then Exit;
  StatusBar1.Panels[0].Text := '行数：' + IntToStr(SynMemo1.Lines.Count) +
    '  已修改';
end;

procedure TForm1.SynMemo1StatusChange(Sender: TObject; Changes: TSynStatusChanges);
begin
  if not FReady then Exit;
  StatusBar1.Panels[0].Text := '行数：' + IntToStr(SynMemo1.Lines.Count) +
    '  光标：' + IntToStr(SynMemo1.CaretX) + ',' + IntToStr(SynMemo1.CaretY);
end;

procedure TForm1.BtnFindClick(Sender: TObject);
begin
  FindNextMatch;
end;

procedure TForm1.BtnReplaceAllClick(Sender: TObject);
begin
  ReplaceAllUpper;
end;

procedure TForm1.BtnSetBookmarksClick(Sender: TObject);
begin
  SetBookmarks;
end;

procedure TForm1.BtnGotoBookmarkClick(Sender: TObject);
begin
  GotoMark(1);
end;

procedure TForm1.BtnClearBookmarksClick(Sender: TObject);
begin
  ClearBookmarks;
  LogMsg('ClearBookMark(0/1) 执行：IsBookmark0=' +
    BoolToStr(SynMemo1.IsBookmark(0), True));
end;

end.