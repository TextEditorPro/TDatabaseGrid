unit FMX.DatabaseGrid.ColumnListDialog;

interface

uses
  System.Classes, Data.DB, FMX.DatabaseGrid, FMX.DatabaseGrid.Columns, FMX.DatabaseGrid.ListDataSet, FMX.Forms, FMX.Graphics;

type
  TDatabaseGridColumnListDialog = class(TForm)
  strict private
    FColumns: TArray<TDatabaseGridColumn>;
    FDataSet: TDatabaseGridListDataSet;
    FDataSource: TDataSource;
    FGrid: TDatabaseGrid;
    function GetValueText(const AColumn: TDatabaseGridColumn): string;
    procedure Accept;
    procedure GridDblClick(ASender: TObject);
  public
    constructor CreateDialog(const AGrid: TCustomDatabaseGrid; const AFont: TFont);
    destructor Destroy; override;
    class function Execute(const AGrid: TCustomDatabaseGrid; const AFont: TFont; var AColumn: TDatabaseGridColumn): Boolean;
    procedure KeyDown(var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState); override;
  end;

implementation

uses
  System.Math, System.SysUtils, System.Types, System.UITypes, FMX.Controls, FMX.DatabaseGrid.Consts, FMX.DatabaseGrid.FieldValues,
  FMX.DatabaseGrid.Language, FMX.DatabaseGrid.PopupForm, FMX.DatabaseGrid.Types, FMX.Types;

const
  VALUE_FIELD_SIZE = 1024;

constructor TDatabaseGridColumnListDialog.CreateDialog(const AGrid: TCustomDatabaseGrid; const AFont: TFont);
var
  LBitmap: FMX.Graphics.TBitmap;
  LColumn: TDatabaseGridColumn;
  LColumnWidth: Integer;
  LGridRect, LWorkArea: TRectF;
  LDetails, LText: string;
  LMeasuring: Boolean;
begin
  inherited CreateNew(nil);

  AssignDatabaseGridStyleBook(Self, AGrid);

  BorderIcons := [TBorderIcon.biSystemMenu];
  BorderStyle := TFmxFormBorderStyle.SizeToolWin;
  Caption := SDatabaseGridJumpToColumnCaption;
  Position := TFormPosition.Designed;

  ClientWidth := 480;
  ClientHeight := 400;
  Constraints.MinWidth := Width div 2;
  Constraints.MinHeight := Height div 2;

  FDataSet := TDatabaseGridListDataSet.Create(Self);
  FDataSet.FieldDefs.Add('COLUMN', ftWideString, 256);
  FDataSet.FieldDefs.Add('VALUE', ftWideString, VALUE_FIELD_SIZE);

  LColumnWidth := 0;

  LBitmap := FMX.Graphics.TBitmap.Create(1, 1);
  try
    LMeasuring := LBitmap.Canvas.BeginScene;
    try
      LBitmap.Canvas.Font.Assign(AFont);

      for var LIndex := 0 to AGrid.Columns.Count - 1 do
      begin
        LColumn := AGrid.Columns[LIndex];

        if not LColumn.Visible then
          Continue;

        LText := LColumn.Title.DisplayCaption;
        LDetails := '';

        if not LColumn.FieldName.IsEmpty and not SameText(LColumn.FieldName, LText) then
          LDetails := LColumn.FieldName;

        if not LColumn.Title.SubCaption.IsEmpty then
          LDetails := if LDetails.IsEmpty then LColumn.Title.SubCaption else LDetails + ', ' + LColumn.Title.SubCaption;

        if not LDetails.IsEmpty then
          LText := LText + ' (' + LDetails + ')';

        FDataSet.AddRow([LText, GetValueText(LColumn)]);
        FColumns := FColumns + [LColumn];

        if LMeasuring then
          LColumnWidth := Max(LColumnWidth, Ceil(LBitmap.Canvas.TextWidth(LText)));
      end;
    finally
      if LMeasuring then
        LBitmap.Canvas.EndScene;
    end;
  finally
    LBitmap.Free;
  end;

  FDataSet.Open;

  FDataSource := TDataSource.Create(Self);
  FDataSource.DataSet := FDataSet;

  FGrid := TDatabaseGrid.Create(Self);
  FGrid.Parent := Self;
  FGrid.Stored := False;
  FGrid.Align := TAlignLayout.Client;
  FGrid.Font.Assign(AFont);
  FGrid.Colors.Assign(AGrid.Colors);
  FGrid.Indicator.Visible := False;
  FGrid.Indicator.TitleMenu.Commands.SetVisible([Low(TDatabaseGridTitleMenuCommand)..High(TDatabaseGridTitleMenuCommand)], False);
  FGrid.Options := [dgoAlwaysShowSelection, dgoAutoFitColumns, dgoColumnResize, dgoShowHints];
  FGrid.SearchPanel.Options := [spoFilterOnTyping, spoHighlightMatches];
  FGrid.SearchPanel.Visible := True;
  FGrid.OnDblClick := GridDblClick;

  LColumn := FGrid.Columns.Add;
  LColumn.Options := LColumn.Options - [coAutoFit];
  LColumn.FieldName := 'COLUMN';
  LColumn.Title.Caption := SDatabaseGridColumn;
  LColumn.Width := Min(LColumnWidth + 24, ClientWidth div 2);

  LColumn := FGrid.Columns.Add;
  LColumn.FieldName := 'VALUE';
  LColumn.Title.Caption := SDatabaseGridValue;

  FGrid.DataSource := FDataSource;

  ActiveControl := FGrid;

  LGridRect := TRectF.Create(AGrid.LocalToScreen(TPointF.Zero), AGrid.Width, AGrid.Height);
  LWorkArea := Screen.DisplayFromRect(LGridRect).WorkareaRect;
  Left := EnsureRange(Round(LGridRect.CenterPoint.X) - Width div 2, Round(LWorkArea.Left),
    Max(Round(LWorkArea.Right) - Width, Round(LWorkArea.Left)));
  Top := EnsureRange(Round(LGridRect.CenterPoint.Y) - Height div 2, Round(LWorkArea.Top),
    Max(Round(LWorkArea.Bottom) - Height, Round(LWorkArea.Top)));
end;

destructor TDatabaseGridColumnListDialog.Destroy;
begin
  TThread.RemoveQueuedEvents(Accept);

  inherited Destroy;
end;

class function TDatabaseGridColumnListDialog.Execute(const AGrid: TCustomDatabaseGrid; const AFont: TFont;
  var AColumn: TDatabaseGridColumn): Boolean;
var
  LDialog: TDatabaseGridColumnListDialog;
begin
  LDialog := TDatabaseGridColumnListDialog.CreateDialog(AGrid, AFont);
  try
    for var LIndex := 0 to High(LDialog.FColumns) do
    if LDialog.FColumns[LIndex] = AColumn then
      LDialog.FDataSet.RecNo := LIndex + 1;

    Result := (LDialog.ShowModal = mrOk) and (LDialog.FDataSet.RowIndex >= 0);

    if Result then
      AColumn := LDialog.FColumns[LDialog.FDataSet.RowIndex];
  finally
    LDialog.Free;
  end;
end;

function TDatabaseGridColumnListDialog.GetValueText(const AColumn: TDatabaseGridColumn): string;
var
  LDataSet: TDataSet;
begin
  if not Assigned(AColumn.Field) then
    Exit('');

  LDataSet := AColumn.Field.DataSet;

  if not LDataSet.Active or LDataSet.IsEmpty and (LDataSet.State <> dsInsert) or AColumn.Field.IsNull then
    Exit('');

  Result := Copy(AdjustLineBreaks(GetFieldText(AColumn.Field), tlbsLF).Replace(TControlCharacters.LineFeed, ' '), 1, VALUE_FIELD_SIZE);
end;

procedure TDatabaseGridColumnListDialog.Accept;
begin
  if FDataSet.RowIndex >= 0 then
    ModalResult := mrOk;
end;

procedure TDatabaseGridColumnListDialog.GridDblClick(ASender: TObject);
var
  LPoint: TPointF;
begin
  LPoint := FGrid.ScreenToLocal(Screen.MousePos);

  if FGrid.GetAreaAt(Trunc(LPoint.X), Trunc(LPoint.Y)) = gaData then
    Accept;
end;

procedure TDatabaseGridColumnListDialog.KeyDown(var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState);
begin
  case AKey of
    vkEscape:
      begin
        AKey := 0;

        ModalResult := mrCancel;
      end;
    vkReturn:
      if FGrid.IsFocused then
      begin
        AKey := 0;

        Accept;
      end
      else
        TThread.ForceQueue(nil, Accept);
  end;

  inherited KeyDown(AKey, AKeyChar, AShift);
end;

end.
