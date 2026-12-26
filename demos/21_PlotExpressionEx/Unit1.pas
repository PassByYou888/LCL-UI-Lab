unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ComCtrls, plotpanel, fpexprpars, exprplotpanel;

type
  { TForm1 }

  TForm1 = class(TForm)
    PanelTop: TPanel;
    LabelTitle: TLabel;
    StatusBar1: TStatusBar;
    PanelLeft: TPanel;
    RadioExpr: TRadioGroup;
    LabelExpr: TLabel;
    EditExpr: TEdit;
    LabelA: TLabel;
    EditA: TEdit;
    LabelB: TLabel;
    EditB: TEdit;
    LabelC: TLabel;
    EditC: TEdit;
    BtnApply: TButton;
    BtnReset: TButton;
    LabelNotes: TLabel;
    MemoNotes: TMemo;
    PanelPlot: TPanel;
    PlotExpr1: TPlotExpressionPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure RadioExprSelectionChanged(Sender: TObject);
    procedure BtnApplyClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
  private
    FPreset: Integer;
    FState: Integer;
    FUpdating: Boolean;
    FLog: TStringList;
    procedure SetupPlot;
    procedure LoadPreset(APreset: Integer; AApply: Boolean);
    procedure ApplyExpression(ALog: Boolean);
    procedure ApplyState(AState: Integer);
    procedure UpdateStatus;
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

procedure ExprSin(var Result: TFPExpressionResult; const Args: TExprParameterArray);
begin
  Result.ResFloat := Sin(Args[0].ResFloat);
end;

procedure ExprCos(var Result: TFPExpressionResult; const Args: TExprParameterArray);
begin
  Result.ResFloat := Cos(Args[0].ResFloat);
end;

procedure ExprExp(var Result: TFPExpressionResult; const Args: TExprParameterArray);
begin
  Result.ResFloat := Exp(Args[0].ResFloat);
end;

function MakeColor(ARed, AGreen, ABlue: Byte): TColor;
begin
  Result := TColor(ARed or (AGreen shl 8) or (ABlue shl 16));
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FLog := TStringList.Create;
  FPreset := 0;
  SetupPlot;
end;

procedure TForm1.SetupPlot;
begin
  PlotExpr1.BkColor := clWhite;
  PlotExpr1.Color := clWhite;
  PlotExpr1.PlotLineWidth := 3;
  PlotExpr1.XAxis.TickMode := tmCount;
  PlotExpr1.YAxis.TickMode := tmCount;
  PlotExpr1.XAxis.TickSize := 5;
  PlotExpr1.YAxis.TickSize := 5;
  PlotExpr1.XAxis.LegendInterval := 1;
  PlotExpr1.YAxis.LegendInterval := 1;
  PlotExpr1.XAxis.GridInterval := 1;
  PlotExpr1.YAxis.GridInterval := 1;
  PlotExpr1.XAxis.GridColor := MakeColor(225, 232, 240);
  PlotExpr1.YAxis.GridColor := MakeColor(225, 232, 240);
  PlotExpr1.XAxis.LegendFormat := '0.##';
  PlotExpr1.YAxis.LegendFormat := '0.##';
  PlotExpr1.XAxis.Caption.Title := 'x';
  PlotExpr1.YAxis.Caption.Title := 'f(x)';
  PlotExpr1.XAxis.Caption.Font.Size := 12;
  PlotExpr1.YAxis.Caption.Font.Size := 12;
  PlotExpr1.XAxis.TickFont.Size := 10;
  PlotExpr1.YAxis.TickFont.Size := 10;
  PlotExpr1.Caption.Font.Size := 14;
  PlotExpr1.Caption.Font.Style := [fsBold];
  PlotExpr1.Caption.Font.Color := MakeColor(30, 41, 59);
  PlotExpr1.Identifiers.AddFunction('sin', 'F', 'F', @ExprSin);
  PlotExpr1.Identifiers.AddFunction('cos', 'F', 'F', @ExprCos);
  PlotExpr1.Identifiers.AddFunction('exp', 'F', 'F', @ExprExp);
  PlotExpr1.Identifiers.AddFloatVariable('a', 1.0);
  PlotExpr1.Identifiers.AddFloatVariable('b', 1.0);
  PlotExpr1.Identifiers.AddFloatVariable('c', 1.0);
end;

procedure TForm1.UpdateStatus;
begin
  if FState = 4 then
    StatusBar1.Panels[0].Text := '状态 4：自定义表达式（手改）'
  else
    StatusBar1.Panels[0].Text := Format('预设 %d/3：%s', [FPreset + 1, RadioExpr.Items[FPreset]]);
  StatusBar1.Panels[1].Text := Format('X [%.0f, %.0f]   Y [%.0f, %.0f]',
    [PlotExpr1.XAxis.Origin, PlotExpr1.XAxis.Origin + PlotExpr1.XAxis.Interval,
     PlotExpr1.YAxis.Origin, PlotExpr1.YAxis.Origin + PlotExpr1.YAxis.Interval]);
  StatusBar1.Panels[2].Text := Format('a=%s  b=%s  c=%s', [EditA.Text, EditB.Text, EditC.Text]);
end;

procedure TForm1.LoadPreset(APreset: Integer; AApply: Boolean);
begin
  if (APreset < 0) or (APreset > 2) then
    APreset := 0;
  FPreset := APreset;
  FUpdating := True;
  try
    RadioExpr.ItemIndex := FPreset;
    case FPreset of
      0:
        begin
          EditExpr.Text := 'a*x*x + b*x + c';
          EditA.Text := '0.18'; EditB.Text := '-2.4'; EditC.Text := '1.0';
          PlotExpr1.XAxis.Origin := -10; PlotExpr1.XAxis.Interval := 20; PlotExpr1.XAxis.Ticks := 10;
          PlotExpr1.YAxis.Origin := -14; PlotExpr1.YAxis.Interval := 28; PlotExpr1.YAxis.Ticks := 7;
          PlotExpr1.PlotColor := MakeColor(37, 99, 235);
        end;
      1:
        begin
          EditExpr.Text := 'a*sin(b*x) + c*cos(3*x)';
          EditA.Text := '4.2'; EditB.Text := '1.0'; EditC.Text := '1.6';
          PlotExpr1.XAxis.Origin := 0; PlotExpr1.XAxis.Interval := 12; PlotExpr1.XAxis.Ticks := 12;
          PlotExpr1.YAxis.Origin := -6; PlotExpr1.YAxis.Interval := 12; PlotExpr1.YAxis.Ticks := 6;
          PlotExpr1.PlotColor := MakeColor(13, 148, 136);
        end;
      2:
        begin
          EditExpr.Text := 'a*exp(-b*x)*sin(c*x)';
          EditA.Text := '8.0'; EditB.Text := '0.12'; EditC.Text := '1.45';
          PlotExpr1.XAxis.Origin := 0; PlotExpr1.XAxis.Interval := 24; PlotExpr1.XAxis.Ticks := 12;
          PlotExpr1.YAxis.Origin := -8; PlotExpr1.YAxis.Interval := 16; PlotExpr1.YAxis.Ticks := 8;
          PlotExpr1.PlotColor := MakeColor(234, 88, 12);
        end;
    end;
  finally
    FUpdating := False;
  end;
  if AApply then
    ApplyExpression(True)
  else
    UpdateStatus;
end;

procedure TForm1.ApplyExpression(ALog: Boolean);
var
  VA, VB, VC: Double;
begin
  try
    VA := StrToFloat(EditA.Text);
    VB := StrToFloat(EditB.Text);
    VC := StrToFloat(EditC.Text);
  except
    on E: Exception do
    begin
      FLog.Add('[错误] 参数不是有效数字：' + E.Message);
      MemoNotes.Lines.Assign(FLog);
      Exit;
    end;
  end;
  try
    PlotExpr1.Identifiers.IdentifierByName('a').AsFloat := VA;
    PlotExpr1.Identifiers.IdentifierByName('b').AsFloat := VB;
    PlotExpr1.Identifiers.IdentifierByName('c').AsFloat := VC;
    PlotExpr1.Expression := EditExpr.Text;
    PlotExpr1.Caption.Title := '解析表达式 · ' + EditExpr.Text;
    PlotExpr1.Invalidate;
    PlotExpr1.Repaint;
    if ALog then
    begin
      FLog.Add('[事件] 应用表达式：' + EditExpr.Text);
      FLog.Add(Format('       a=%g  b=%g  c=%g', [VA, VB, VC]));
      MemoNotes.Lines.Assign(FLog);
      MemoNotes.SelStart := Length(MemoNotes.Text);
    end;
  except
    on E: Exception do
    begin
      FLog.Add('[异常] 表达式解析/绘制失败：' + E.Message);
      MemoNotes.Lines.Assign(FLog);
    end;
  end;
  UpdateStatus;
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  FLog.Clear;
  case AState of
    1:
      begin
        PlotExpr1.PlotLineWidth := 3;
        FLog.Add('状态 1：二次函数，a=0.18 b=-2.4 c=1');
        LoadPreset(0, False);
      end;
    2:
      begin
        PlotExpr1.PlotLineWidth := 3;
        FLog.Add('状态 2：sin/cos 组合，a=4.2 b=1.0 c=1.6');
        LoadPreset(1, False);
      end;
    3:
      begin
        PlotExpr1.PlotLineWidth := 4;
        FLog.Add('状态 3：exp 衰减振荡，a=8 b=0.12 c=1.45');
        LoadPreset(2, False);
      end;
    4:
      begin
        PlotExpr1.PlotLineWidth := 3;
        FState := 4;
        FLog.Add('状态 4：手改表达式 a*x*x/10 - b*sin(c*x)');
        LoadPreset(0, False);
        EditExpr.Text := 'a*x*x/10 - b*sin(c*x)';
        EditA.Text := '1.0'; EditB.Text := '4.0'; EditC.Text := '1.5';
        PlotExpr1.XAxis.Origin := -12; PlotExpr1.XAxis.Interval := 24; PlotExpr1.XAxis.Ticks := 12;
        PlotExpr1.YAxis.Origin := -10; PlotExpr1.YAxis.Interval := 20; PlotExpr1.YAxis.Ticks := 10;
        PlotExpr1.PlotColor := MakeColor(124, 58, 237);
      end;
  else
    AState := 1;
    FLog.Add('状态 1：二次函数，a=0.18 b=-2.4 c=1');
    LoadPreset(0, False);
  end;
  FLog.Add('控件：TPlotExpressionPanel');
  FLog.Add('依赖：fpexprpars 表达式解析器');
  FLog.Add('标识符：a / b / c 可运行期改值');
  ApplyExpression(False);
  MemoNotes.Lines.Assign(FLog);
  PlotExpr1.Invalidate;
  PlotExpr1.Repaint;
end;

procedure TForm1.FormShow(Sender: TObject);
var
  P: string;
  N: Integer;
begin
  N := 1;
  if ParamCount >= 1 then
  begin
    P := ParamStr(1);
    if Copy(P, 1, 8) = '--state=' then
      TryStrToInt(Copy(P, 9, MaxInt), N);
  end;
  ApplyState(N);
end;

procedure TForm1.RadioExprSelectionChanged(Sender: TObject);
begin
  if FUpdating then Exit;
  LoadPreset(RadioExpr.ItemIndex, True);
end;

procedure TForm1.BtnApplyClick(Sender: TObject);
begin
  ApplyExpression(True);
end;

procedure TForm1.BtnResetClick(Sender: TObject);
begin
  ApplyState(1);
end;

end.