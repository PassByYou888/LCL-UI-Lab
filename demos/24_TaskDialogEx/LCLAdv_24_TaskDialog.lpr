program LCLAdv_24_TaskDialog;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Unit1;

{$R 'LCLAdv_24_TaskDialog.res'}

begin
  Application.Initialize;
  Application.Title := 'LCL Advanced Controls Lab 24 - TTaskDialog';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.