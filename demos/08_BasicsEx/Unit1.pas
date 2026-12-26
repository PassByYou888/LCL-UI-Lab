unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, MaskEdit, CheckLst, Spin, Buttons, Types, LCLType, Math;

type
  TForm1 = class(TForm)
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    LabelCheckList: TLabel;
    CheckListBox1: TCheckListBox;
    LabelCombo: TLabel;
    ComboBox1: TComboBox;
    LabelMask: TLabel;
    MaskEdit1: TMaskEdit;
    LabelSpin: TLabel;
    SpinEdit1: TSpinEdit;
    FloatSpinEdit1: TFloatSpinEdit;
    LabelToggle: TLabel;
    CheckBox1: TCheckBox;
    ToggleBox1: TToggleBox;
    StaticText1: TStaticText;
    Memo1: TMemo;
    LabelRule: TLabel;
    MemoNotes: TMemo;
    TabSheet2: TTabSheet;
    Shape1: TShape;
    Shape2: TShape;
    Shape3: TShape;
    Bevel1: TBevel;
    LabelShape: TLabel;
    PaintBox1: TPaintBox;
    LabelScroll: TLabel;
    ProgressBar1: TProgressBar;
    ScrollBar1: TScrollBar;
    LabelScrollVal: TLabel;
    BitBtn1: TBitBtn;
    SpeedButton1: TSpeedButton;
    LabelPaintInfo: TLabel;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure CheckListBox1ItemClick(Sender: TObject; Index: Integer);
    procedure ComboBox1Change(Sender: TObject);
    procedure MaskEdit1Change(Sender: TObject);
    procedure SpinEdit1Change(Sender: TObject);
    procedure FloatSpinEdit1Change(Sender: TObject);
    procedure CheckBox1Change(Sender: TObject);
    procedure ToggleBox1Change(Sender: TObject);
    procedure PaintBox1Paint(Sender: TObject);
    procedure ScrollBar1Scroll(Sender: TObject; ScrollCode: TScrollCode;
      var ScrollPos: Integer);
    procedure BitBtn1Click(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
  private
    FState: Integer;
    FReady: Boolean;
    procedure SetStatus(const AMsg: string);
    function SelectedState: Integer;
    procedure UpdateReadout;
    procedure ApplyState(AState: Integer);
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

function RGB(r, g, b: Byte): TColor;
begin
  Result := TColor(r or (g shl 8) or (b shl 16));
end;

function TForm1.SelectedState: Integer;
var
  i: Integer;
  s: string;
begin
  Result := 1;
  for i := 1 to ParamCount do
  begin
    s := ParamStr(i);
    if Copy(s, 1, 8) = '--state=' then
      Result := StrToIntDef(Copy(s, 9, MaxInt), 1);
  end;
end;

procedure TForm1.SetStatus(const AMsg: string);
begin
  StatusBar1.Panels[1].Text := AMsg;
end;

procedure TForm1.UpdateReadout;
var
  i, Cnt: Integer;
  CheckedList: string;
begin
  Cnt := 0;
  CheckedList := '';
  for i := 0 to CheckListBox1.Items.Count - 1 do
    if CheckListBox1.Checked[i] then
    begin
      Inc(Cnt);
      if CheckedList <> '' then CheckedList := CheckedList + ', ';
      CheckedList := CheckedList + IntToStr(i);
    end;

  StaticText1.Caption := Format('勾选=%d 项；Combo=%d；Spin=%d；Float=%.2f；Toggle=%s',
    [Cnt, ComboBox1.ItemIndex, SpinEdit1.Value, FloatSpinEdit1.Value,
     BoolToStr(ToggleBox1.Checked, True)]);

  Memo1.Lines.Text :=
    'TCheckListBox: 已勾选索引 [' + CheckedList + ']，共 ' + IntToStr(Cnt) + ' 项' + LineEnding +
    'TComboBox: ItemIndex=' + IntToStr(ComboBox1.ItemIndex) +
      '，Text=' + ComboBox1.Text + LineEnding +
    'TMaskEdit: Text=' + MaskEdit1.Text + LineEnding +
    'TSpinEdit: Value=' + IntToStr(SpinEdit1.Value) + LineEnding +
    'TFloatSpinEdit: Value=' + FormatFloat('0.00', FloatSpinEdit1.Value) + LineEnding +
    'TCheckBox: Checked=' + BoolToStr(CheckBox1.Checked, True) + LineEnding +
    'TToggleBox: Checked=' + BoolToStr(ToggleBox1.Checked, True);
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FReady := False;
  CheckListBox1.ItemIndex := 1;
  CheckListBox1.Checked[0] := True;
  CheckListBox1.Checked[3] := True;
  ComboBox1.ItemIndex := 0;
  MaskEdit1.Text := '192.168.10.26';
  SpinEdit1.Value := 320;
  FloatSpinEdit1.Value := 3.5;
  CheckBox1.Checked := True;
  ToggleBox1.Checked := False;
  ScrollBar1.Position := 40;
  ProgressBar1.Position := 40;
  LabelScrollVal.Caption := 'ScrollBar.Position = 40';
  UpdateReadout;
  FReady := True;
  SetStatus('状态 1：标准选择/输入控件初始值');
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  if AState = 2 then
  begin
    CheckListBox1.Checked[1] := True;
    CheckListBox1.Checked[2] := True;
    CheckListBox1.Checked[4] := True;
    CheckListBox1.Checked[5] := True;
    ComboBox1.ItemIndex := 3;
    MaskEdit1.Text := '10.0.0.88';
    SpinEdit1.Value := 880;
    FloatSpinEdit1.Value := 12.75;
    CheckBox1.Checked := False;
    ToggleBox1.Checked := True;
    UpdateReadout;
    SetStatus('状态 2：所有输入控件改用另一组值并刷新读数');
  end
  else if AState = 3 then
  begin
    PageControl1.ActivePage := TabSheet2;
    ScrollBar1.Position := 72;
    ProgressBar1.Position := 72;
    LabelScrollVal.Caption := 'ScrollBar.Position = 72';
    PaintBox1.Invalidate;
    SetStatus('状态 3：图形与自绘页，Progress=72%，OnPaint 重绘渐变与折线');
  end
  else
  begin
    PageControl1.ActivePage := TabSheet1;
    SetStatus('状态 1：标准选择/输入控件初始值');
  end;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  ApplyState(FState);
end;

procedure TForm1.CheckListBox1ItemClick(Sender: TObject; Index: Integer);
begin
  UpdateReadout;
  if FReady then
    SetStatus(Format('TCheckListBox.OnItemClick：Index=%d，Checked=%s',
      [Index, BoolToStr(CheckListBox1.Checked[Index], True)]));
end;

procedure TForm1.ComboBox1Change(Sender: TObject);
begin
  UpdateReadout;
  if FReady then
    SetStatus('TComboBox.OnChange：' + ComboBox1.Text);
end;

procedure TForm1.MaskEdit1Change(Sender: TObject);
begin
  UpdateReadout;
  if FReady then
    SetStatus('TMaskEdit.OnChange：' + MaskEdit1.Text);
end;

procedure TForm1.SpinEdit1Change(Sender: TObject);
begin
  UpdateReadout;
  if FReady then
    SetStatus('TSpinEdit.OnChange：' + IntToStr(SpinEdit1.Value));
end;

procedure TForm1.FloatSpinEdit1Change(Sender: TObject);
begin
  UpdateReadout;
  if FReady then
    SetStatus('TFloatSpinEdit.OnChange：' + FormatFloat('0.00', FloatSpinEdit1.Value));
end;

procedure TForm1.CheckBox1Change(Sender: TObject);
begin
  UpdateReadout;
  if FReady then
    SetStatus('TCheckBox.OnChange：Checked=' + BoolToStr(CheckBox1.Checked, True));
end;

procedure TForm1.ToggleBox1Change(Sender: TObject);
begin
  UpdateReadout;
  if FReady then
    SetStatus('TToggleBox.OnChange：Checked=' + BoolToStr(ToggleBox1.Checked, True));
end;

procedure TForm1.PaintBox1Paint(Sender: TObject);
var
  C: TCanvas;
  W, H, X, Y, I, BarH, Pct: Integer;
  R, G, B: Byte;
  Pts: array[0..6] of TPoint;
begin
  C := PaintBox1.Canvas;
  W := PaintBox1.Width;
  H := PaintBox1.Height;
  C.Brush.Color := RGB(248, 250, 252);
  C.FillRect(0, 0, W, H);
  C.Pen.Color := RGB(203, 213, 225);
  C.Pen.Width := 1;
  C.RoundRect(8, 8, W - 8, H - 8, 12, 12);

  Pct := ScrollBar1.Position;
  if Pct < 0 then Pct := 0;
  if Pct > 100 then Pct := 100;
  BarH := 26;
  for X := 0 to W - 48 do
  begin
    R := 37 + Round((22 - 37) * X / Max(1, W - 48));
    G := 99 + Round((163 - 99) * X / Max(1, W - 48));
    B := 235 + Round((74 - 235) * X / Max(1, W - 48));
    C.Pen.Color := RGB(R, G, B);
    C.Line(X + 24, 30, X + 24, 30 + BarH);
  end;
  C.Brush.Color := RGB(226, 232, 240);
  C.Pen.Color := RGB(148, 163, 184);
  C.Rectangle(24 + Round((W - 48) * Pct / 100), 28,
    24 + Round((W - 48) * Pct / 100) + 4, 58);
  C.Font.Size := 10;
  C.Brush.Style := bsClear;
  C.TextOut(24, 66, 'OnPaint 渐变进度 ' + IntToStr(Pct) + '%');

  C.Pen.Color := RGB(203, 213, 225);
  C.MoveTo(24, H - 90);
  C.LineTo(W - 24, H - 90);
  C.MoveTo(24, 108);
  C.LineTo(24, H - 30);
  Pts[0] := Point(30, H - 50);
  Pts[1] := Point(90, H - 78);
  Pts[2] := Point(150, H - 62);
  Pts[3] := Point(210, H - 100);
  Pts[4] := Point(270, H - 86);
  Pts[5] := Point(330, H - 126);
  Pts[6] := Point(W - 34, H - 112);
  C.Pen.Color := RGB(37, 99, 235);
  C.Pen.Width := 3;
  for I := 1 to High(Pts) do
  begin
    C.MoveTo(Pts[I - 1].X, Pts[I - 1].Y);
    C.LineTo(Pts[I].X, Pts[I].Y);
  end;
  C.Brush.Color := RGB(249, 115, 22);
  C.Pen.Color := RGB(249, 115, 22);
  for I := 0 to High(Pts) do
    C.Ellipse(Pts[I].X - 4, Pts[I].Y - 4, Pts[I].X + 4, Pts[I].Y + 4);
end;

procedure TForm1.ScrollBar1Scroll(Sender: TObject; ScrollCode: TScrollCode;
  var ScrollPos: Integer);
begin
  ProgressBar1.Position := ScrollPos;
  LabelScrollVal.Caption := 'ScrollBar.Position = ' + IntToStr(ScrollPos);
  PaintBox1.Invalidate;
  if FReady then
    SetStatus(Format('TScrollBar.OnScroll：Code=%d Pos=%d',
      [Ord(ScrollCode), ScrollPos]));
end;

procedure TForm1.BitBtn1Click(Sender: TObject);
begin
  PaintBox1.Invalidate;
  SetStatus('TBitBtn.OnClick：已刷新 TPaintBox');
end;

procedure TForm1.SpeedButton1Click(Sender: TObject);
begin
  SpeedButton1.Flat := not SpeedButton1.Flat;
  SetStatus('TSpeedButton.OnClick：Flat=' + BoolToStr(SpeedButton1.Flat, True));
end;

end.