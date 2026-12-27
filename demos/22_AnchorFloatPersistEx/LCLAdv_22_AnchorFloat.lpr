program LCLAdv_22_AnchorFloat;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Unit1;
{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'LCL Advanced Controls Lab 22 - AnchorDock Float and Layout Persistence';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
