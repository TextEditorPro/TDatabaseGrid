unit DatabaseGrid.ColumnListDialog;

interface

uses
  Winapi.Messages, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.Graphics, Data.DB, DatabaseGrid, DatabaseGrid.Columns, DatabaseGrid.Consts,
  DatabaseGrid.ListDataSet;

type
  TDatabaseGridColumnListDialog = class(TCustomForm)
  strict private
    FBookmarks: TArray<TBookmark>;
    FCheckList: Boolean;
    FColumns: TArray<TDatabaseGridColumn>;
    FDataSet: TDatabaseGridListDataSet;
    FDataSource: TDataSource;
    FGrid: TDatabaseGrid;
    FRequireChecked: Boolean;
    function GetValueText(const AColumn: TDatabaseGridColumn): string;
    procedure Accept;
    procedure AddButtons;
    procedure FormKeyDown(ASender: TObject; var AKey: Word; AShift: TShiftState);
    procedure GridDblClick(ASender: TObject);
    procedure OKButtonClick(ASender: TObject);
    procedure SetChecked(const AChecked: TArray<Boolean>);
    procedure WMAccept(var AMessage: TMessage); message TDatabaseGridMessage.WM_ACCEPT;
  public
    constructor CreateDialog(const AGrid: TCustomDatabaseGrid; const AFont: TFont; const ACaption: string;
      const AColumns: TArray<TDatabaseGridColumn>; const ACheckList: Boolean);
    class function Execute(const AGrid: TCustomDatabaseGrid; const AFont: TFont; var AColumn: TDatabaseGridColumn): Boolean;
    class function ExecuteCheckList(const AGrid: TCustomDatabaseGrid; const AFont: TFont; const ACaption: string;
      const AColumns: TArray<TDatabaseGridColumn>; const ARequireChecked: Boolean; var AChecked: TArray<Boolean>): Boolean;
  end;

implementation

uses
  Winapi.Windows, System.Math, System.SysUtils, System.Types, System.UITypes, DatabaseGrid.ColumnFilter.Popup, DatabaseGrid.FieldValues,
  DatabaseGrid.Language, DatabaseGrid.PopupForm, DatabaseGrid.Types;

const
  BUTTON_HEIGHT = 25;
  BUTTON_MARGIN = 8;
  BUTTON_WIDTH = 75;
  VALUE_FIELD_SIZE = 1024;

constructor TDatabaseGridColumnListDialog.CreateDialog(const AGrid: TCustomDatabaseGrid; const AFont: TFont; const ACaption: string;
  const AColumns: TArray<TDatabaseGridColumn>; const ACheckList: Boolean);
var
  LBitmap: Vcl.Graphics.TBitmap;
  LColumn: TDatabaseGridColumn;
  LColumnWidth: Integer;
  LGridRect, LWorkArea: TRect;
  LDetails, LText: string;
begin
  inherited CreateNew(nil);

  FCheckList := ACheckList;

  BorderIcons := [biSystemMenu];
  BorderStyle := bsSizeToolWin;
  Caption := ACaption;
  Color := GetDatabaseGridSystemColor(clBtnFace);
  Font.Assign(AFont);
  KeyPreview := True;
  Position := poDesigned;
  OnKeyDown := FormKeyDown;

  ClientWidth := MulDiv(480, AGrid.CurrentPPI, USER_DEFAULT_SCREEN_DPI);
  ClientHeight := MulDiv(400, AGrid.CurrentPPI, USER_DEFAULT_SCREEN_DPI);
  Constraints.MinWidth := Width div 2;
  Constraints.MinHeight := Height div 2;

  FDataSet := TDatabaseGridListDataSet.Create(Self);
  FDataSet.FieldDefs.Add('COLUMN', ftWideString, 256);
  FDataSet.FieldDefs.Add('VALUE', ftWideString, VALUE_FIELD_SIZE);

  LColumnWidth := 0;

  LBitmap := Vcl.Graphics.TBitmap.Create;
  try
    LBitmap.Canvas.Font.Assign(Font);

    for var LIndex := 0 to High(AColumns) do
    begin
      LColumn := AColumns[LIndex];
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
      LColumnWidth := Max(LColumnWidth, LBitmap.Canvas.TextWidth(LText));
    end;
  finally
    LBitmap.Free;
  end;

  FDataSet.Open;

  FDataSource := TDataSource.Create(Self);
  FDataSource.DataSet := FDataSet;

  FGrid := TDatabaseGrid.Create(Self);
  FGrid.Parent := Self;
  FGrid.Align := alClient;
  FGrid.Colors.Assign(AGrid.Colors);
  FGrid.Indicator.TitleMenu.Commands.SetVisible([Low(TDatabaseGridTitleMenuCommand)..High(TDatabaseGridTitleMenuCommand)], False);
  FGrid.Options := [dgoAlwaysShowSelection, dgoAutoFitColumns, dgoColumnResize, dgoShowHints];

  if FCheckList then
  begin
    FGrid.Indicator.Options := [ioShowCheckBox];
    FGrid.Indicator.TitleMenu.Commands.SetVisible([tmcSelectAll, tmcInvertSelection, tmcUnselectAll], True);
    FGrid.Options := FGrid.Options + [dgoMultiSelect];

    FGrid.Colors.SelectionBackground := FGrid.Colors.DataBackground;
    FGrid.Colors.SelectionBackgroundUnfocused := FGrid.Colors.DataBackground;
    FGrid.Colors.SelectionForeground := FGrid.Colors.DataForeground;
    FGrid.Colors.SelectionForegroundUnfocused := FGrid.Colors.DataForeground;

    AddButtons;
  end
  else
    FGrid.Indicator.Visible := False;

  FGrid.SearchPanel.Options := [spoFilterOnTyping, spoHighlightMatches];
  FGrid.SearchPanel.Visible := True;
  FGrid.OnDblClick := GridDblClick;

  LColumn := FGrid.Columns.Add;
  LColumn.Options := LColumn.Options - [coAutoFit];
  LColumn.FieldName := 'COLUMN';
  LColumn.Title.Caption := SDatabaseGridColumn;
  LColumn.Width := Min(LColumnWidth + MulDiv(24, AGrid.CurrentPPI, USER_DEFAULT_SCREEN_DPI), ClientWidth div 2);

  LColumn := FGrid.Columns.Add;
  LColumn.FieldName := 'VALUE';
  LColumn.Title.Caption := SDatabaseGridValue;

  FGrid.DataSource := FDataSource;

  ActiveControl := FGrid;

  LGridRect := TRect.Create(AGrid.ClientToScreen(Point(0, 0)), AGrid.ClientWidth, AGrid.ClientHeight);
  LWorkArea := Screen.MonitorFromRect(LGridRect).WorkareaRect;
  Left := EnsureRange(LGridRect.CenterPoint.X - Width div 2, LWorkArea.Left, Max(LWorkArea.Right - Width, LWorkArea.Left));
  Top := EnsureRange(LGridRect.CenterPoint.Y - Height div 2, LWorkArea.Top, Max(LWorkArea.Bottom - Height, LWorkArea.Top));
end;

class function TDatabaseGridColumnListDialog.Execute(const AGrid: TCustomDatabaseGrid; const AFont: TFont;
  var AColumn: TDatabaseGridColumn): Boolean;
var
  LColumns: TArray<TDatabaseGridColumn>;
  LDialog: TDatabaseGridColumnListDialog;
begin
  LColumns := nil;

  for var LIndex := 0 to AGrid.Columns.Count - 1 do
  if AGrid.Columns[LIndex].Visible then
    LColumns := LColumns + [AGrid.Columns[LIndex]];

  LDialog := TDatabaseGridColumnListDialog.CreateDialog(AGrid, AFont, SDatabaseGridJumpToColumnCaption, LColumns, False);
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

class function TDatabaseGridColumnListDialog.ExecuteCheckList(const AGrid: TCustomDatabaseGrid; const AFont: TFont;
  const ACaption: string; const AColumns: TArray<TDatabaseGridColumn>; const ARequireChecked: Boolean;
  var AChecked: TArray<Boolean>): Boolean;
var
  LDialog: TDatabaseGridColumnListDialog;
begin
  LDialog := TDatabaseGridColumnListDialog.CreateDialog(AGrid, AFont, ACaption, AColumns, True);
  try
    LDialog.FRequireChecked := ARequireChecked;
    LDialog.SetChecked(AChecked);

    Result := LDialog.ShowModal = mrOk;

    if Result then
    for var LIndex := 0 to High(AChecked) do
      AChecked[LIndex] := LDialog.FGrid.SelectedRows.IsSelected(LDialog.FBookmarks[LIndex]);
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
  if FCheckList then
  begin
    if not FRequireChecked or (FGrid.SelectedRows.Count > 0) then
      ModalResult := mrOk;
  end
  else
  if FDataSet.RowIndex >= 0 then
    ModalResult := mrOk;
end;

procedure TDatabaseGridColumnListDialog.AddButtons;
var
  LButton: TDatabaseGridPopupButton;
  LHeight, LMargin, LWidth: Integer;
begin
  LHeight := MulDiv(BUTTON_HEIGHT, CurrentPPI, USER_DEFAULT_SCREEN_DPI);
  LMargin := MulDiv(BUTTON_MARGIN, CurrentPPI, USER_DEFAULT_SCREEN_DPI);
  LWidth := MulDiv(BUTTON_WIDTH, CurrentPPI, USER_DEFAULT_SCREEN_DPI);

  FGrid.Align := alNone;
  FGrid.SetBounds(0, 0, ClientWidth, ClientHeight - LHeight - 2 * LMargin);
  FGrid.Anchors := [akLeft, akTop, akRight, akBottom];

  LButton := TDatabaseGridPopupButton.Create(Self);
  LButton.Parent := Self;
  LButton.SetBounds(ClientWidth - 2 * (LWidth + LMargin), ClientHeight - LHeight - LMargin, LWidth, LHeight);
  LButton.Anchors := [akRight, akBottom];
  LButton.Caption := SDatabaseGridOK;
  LButton.OnClick := OKButtonClick;

  LButton := TDatabaseGridPopupButton.Create(Self);
  LButton.Parent := Self;
  LButton.SetBounds(ClientWidth - LWidth - LMargin, ClientHeight - LHeight - LMargin, LWidth, LHeight);
  LButton.Anchors := [akRight, akBottom];
  LButton.Caption := SDatabaseGridCancel;
  LButton.ModalResult := mrCancel;
end;

procedure TDatabaseGridColumnListDialog.FormKeyDown(ASender: TObject; var AKey: Word; AShift: TShiftState);
begin
  case AKey of
    vkEscape:
      begin
        AKey := 0;

        ModalResult := mrCancel;
      end;
    vkReturn:
      if ActiveControl is TDatabaseGridPopupButton then
        Exit
      else
      if FGrid.Focused then
      begin
        AKey := 0;

        Accept;
      end
      else
        PostMessage(Handle, TDatabaseGridMessage.WM_ACCEPT, 0, 0);
  end;
end;

procedure TDatabaseGridColumnListDialog.GridDblClick(ASender: TObject);
var
  LPoint: TPoint;
begin
  LPoint := FGrid.ScreenToClient(Mouse.CursorPos);

  if not FCheckList and (FGrid.GetAreaAt(LPoint.X, LPoint.Y) = gaData) then
    Accept;
end;

procedure TDatabaseGridColumnListDialog.OKButtonClick(ASender: TObject);
begin
  Accept;
end;

procedure TDatabaseGridColumnListDialog.SetChecked(const AChecked: TArray<Boolean>);
begin
  SetLength(FBookmarks, Length(FColumns));

  FDataSet.DisableControls;
  try
    for var LIndex := 0 to High(FColumns) do
    begin
      FDataSet.RecNo := LIndex + 1;

      FBookmarks[LIndex] := FDataSet.Bookmark;

      FGrid.SelectedRows.Select(FBookmarks[LIndex], AChecked[LIndex]);
    end;

    FDataSet.First;
  finally
    FDataSet.EnableControls;
  end;
end;

procedure TDatabaseGridColumnListDialog.WMAccept(var AMessage: TMessage);
begin
  Accept;
end;

end.
