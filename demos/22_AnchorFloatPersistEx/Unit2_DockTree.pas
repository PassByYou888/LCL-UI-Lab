unit Unit2_DockTree;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, ComCtrls, Graphics, Dialogs;

type
  TDockTreeForm = class(TForm)
    TreeView1: TTreeView;
    procedure FormCreate(Sender: TObject);
  private
  public
  end;

var
  DockTreeForm: TDockTreeForm;

implementation

{$R *.lfm}

procedure TDockTreeForm.FormCreate(Sender: TObject);
var
  Root, SrcNode, DocNode, TestNode: TTreeNode;
begin
  TreeView1.Items.BeginUpdate;
  try
    TreeView1.Items.Clear;
    Root := TreeView1.Items.Add(nil, 'LCLDockDemo');
    SrcNode := TreeView1.Items.AddChild(Root, 'src');
    TreeView1.Items.AddChild(SrcNode, 'main.pas');
    TreeView1.Items.AddChild(SrcNode, 'workspace.pas');
    TreeView1.Items.AddChild(SrcNode, 'theme.pas');
    DocNode := TreeView1.Items.AddChild(Root, 'docs');
    TreeView1.Items.AddChild(DocNode, 'README.md');
    TreeView1.Items.AddChild(DocNode, 'release-notes.md');
    TestNode := TreeView1.Items.AddChild(Root, 'tests');
    TreeView1.Items.AddChild(TestNode, 'workspace_test.pas');
    TreeView1.Items.AddChild(TestNode, 'dock_test.pas');
    TreeView1.FullExpand;
  finally
    TreeView1.Items.EndUpdate;
  end;
end;

end.