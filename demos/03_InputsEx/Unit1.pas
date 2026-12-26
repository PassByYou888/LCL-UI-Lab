unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Spin, Calendar, ComCtrls, ColorBox, EditBtn, DateTimePicker, LCLType;

type
  TForm1 = class(TForm)
    StatusBar1: TStatusBar;
    GroupBoxNum: TGroupBox;
    LabeledEditName: TLabeledEdit;
    LabeledEditQty: TLabeledEdit;
    UpDownQty: TUpDown;
    LabelSpin: TLabel;
    SpinEdit1: TSpinEdit;
    LabelFloat: TLabel;
    FloatSpinEdit1: TFloatSpinEdit;
    LabelNumSummary: TLabel;
    LabelUpDownHint: TLabel;
    GroupBoxDate: TGroupBox;
    Calendar1: TCalendar;
    LabelDateTimePicker: TLabel;
    DateTimePicker1: TDateTimePicker;
    LabelDateEdit: TLabel;
    DateEdit1: TDateEdit;
    LabelDateHint: TLabel;
    LabelDateSummary: TLabel;
    GroupBoxColor: TGroupBox;
    LabelColorBox: TLabel;
    ColorBox1: TColorBox;
    LabelColorList: TLabel;
    ColorListBox1: TColorListBox;
    ColorPreview: TPanel;
    LabelColorInfo: TLabel;
    GroupBoxOptions: TGroupBox;
    RadioGroup1: TRadioGroup;
    CheckGroup1: TCheckGroup;
    LabelOptionSummary: TLabel;
    LabelOptionHint: TLabel;
    TimerInit: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure TimerInitTimer(Sender: TObject);
    procedure LabeledEditQtyChange(Sender: TObject);
    procedure UpDownQtyChangingEx(Sender: TObject; var AllowChange: Boolean;
      NewValue: SmallInt; Direction: TUpDownDirection);
    procedure SpinEdit1Change(Sender: TObject);
    procedure FloatSpinEdit1Change(Sender: TObject);
    procedure Calendar1Change(Sender: TObject);
    procedure DateTimePicker1Change(Sender: TObject);
    procedure DateEdit1Change(Sender: TObject);
    procedure ColorBox1Change(Sender: TObject);
    procedure ColorListBox1SelectionChange(Sender: TObject);
    procedure ColorPreviewClick(Sender: TObject);
    procedure RadioGroup1SelectionChanged(Sender: TObject);
    procedure CheckGroup1ItemClick(Sender: TObject; Index: Integer);
  private
    FState: Integer;
    FInitialized: Boolean;
    procedure UpdateNumSummary(const Msg: string);
    procedure UpdateDateSummary(const Msg: string);
    procedure UpdateColorInfo(const Msg: string);
    procedure UpdateOptionsSummary(const Msg: string);
    procedure SetPreviewColor(AColor: TColor);
    procedure SetStatus(const AMsg: string);
    function SelectedState: Integer;
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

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

procedure TForm1.UpdateNumSummary(const Msg: string);
begin
  LabelNumSummary.Caption := Format('名称=%s  数量=%d  整数=%d  浮点=%.2f',
    [LabeledEditName.Text, UpDownQty.Position, SpinEdit1.Value, FloatSpinEdit1.Value]);
  if Msg <> '' then
  begin
    StatusBar1.Panels[0].Text := Msg;
    SetStatus(Msg);
  end;
end;

procedure TForm1.UpdateDateSummary(const Msg: string);
begin
  LabelDateSummary.Caption := Format('Calendar=%s  Picker=%s',
    [FormatDateTime('yyyy-mm-dd', Calendar1.DateTime),
     FormatDateTime('yyyy-mm-dd', DateTimePicker1.Date)]) + LineEnding +
    'DateEdit=' + FormatDateTime('yyyy-mm-dd', DateEdit1.Date);
  if Msg <> '' then
  begin
    StatusBar1.Panels[0].Text := Msg;
    SetStatus(Msg);
  end;
end;

procedure TForm1.SetPreviewColor(AColor: TColor);
begin
  if AColor = clNone then
    ColorPreview.Color := clBtnFace
  else
    ColorPreview.Color := AColor;
  if (AColor = clBlack) or (AColor = clNavy) or (AColor = clPurple) or (AColor = clGreen) or (AColor = clMaroon) or (AColor = clOlive) then
    ColorPreview.Font.Color := clWhite
  else
    ColorPreview.Font.Color := clBlack;
  ColorPreview.Caption := '颜色预览: ' + ColorToString(AColor);
  ColorPreview.Invalidate;
end;

procedure TForm1.UpdateColorInfo(const Msg: string);
begin
  LabelColorInfo.Caption := Format('ColorBox=%s' + LineEnding +
    'ColorListBox=%s' + LineEnding + '点击预览块可刷新',
    [ColorToString(ColorBox1.Selected), ColorToString(ColorListBox1.Selected)]);
  if Msg <> '' then
  begin
    StatusBar1.Panels[0].Text := Msg;
    SetStatus(Msg);
  end;
end;

procedure TForm1.UpdateOptionsSummary(const Msg: string);
var
  i: Integer;
  S: string;
begin
  S := '模式: ';
  if RadioGroup1.ItemIndex >= 0 then
    S := S + RadioGroup1.Items[RadioGroup1.ItemIndex]
  else
    S := S + '(未选)';
  S := S + ' | 勾选: ';
  for i := 0 to CheckGroup1.Items.Count - 1 do
    if CheckGroup1.Checked[i] then
      S := S + CheckGroup1.Items[i] + ' ';
  LabelOptionSummary.Caption := S;
  if Msg <> '' then
  begin
    StatusBar1.Panels[0].Text := Msg;
    SetStatus(Msg);
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FInitialized := False;
  Calendar1.MinDate := EncodeDate(2026, 1, 1);
  Calendar1.MaxDate := EncodeDate(2027, 12, 31);
  DateTimePicker1.MinDate := EncodeDate(2026, 1, 1);
  DateTimePicker1.MaxDate := EncodeDate(2027, 12, 31);
  DateEdit1.MinDate := EncodeDate(2026, 1, 1);
  DateEdit1.MaxDate := EncodeDate(2027, 12, 31);
  Calendar1.DateTime := EncodeDate(2026, 12, 26);
  DateTimePicker1.Date := EncodeDate(2026, 12, 26);
  DateEdit1.Date := EncodeDate(2026, 12, 26);
  FInitialized := True;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  TimerInit.Enabled := True;
end;

procedure TForm1.TimerInitTimer(Sender: TObject);
begin
  TimerInit.Enabled := False;
  // 初始状态
  UpDownQty.Position := 2;
  ColorBox1.Selected := clNavy;
  ColorListBox1.Selected := clGreen;
  SetPreviewColor(clGreen);
  CheckGroup1.Checked[0] := True;
  CheckGroup1.Checked[1] := True;
  RadioGroup1.ItemIndex := 0;
  UpdateNumSummary('');
  UpdateDateSummary('');
  UpdateColorInfo('');
  UpdateOptionsSummary('');

  if FState = 2 then
  begin
    LabeledEditName.Text := 'LCL 高级控件';
    LabeledEditQty.Text := '7';
    UpDownQty.Position := 7;
    SpinEdit1.Value := 80;
    FloatSpinEdit1.Value := 66.5;
    Calendar1.DateTime := EncodeDate(2027, 3, 8);
    DateTimePicker1.Date := EncodeDate(2027, 3, 8);
    DateEdit1.Date := EncodeDate(2027, 3, 8);
    ColorBox1.Selected := clOlive;
    ColorListBox1.Selected := clRed;
    SetPreviewColor(ColorListBox1.Selected);
    RadioGroup1.ItemIndex := 1;
    CheckGroup1.Checked[2] := True;
    CheckGroup1.Checked[3] := True;
    UpdateNumSummary('');
    UpdateDateSummary('');
    UpdateColorInfo('');
    UpdateOptionsSummary('');
    SetStatus('状态 2：数量 7 / 整数 80 / 浮点 66.50 / 2027-03-08 / 专家模式 + 4 项勾选');
  end
  else if FState = 3 then
  begin
    LabeledEditName.Text := '配置快照';
    LabeledEditQty.Text := '3';
    UpDownQty.Position := 3;
    SpinEdit1.Value := 40;
    FloatSpinEdit1.Value := 3.25;
    Calendar1.DateTime := EncodeDate(2026, 6, 15);
    DateTimePicker1.Date := EncodeDate(2026, 6, 15);
    DateEdit1.Date := EncodeDate(2026, 6, 15);
    ColorBox1.Selected := clPurple;
    ColorListBox1.Selected := clOlive;
    SetPreviewColor(clPurple);
    RadioGroup1.ItemIndex := 2;
    CheckGroup1.Checked[0] := True;
    CheckGroup1.Checked[1] := False;
    CheckGroup1.Checked[2] := False;
    CheckGroup1.Checked[3] := False;
    UpdateNumSummary('');
    UpdateDateSummary('');
    UpdateColorInfo('');
    UpdateOptionsSummary('');
    SetStatus('状态 3：数量 3 / 整数 40 / 浮点 3.25 / 2026-06-15 / 调试模式 + 仅自动保存');
  end
  else
    SetStatus('就绪：试着修改任意控件并观察状态栏事件反馈');
end;

procedure TForm1.LabeledEditQtyChange(Sender: TObject);
begin
  if not FInitialized then
    Exit;
  UpdateNumSummary('LabeledEdit 文本变化：' + LabeledEditQty.Text);
end;

procedure TForm1.UpDownQtyChangingEx(Sender: TObject; var AllowChange: Boolean;
  NewValue: SmallInt; Direction: TUpDownDirection);
begin
  if (NewValue < UpDownQty.Min) or (NewValue > UpDownQty.Max) then
    AllowChange := False;
  if FInitialized then
  begin
    if Direction = updUp then
      SetStatus(Format('TUpDown 增加 → %d', [NewValue]))
    else if Direction = updDown then
      SetStatus(Format('TUpDown 减少 → %d', [NewValue]));
    UpdateNumSummary('');
  end;
end;

procedure TForm1.SpinEdit1Change(Sender: TObject);
begin
  if not FInitialized then
    Exit;
  UpdateNumSummary(Format('TSpinEdit 变化：%d', [SpinEdit1.Value]));
end;

procedure TForm1.FloatSpinEdit1Change(Sender: TObject);
begin
  if not FInitialized then
    Exit;
  UpdateNumSummary(Format('TFloatSpinEdit 变化：%.2f', [FloatSpinEdit1.Value]));
end;

procedure TForm1.Calendar1Change(Sender: TObject);
begin
  if not FInitialized then
    Exit;
  UpdateDateSummary('TCalendar 变化：' + FormatDateTime('yyyy-mm-dd', Calendar1.DateTime));
end;

procedure TForm1.DateTimePicker1Change(Sender: TObject);
begin
  if not FInitialized then
    Exit;
  UpdateDateSummary('TDateTimePicker 变化：' + FormatDateTime('yyyy-mm-dd', DateTimePicker1.Date));
end;

procedure TForm1.DateEdit1Change(Sender: TObject);
begin
  if not FInitialized then
    Exit;
  UpdateDateSummary('TDateEdit 变化：' + DateEdit1.Text);
end;

procedure TForm1.ColorBox1Change(Sender: TObject);
begin
  if not FInitialized then
    Exit;
  SetPreviewColor(ColorBox1.Selected);
  UpdateColorInfo('TColorBox 选中：' + ColorToString(ColorBox1.Selected));
end;

procedure TForm1.ColorListBox1SelectionChange(Sender: TObject);
begin
  if not FInitialized then
    Exit;
  SetPreviewColor(ColorListBox1.Selected);
  UpdateColorInfo('TColorListBox 选中：' + ColorToString(ColorListBox1.Selected));
end;

procedure TForm1.ColorPreviewClick(Sender: TObject);
begin
  SetPreviewColor(ColorListBox1.Selected);
  UpdateColorInfo('点击了颜色预览块（当前以 ColorListBox 为准）');
end;

procedure TForm1.RadioGroup1SelectionChanged(Sender: TObject);
begin
  if not FInitialized then
    Exit;
  UpdateOptionsSummary('TRadioGroup 选择：' +
    RadioGroup1.Items[RadioGroup1.ItemIndex]);
end;

procedure TForm1.CheckGroup1ItemClick(Sender: TObject; Index: Integer);
begin
  if not FInitialized then
    Exit;
  UpdateOptionsSummary(Format('TCheckGroup 点击第 %d 项（当前=%s）',
    [Index, BoolToStr(CheckGroup1.Checked[Index], '勾选', '取消')]));
end;

end.