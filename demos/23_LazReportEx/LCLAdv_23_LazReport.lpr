program LCLAdv_23_LazReport;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, LR_Class, Unit1;
{$R *.res}

var
  R: TfrReport;

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  // LazReport initialization workaround: first TfrReport.Create in this environment
  // can fail with OS Code 6 (WideCompareText), after which the next one succeeds.
  try
    R := TfrReport.Create(nil);
    R.Free;
  except
  end;
  Application.Title := 'LCL Advanced Controls Lab 23 - LazReport Bands and Preview';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
