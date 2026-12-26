unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ComCtrls, AnchorDocking, AnchorDockPanel,
  Unit2_DockTree, Unit3_DockProps, Unit4_DockEditor;

type
  TForm1 = class(TForm)
    PanelTop: TPanel;
    LabelTitle: TLabel;
    LabelHint: TLabel;
    BtnTree: TButton;
    BtnEditor: TButton;
    BtnProps: TButton;
    BtnReset: TButton;
    StatusBar1: TStatusBar;
    AnchorDockPanel1: TAnchorDockPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnTreeClick(Sender: TObject);
    procedure BtnEditorClick(Sender: TObject);
    procedure BtnPropsClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
  private
    FReady: Boolean;
    FState: Integer;
    FPanelsDocked: Boolean;
    FTreeForm: TDockTreeForm;
    FPropsForm: TDockPropsForm;
    FEditorForm: TDockEditorForm;
    procedure DockMasterCreateControl(Sender: TObject; aName: string;
      var AControl: TControl; DoDisableAutoSizing: Boolean);
    procedure ShowAllPanels;
    procedure FocusPanel(const AName: string; const AStatus: string);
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

procedure TForm1.DockMasterCreateControl(Sender: TObject; aName: string;
  var AControl: TControl; DoDisableAutoSizing: Boolean);
begin
  AControl := nil;
  if aName = 'ProjectTree' then
  begin
    if FTreeForm = nil then
    begin
      FTreeForm := TDockTreeForm.Create(Application);
      FTreeForm.Name := 'ProjectTree';
    end;
    AControl := FTreeForm;
  end
  else if aName = 'ProjectProps' then
  begin
    if FPropsForm = nil then
    begin
      FPropsForm := TDockPropsForm.Create(Application);
      FPropsForm.Name := 'ProjectProps';
    end;
    AControl := FPropsForm;
  end
  else if aName = 'ProjectEditor' then
  begin
    if FEditorForm = nil then
    begin
      FEditorForm := TDockEditorForm.Create(Application);
      FEditorForm.Name := 'ProjectEditor';
    end;
    AControl := FEditorForm;
  end;
end;

procedure TForm1.ShowAllPanels;
var
  Ctl: TControl;
  Site: TAnchorDockHostSite;
begin
  if not FPanelsDocked then
  begin
    FPanelsDocked := True;
    // 第一个面板用 alClient 作为 AnchorDockPanel 的根站点
    Ctl := DockMaster.ShowControl('ProjectEditor', False);
    Site := DockMaster.GetAnchorSite(Ctl);
    if Site <> nil then
      DockMaster.ManualDock(Site, AnchorDockPanel1, alClient);
    // 左侧：项目目录
    Ctl := DockMaster.ShowControl('ProjectTree', False);
    Site := DockMaster.GetAnchorSite(Ctl);
    if Site <> nil then
      DockMaster.ManualDock(Site, AnchorDockPanel1, alLeft);
    // 右侧：属性面板
    Ctl := DockMaster.ShowControl('ProjectProps', False);
    Site := DockMaster.GetAnchorSite(Ctl);
    if Site <> nil then
      DockMaster.ManualDock(Site, AnchorDockPanel1, alRight);
  end
  else
  begin
    DockMaster.ShowControl('ProjectTree', False);
    DockMaster.ShowControl('ProjectEditor', False);
    DockMaster.ShowControl('ProjectProps', False);
  end;
end;

procedure TForm1.FocusPanel(const AName: string; const AStatus: string);
begin
  ShowAllPanels;
  DockMaster.ShowControl(AName, True);
  StatusBar1.Panels[1].Text := AStatus;
end;

procedure TForm1.ApplyState(AState: Integer);
var
  p: Integer;
begin
  FReady := False;
  try
    if AState = 2 then
    begin
      FocusPanel('ProjectProps', '状态 2：聚焦“属性面板”（BringToFront=True）');
      if FPropsForm <> nil then
      begin
        if FPropsForm.ListView1.Items.Count > 3 then
          FPropsForm.ListView1.ItemIndex := 3;
        FPropsForm.ListView1.SetFocus;
      end;
      StatusBar1.Panels[0].Text := 'TAnchorDockPanel 停靠工作区：属性面板已激活';
    end
    else if AState = 3 then
    begin
      FocusPanel('ProjectEditor', '状态 3：聚焦“代码编辑区”（BringToFront=True）');
      if FEditorForm <> nil then
      begin
        p := Pos('DockMaster.ShowControl(''ProjectEditor'', True);',
          FEditorForm.Memo1.Text);
        if p > 0 then
        begin
          FEditorForm.Memo1.SelStart := p - 1;
          FEditorForm.Memo1.SelLength := Length('DockMaster.ShowControl(''ProjectEditor'', True);');
        end;
        FEditorForm.Memo1.SetFocus;
      end;
      StatusBar1.Panels[0].Text := 'TAnchorDockPanel 停靠工作区：代码编辑区已激活';
    end
    else
    begin
      ShowAllPanels;
      StatusBar1.Panels[0].Text := 'TAnchorDockPanel 停靠工作区：项目目录 / 代码编辑区 / 属性面板';
      StatusBar1.Panels[1].Text := '状态 1：三个可停靠面板已打开';
    end;
  finally
    FReady := True;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FReady := False;
  FState := 1;
  FPanelsDocked := False;
  FTreeForm := nil;
  FPropsForm := nil;
  FEditorForm := nil;
  DockMaster.MakeDockPanel(AnchorDockPanel1, admrpChild);
  DockMaster.OnCreateControl := @DockMasterCreateControl;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  ApplyState(FState);
end;

procedure TForm1.BtnTreeClick(Sender: TObject);
begin
  FocusPanel('ProjectTree', '切换到“项目目录”');
end;

procedure TForm1.BtnEditorClick(Sender: TObject);
begin
  FocusPanel('ProjectEditor', '切换到“代码编辑区”');
end;

procedure TForm1.BtnPropsClick(Sender: TObject);
begin
  FocusPanel('ProjectProps', '切换到“属性面板”');
end;

procedure TForm1.BtnResetClick(Sender: TObject);
begin
  ShowAllPanels;
  StatusBar1.Panels[1].Text := '重新打开三个面板';
end;

end.