program LCLAdv_25_ChartTools;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Unit1;
{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'LCL Advanced Controls Lab 25 - TAChart Tools';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
