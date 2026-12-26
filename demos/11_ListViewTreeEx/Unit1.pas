unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, ImgList, LCLType;

type
  TFileRec = record
    Name: string;
    Kind: string;
    SizeKB: Integer;
    Icon: Integer;
  end;

  TForm1 = class(TForm)
    ImageListSmall: TImageList;
    ImageListLarge: TImageList;
    LabelTree: TLabel;
    LabelList: TLabel;
    TreeView1: TTreeView;
    ListView1: TListView;
    LabelView: TLabel;
    ComboBoxView: TComboBox;
    CheckBoxCheck: TCheckBox;
    CheckBoxMulti: TCheckBox;
    LabelHint: TLabel;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure TreeView1SelectionChanged(Sender: TObject);
    procedure ListView1ColumnClick(Sender: TObject; Column: TListColumn);
    procedure ListView1SelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure ComboBoxViewChange(Sender: TObject);
    procedure CheckBoxCheckChange(Sender: TObject);
    procedure CheckBoxMultiChange(Sender: TObject);
  private
    FReady: Boolean;
    FPopulating: Boolean;
    FCurrentCat: Integer;
    FSortDesc: Boolean;
    FState: Integer;
    procedure BuildGlyphs;
    procedure AddGlyph(AList: TImageList; AKind, ASize: Integer);
    procedure BuildTree;
    procedure BuildListColumns;
    procedure Populate(ACat: Integer; ASortBySize: Boolean; ADesc: Boolean);
    procedure SelectTreeByCat(ACat: Integer);
    function CatOfNode(ANode: TTreeNode): Integer;
    procedure ApplyState(AState: Integer);
    procedure SetViewIndex(AIndex: Integer);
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

procedure TForm1.AddGlyph(AList: TImageList; AKind, ASize: Integer);
var
  Bmp: TBitmap;
  R: TRect;
  P: Integer;
begin
  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(ASize, ASize);
    Bmp.Canvas.Brush.Style := bsSolid;
    Bmp.Canvas.Brush.Color := clWhite;
    Bmp.Canvas.FillRect(0, 0, ASize, ASize);
    P := ASize div 8;
    if P < 1 then P := 1;
    Bmp.Canvas.Pen.Width := P;
    case AKind of
      0: // folder
        begin
          Bmp.Canvas.Brush.Color := RGBToColor(255, 224, 130);
          Bmp.Canvas.Pen.Color := RGBToColor(176, 132, 20);
          Bmp.Canvas.Rectangle(P, ASize div 4, ASize - P, ASize - P);
          Bmp.Canvas.Rectangle(P, ASize div 8, ASize div 2, ASize div 4 + P);
        end;
      1: // text document
        begin
          Bmp.Canvas.Brush.Color := RGBToColor(248, 250, 252);
          Bmp.Canvas.Pen.Color := RGBToColor(80, 110, 170);
          Bmp.Canvas.Rectangle(P, P, ASize - P, ASize - P);
          Bmp.Canvas.Pen.Color := RGBToColor(100, 140, 210);
          Bmp.Canvas.Line(P * 2, ASize div 3, ASize - P * 2, ASize div 3);
          Bmp.Canvas.Line(P * 2, ASize div 2, ASize - P * 2, ASize div 2);
          Bmp.Canvas.Line(P * 2, ASize * 2 div 3, ASize - P * 2, ASize * 2 div 3);
        end;
      2: // image
        begin
          Bmp.Canvas.Brush.Color := RGBToColor(208, 242, 214);
          Bmp.Canvas.Pen.Color := RGBToColor(42, 128, 72);
          Bmp.Canvas.Rectangle(P, P, ASize - P, ASize - P);
          Bmp.Canvas.Brush.Color := RGBToColor(250, 204, 72);
          Bmp.Canvas.Ellipse(ASize div 4, ASize div 5, ASize div 2, ASize div 2);
          Bmp.Canvas.Line(P * 2, ASize - P * 2, ASize div 2, ASize div 2);
          Bmp.Canvas.Line(ASize div 2, ASize div 2, ASize - P * 2, ASize - P * 2);
        end;
      3: // data table
        begin
          Bmp.Canvas.Brush.Color := RGBToColor(214, 232, 252);
          Bmp.Canvas.Pen.Color := RGBToColor(32, 92, 172);
          Bmp.Canvas.Rectangle(P, P, ASize - P, ASize - P);
          Bmp.Canvas.Line(P, ASize div 3, ASize - P, ASize div 3);
          Bmp.Canvas.Line(P, ASize * 2 div 3, ASize - P, ASize * 2 div 3);
          Bmp.Canvas.Line(ASize div 2, P, ASize div 2, ASize - P);
        end;
      else // root / library
        begin
          Bmp.Canvas.Brush.Color := RGBToColor(228, 232, 244);
          Bmp.Canvas.Pen.Color := RGBToColor(74, 82, 128);
          Bmp.Canvas.Rectangle(P, P, ASize - P, ASize - P);
          Bmp.Canvas.Brush.Color := RGBToColor(120, 132, 220);
          Bmp.Canvas.Rectangle(ASize div 3, ASize div 3, ASize * 2 div 3, ASize * 2 div 3);
        end;
    end;
    R := Rect(0, 0, ASize, ASize);
    AList.Add(Bmp, nil);
  finally
    Bmp.Free;
  end;
end;

procedure TForm1.BuildGlyphs;
var
  K: Integer;
begin
  ImageListSmall.Clear;
  ImageListLarge.Clear;
  for K := 0 to 4 do
  begin
    AddGlyph(ImageListSmall, K, 16);
    AddGlyph(ImageListLarge, K, 32);
  end;
end;

procedure TForm1.BuildTree;
var
  Root, CatNode, FileNode: TTreeNode;

  procedure AddCat(const AName: string; ACat: Integer; const AChildren: array of string);
  var
    i: Integer;
  begin
    CatNode := TreeView1.Items.AddChild(Root, AName);
    CatNode.ImageIndex := 0;
    CatNode.SelectedIndex := 0;
    CatNode.Data := TObject(PtrInt(ACat));
    for i := 0 to High(AChildren) do
    begin
      FileNode := TreeView1.Items.AddChild(CatNode, AChildren[i]);
      if ACat = 1 then FileNode.ImageIndex := 2 else FileNode.ImageIndex := ACat + 1;
      FileNode.SelectedIndex := FileNode.ImageIndex;
    end;
    CatNode.Expanded := True;
  end;

begin
  TreeView1.Items.BeginUpdate;
  try
    TreeView1.Items.Clear;
    Root := TreeView1.Items.Add(nil, '资源库');
    Root.ImageIndex := 4;
    Root.SelectedIndex := 4;
    Root.Expanded := True;
    AddCat('文档', 0, ['readme.txt', 'notes.md', 'manual.pdf', 'changelog.txt', 'license.txt']);
    AddCat('图像', 1, ['logo.bmp', 'shot1.png', 'shot2.png', 'banner.jpg']);
    AddCat('数据', 2, ['metrics.csv', 'users.json', 'config.ini', 'events.log']);
  finally
    TreeView1.Items.EndUpdate;
  end;
end;

procedure TForm1.BuildListColumns;
begin
  while ListView1.Columns.Count < 3 do
    ListView1.Columns.Add;
  ListView1.Columns[0].Caption := '名称';
  ListView1.Columns[0].Width := 270;
  ListView1.Columns[1].Caption := '类型';
  ListView1.Columns[1].Width := 130;
  ListView1.Columns[2].Caption := '大小';
  ListView1.Columns[2].Width := 110;
end;

function TForm1.CatOfNode(ANode: TTreeNode): Integer;
var
  N: TTreeNode;
begin
  Result := 0;
  N := ANode;
  while (N <> nil) and (N.Data = nil) do
    N := N.Parent;
  if N <> nil then
    Result := PtrInt(N.Data);
end;

procedure TForm1.SelectTreeByCat(ACat: Integer);
var
  i: Integer;
  N: TTreeNode;
begin
  for i := 0 to TreeView1.Items.Count - 1 do
  begin
    N := TreeView1.Items[i];
    if (N.Data <> nil) and (PtrInt(N.Data) = ACat) then
    begin
      TreeView1.Selected := N;
      Exit;
    end;
  end;
end;

procedure TForm1.Populate(ACat: Integer; ASortBySize: Boolean; ADesc: Boolean);
var
  Arr: array of TFileRec;

  procedure AddFile(const AName, AKind: string; ASizeKB, AIcon: Integer);
  begin
    SetLength(Arr, Length(Arr) + 1);
    Arr[High(Arr)].Name := AName;
    Arr[High(Arr)].Kind := AKind;
    Arr[High(Arr)].SizeKB := ASizeKB;
    Arr[High(Arr)].Icon := AIcon;
  end;

var
  i, j: Integer;
  Tmp: TFileRec;
  Item: TListItem;
begin
  FPopulating := True;
  ListView1.Items.BeginUpdate;
  try
    ListView1.Items.Clear;
    case ACat of
      0:
        begin
          AddFile('readme.txt', 'TXT 文本', 12, 1);
          AddFile('notes.md', 'Markdown', 28, 1);
          AddFile('manual.pdf', 'PDF 文档', 480, 1);
          AddFile('changelog.txt', 'TXT 文本', 6, 1);
          AddFile('license.txt', 'TXT 文本', 3, 1);
        end;
      1:
        begin
          AddFile('logo.bmp', 'BMP 图像', 96, 2);
          AddFile('shot1.png', 'PNG 图像', 240, 2);
          AddFile('shot2.png', 'PNG 图像', 182, 2);
          AddFile('banner.jpg', 'JPEG 图像', 310, 2);
        end;
      else
        begin
          AddFile('metrics.csv', 'CSV 数据', 44, 3);
          AddFile('users.json', 'JSON 数据', 19, 3);
          AddFile('config.ini', 'INI 配置', 2, 3);
          AddFile('events.log', '日志文件', 860, 3);
        end;
    end;

    if ASortBySize then
      for i := 0 to High(Arr) - 1 do
        for j := i + 1 to High(Arr) do
          if (ADesc and (Arr[j].SizeKB > Arr[i].SizeKB)) or
             ((not ADesc) and (Arr[j].SizeKB < Arr[i].SizeKB)) then
          begin
            Tmp := Arr[i];
            Arr[i] := Arr[j];
            Arr[j] := Tmp;
          end;

    for i := 0 to High(Arr) do
    begin
      Item := ListView1.Items.Add;
      Item.Caption := Arr[i].Name;
      Item.ImageIndex := Arr[i].Icon;
      Item.SubItems.Add(Arr[i].Kind);
      Item.SubItems.Add(IntToStr(Arr[i].SizeKB) + ' KB');
    end;
  finally
    ListView1.Items.EndUpdate;
    FPopulating := False;
  end;
  FCurrentCat := ACat;
  if ACat = 0 then
  begin
    StatusBar1.Panels[0].Text := '当前目录：文档（5 项）';
    LabelList.Caption := 'TListView - 当前目录：文档（SmallImages 16×16）';
  end
  else if ACat = 1 then
  begin
    StatusBar1.Panels[0].Text := '当前目录：图像（4 项）';
    LabelList.Caption := 'TListView - 当前目录：图像（LargeImages 32×32）';
  end
  else
  begin
    StatusBar1.Panels[0].Text := '当前目录：数据（4 项）';
    LabelList.Caption := 'TListView - 当前目录：数据（Checkboxes + MultiSelect）';
  end;
end;

procedure TForm1.SetViewIndex(AIndex: Integer);
begin
  if AIndex = 1 then
    ListView1.ViewStyle := vsList
  else if AIndex = 2 then
    ListView1.ViewStyle := vsIcon
  else
    ListView1.ViewStyle := vsReport;
end;

procedure TForm1.ApplyState(AState: Integer);
begin
  FReady := False;
  try
    if AState = 2 then
    begin
      CheckBoxCheck.Checked := True;
      CheckBoxMulti.Checked := True;
      ListView1.Checkboxes := True;
      ListView1.MultiSelect := True;
      ComboBoxView.ItemIndex := 0;
      SetViewIndex(0);
      SelectTreeByCat(2);
      Populate(2, True, True);
      if ListView1.Items.Count > 0 then ListView1.Items[0].Checked := True;
      if ListView1.Items.Count > 2 then ListView1.Items[2].Checked := True;
      if ListView1.Items.Count > 0 then ListView1.Items[0].Selected := True;
      StatusBar1.Panels[1].Text := '状态 2：数据目录 + 复选框 + 多选 + 按大小降序';
    end
    else if AState = 3 then
    begin
      CheckBoxCheck.Checked := False;
      CheckBoxMulti.Checked := True;
      ListView1.Checkboxes := False;
      ListView1.MultiSelect := True;
      ComboBoxView.ItemIndex := 2;
      SetViewIndex(2);
      SelectTreeByCat(1);
      Populate(1, False, False);
      if ListView1.Items.Count > 0 then ListView1.Items[0].Selected := True;
      StatusBar1.Panels[1].Text := '状态 3：图像目录 + vsIcon 大图标（LargeImages 32×32）';
    end
    else
    begin
      CheckBoxCheck.Checked := False;
      CheckBoxMulti.Checked := True;
      ListView1.Checkboxes := False;
      ListView1.MultiSelect := True;
      ComboBoxView.ItemIndex := 0;
      SetViewIndex(0);
      SelectTreeByCat(0);
      Populate(0, False, False);
      if ListView1.Items.Count > 0 then ListView1.Items[0].Selected := True;
      StatusBar1.Panels[1].Text := '状态 1：文档目录 + vsReport 详细信息 + SmallImages';
    end;
  finally
    FReady := True;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FReady := False;
  FPopulating := False;
  FCurrentCat := 0;
  FSortDesc := True;
  ComboBoxView.Items.Clear;
  ComboBoxView.Items.Add('详细信息 (vsReport)');
  ComboBoxView.Items.Add('列表 (vsList)');
  ComboBoxView.Items.Add('大图标 (vsIcon)');
  ComboBoxView.ItemIndex := 0;
  BuildGlyphs;
  BuildTree;
  TreeView1.FullExpand;
  BuildListColumns;
  ListView1.ViewStyle := vsReport;
  ListView1.MultiSelect := True;
  FReady := True;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  ApplyState(FState);
end;

procedure TForm1.TreeView1SelectionChanged(Sender: TObject);
var
  Cat: Integer;
begin
  if (not FReady) or FPopulating then Exit;
  if TreeView1.Selected = nil then Exit;
  Cat := CatOfNode(TreeView1.Selected);
  if Cat <> FCurrentCat then
    Populate(Cat, False, False)
  else
    Populate(Cat, False, False);
  StatusBar1.Panels[1].Text := 'TTreeView 选中节点：' + TreeView1.Selected.Text;
end;

procedure TForm1.ListView1ColumnClick(Sender: TObject; Column: TListColumn);
begin
  if Column = nil then Exit;
  if Column.Index = 2 then
  begin
    FSortDesc := not FSortDesc;
    Populate(FCurrentCat, True, FSortDesc);
    if FSortDesc then
      StatusBar1.Panels[1].Text := '列头点击：按大小降序'
    else
      StatusBar1.Panels[1].Text := '列头点击：按大小升序';
  end
  else
    StatusBar1.Panels[1].Text := '列头点击：' + Column.Caption;
end;

procedure TForm1.ListView1SelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
begin
  if FPopulating then Exit;
  if Selected and (Item <> nil) then
  begin
    if Item.Checked then
      StatusBar1.Panels[1].Text := '选中（已勾选）：' + Item.Caption
    else
      StatusBar1.Panels[1].Text := '选中：' + Item.Caption;
  end;
end;

procedure TForm1.ComboBoxViewChange(Sender: TObject);
begin
  if not FReady then Exit;
  SetViewIndex(ComboBoxView.ItemIndex);
  StatusBar1.Panels[1].Text := '视图模式切换：' + ComboBoxView.Items[ComboBoxView.ItemIndex];
end;

procedure TForm1.CheckBoxCheckChange(Sender: TObject);
begin
  if not FReady then Exit;
  ListView1.Checkboxes := CheckBoxCheck.Checked;
end;

procedure TForm1.CheckBoxMultiChange(Sender: TObject);
begin
  if not FReady then Exit;
  ListView1.MultiSelect := CheckBoxMulti.Checked;
end;

end.