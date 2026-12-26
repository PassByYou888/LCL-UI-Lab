unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ComCtrls,
  ExtCtrls;

type
  TForm1 = class(TForm)
    PanelTop: TPanel;
    LabelTitle: TLabel;
    LabelHint: TLabel;
    PanelTool: TPanel;
    BtnFilter: TButton;
    BtnOrder: TButton;
    LabelJump: TLabel;
    EdtJump: TEdit;
    BtnJump: TButton;
    BtnTop: TButton;
    BtnReset: TButton;
    StatusBar1: TStatusBar;
    GbLog: TGroupBox;
    MemoLog: TMemo;
    PanelBody: TPanel;
    LvVirtual: TListView;
    TimerStats: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure LvVirtualData(Sender: TObject; Item: TListItem);
    procedure LvVirtualDataHint(Sender: TObject; StartIndex, EndIndex: Integer);
    procedure LvVirtualSelectItem(Sender: TObject; Item: TListItem;
      Selected: Boolean);
    procedure TimerStatsTimer(Sender: TObject);
    procedure BtnFilterClick(Sender: TObject);
    procedure BtnOrderClick(Sender: TObject);
    procedure BtnJumpClick(Sender: TObject);
    procedure BtnTopClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
  private
    FCount: Integer;
    FDataCalls: Integer;
    FHintCalls: Integer;
    FLastDataIndex: Integer;
    FLastHintStart: Integer;
    FLastHintEnd: Integer;
    FFilterWarn: Boolean;
    FDesc: Boolean;
    FShown: Boolean;
    procedure AddLog(const ALine: string);
    procedure UpdateButtonCaptions;
    procedure UpdateStats;
    procedure SetFilter(AValue: Boolean; const ASource: string);
    procedure SetOrder(AValue: Boolean; const ASource: string);
    procedure ReloadList;
    procedure SelectPos(APos: Integer);
    procedure DoJumpToSerial(ASerial: Integer; const ASource: string);
    procedure ApplyState(AState: Integer);
    function ComputeCount: Integer;
    function SerialAtPos(APos: Integer): Integer;
    function PosAtSerial(ASerial: Integer): Integer;
    function FileNameFor(ASerial: Integer): string;
    function KindFor(ASerial: Integer): string;
    function SizeFor(ASerial: Integer): string;
    function StatusFor(ASerial: Integer): string;
    function OwnerFor(ASerial: Integer): string;
    function NoteFor(ASerial: Integer): string;
  end;

const
  TOTAL_RECORDS = 50000;
  OWNER_NAMES: array[0..4] of string =
    ('张工', '李工', '王工', '赵工', '陈工');

var
  Form1: TForm1;

implementation

{$R *.lfm}

function GetStateParam: Integer;
var
  I: Integer;
  S: string;
begin
  Result := 1;
  for I := 1 to ParamCount do
  begin
    S := ParamStr(I);
    if Pos('--state=', S) = 1 then
      Result := StrToIntDef(Copy(S, 9, 10), 1);
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FFilterWarn := False;
  FDesc := False;
  FShown := False;
  FDataCalls := 0;
  FHintCalls := 0;
  FLastDataIndex := -1;
  FLastHintStart := -1;
  FLastHintEnd := -1;
  FCount := TOTAL_RECORDS;
  MemoLog.Lines.Clear;
  MemoLog.Lines.Add('虚拟模式已初始化：数据总量 50000 条，LvVirtual.Items.Count = 50000，未为每行创建 TListItem 对象。');
  MemoLog.Lines.Add('操作提示：滚动列表观察 OnData 次数；点击“仅看警告 / 倒序 / 跳转”测试虚拟列表重载与选中。');
  UpdateButtonCaptions;
  UpdateStats;
end;

procedure TForm1.FormShow(Sender: TObject);
var
  AState: Integer;
begin
  if FShown then
    Exit;
  FShown := True;
  LvVirtual.Items.Count := FCount;
  UpdateButtonCaptions;
  UpdateStats;
  AState := GetStateParam;
  ApplyState(AState);
end;

function TForm1.ComputeCount: Integer;
begin
  Result := TOTAL_RECORDS;
end;

function TForm1.SerialAtPos(APos: Integer): Integer;
var
  BasePos: Integer;
begin
  BasePos := APos;
  if FDesc then
    BasePos := FCount - 1 - APos;
  if FFilterWarn then
    Result := (BasePos + 1) * 8
  else
    Result := BasePos + 1;
end;

function TForm1.PosAtSerial(ASerial: Integer): Integer;
var
  BasePos: Integer;
begin
  Result := -1;
  if (ASerial < 1) or (ASerial > TOTAL_RECORDS) then
    Exit;
  if FFilterWarn then
  begin
    if (ASerial mod 8) <> 0 then
      Exit;
    BasePos := ASerial div 8 - 1;
  end
  else
    BasePos := ASerial - 1;
  if (BasePos < 0) or (BasePos >= FCount) then
    Exit;
  if FDesc then
    Result := FCount - 1 - BasePos
  else
    Result := BasePos;
end;

function TForm1.FileNameFor(ASerial: Integer): string;
begin
  case ASerial mod 4 of
    0: Result := Format('report_%.6d.csv', [ASerial]);
    1: Result := Format('notes_%.6d.txt', [ASerial]);
    2: Result := Format('data_%.6d.json', [ASerial]);
  else
    Result := Format('image_%.6d.png', [ASerial]);
  end;
end;

function TForm1.KindFor(ASerial: Integer): string;
begin
  case ASerial mod 4 of
    0: Result := 'CSV';
    1: Result := 'TXT';
    2: Result := 'JSON';
  else
    Result := 'PNG';
  end;
end;

function TForm1.SizeFor(ASerial: Integer): string;
begin
  Result := Format('%d KB', [((ASerial * 37) mod 8900) + 100]);
end;

function TForm1.StatusFor(ASerial: Integer): string;
begin
  if (ASerial mod 8) = 0 then
    Result := '警告'
  else if (ASerial mod 5) = 0 then
    Result := '已完成'
  else
    Result := '正常';
end;

function TForm1.OwnerFor(ASerial: Integer): string;
begin
  Result := OWNER_NAMES[ASerial mod 5];
end;

function TForm1.NoteFor(ASerial: Integer): string;
begin
  if (ASerial mod 8) = 0 then
    Result := '记录校验不一致，需复核'
  else if (ASerial mod 5) = 0 then
    Result := '已归档'
  else
    Result := '——';
end;

procedure TForm1.AddLog(const ALine: string);
begin
  MemoLog.Lines.Add(ALine);
end;

procedure TForm1.UpdateButtonCaptions;
begin
  if FFilterWarn then
    BtnFilter.Caption := '显示全部（50000 条）'
  else
    BtnFilter.Caption := '仅看警告（6250 条）';
  if FDesc then
    BtnOrder.Caption := '切换为正序'
  else
    BtnOrder.Caption := '切换为倒序';
end;

procedure TForm1.UpdateStats;
begin
  StatusBar1.Panels[0].Text := Format('总量 %d ｜ 当前列表 %d 条',
    [TOTAL_RECORDS, FCount]);
  if FLastHintStart >= 0 then
    StatusBar1.Panels[1].Text := Format('OnData %d 次 ｜ Hint %d 次（%d..%d）｜ 最近索引 %d',
      [FDataCalls, FHintCalls, FLastHintStart, FLastHintEnd, FLastDataIndex])
  else
    StatusBar1.Panels[1].Text := Format('OnData %d 次 ｜ Hint %d 次 ｜ 最近索引 %d',
      [FDataCalls, FHintCalls, FLastDataIndex]);
  if LvVirtual.ItemIndex >= 0 then
  begin
    StatusBar1.Panels[2].Text := Format('已选第 %d 行 ｜ 序号 %d',
      [LvVirtual.ItemIndex + 1, SerialAtPos(LvVirtual.ItemIndex)])
  end
  else
    StatusBar1.Panels[2].Text := '未选中行';
end;

procedure TForm1.LvVirtualData(Sender: TObject; Item: TListItem);
var
  Serial: Integer;
begin
  Inc(FDataCalls);
  FLastDataIndex := Item.Index;
  Serial := SerialAtPos(Item.Index);
  Item.Caption := Format('%.6d', [Serial]);
  Item.SubItems.Clear;
  Item.SubItems.Add(FileNameFor(Serial));
  Item.SubItems.Add(KindFor(Serial));
  Item.SubItems.Add(SizeFor(Serial));
  Item.SubItems.Add(StatusFor(Serial));
  Item.SubItems.Add(OwnerFor(Serial));
  Item.SubItems.Add(NoteFor(Serial));
end;

procedure TForm1.LvVirtualDataHint(Sender: TObject; StartIndex, EndIndex: Integer);
begin
  Inc(FHintCalls);
  FLastHintStart := StartIndex;
  FLastHintEnd := EndIndex;
end;

procedure TForm1.LvVirtualSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  if (not Selected) or (Item = nil) then
    Exit;
  UpdateStats;
end;

procedure TForm1.TimerStatsTimer(Sender: TObject);
begin
  UpdateStats;
end;

procedure TForm1.ReloadList;
begin
  LvVirtual.Items.Count := 0;
  LvVirtual.Items.Count := FCount;
  LvVirtual.ItemIndex := -1;
  if FCount > 0 then
  begin
    LvVirtual.ItemIndex := 0;
    LvVirtual.Selected := LvVirtual.Items[0];
    LvVirtual.Items[0].MakeVisible(False);
  end;
  LvVirtual.Invalidate;
  LvVirtual.Repaint;
  UpdateStats;
end;

procedure TForm1.SelectPos(APos: Integer);
begin
  if (APos < 0) or (APos >= FCount) then
    Exit;
  LvVirtual.ItemIndex := APos;
  if LvVirtual.Items.Count > APos then
  begin
    LvVirtual.Selected := LvVirtual.Items[APos];
    LvVirtual.Items[APos].MakeVisible(False);
  end;
  UpdateStats;
end;

procedure TForm1.SetFilter(AValue: Boolean; const ASource: string);
begin
  if FFilterWarn = AValue then
    Exit;
  FFilterWarn := AValue;
  if FFilterWarn then
    FCount := TOTAL_RECORDS div 8
  else
    FCount := TOTAL_RECORDS;
  UpdateButtonCaptions;
  ReloadList;
  if FFilterWarn then
    AddLog(Format('[%s] 筛选切换：仅看警告 → 当前列表 %d 条（序号为 8 的倍数）', [ASource, FCount]))
  else
    AddLog(Format('[%s] 筛选切换：显示全部 → 当前列表 %d 条', [ASource, FCount]));
  UpdateStats;
end;

procedure TForm1.SetOrder(AValue: Boolean; const ASource: string);
begin
  if FDesc = AValue then
    Exit;
  FDesc := AValue;
  UpdateButtonCaptions;
  ReloadList;
  if FDesc then
    AddLog(Format('[%s] 排序切换：倒序排列 → 当前列表 %d 条', [ASource, FCount]))
  else
    AddLog(Format('[%s] 排序切换：正序排列 → 当前列表 %d 条', [ASource, FCount]));
  UpdateStats;
end;

procedure TForm1.DoJumpToSerial(ASerial: Integer; const ASource: string);
var
  Pos: Integer;
begin
  Pos := PosAtSerial(ASerial);
  if Pos < 0 then
  begin
    AddLog(Format('[%s] 跳转失败：序号 %d 不在当前虚拟列表中（筛选/范围限制）', [ASource, ASerial]));
    Exit;
  end;
  SelectPos(Pos);
  AddLog(Format('[%s] 跳转到序号 %d → 列表第 %d 行（%s）',
    [ASource, ASerial, Pos + 1, FileNameFor(ASerial)]));
  UpdateStats;
end;

procedure TForm1.BtnFilterClick(Sender: TObject);
begin
  SetFilter(not FFilterWarn, '按钮');
end;

procedure TForm1.BtnOrderClick(Sender: TObject);
begin
  SetOrder(not FDesc, '按钮');
end;

procedure TForm1.BtnJumpClick(Sender: TObject);
var
  ASerial: Integer;
begin
  ASerial := StrToIntDef(Trim(EdtJump.Text), -1);
  if ASerial < 1 then
  begin
    AddLog('[按钮] 跳转失败：请输入 1..50000 的序号');
    Exit;
  end;
  DoJumpToSerial(ASerial, '按钮');
end;

procedure TForm1.BtnTopClick(Sender: TObject);
begin
  if FCount > 0 then
  begin
    SelectPos(0);
    AddLog('[按钮] 回到顶部：选中第 1 行');
  end;
  UpdateStats;
end;

procedure TForm1.BtnResetClick(Sender: TObject);
begin
  FFilterWarn := False;
  FDesc := False;
  FCount := TOTAL_RECORDS;
  EdtJump.Text := '40000';
  UpdateButtonCaptions;
  ReloadList;
  AddLog('[按钮] 重置全部：正序、显示全部 50000 条，并选中第 1 行');
  UpdateStats;
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  if AState = 2 then
  begin
    if not FFilterWarn then
      SetFilter(True, 'State2');
    SelectPos(2);
    AddLog('[Sim] 状态 2：仅看警告筛选已生效，并选中第 3 行');
  end
  else if AState = 3 then
  begin
    if FFilterWarn then
      SetFilter(False, 'State3');
    if FDesc then
      SetOrder(False, 'State3');
    EdtJump.Text := '40000';
    DoJumpToSerial(40000, 'Sim');
    AddLog('[Sim] 状态 3：关闭筛选后跳转到序号 40000 并选中');
  end
  else if AState = 4 then
  begin
    if FFilterWarn then
      SetFilter(False, 'State4');
    SetOrder(True, 'State4');
    SelectPos(0);
    AddLog('[Sim] 状态 4：倒序排列已生效，并选中第 1 行（序号 50000）');
  end;
  UpdateStats;
end;

end.