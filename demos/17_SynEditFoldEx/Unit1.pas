unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Spin, ComCtrls, LCLType, SynEdit, SynMemo, SynEditTypes,
  SynHighlighterJScript, SynEditFoldedView;

type
  TSynMemoAccess = class(TSynMemo);

  TForm1 = class(TForm)
    PanelTop: TPanel;
    LabelTitle: TLabel;
    LabelLang: TLabel;
    PanelSide: TPanel;
    LabelOps: TLabel;
    BtnFoldAll: TButton;
    BtnUnfoldAll: TButton;
    LabelLine: TLabel;
    SpinEditLine: TSpinEdit;
    BtnFoldLine: TButton;
    BtnUnfoldLine: TButton;
    BtnFoldCaret: TButton;
    LabelInfo: TLabel;
    MemoLog: TMemo;
    PanelEditor: TPanel;
    SynMemo1: TSynMemo;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure SynMemo1StatusChange(Sender: TObject; Changes: TSynStatusChanges);
    procedure BtnFoldAllClick(Sender: TObject);
    procedure BtnUnfoldAllClick(Sender: TObject);
    procedure BtnFoldLineClick(Sender: TObject);
    procedure BtnUnfoldLineClick(Sender: TObject);
    procedure BtnFoldCaretClick(Sender: TObject);
  private
    FReady: Boolean;
    FState: Integer;
    FJScriptSyn: TSynJScriptSyn;
    function GetFoldView: TSynEditFoldedView;
    procedure FoldLine(AZeroBasedLine: Integer);
    procedure LogStep(const AMsg: string);
    procedure LogFoldState(const AAction: string);
    function SelectedState: Integer;
    procedure ApplyState(AState: Integer);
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

function TForm1.GetFoldView: TSynEditFoldedView;
begin
  Result := TSynEditFoldedView(TSynMemoAccess(SynMemo1).GetFoldedTextBuffer);
end;

procedure TForm1.FoldLine(AZeroBasedLine: Integer);
begin
  GetFoldView.FoldAtTextIndex(AZeroBasedLine);
  SynMemo1.Invalidate;
end;

procedure TForm1.LogStep(const AMsg: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + AMsg);
  MemoLog.SelStart := Length(MemoLog.Text);
  MemoLog.SelLength := 0;
end;

procedure TForm1.LogFoldState(const AAction: string);
var
  fs: string;
begin
  fs := SynMemo1.FoldState;
  if fs = '' then
    fs := '(展开)'
  else if Length(fs) > 46 then
    fs := Copy(fs, 1, 46) + '...';
  LabelInfo.Caption := Format('行数 %d　折叠串长度 %d',
    [SynMemo1.Lines.Count, Length(SynMemo1.FoldState)]);
  StatusBar1.Panels[0].Text := AAction;
  StatusBar1.Panels[1].Text := 'FoldState=' + fs;
  LogStep(AAction + ' | 折叠状态长度=' + IntToStr(Length(SynMemo1.FoldState)));
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FReady := False;
  FJScriptSyn := TSynJScriptSyn.Create(Self);
  SynMemo1.Highlighter := FJScriptSyn;
  SynMemo1.FoldedCodeColor.Background := $00F0E8E0;
  SynMemo1.FoldedCodeColor.Foreground := clGray;
  SynMemo1.FoldedCodeColor.FrameColor := clGray;
  SynMemo1.CaretY := 4;
  SynMemo1.CaretX := 1;
  FReady := True;
  LogStep('SynMemo1.Highlighter := TSynJScriptSyn');
  LogStep('默认 Gutter 部件：Marks/LineNumber/Changes/Separator/CodeFolding');
  LogStep('注意：CodeFoldAction(iLine) 内部少减 1，改用 FoldAtTextIndex(行号-1)');
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  SynMemo1.UnfoldAll;
  case AState of
    2:
      begin
        SynMemo1.FoldAll(0);
        SynMemo1.CaretY := 4;
        SynMemo1.CaretX := 1;
        LogStep('调用 FoldAll(0) 折叠全部顶层块');
        LogFoldState('状态 2：FoldAll(0) 全部折叠');
      end;
    3:
      begin
        FoldLine(4 - 1);
        SynMemo1.CaretY := 4;
        SynMemo1.CaretX := 1;
        LogStep('FoldAtTextIndex(4-1=3) 折叠 loadConfig 函数');
        LogFoldState('状态 3：只折叠第 4 行 loadConfig 函数');
      end;
    4:
      begin
        FoldLine(17 - 1);
        SynMemo1.CaretY := 17;
        SynMemo1.CaretX := 3;
        LogStep('FoldAtTextIndex(17-1=16) 折叠 renderPanel 内的 for 块');
        LogFoldState('状态 4：折叠嵌套的第 17 行 for 块');
      end;
    else
      begin
        SynMemo1.CaretY := 4;
        SynMemo1.CaretX := 1;
        LogStep('初始状态：全部展开，折叠栏显示 [-] 标记');
        LogFoldState('状态 1：全部展开，折叠栏 [-] 可见');
      end;
  end;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  ApplyState(FState);
end;

procedure TForm1.SynMemo1StatusChange(Sender: TObject;
  Changes: TSynStatusChanges);
begin
  if not FReady then Exit;
  if StatusBar1.Panels[0].Text <> '' then
    StatusBar1.Panels[0].Text := Format('光标第 %d 行，第 %d 列　文本共 %d 行',
      [SynMemo1.CaretY, SynMemo1.CaretX, SynMemo1.Lines.Count]);
end;

procedure TForm1.BtnFoldAllClick(Sender: TObject);
begin
  SynMemo1.FoldAll(0);
  LogStep('按钮：FoldAll(0)');
  LogFoldState('按钮触发：全部折叠');
end;

procedure TForm1.BtnUnfoldAllClick(Sender: TObject);
begin
  SynMemo1.UnfoldAll;
  LogStep('按钮：UnfoldAll');
  LogFoldState('按钮触发：全部展开');
end;

procedure TForm1.BtnFoldLineClick(Sender: TObject);
var
  n: Integer;
begin
  n := SpinEditLine.Value;
  FoldLine(n - 1);
  SynMemo1.CaretY := n;
  SynMemo1.CaretX := 1;
  LogStep('按钮：FoldAtTextIndex(' + IntToStr(n) + '-1)');
  LogFoldState(Format('按钮触发：折叠第 %d 行所在块', [n]));
end;

procedure TForm1.BtnUnfoldLineClick(Sender: TObject);
var
  n: Integer;
begin
  n := SpinEditLine.Value;
  GetFoldView.UnFoldAtTextIndex(n - 1);
  SynMemo1.Invalidate;
  SynMemo1.CaretY := n;
  SynMemo1.CaretX := 1;
  LogStep('按钮：UnFoldAtTextIndex(' + IntToStr(n) + '-1)');
  LogFoldState(Format('按钮触发：展开第 %d 行所在块', [n]));
end;

procedure TForm1.BtnFoldCaretClick(Sender: TObject);
begin
  FoldLine(SynMemo1.CaretY - 1);
  LogStep('按钮：FoldAtTextIndex(光标行=' + IntToStr(SynMemo1.CaretY) + '-1)');
  LogFoldState(Format('按钮触发：折叠光标第 %d 行所在块', [SynMemo1.CaretY]));
end;

end.
