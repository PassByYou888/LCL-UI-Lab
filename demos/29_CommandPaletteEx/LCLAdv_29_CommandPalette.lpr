program LCLAdv_29_CommandPalette;
{$mode objfpc}{$H+}
uses Interfaces, Forms, Unit1;
{$R *.res}
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'LCL Advanced Controls Lab 29 - Command Palette and Notifications';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.