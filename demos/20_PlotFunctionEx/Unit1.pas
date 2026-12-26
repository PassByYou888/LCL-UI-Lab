unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ComCtrls, plotpanel;

type
  { TForm1 }

  TForm1 = class(TForm)
    PanelTop: TPanel;
    LabelTitle: TLabel;
    StatusBar1: TStatusBar;
    PanelLeft: TPanel;
    RadioPreset: TRadioGroup;
    LabelFormula: TLabel;
    MemoFormula: TMemo;
    LabelWidth: TLabel;
    TrackBarWidth: TTrackBar;
    ChkActive: TCheckBox;
    BtnNext: TButton;
    BtnReset: TButton;
    LabelNotes: TLabel;
    MemoNotes: TMemo;
    PanelPlot: TPanel;
    PlotFunction1: TPlotFunctionPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure PlotCalc(const X: TPlotFloat; out Y: TPlotFloat);
    procedure RadioPresetSelectionChanged(Sender: TObject);
    procedure TrackBarWidthChange(Sender: TObject);
    procedure ChkActiveChange(Sender: TObject);
    procedure BtnNextClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
  private
    FPreset: Integer;
    FUpdating: Boolean;
    FLog: TStringList;
    procedure SetupPlot;
    procedure ApplyPreset(APreset: Integer; AAddLog: Boolean);
    procedure ApplyState(AState: Integer);
    procedure UpdateSummary;
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

function MakeColor(ARed, AGreen, ABlue: Byte): TColor;
begin
  Result := TColor(ARed or (AGreen shl 8) or (ABlue shl 16));
end;

function PresetName(APreset: Integer): string;
begin
  case APreset of
    0: Result := '二次函数';
    1: Result := '正弦叠加';
    2: Result := '衰减振荡';
  else
    Result := '未知';
  end;
end;

function PresetFormula(APreset: Integer): string;
begin
  case APreset of
    0: Result := 'y = 0.18*x*x - 2.4*x + 1' + LineEnding + 'X ∈ [-10, 10]';
    1: Result := 'y = 4.2*sin(x) + 1.6*cos(3*x)' + LineEnding + 'X ∈ [0, 12]';
    2: Result := 'y = 8*exp(-0.12*x)*sin(1.45*x)' + LineEnding + 'X ∈ [0, 24]';
  else
    Result := '';
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FLog := TStringList.Create;
  SetupPlot;
  FPreset := 0;
end;

procedure TForm1.SetupPlot;
begin
  PlotFunction1.BkColor := clWhite;
  PlotFunction1.Color := clWhite;
  PlotFunction1.PlotLineWidth := 3;
  PlotFunction1.XAxis.TickMode := tmCount;
  PlotFunction1.YAxis.TickMode := tmCount;
  PlotFunction1.XAxis.Ticks := 10;
  PlotFunction1.YAxis.Ticks := 7;
  PlotFunction1.XAxis.TickSize := 5;
  PlotFunction1.YAxis.TickSize := 5;
  PlotFunction1.XAxis.LegendInterval := 1;
  PlotFunction1.YAxis.LegendInterval := 1;
  PlotFunction1.XAxis.GridInterval := 1;
  PlotFunction1.YAxis.GridInterval := 1;
  PlotFunction1.XAxis.GridColor := MakeColor(225, 232, 240);
  PlotFunction1.YAxis.GridColor := MakeColor(225, 232, 240);
  PlotFunction1.XAxis.GridLinewidth := 1;
  PlotFunction1.YAxis.GridLinewidth := 1;
  PlotFunction1.XAxis.LegendFormat := '0.##';
  PlotFunction1.YAxis.LegendFormat := '0.##';
  PlotFunction1.XAxis.Caption.Title := 'x';
  PlotFunction1.YAxis.Caption.Title := 'f(x)';
  PlotFunction1.XAxis.Caption.Font.Size := 12;
  PlotFunction1.YAxis.Caption.Font.Size := 12;
  PlotFunction1.XAxis.TickFont.Size := 10;
  PlotFunction1.YAxis.TickFont.Size := 10;
  PlotFunction1.Caption.Font.Size := 14;
  PlotFunction1.Caption.Font.Style := [fsBold];
  PlotFunction1.Caption.Font.Color := MakeColor(30, 41, 59);
end;

procedure TForm1.PlotCalc(const X: TPlotFloat; out Y: TPlotFloat);
begin
  case FPreset of
    0: Y := 0.18 * X * X - 2.4 * X + 1.0;
    1: Y := 4.2 * Sin(X) + 1.6 * Cos(3.0 * X);
    2: Y := 8.0 * Exp(-0.12 * X) * Sin(1.45 * X);
  else
    Y := 0;
  end;
end;

procedure TForm1.UpdateSummary;
begin
  StatusBar1.Panels[0].Text := Format('预设 %d：%s', [FPreset + 1, PresetName(FPreset)]);
  StatusBar1.Panels[1].Text := Format('X [%.0f, %.0f]   Y [%.0f, %.0f]',
    [PlotFunction1.XAxis.Origin, PlotFunction1.XAxis.Origin + PlotFunction1.XAxis.Interval,
     PlotFunction1.YAxis.Origin, PlotFunction1.YAxis.Origin + PlotFunction1.YAxis.Interval]);
  StatusBar1.Panels[2].Text := Format('线宽 %d px  ·  Active=%s',
    [PlotFunction1.PlotLineWidth, BoolToStr(PlotFunction1.Active, True)]);
end;

procedure TForm1.ApplyPreset(APreset: Integer; AAddLog: Boolean);
begin
  if (APreset < 0) or (APreset > 2) then
    APreset := 0;
  FPreset := APreset;
  FUpdating := True;
  try
    RadioPreset.ItemIndex := FPreset;
    MemoFormula.Text := PresetFormula(FPreset);
    case FPreset of
      0:
        begin
          PlotFunction1.XAxis.Origin := -10;
          PlotFunction1.XAxis.Interval := 20;
          PlotFunction1.XAxis.Ticks := 10;
          PlotFunction1.YAxis.Origin := -14;
          PlotFunction1.YAxis.Interval := 28;
          PlotFunction1.YAxis.Ticks := 7;
          PlotFunction1.PlotColor := MakeColor(37, 99, 235);
          PlotFunction1.Caption.Title := '二次函数 · y = 0.18x² - 2.4x + 1';
        end;
      1:
        begin
          PlotFunction1.XAxis.Origin := 0;
          PlotFunction1.XAxis.Interval := 12;
          PlotFunction1.XAxis.Ticks := 12;
          PlotFunction1.YAxis.Origin := -6;
          PlotFunction1.YAxis.Interval := 12;
          PlotFunction1.YAxis.Ticks := 6;
          PlotFunction1.PlotColor := MakeColor(13, 148, 136);
          PlotFunction1.Caption.Title := '正弦叠加 · y = 4.2sin(x) + 1.6cos(3x)';
        end;
      2:
        begin
          PlotFunction1.XAxis.Origin := 0;
          PlotFunction1.XAxis.Interval := 24;
          PlotFunction1.XAxis.Ticks := 12;
          PlotFunction1.YAxis.Origin := -8;
          PlotFunction1.YAxis.Interval := 16;
          PlotFunction1.YAxis.Ticks := 8;
          PlotFunction1.PlotColor := MakeColor(234, 88, 12);
          PlotFunction1.Caption.Title := '衰减振荡 · y = 8e^-0.12x sin(1.45x)';
        end;
    end;
  finally
    FUpdating := False;
  end;
  if AAddLog then
  begin
    FLog.Add(Format('[事件] 切换预设 → %s', [PresetName(FPreset)]));
    MemoNotes.Lines.Assign(FLog);
    MemoNotes.SelStart := Length(MemoNotes.Text);
    MemoNotes.SelLength := 0;
  end;
  UpdateSummary;
  PlotFunction1.Invalidate;
  PlotFunction1.Repaint;
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  FLog.Clear;
  case AState of
    1:
      begin
        ChkActive.Checked := True;
        TrackBarWidth.Position := 3;
        FLog.Add('状态 1：默认二次函数，网格完整');
      end;
    2:
      begin
        ChkActive.Checked := True;
        TrackBarWidth.Position := 4;
        FLog.Add('状态 2：切换正弦叠加，线宽 4');
      end;
    3:
      begin
        ChkActive.Checked := True;
        TrackBarWidth.Position := 3;
        FLog.Add('状态 3：切换衰减振荡，X 区间扩展到 24');
      end;
    4:
      begin
        ChkActive.Checked := False;
        TrackBarWidth.Position := 2;
        FLog.Add('状态 4：Active=False，仅保留坐标轴与网格');
      end;
  else
    AState := 1;
    FLog.Add('状态 1：默认二次函数，网格完整');
  end;
  FUpdating := True;
  try
    if AState = 4 then
      ApplyPreset(2, False)
    else
      ApplyPreset(AState - 1, False);
    PlotFunction1.PlotLineWidth := TrackBarWidth.Position;
    PlotFunction1.Active := ChkActive.Checked;
  finally
    FUpdating := False;
  end;
  FLog.Add('控件：TPlotFunctionPanel');
  FLog.Add('事件：OnCalcPlot 采样回调');
  FLog.Add('属性：XAxis/YAxis 区间/刻度/网格');
  MemoNotes.Lines.Assign(FLog);
  UpdateSummary;
  PlotFunction1.Invalidate;
  PlotFunction1.Repaint;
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

procedure TForm1.RadioPresetSelectionChanged(Sender: TObject);
begin
  if FUpdating then Exit;
  ApplyPreset(RadioPreset.ItemIndex, True);
end;

procedure TForm1.TrackBarWidthChange(Sender: TObject);
begin
  if FUpdating then Exit;
  PlotFunction1.PlotLineWidth := TrackBarWidth.Position;
  FLog.Add(Format('[事件] PlotLineWidth → %d', [TrackBarWidth.Position]));
  MemoNotes.Lines.Assign(FLog);
  UpdateSummary;
  PlotFunction1.Invalidate;
end;

procedure TForm1.ChkActiveChange(Sender: TObject);
begin
  if FUpdating then Exit;
  PlotFunction1.Active := ChkActive.Checked;
  FLog.Add(Format('[事件] Active → %s', [BoolToStr(ChkActive.Checked, True)]));
  MemoNotes.Lines.Assign(FLog);
  UpdateSummary;
  PlotFunction1.Invalidate;
end;

procedure TForm1.BtnNextClick(Sender: TObject);
begin
  ApplyPreset((FPreset + 1) mod 3, True);
end;

procedure TForm1.BtnResetClick(Sender: TObject);
begin
  ApplyState(1);
end;

end.