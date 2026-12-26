unit Unit4_DockEditor;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, Graphics, Dialogs;

type
  TDockEditorForm = class(TForm)
    Memo1: TMemo;
    procedure FormCreate(Sender: TObject);
  private
  public
  end;

var
  DockEditorForm: TDockEditorForm;

implementation

{$R *.lfm}

procedure TDockEditorForm.FormCreate(Sender: TObject);
begin
  // 编辑器内容在 .lfm 的 Memo1.Lines.Strings 中声明，这里不做界面拼装。
end;

end.