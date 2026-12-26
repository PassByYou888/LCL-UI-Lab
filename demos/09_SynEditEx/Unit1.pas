unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, LCLType, SynEdit, SynMemo, SynEditTypes,
  SynHighlighterPas, SynHighlighterXML, SynHighlighterPython;

type
  TForm1 = class(TForm)
    LabelLeft: TLabel;
    SynMemo1: TSynMemo;
    LabelRight: TLabel;
    SynMemo2: TSynMemo;
    MemoInfo: TMemo;
    BtnAnalyze: TButton;
    BtnInsert: TButton;
    LabelLines: TLabel;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure SynMemo1Change(Sender: TObject);
    procedure SynMemo1StatusChange(Sender: TObject; Changes: TSynStatusChanges);
    procedure BtnAnalyzeClick(Sender: TObject);
    procedure BtnInsertClick(Sender: TObject);
  private
    FReady: Boolean;
    FState: Integer;
    FPythonSyn: TSynPythonSyn;
    FXMLSyn: TSynXMLSyn;
    procedure SetStatus(const AMsg: string);
    function SelectedState: Integer;
    procedure RefreshStats(const AAction: string);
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

procedure TForm1.SetStatus(const AMsg: string);
begin
  StatusBar1.Panels[1].Text := AMsg;
end;

procedure LogStep(const AMsg: string);
begin
  // 调试期日志占位：正式版不写盘
end;

procedure TForm1.RefreshStats(const AAction: string);
begin
  LabelLines.Caption := Format('行数：%d　字符数：%d　光标：(%d,%d)',
    [SynMemo1.Lines.Count, Length(SynMemo1.Lines.Text), SynMemo1.CaretX, SynMemo1.CaretY]);
  MemoInfo.Lines.Text :=
    'SynEdit 学习要点：' + LineEnding +
    '1) 组件包名：SynEdit；主单元 SynEdit / SynMemo。' + LineEnding +
    '2) TSynMemo 继承 TCustomSynMemo，自带滚动条，适合直接当编辑器。' + LineEnding +
    '3) Highlighter 在 FormCreate 中用代码创建并赋值：TSynPythonSyn / TSynXMLSyn。' + LineEnding +
    '4) 实测 LCL 4.8：TSynPasSyn / TSynFreePascalSyn.Create 会触发 OS Code 6，暂用 Python/XML 高亮替代。' + LineEnding +
    '5) Gutter 默认显示行号；OnStatusChange(Sender; Changes: TSynStatusChanges) 更新光标状态。' + LineEnding +
    '6) Lines 是 TStrings；ReadOnly 控制只读；ScrollBars=ssBoth。' + LineEnding +
    '7) 当前动作：' + AAction + LineEnding +
    Format('8) 状态：行=%d 光标X=%d Y=%d',
      [SynMemo1.Lines.Count, SynMemo1.CaretX, SynMemo1.CaretY]);
  StatusBar1.Panels[0].Text := Format('TSynMemo 行 %d，列 %d', [SynMemo1.CaretY, SynMemo1.CaretX]);
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FReady := False;
  FPythonSyn := TSynPythonSyn.Create(Self);
  FXMLSyn := TSynXMLSyn.Create(Self);
  SynMemo1.Highlighter := FPythonSyn;
  SynMemo2.Highlighter := FXMLSyn;
  RefreshStats('初始化');
  FReady := True;
  SetStatus('状态 1：Python 高亮代码初始显示');
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  if AState = 2 then
  begin
    SynMemo1.Lines.Add('');
    SynMemo1.Lines.Add('# 由按钮事件在运行期追加的注释行');
    SynMemo1.Lines.Add('# 行号与语法高亮会自动刷新');
    SynMemo1.CaretY := SynMemo1.Lines.Count;
    SynMemo1.CaretX := 1;
    RefreshStats('追加注释行');
    SetStatus('状态 2：运行期 Lines.Add 追加注释后统计刷新');
  end
  else if AState = 3 then
  begin
    SynMemo2.SetFocus;
    SynMemo2.CaretY := 3;
    SynMemo2.CaretX := 5;
    RefreshStats('只读 XML 面板获得焦点');
    SetStatus('状态 3：只读 TSynMemo + TSynXMLSyn 语法高亮');
  end
  else
  begin
    SetStatus('状态 1：Python 高亮代码初始显示');
  end;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  ApplyState(FState);
end;

procedure TForm1.SynMemo1Change(Sender: TObject);
begin
  if not FReady then Exit;
  RefreshStats('OnChange');
  SetStatus('TSynMemo.OnChange：文本发生变化');
end;

procedure TForm1.SynMemo1StatusChange(Sender: TObject;
  Changes: TSynStatusChanges);
begin
  if not FReady then Exit;
  RefreshStats('OnStatusChange');
end;

procedure TForm1.BtnAnalyzeClick(Sender: TObject);
begin
  RefreshStats('点击“统计代码行”按钮');
  SetStatus(Format('统计完成：%d 行，%d 个字符',
    [SynMemo1.Lines.Count, Length(SynMemo1.Lines.Text)]));
end;

procedure TForm1.BtnInsertClick(Sender: TObject);
begin
  SynMemo1.Lines.Add('# 插入注释：' + FormatDateTime('hh:nn:ss', Now));
  RefreshStats('点击“插入注释行”按钮');
  SetStatus('已通过 TSynMemo.Lines.Add 插入注释行');
end;

end.