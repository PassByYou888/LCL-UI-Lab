program LCLAdv_19_TreeCustomDraw;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Unit1;
{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'LCL Advanced Controls Lab 19 - TreeView Custom Draw';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
