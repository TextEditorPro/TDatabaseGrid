unit DatabaseGridDemo.Frame.DataGrouping;

interface

uses
  System.Classes, System.ImageList, System.SysUtils, System.Types, Data.DB, Datasnap.DBClient, FMX.Controls, FMX.Controls.Presentation,
  FMX.DatabaseGrid, FMX.DatabaseGrid.Groups, FMX.DatabaseGrid.Types, FMX.Forms, FMX.Graphics, FMX.ImgList, FMX.Layouts, FMX.StdCtrls,
  FMX.Types;

type
  TFrameDataGrouping = class(TFrame)
    ButtonCollapseAll: TButton;
    ButtonExpandAll: TButton;
    CheckBoxGroupByCity: TCheckBox;
    CheckBoxGroupByCountry: TCheckBox;
    DatabaseGrid: TDatabaseGrid;
    GroupImageList: TImageList;
    OrderDataSet: TClientDataSet;
    OrderDataSetAMOUNT: TCurrencyField;
    OrderDataSetCITY: TStringField;
    OrderDataSetCOUNTRY: TStringField;
    OrderDataSetCUSTOMER: TStringField;
    OrderDataSetID: TIntegerField;
    OrderDataSetORDERED: TDateField;
    OrderDataSource: TDataSource;
    SpeedButtonZoomIn: TSpeedButton;
    SpeedButtonZoomOut: TSpeedButton;
    SpeedButtonZoomReset: TSpeedButton;
    StatusLabel: TLabel;
    StatusPanel: TLayout;
    ToolPanel: TLayout;
    procedure ButtonCollapseAllClick(ASender: TObject);
    procedure ButtonExpandAllClick(ASender: TObject);
    procedure CheckBoxGroupByChange(ASender: TObject);
    procedure DatabaseGridDrawGroupRow(ASender: TObject; const ANode: TDatabaseGridGroupNode; const ACanvas: TCanvas;
      const ARect: TRect; const AState: TDatabaseGridDrawCellStates; var AParams: TDatabaseGridDrawGroupRowParams);
    procedure DatabaseGridGroupExpandedChange(ASender: TObject; const ANode: TDatabaseGridGroupNode);
    procedure DatabaseGridScroll(ASender: TObject);
    procedure DatabaseGridZoomChange(ASender: TObject);
    procedure OrderDataSetAfterScroll(ADataSet: TDataSet);
    procedure SpeedButtonZoomInClick(ASender: TObject);
    procedure SpeedButtonZoomOutClick(ASender: TObject);
    procedure SpeedButtonZoomResetClick(ASender: TObject);
  strict private
    procedure AddGroupImages;
    procedure AddOrders;
    procedure UpdateStatus;
    procedure UpdateZoomButton;
  public
    procedure LoadDemoData;
  end;

implementation

{$R *.fmx}

uses
  System.UITypes, DatabaseGridDemo.Images;

const
  DEMO_GROUP_IMAGE_CITY = 1;
  DEMO_GROUP_IMAGE_COUNTRY = 0;
  DEMO_ORDER_COUNT = 2000;

procedure TFrameDataGrouping.AddGroupImages;
begin
  AddDemoImage(GroupImageList, 'Country',
    procedure(ACanvas: TCanvas)
    begin
      DrawDemoEllipse(ACanvas, TRectF.Create(1, 1, 15, 15), TAlphaColor($FF205090), TAlphaColor($FF70B0E0));
      DrawDemoLine(ACanvas, TPointF.Create(1, 8), TPointF.Create(15, 8), TAlphaColor($FF205090));
      DrawDemoEllipse(ACanvas, TRectF.Create(4, 1, 12, 15), TAlphaColor($FF205090), TAlphaColors.Null);
    end);

  AddDemoImage(GroupImageList, 'City',
    procedure(ACanvas: TCanvas)
    begin
      DrawDemoPolygon(ACanvas, [TPointF.Create(1, 7), TPointF.Create(8, 1), TPointF.Create(15, 7)], TAlphaColor($FF306020),
        TAlphaColor($FF80C070));
      DrawDemoRectangle(ACanvas, TRectF.Create(3, 7, 13, 15), TAlphaColor($FF306020), TAlphaColor($FF80C070));
    end);
end;

procedure TFrameDataGrouping.AddOrders;
const
  CITIES: array [0..4, 0..2] of string = (('Helsinki', 'Tampere', 'Turku'), ('Stockholm', 'Gothenburg', 'Malmo'),
    ('Oslo', 'Bergen', 'Trondheim'), ('Copenhagen', 'Aarhus', 'Odense'), ('Tallinn', 'Tartu', 'Parnu'));
  COUNTRIES: array [0..4] of string = ('Finland', 'Sweden', 'Norway', 'Denmark', 'Estonia');
var
  LCountryIndex: Integer;
begin
  OrderDataSet.DisableControls;
  try
    for var LIndex := 1 to DEMO_ORDER_COUNT do
    begin
      LCountryIndex := LIndex * 7 mod Length(COUNTRIES);

      OrderDataSet.AppendRecord([LIndex, COUNTRIES[LCountryIndex], CITIES[LCountryIndex, LIndex * 11 mod 3],
        Format('Customer %d', [LIndex * 13 mod 400 + 1]), (LIndex * 53 mod 50000) / 100, EncodeDate(2026, 1, 1) + LIndex mod 280]);
    end;

    OrderDataSet.First;
  finally
    OrderDataSet.EnableControls;
  end;
end;

procedure TFrameDataGrouping.ButtonCollapseAllClick(ASender: TObject);
begin
  DatabaseGrid.Groups.CollapseAll;
end;

procedure TFrameDataGrouping.ButtonExpandAllClick(ASender: TObject);
begin
  DatabaseGrid.Groups.ExpandAll;
end;

procedure TFrameDataGrouping.CheckBoxGroupByChange(ASender: TObject);
begin
  { A check box loaded as checked reports the change while the frame is still being read. }
  if csLoading in ComponentState then
    Exit;

  DatabaseGrid.DataGrouping.Levels.BeginUpdate;
  try
    DatabaseGrid.DataGrouping.Levels.Clear;

    if CheckBoxGroupByCountry.IsChecked then
      DatabaseGrid.DataGrouping.Levels.Add.FieldName := 'COUNTRY';

    if CheckBoxGroupByCity.IsChecked then
      DatabaseGrid.DataGrouping.Levels.Add.FieldName := 'CITY';
  finally
    DatabaseGrid.DataGrouping.Levels.EndUpdate;
  end;

  UpdateStatus;
end;

procedure TFrameDataGrouping.DatabaseGridDrawGroupRow(ASender: TObject; const ANode: TDatabaseGridGroupNode;
  const ACanvas: TCanvas; const ARect: TRect; const AState: TDatabaseGridDrawCellStates;
  var AParams: TDatabaseGridDrawGroupRowParams);
begin
  if ANode.Field = OrderDataSetCOUNTRY then
  begin
    AParams.ImageIndex := DEMO_GROUP_IMAGE_COUNTRY;

    if ANode.Count > 0 then
      AParams.Text := Format('%s - %d cities, %d orders', [ANode.Text, ANode.Count, ANode.RecordCount])
    else
      AParams.Text := Format('%s - %d orders', [ANode.Text, ANode.RecordCount]);
  end
  else
  begin
    AParams.ImageIndex := DEMO_GROUP_IMAGE_CITY;
    AParams.Text := Format('%s - %d orders', [ANode.Text, ANode.RecordCount]);

    if ANode.Level > 0 then
      AParams.FontStyle := AParams.FontStyle - [TFontStyle.fsBold];
  end;
end;

procedure TFrameDataGrouping.DatabaseGridGroupExpandedChange(ASender: TObject; const ANode: TDatabaseGridGroupNode);
begin
  UpdateStatus;
end;

procedure TFrameDataGrouping.DatabaseGridScroll(ASender: TObject);
begin
  UpdateStatus;
end;

procedure TFrameDataGrouping.DatabaseGridZoomChange(ASender: TObject);
begin
  UpdateZoomButton;
end;

procedure TFrameDataGrouping.LoadDemoData;
begin
  AddGroupImages;

  OrderDataSet.CreateDataSet;
  OrderDataSet.LogChanges := False;

  AddOrders;

  if DatabaseGrid.Groups.Count > 0 then
  begin
    DatabaseGrid.Groups[0].Expanded := True;

    OrderDataSet.Locate('COUNTRY', DatabaseGrid.Groups[0].Text, []);
    DatabaseGrid.Groups.FocusedNode := DatabaseGrid.Groups[0];
  end;

  UpdateStatus;
  UpdateZoomButton;
end;

procedure TFrameDataGrouping.OrderDataSetAfterScroll(ADataSet: TDataSet);
begin
  UpdateStatus;
end;

procedure TFrameDataGrouping.SpeedButtonZoomInClick(ASender: TObject);
begin
  DatabaseGrid.ZoomIn;
end;

procedure TFrameDataGrouping.SpeedButtonZoomOutClick(ASender: TObject);
begin
  DatabaseGrid.ZoomOut;
end;

procedure TFrameDataGrouping.SpeedButtonZoomResetClick(ASender: TObject);
begin
  DatabaseGrid.ZoomReset;
end;

procedure TFrameDataGrouping.UpdateStatus;
var
  LNode: TDatabaseGridGroupNode;
  LText: string;
begin
  if not OrderDataSet.Active then
    Exit;

  LText := '';
  LNode := DatabaseGrid.Groups.CurrentNode;

  while Assigned(LNode) do
  begin
    LText := if LText.IsEmpty then LNode.Text else LNode.Text + ' / ' + LText;
    LNode := LNode.Parent;
  end;

  if LText.IsEmpty then
    LText := '-';

  StatusLabel.Text := Format('Order %d - group %s - %d groups - %d rows shown', [OrderDataSetID.AsInteger, LText,
    DatabaseGrid.Groups.NodeCount, DatabaseGrid.Groups.RowCount]);
end;

procedure TFrameDataGrouping.UpdateZoomButton;
begin
  SpeedButtonZoomReset.Text := Format('%d %%', [DatabaseGrid.ZoomPercentage]);
end;

end.
