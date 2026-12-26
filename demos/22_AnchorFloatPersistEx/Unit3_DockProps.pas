unit Unit3_DockProps;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, ComCtrls, Graphics, Dialogs;

type
  TDockPropsForm = class(TForm)
    ListView1: TListView;
    procedure FormCreate(Sender: TObject);
  private
    procedure AddProp(const AName, AValue: string);
  public
  end;

var
  DockPropsForm: TDockPropsForm;

implementation

{$R *.lfm}

procedure TDockPropsForm.AddProp(const AName, AValue: string);
var
  Item: TListItem;
begin
  Item := ListView1.Items.Add;
  Item.Caption := AName;
  Item.SubItems.Add(AValue);
end;

procedure TDockPropsForm.FormCreate(Sender: TObject);
begin
  while ListView1.Columns.Count < 2 do
    ListView1.Columns.Add;
  ListView1.Columns[0].Caption := '属性';
  ListView1.Columns[0].Width := 150;
  ListView1.Columns[1].Caption := '值';
  ListView1.Columns[1].Width := 200;
  ListView1.Items.BeginUpdate;
  try
    ListView1.Items.Clear;
    AddProp('工程名', 'LCLAdv_22_AnchorFloat');
    AddProp('窗体', 'Form1 / 1180×820');
    AddProp('停靠组件', 'TAnchorDockPanel');
    AddProp('面板数量', '3 个可停靠窗体');
    AddProp('编译器', 'FPC 3.2.2 / Lazarus 4.8');
    AddProp('界面语言', '简体中文');
  finally
    ListView1.Items.EndUpdate;
  end;
end;

end.