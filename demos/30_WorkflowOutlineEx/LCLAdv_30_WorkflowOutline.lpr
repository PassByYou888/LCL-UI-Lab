program LCLAdv_30_WorkflowOutline;
{$mode objfpc}{$H+}
uses Interfaces, Forms, Unit1;
{$R *.res}
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'LCL Advanced Controls Lab 30 - Workflow Outline and Status Editor';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
