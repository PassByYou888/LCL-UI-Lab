program LCLAdv_18_SynEditMulti;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Unit1;
{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'LCL Advanced Controls Lab 18 - Multi Highlighter Fold';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
