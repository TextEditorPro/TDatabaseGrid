unit DatabaseGridDemo.Frame.Customers;

interface

uses
  System.Classes, System.ImageList, System.SysUtils, System.Types, Data.DB, Datasnap.DBClient, FMX.Controls, FMX.Controls.Presentation,
  FMX.DatabaseGrid, FMX.DatabaseGrid.Columns, FMX.DatabaseGrid.SearchPanel, FMX.DatabaseGrid.Types, FMX.Forms, FMX.Graphics, FMX.ImgList,
  FMX.Layouts, FMX.Menus, FMX.StdCtrls, FMX.Types;

type
  TFrameCustomers = class(TFrame)
    ClientDataSet: TClientDataSet;
    ClientDataSetACTIVE: TBooleanField;
    ClientDataSetAMOUNT: TCurrencyField;
    ClientDataSetCITY: TStringField;
    ClientDataSetCOUNTRY: TStringField;
    ClientDataSetCOUNTRYID: TIntegerField;
    ClientDataSetCREATED: TDateField;
    ClientDataSetID: TIntegerField;
    ClientDataSetNAME: TStringField;
    ClientDataSetNOTES: TMemoField;
    ClientDataSetPRIORITY: TIntegerField;
    CountryDataSet: TClientDataSet;
    CountryDataSetID: TIntegerField;
    CountryDataSetNAME: TStringField;
    DatabaseGrid: TDatabaseGrid;
    DatabaseGridOrders: TDatabaseGrid;
    DataSource: TDataSource;
    OrdersDataSet: TClientDataSet;
    OrdersDataSetORDERDATE: TDateField;
    OrdersDataSetORDERNO: TIntegerField;
    OrdersDataSetPRODUCT: TStringField;
    OrdersDataSetQUANTITY: TIntegerField;
    OrdersDataSetTOTAL: TCurrencyField;
    OrdersDataSource: TDataSource;
    SpeedButtonZoomIn: TSpeedButton;
    SpeedButtonZoomOut: TSpeedButton;
    SpeedButtonZoomReset: TSpeedButton;
    StatusImageList: TImageList;
    StatusLabel: TLabel;
    StatusPanel: TLayout;
    procedure DatabaseGridDrawColumnCell(ASender: TObject; const AColumn: TDatabaseGridColumn; const ACanvas: TCanvas;
      const ARect: TRect; const AState: TDatabaseGridDrawCellStates; var AParams: TDatabaseGridDrawCellParams);
    procedure DatabaseGridIndicatorTitleMenuPopup(ASender: TObject; const AMenu: TPopupMenu);
    procedure DatabaseGridRefresh(ASender: TObject);
    procedure DatabaseGridRowPanelExpanding(ASender: TObject; var AAllow: Boolean);
    procedure DatabaseGridScroll(ASender: TObject);
    procedure DatabaseGridSearchPanelItemChange(ASender: TObject; const AItem: TDatabaseGridSearchPanelItem);
    procedure DatabaseGridSelectionChanged(ASender: TObject);
    procedure DatabaseGridZoomChange(ASender: TObject);
    procedure DataSourceDataChange(ASender: TObject; AField: TField);
    procedure MenuItemShowCheckBoxesClick(ASender: TObject);
    procedure SpeedButtonZoomInClick(ASender: TObject);
    procedure SpeedButtonZoomOutClick(ASender: TObject);
    procedure SpeedButtonZoomResetClick(ASender: TObject);
  strict private
    FOrdersCustomerID: Integer;
    procedure AddCountries;
    procedure AddData(const ADataSet: TClientDataSet);
    procedure AddStatusImages;
    procedure LoadData;
    procedure LoadOrders;
    procedure UpdateStatus;
    procedure UpdateZoomButton;
  public
    procedure LoadDemoData;
  end;

implementation

{$R *.fmx}

uses
  System.UITypes, System.Variants, FMX.DatabaseGrid.Colors, FMX.DatabaseGrid.DataSetFeatures.ClientDataSet, DatabaseGridDemo.Images;

const
  DEMO_CITIES: array [0..4] of string = ('Helsinki', 'Tampere', 'Turku', 'Oulu', 'Kuopio');
  DEMO_COUNTRIES: array [0..4] of string = ('Finland', 'Sweden', 'Norway', 'Denmark', 'Estonia');
  DEMO_PRODUCTS: array [0..5] of string = ('Annual licence', 'Support contract', 'Training day', 'Consulting', 'Installation', 'Hardware');
  DEMO_ROW_COUNT = 100000;

procedure TFrameCustomers.AddCountries;
begin
  for var LIndex := 0 to High(DEMO_COUNTRIES) do
    CountryDataSet.AppendRecord([LIndex + 1, DEMO_COUNTRIES[LIndex]]);

  CountryDataSet.First;
end;

procedure TFrameCustomers.AddData(const ADataSet: TClientDataSet);
var
  LAmount: Currency;
  LCity, LName: string;
  LNotes: Variant;
begin
  for var LIndex := 1 to DEMO_ROW_COUNT do
  begin
    if LIndex mod 10 = 0 then
    begin
      LName := Format('Customer %d - a company with a long name that runs over', [LIndex]);
      LCity := '';
    end
    else
    begin
      LName := Format('Customer %d', [LIndex]);
      LCity := DEMO_CITIES[LIndex mod Length(DEMO_CITIES)];
    end;

    LAmount := (LIndex * 37 mod 100000) / 100;
    LNotes := Null;

    if LIndex mod 50 = 1 then
      LNotes := Format('Called on %d.1.' + sLineBreak + 'Wants an offer.', [LIndex mod 28 + 1]);

    ADataSet.AppendRecord([LIndex, LName, LCity, LAmount, EncodeDate(2026, 1, 1) + LIndex mod 365, LIndex mod 3 <> 0,
      LIndex mod Length(DEMO_COUNTRIES) + 1, LNotes, LIndex * 7 mod 11 mod 3]);
  end;
end;

procedure TFrameCustomers.AddStatusImages;
const
  DOT_COLORS: array [0..2, 0..1] of TAlphaColor = ((TAlphaColor($FF40A040), TAlphaColor($FF207020)),
    (TAlphaColor($FFF0C030), TAlphaColor($FFB08C10)), (TAlphaColor($FFE04040), TAlphaColor($FFA02020)));
  DOT_NAMES: array [0..2] of string = ('Low', 'Normal', 'High');
begin
  for var LIndex := 0 to High(DOT_NAMES) do
    AddDemoImage(StatusImageList, DOT_NAMES[LIndex],
      procedure(ACanvas: TCanvas)
      begin
        DrawDemoEllipse(ACanvas, TRectF.Create(3, 3, 13, 13), DOT_COLORS[LIndex, 1], DOT_COLORS[LIndex, 0]);
      end);

  AddDemoImage(StatusImageList, 'Priority',
    procedure(ACanvas: TCanvas)
    begin
      DrawDemoRectangle(ACanvas, TRectF.Create(3, 1, 4, 15), TAlphaColor($FF404040), TAlphaColor($FF404040));
      DrawDemoPolygon(ACanvas, [TPointF.Create(5, 2), TPointF.Create(14, 5), TPointF.Create(5, 9)], TAlphaColor($FFA02020),
        TAlphaColor($FFE04040));
    end);
end;

procedure TFrameCustomers.DatabaseGridDrawColumnCell(ASender: TObject; const AColumn: TDatabaseGridColumn;
  const ACanvas: TCanvas; const ARect: TRect; const AState: TDatabaseGridDrawCellStates;
  var AParams: TDatabaseGridDrawCellParams);
begin
  if (AColumn.Field <> ClientDataSetAMOUNT) or (dcHighlighted in AState) then
    Exit;

  if ClientDataSetAMOUNT.AsCurrency >= 900 then
  begin
    AParams.Background := BlendDatabaseGridColor(AParams.Background, TAlphaColors.Green, 30);
    AParams.FontStyle := AParams.FontStyle + [TFontStyle.fsBold];
  end
  else
  if ClientDataSetAMOUNT.AsCurrency < 50 then
    AParams.FontColor := BlendDatabaseGridColor(AParams.FontColor, TAlphaColors.Red, 70);
end;

procedure TFrameCustomers.DatabaseGridIndicatorTitleMenuPopup(ASender: TObject; const AMenu: TPopupMenu);
var
  LMenuItem: TMenuItem;
begin
  LMenuItem := TMenuItem.Create(AMenu);
  LMenuItem.Text := '-';

  AMenu.AddObject(LMenuItem);

  LMenuItem := TMenuItem.Create(AMenu);
  LMenuItem.Text := 'Show check boxes';
  LMenuItem.IsChecked := ioShowCheckBox in DatabaseGrid.Indicator.Options;
  LMenuItem.OnClick := MenuItemShowCheckBoxesClick;

  AMenu.AddObject(LMenuItem);
end;

procedure TFrameCustomers.DatabaseGridRefresh(ASender: TObject);
begin
  LoadData;
end;

procedure TFrameCustomers.DatabaseGridRowPanelExpanding(ASender: TObject; var AAllow: Boolean);
begin
  LoadOrders;
end;

procedure TFrameCustomers.DatabaseGridScroll(ASender: TObject);
begin
  UpdateStatus;
end;

procedure TFrameCustomers.DatabaseGridSearchPanelItemChange(ASender: TObject; const AItem: TDatabaseGridSearchPanelItem);
begin
  ClientDataSet.Filter := if AItem.ItemIndex > 0 then 'CITY = ' + QuotedStr(AItem.Value) else '';
  ClientDataSet.Filtered := True;
end;

procedure TFrameCustomers.DatabaseGridSelectionChanged(ASender: TObject);
begin
  UpdateStatus;
end;

procedure TFrameCustomers.DatabaseGridZoomChange(ASender: TObject);
begin
  UpdateZoomButton;
end;

procedure TFrameCustomers.DataSourceDataChange(ASender: TObject; AField: TField);
begin
  if not Assigned(AField) and DatabaseGrid.RowPanel.Expanded then
    LoadOrders;
end;

procedure TFrameCustomers.LoadData;
var
  LDataSet: TClientDataSet;
begin
  LDataSet := TClientDataSet.Create(nil);
  try
    for var LField in ClientDataSet.Fields do
    if LField.FieldKind = fkData then
      LDataSet.FieldDefs.Add(LField.FieldName, LField.DataType, LField.Size);

    LDataSet.CreateDataSet;
    LDataSet.LogChanges := False;

    AddData(LDataSet);

    ClientDataSet.Data := LDataSet.Data;
    ClientDataSet.LogChanges := False;
  finally
    LDataSet.Free;
  end;
end;

procedure TFrameCustomers.LoadDemoData;
begin
  CountryDataSet.CreateDataSet;
  CountryDataSet.LogChanges := False;

  OrdersDataSet.CreateDataSet;
  OrdersDataSet.LogChanges := False;

  AddCountries;
  AddStatusImages;

  for var LCity in DEMO_CITIES do
    DatabaseGrid.Columns.FindColumn('CITY').PickList.Add(LCity);

  LoadData;
  UpdateStatus;
  UpdateZoomButton;
end;

{ The row panel shows the orders of the current customer. They are made up from the customer number when the panel needs them. }
procedure TFrameCustomers.LoadOrders;
var
  LCustomerID, LQuantity: Integer;
begin
  if not ClientDataSet.Active or not OrdersDataSet.Active then
    Exit;

  LCustomerID := if ClientDataSet.IsEmpty then 0 else ClientDataSetID.AsInteger;

  if LCustomerID = FOrdersCustomerID then
    Exit;

  FOrdersCustomerID := LCustomerID;

  OrdersDataSet.DisableControls;
  try
    OrdersDataSet.EmptyDataSet;

    if LCustomerID > 0 then
      for var LIndex := 1 to LCustomerID mod 5 + 2 do
      begin
        LQuantity := (LCustomerID + LIndex * 3) mod 7 + 1;

        OrdersDataSet.AppendRecord([LCustomerID * 10 + LIndex, EncodeDate(2026, 1, 1) + (LCustomerID * 7 + LIndex * 31) mod 365,
          DEMO_PRODUCTS[(LCustomerID + LIndex) mod Length(DEMO_PRODUCTS)], LQuantity,
          LQuantity * (((LCustomerID * 13 + LIndex * 29) mod 90 + 10) * 5)]);
      end;

    OrdersDataSet.First;
  finally
    OrdersDataSet.EnableControls;
  end;
end;

procedure TFrameCustomers.MenuItemShowCheckBoxesClick(ASender: TObject);
begin
  DatabaseGrid.Indicator.SetOption(ioShowCheckBox, not (ioShowCheckBox in DatabaseGrid.Indicator.Options));
end;

procedure TFrameCustomers.SpeedButtonZoomInClick(ASender: TObject);
begin
  DatabaseGrid.ZoomIn;
end;

procedure TFrameCustomers.SpeedButtonZoomOutClick(ASender: TObject);
begin
  DatabaseGrid.ZoomOut;
end;

procedure TFrameCustomers.SpeedButtonZoomResetClick(ASender: TObject);
begin
  DatabaseGrid.ZoomReset;
end;

procedure TFrameCustomers.UpdateStatus;
begin
  if not ClientDataSet.Active then
    Exit;

  StatusLabel.Text := Format('Dataset record %d of %d - top row %d - selected rows %d', [ClientDataSet.RecNo,
    ClientDataSet.RecordCount, DatabaseGrid.TopRow, DatabaseGrid.SelectedRows.Count]);
end;

procedure TFrameCustomers.UpdateZoomButton;
begin
  SpeedButtonZoomReset.Text := Format('%d %%', [DatabaseGrid.ZoomPercentage]);
end;

end.
