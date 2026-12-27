program LCLAdv_05_VST;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Unit1;
{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'LCL Advanced Controls Lab 05';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.