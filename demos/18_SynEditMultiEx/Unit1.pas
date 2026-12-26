unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ComCtrls, LCLType, SynEdit, SynMemo, SynEditTypes,
  SynHighlighterLFM, SynHighlighterDiff, SynEditFoldedView;

type
  TSynMemoAccess = class(TSynMemo);

  TForm1 = class(TForm)
    PanelTop: TPanel;
    LabelTitle: TLabel;
    BtnFoldLfm: TButton;
    BtnFoldDiff: TButton;
    BtnFoldAll: TButton;
    BtnUnfoldAll: TButton;
    BtnFoldInner: TButton;
    PanelBottom: TPanel;
    MemoLog: TMemo;
    PanelLeft: TPanel;
    LabelLeft: TLabel;
    SynMemoLfm: TSynMemo;
    Splitter1: TSplitter;
    PanelRight: TPanel;
    LabelRight: TLabel;
    SynMemoDiff: TSynMemo;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnFoldLfmClick(Sender: TObject);
    procedure BtnFoldDiffClick(Sender: TObject);
    procedure BtnFoldAllClick(Sender: TObject);
    procedure BtnUnfoldAllClick(Sender: TObject);
    procedure BtnFoldInnerClick(Sender: TObject);
  private
    FReady: Boolean;
    FState: Integer;
    FLFMSyn: TSynLFMSyn;
    FDiffSyn: TSynDiffSyn;
    procedure LogStep(const AMsg: string);
    procedure LogState(const AAction: string);
    function SelectedState: Integer;
    function GetFoldView(AMemo: TSynMemo): TSynEditFoldedView;
    procedure FoldAt(AMemo: TSynMemo; ALine1Based: Integer);
    procedure UnfoldAt(AMemo: TSynMemo; ALine1Based: Integer);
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

procedure TForm1.LogStep(const AMsg: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + AMsg);
  MemoLog.SelStart := Length(MemoLog.Text);
  MemoLog.SelLength := 0;
end;

procedure TForm1.LogState(const AAction: string);
begin
  StatusBar1.Panels[0].Text := AAction;
  StatusBar1.Panels[1].Text := Format('LFM FoldState=%d　Diff FoldState=%d',
    [Length(SynMemoLfm.FoldState), Length(SynMemoDiff.FoldState)]);
  LogStep(AAction + Format(' | LFM状态=%d Diff状态=%d',
    [Length(SynMemoLfm.FoldState), Length(SynMemoDiff.FoldState)]));
end;

function TForm1.GetFoldView(AMemo: TSynMemo): TSynEditFoldedView;
begin
  Result := TSynEditFoldedView(TSynMemoAccess(AMemo).GetFoldedTextBuffer);
end;

procedure TForm1.FoldAt(AMemo: TSynMemo; ALine1Based: Integer);
begin
  GetFoldView(AMemo).FoldAtTextIndex(ALine1Based - 1);
  AMemo.Invalidate;
end;

procedure TForm1.UnfoldAt(AMemo: TSynMemo; ALine1Based: Integer);
begin
  GetFoldView(AMemo).UnFoldAtTextIndex(ALine1Based - 1);
  AMemo.Invalidate;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FReady := False;
  FLFMSyn := TSynLFMSyn.Create(Self);
  FDiffSyn := TSynDiffSyn.Create(Self);
  SynMemoLfm.Highlighter := FLFMSyn;
  SynMemoDiff.Highlighter := FDiffSyn;
  SynMemoLfm.FoldedCodeColor.Background := $00F0E8E0;
  SynMemoLfm.FoldedCodeColor.Foreground := clGray;
  SynMemoLfm.FoldedCodeColor.FrameColor := clGray;
  SynMemoDiff.FoldedCodeColor.Background := $00F0E8E0;
  SynMemoDiff.FoldedCodeColor.Foreground := clGray;
  SynMemoDiff.FoldedCodeColor.FrameColor := clGray;
  FReady := True;
  LogStep('SynMemoLfm.Highlighter := TSynLFMSyn');
  LogStep('SynMemoDiff.Highlighter := TSynDiffSyn');
  LogStep('两个高亮器均继承 TSynCustomFoldHighlighter，各自独立折叠');
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  SynMemoLfm.UnfoldAll;
  SynMemoDiff.UnfoldAll;
  case AState of
    2:
      begin
        FoldAt(SynMemoLfm, 7);
        LogStep('FoldAtTextIndex(7-1=6) 折叠 LFM 的 PanelTop 对象块');
        LogState('状态 2：折叠 LFM 第 7 行 PanelTop 对象');
      end;
    3:
      begin
        FoldAt(SynMemoDiff, 5);
        LogStep('FoldAtTextIndex(5-1=4) 折叠 Diff 的 @@ hunk 块');
        LogState('状态 3：折叠 Diff 第 5 行 hunk');
      end;
    4:
      begin
        FoldAt(SynMemoLfm, 13);
        FoldAt(SynMemoDiff, 3);
        LogStep('FoldAtTextIndex(13-1=12) 折叠 LFM 内层 LabelTitle');
        LogStep('FoldAtTextIndex(3-1=2) 折叠 Diff 第 3 行 --- 起的文件块');
        LogState('状态 4：同时折叠 LFM 内层 + Diff 文件块');
      end;
    else
      begin
        LogStep('初始状态：两栏全展开，各自显示折叠槽 [-]');
        LogState('状态 1：LFM + Diff 双栏全展开');
      end;
  end;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  ApplyState(FState);
end;

procedure TForm1.BtnFoldLfmClick(Sender: TObject);
begin
  FoldAt(SynMemoLfm, 7);
  LogStep('按钮：折叠 LFM PanelTop（第 7 行）');
  LogState('按钮触发：折叠 LFM PanelTop');
end;

procedure TForm1.BtnFoldDiffClick(Sender: TObject);
begin
  FoldAt(SynMemoDiff, 5);
  LogStep('按钮：折叠 Diff hunk（第 5 行）');
  LogState('按钮触发：折叠 Diff hunk');
end;

procedure TForm1.BtnFoldInnerClick(Sender: TObject);
begin
  FoldAt(SynMemoLfm, 13);
  LogStep('按钮：折叠 LFM 内层 LabelTitle（第 13 行）');
  LogState('按钮触发：折叠 LFM 内层对象');
end;

procedure TForm1.BtnFoldAllClick(Sender: TObject);
begin
  SynMemoLfm.FoldAll(0);
  SynMemoDiff.FoldAll(0);
  LogStep('按钮：两个编辑器分别 FoldAll(0)');
  LogState('按钮触发：双栏全部折叠');
end;

procedure TForm1.BtnUnfoldAllClick(Sender: TObject);
begin
  SynMemoLfm.UnfoldAll;
  SynMemoDiff.UnfoldAll;
  LogStep('按钮：两个编辑器分别 UnfoldAll');
  LogState('按钮触发：双栏全部展开');
end;

end.
