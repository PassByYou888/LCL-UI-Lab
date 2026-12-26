unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ComCtrls, XMLPropStorage, AnchorDocking, AnchorDockPanel,
  Unit2_DockTree, Unit3_DockProps, Unit4_DockEditor;

type
  TForm1 = class(TForm)
    PanelTop: TPanel;
    LabelTitle: TLabel;
    LabelHint: TLabel;
    BtnFloat: TButton;
    BtnDock: TButton;
    BtnSave: TButton;
    BtnLoad: TButton;
    BtnReset: TButton;
    StatusBar1: TStatusBar;
    AnchorDockPanel1: TAnchorDockPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnFloatClick(Sender: TObject);
    procedure BtnDockClick(Sender: TObject);
    procedure BtnSaveClick(Sender: TObject);
    procedure BtnLoadClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
  private
    FReady: Boolean;
    FState: Integer;
    FPanelsDocked: Boolean;
    FLayoutFile: string;
    FDefaultFile: string;
    FTreeForm: TDockTreeForm;
    FPropsForm: TDockPropsForm;
    FEditorForm: TDockEditorForm;
    procedure DockMasterCreateControl(Sender: TObject; aName: string;
      var AControl: TControl; DoDisableAutoSizing: Boolean);
    procedure ShowAllPanels;
    procedure FloatProps;
    procedure DockProps;
    procedure SaveLayoutFile(const AFileName: string);
    procedure LoadLayoutFile(const AFileName: string);
    procedure UpdateStatus(const AStateText, AExtra: string);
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

procedure TForm1.FloatProps;
var
  Ctl: TControl;
  Site: TAnchorDockHostSite;
begin
  Ctl := DockMaster.ShowControl('ProjectProps', True);
  if Ctl = nil then Exit;
  if FPropsForm = nil then Exit;
  if not DockMaster.IsFloating(FPropsForm) then
    DockMaster.ManualFloat(FPropsForm);
  Site := DockMaster.GetAnchorSite(FPropsForm);
  if Site <> nil then
  begin
    Site.Caption := '浮动属性面板（ManualFloat）';
    Site.BorderStyle := bsSizeToolWin;
    Site.Width := 420;
    Site.Height := 480;
    Site.Left := Self.Left + Self.Width - 450;
    Site.Top := Self.Top + 110;
    Site.Show;
    Site.BringToFront;
  end;
end;

procedure TForm1.DockProps;
var
  Ctl: TControl;
  Site: TAnchorDockHostSite;
begin
  Ctl := DockMaster.ShowControl('ProjectProps', True);
  if Ctl = nil then Exit;
  Site := DockMaster.GetAnchorSite(Ctl);
  if Site <> nil then
  begin
    if Site.Parent = nil then
      DockMaster.ManualDock(Site, AnchorDockPanel1, alRight);
  end;
end;

procedure TForm1.SaveLayoutFile(const AFileName: string);
var
  XMLConfig: TXMLConfigStorage;
begin
  try
    if FileExists(AFileName) then
      DeleteFile(AFileName);
    XMLConfig := TXMLConfigStorage.Create(AFileName, False);
    try
      DockMaster.SaveLayoutToConfig(XMLConfig);
      DockMaster.SaveSettingsToConfig(XMLConfig);
      XMLConfig.WriteToDisk;
    finally
      XMLConfig.Free;
    end;
  except
    on E: Exception do
      StatusBar1.Panels[1].Text := '保存布局失败：' + E.Message;
  end;
end;

procedure TForm1.LoadLayoutFile(const AFileName: string);
var
  XMLConfig: TXMLConfigStorage;
begin
  if not FileExists(AFileName) then
  begin
    StatusBar1.Panels[1].Text := '布局文件不存在：' + ExtractFileName(AFileName);
    Exit;
  end;
  try
    XMLConfig := TXMLConfigStorage.Create(AFileName, True);
    try
      DockMaster.LoadLayoutFromConfig(XMLConfig, True);
      DockMaster.LoadSettingsFromConfig(XMLConfig);
    finally
      XMLConfig.Free;
    end;
    FPanelsDocked := True;
  except
    on E: Exception do
      StatusBar1.Panels[1].Text := '加载布局失败：' + E.Message;
  end;
end;

procedure TForm1.UpdateStatus(const AStateText, AExtra: string);
begin
  StatusBar1.Panels[0].Text := AStateText;
  if FPropsForm <> nil then
    StatusBar1.Panels[1].Text := Format('属性面板 IsFloating=%s', [BoolToStr(DockMaster.IsFloating(FPropsForm), True)])
  else
    StatusBar1.Panels[1].Text := '属性面板尚未创建';
  StatusBar1.Panels[2].Text := AExtra;
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  FReady := False;
  try
    case AState of
      2:
        begin
          ShowAllPanels;
          FloatProps;
          UpdateStatus('状态 2：ManualFloat(ProjectProps)', '属性面板已弹出为独立浮动窗口');
        end;
      3:
        begin
          ShowAllPanels;
          FloatProps;
          SaveLayoutFile(FLayoutFile);
          UpdateStatus('状态 3：浮动布局已保存到 XML', ExtractFileName(FLayoutFile));
        end;
      4:
        begin
          ShowAllPanels;
          FloatProps;
          SaveLayoutFile(FLayoutFile);
          DockProps;
          LoadLayoutFile(FLayoutFile);
          UpdateStatus('状态 4：从 XML 加载布局并恢复浮动', ExtractFileName(FLayoutFile) + ' 已加载并恢复布局');
        end;
      else
        begin
          ShowAllPanels;
          SaveLayoutFile(FDefaultFile);
          UpdateStatus('状态 1：默认三栏停靠布局', '默认布局已缓存，可随时重置');
        end;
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
  FLayoutFile := IncludeTrailingPathDelimiter(GetTempDir) + 'lcl_lab22_layout.xml';
  FDefaultFile := IncludeTrailingPathDelimiter(GetTempDir) + 'lcl_lab22_default.xml';
  DockMaster.MakeDockPanel(AnchorDockPanel1, admrpChild);
  DockMaster.OnCreateControl := @DockMasterCreateControl;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  ApplyState(FState);
end;

procedure TForm1.BtnFloatClick(Sender: TObject);
begin
  FloatProps;
  UpdateStatus('操作：浮动属性面板', '已执行 DockMaster.ManualFloat(ProjectProps)');
end;

procedure TForm1.BtnDockClick(Sender: TObject);
begin
  DockProps;
  UpdateStatus('操作：重新停靠属性面板', '已执行 DockMaster.ManualDock(..., alRight)');
end;

procedure TForm1.BtnSaveClick(Sender: TObject);
begin
  SaveLayoutFile(FLayoutFile);
  UpdateStatus('操作：保存布局', ExtractFileName(FLayoutFile));
end;

procedure TForm1.BtnLoadClick(Sender: TObject);
begin
  LoadLayoutFile(FLayoutFile);
  UpdateStatus('操作：加载布局', ExtractFileName(FLayoutFile));
end;

procedure TForm1.BtnResetClick(Sender: TObject);
begin
  ShowAllPanels;
  DockProps;
  UpdateStatus('操作：重置布局', '已恢复三栏停靠并重新显示全部面板');
end;

end.
