program LCLAdv_20_PlotFunction;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Unit1;
{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'LCL Advanced Controls Lab 20 - TPlotFunctionPanel';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.