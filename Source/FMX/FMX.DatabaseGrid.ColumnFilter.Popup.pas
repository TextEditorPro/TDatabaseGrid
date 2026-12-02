unit FMX.DatabaseGrid.ColumnFilter.Popup;

interface

uses
  System.Classes, System.Types, System.UITypes, FMX.Controls, FMX.DatabaseGrid.Columns, FMX.DatabaseGrid.PopupForm, FMX.DatabaseGrid.Types,
  FMX.Edit, FMX.Forms, FMX.Graphics, FMX.ListBox, FMX.StdCtrls, FMX.Types;

type
  TDatabaseGridPopupButton = FMX.StdCtrls.TButton;
  TDatabaseGridPopupComboBox = FMX.ListBox.TComboBox;
  TDatabaseGridPopupEdit = FMX.Edit.TEdit;
  TDatabaseGridPopupLabel = FMX.StdCtrls.TLabel;
  TDatabaseGridPopupListBox = FMX.ListBox.TListBox;

  TDatabaseGridPopupListDrawItemEvent = procedure(ASender: TObject; const ACanvas: TCanvas; const AIndex: Integer; const ARect: TRectF;
    const ASelected: Boolean) of object;
  TDatabaseGridPopupListMeasureItemEvent = procedure(ASender: TObject; const AIndex: Integer; var AHeight: Single) of object;

  TDatabaseGridPopupList = class(TControl)
  strict private
    FBorderColor: TAlphaColor;
    FColor: TAlphaColor;
    FFont: TFont;
    FItemHeight: Single;
    FItemIndex: Integer;
    FItems: TStringList;
    FOnDrawItem: TDatabaseGridPopupListDrawItemEvent;
    FOnMeasureItem: TDatabaseGridPopupListMeasureItemEvent;
    FScrollBar: TScrollBar;
    FShowBorder: Boolean;
    FTopIndex: Integer;
    FUpdatingScrollBar: Boolean;
    function GetBorderWidth: Single;
    function GetInnerRect: TRectF;
    function GetItemHeight(const AIndex: Integer): Single;
    function GetMaxTopIndex: Integer;
    function GetVisibleRowCount: Integer;
    procedure ItemsChange(ASender: TObject);
    procedure ScrollBarChange(ASender: TObject);
    procedure SetBorderColor(const AValue: TAlphaColor);
    procedure SetColor(const AValue: TAlphaColor);
    procedure SetFont(const AValue: TFont);
    procedure SetItemHeight(const AValue: Single);
    procedure SetItemIndex(const AValue: Integer);
    procedure SetShowBorder(const AValue: Boolean);
    procedure SetTopIndex(const AValue: Integer);
    procedure UpdateScrollBar;
  protected
    procedure KeyDown(var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState); override;
    procedure MouseWheel(AShift: TShiftState; AWheelDelta: Integer; var AHandled: Boolean); override;
    procedure Paint; override;
    procedure Resize; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function ItemAtPos(const APoint: TPointF; const AExisting: Boolean): Integer;
    function ItemRect(const AIndex: Integer): TRectF;
    property BorderColor: TAlphaColor read FBorderColor write SetBorderColor;
    property Color: TAlphaColor read FColor write SetColor;
    property Font: TFont read FFont write SetFont;
    property ItemHeight: Single read FItemHeight write SetItemHeight;
    property ItemIndex: Integer read FItemIndex write SetItemIndex;
    property Items: TStringList read FItems;
    property ShowBorder: Boolean read FShowBorder write SetShowBorder;
    property TopIndex: Integer read FTopIndex write SetTopIndex;
    property OnClick;
    property OnDrawItem: TDatabaseGridPopupListDrawItemEvent read FOnDrawItem write FOnDrawItem;
    property OnKeyDown;
    property OnMeasureItem: TDatabaseGridPopupListMeasureItemEvent read FOnMeasureItem write FOnMeasureItem;
    property OnMouseDown;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
  end;

  TDatabaseGridColumnSortEvent = procedure(ASender: TObject; const AColumn: TDatabaseGridColumn;
    const ASortMarker: TDatabaseGridSortMarker) of object;

  TDatabaseGridColumnFilterPopup = class(TDatabaseGridPopupForm)
  strict private type
    TResizeEdge = (reLeft, reTop, reRight, reBottom);
    TResizeEdges = set of TResizeEdge;
  strict private
    FAllValues: TStringList;
    FCancelButton: TDatabaseGridPopupButton;
    FCheckedValues: TStringList;
    FColumn: TDatabaseGridColumn;
    FDragChecked: Boolean;
    FDragging: Boolean;
    FMenuCommands: TArray<Integer>;
    FMenuHeight: Single;
    FMenuList: TDatabaseGridPopupList;
    FMinHeight: Single;
    FOKButton: TDatabaseGridPopupButton;
    FOnClearAllColumnFilters: TNotifyEvent;
    FOnSort: TDatabaseGridColumnSortEvent;
    FOptions: TDatabaseGridColumnFilterOptions;
    FResizeEdges: TResizeEdges;
    FResizeStartBounds: TRectF;
    FResizeStartPoint: TPointF;
    FSearchEdit: TDatabaseGridPopupEdit;
    FValuesList: TDatabaseGridPopupList;
    function GetHasValueList: Boolean;
    function GetItemValue(const AIndex: Integer): string;
    function GetResizeEdgesAt(const AX, AY: Single): TResizeEdges;
    function GetTextHeight: Single;
    function GetValuesTop: Single;
    function IsItemChecked(const AIndex: Integer): Boolean;
    procedure ButtonClick(ASender: TObject);
    procedure ExecuteMenuCommand(const AIndex: Integer);
    procedure FillValuesList;
    procedure FitHeight;
    procedure LayoutControls;
    procedure MenuListClick(ASender: TObject);
    procedure MenuListDrawItem(ASender: TObject; const ACanvas: TCanvas; const AIndex: Integer; const ARect: TRectF;
      const ASelected: Boolean);
    procedure MenuListKeyDown(ASender: TObject; var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState);
    procedure MenuListMeasureItem(ASender: TObject; const AIndex: Integer; var AHeight: Single);
    procedure MenuListMouseLeave(ASender: TObject);
    procedure MenuListMouseMove(ASender: TObject; AShift: TShiftState; AX, AY: Single);
    procedure SearchEditChange(ASender: TObject);
    procedure SetItemChecked(const AIndex: Integer; const AChecked: Boolean);
    procedure ShowConditionDialog;
    procedure ToggleItem(const AIndex: Integer);
    procedure UpdateResizeCursor(const AEdges: TResizeEdges);
    procedure ValuesListDrawItem(ASender: TObject; const ACanvas: TCanvas; const AIndex: Integer; const ARect: TRectF;
      const ASelected: Boolean);
    procedure ValuesListKeyDown(ASender: TObject; var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState);
    procedure ValuesListMouseDown(ASender: TObject; AButton: TMouseButton; AShift: TShiftState; AX, AY: Single);
    procedure ValuesListMouseLeave(ASender: TObject);
    procedure ValuesListMouseMove(ASender: TObject; AShift: TShiftState; AX, AY: Single);
    procedure ValuesListMouseUp(ASender: TObject; AButton: TMouseButton; AShift: TShiftState; AX, AY: Single);
  protected
    procedure DialogKey(var AKey: Word; AShift: TShiftState); override;
    procedure DoMouseLeave; override;
    procedure MouseDown(AButton: TMouseButton; AShift: TShiftState; AX, AY: Single); override;
    procedure MouseMove(AShift: TShiftState; AX, AY: Single); override;
    procedure MouseUp(AButton: TMouseButton; AShift: TShiftState; AX, AY: Single); override;
    procedure Resize; override;
  public
    constructor CreatePopup(const AOwner: TComponent; const AColumn: TDatabaseGridColumn; const AValues: TStrings;
      const AFont: TFont; const AOptions: TDatabaseGridColumnFilterOptions; const ASortable: Boolean);
    destructor Destroy; override;
    procedure Popup(const APosition: TPoint);
    property Column: TDatabaseGridColumn read FColumn;
    property HasValueList: Boolean read GetHasValueList;
    property OnClearAllColumnFilters: TNotifyEvent read FOnClearAllColumnFilters write FOnClearAllColumnFilters;
    property OnSort: TDatabaseGridColumnSortEvent read FOnSort write FOnSort;
  end;

  TDatabaseGridColumnFilterDialog = class(TForm)
  strict private
    FAndLabel: TDatabaseGridPopupLabel;
    FColumn: TDatabaseGridColumn;
    FOperatorComboBox: TDatabaseGridPopupComboBox;
    FValue2Edit: TDatabaseGridPopupEdit;
    FValueEdit: TDatabaseGridPopupEdit;
    function GetOperator: TDatabaseGridColumnFilterOperator;
    procedure OperatorComboBoxChange(ASender: TObject);
  public
    constructor CreateDialog(const AOwner: TComponent; const AColumn: TDatabaseGridColumn; const AFont: TFont);
    function Execute: Boolean;
  end;

function DatabaseGridFilterOperatorCaption(const AOperator: TDatabaseGridColumnFilterOperator): string;

implementation

uses
  System.Math, System.SysUtils, FMX.DatabaseGrid.Colors, FMX.DatabaseGrid.Consts, FMX.DatabaseGrid.Glyphs, FMX.DatabaseGrid.Language;

const
  MENU_SORT_ASCENDING = 0;
  MENU_SORT_DESCENDING = 1;
  MENU_CLEAR_SORT = 2;
  MENU_SEPARATOR = 3;
  MENU_COLUMN_FILTER = 4;
  MENU_CLEAR_COLUMN_FILTER = 5;
  MENU_CLEAR_ALL_COLUMN_FILTERS = 6;
  MENU_ITEM_COUNT = 7;
  MENU_GLYPHS: array [0..MENU_ITEM_COUNT - 1] of TDatabaseGridGlyph = (glSortAscending, glSortDescending, glClear, glClear, glFilter,
    glClear, glClear);
  DIALOG_OPERATORS: array [0..12] of TDatabaseGridColumnFilterOperator = (foEquals, foNotEquals, foContains, foNotContains, foBeginsWith,
    foEndsWith, foGreater, foGreaterOrEqual, foLess, foLessOrEqual, foBetween, foEmpty, foNotEmpty);
  POPUP_BUTTON_HEIGHT = 25;
  POPUP_BUTTON_WIDTH = 75;
  POPUP_CONTROL_HEIGHT = 23;
  POPUP_MARGIN = 6;
  POPUP_MENU_TOP = 2;
  POPUP_SCROLL_BAR_WIDTH = 16;
  POPUP_WHEEL_ROW_COUNT = 3;

function DatabaseGridFilterOperatorCaption(const AOperator: TDatabaseGridColumnFilterOperator): string;
begin
  case AOperator of
    foEquals:
      Result := SDatabaseGridEquals;
    foNotEquals:
      Result := SDatabaseGridDoesNotEqual;
    foContains:
      Result := SDatabaseGridContains;
    foNotContains:
      Result := SDatabaseGridDoesNotContain;
    foBeginsWith:
      Result := SDatabaseGridBeginsWith;
    foEndsWith:
      Result := SDatabaseGridEndsWith;
    foGreater:
      Result := SDatabaseGridGreater;
    foGreaterOrEqual:
      Result := SDatabaseGridGreaterOrEqual;
    foLess:
      Result := SDatabaseGridLess;
    foLessOrEqual:
      Result := SDatabaseGridLessOrEqual;
    foBetween:
      Result := SDatabaseGridBetween;
    foEmpty:
      Result := SDatabaseGridIsEmpty;
    foNotEmpty:
      Result := SDatabaseGridIsNotEmpty;
  else
    Result := '';
  end;
end;

procedure ApplyControlFont(const AControl: TControl; const AFont: TFont);
var
  LTextSettings: ITextSettings;
begin
  if not Supports(AControl, ITextSettings, LTextSettings) then
    Exit;

  LTextSettings.TextSettings.Font.Assign(AFont);
  LTextSettings.StyledSettings := LTextSettings.StyledSettings - [TStyledSetting.Family, TStyledSetting.Size, TStyledSetting.Style];
end;

function GetPixelThickness(const AControl: TControl): Single;
var
  LScale: Single;
begin
  if Assigned(AControl.Scene) then
    LScale := AControl.Scene.GetSceneScale
  else
    LScale := 1;

  if LScale <= 0 then
    LScale := 1;

  Result := Max(1, Round(LScale)) / LScale;
end;

{ TDatabaseGridPopupList }

constructor TDatabaseGridPopupList.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  { Null = the color of the active style, resolved when painting. }
  FBorderColor := TAlphaColors.Null;
  FColor := TAlphaColors.Null;
  FFont := TFont.Create;
  FItemHeight := POPUP_CONTROL_HEIGHT;
  FItemIndex := -1;
  FShowBorder := True;

  FItems := TStringList.Create;
  FItems.OnChange := ItemsChange;

  CanFocus := True;
  HitTest := True;
  Stored := False;

  FScrollBar := TScrollBar.Create(Self);
  FScrollBar.Stored := False;
  FScrollBar.Parent := Self;
  FScrollBar.Orientation := TOrientation.Vertical;
  FScrollBar.Cursor := crArrow;
  FScrollBar.SmallChange := 1;
  FScrollBar.Visible := False;
  FScrollBar.OnChange := ScrollBarChange;
end;

destructor TDatabaseGridPopupList.Destroy;
begin
  FItems.OnChange := nil;
  FItems.Free;
  FFont.Free;

  inherited Destroy;
end;

function TDatabaseGridPopupList.GetBorderWidth: Single;
begin
  if FShowBorder then
    Result := GetPixelThickness(Self)
  else
    Result := 0;
end;

function TDatabaseGridPopupList.GetInnerRect: TRectF;
var
  LBorderWidth: Single;
begin
  LBorderWidth := GetBorderWidth;

  Result := LocalRect;
  Result.Inflate(-LBorderWidth, -LBorderWidth);

  if FScrollBar.Visible then
    Result.Right := Result.Right - FScrollBar.Width;
end;

function TDatabaseGridPopupList.GetItemHeight(const AIndex: Integer): Single;
begin
  Result := FItemHeight;

  if Assigned(FOnMeasureItem) then
    FOnMeasureItem(Self, AIndex, Result);
end;

function TDatabaseGridPopupList.GetMaxTopIndex: Integer;
var
  LHeight, LTotal: Single;
begin
  LHeight := Height - 2 * GetBorderWidth;
  LTotal := 0;
  Result := FItems.Count;

  while Result > 0 do
  begin
    LTotal := LTotal + GetItemHeight(Result - 1);

    if LTotal > LHeight + 0.01 then
      Break;

    Dec(Result);
  end;
end;

function TDatabaseGridPopupList.GetVisibleRowCount: Integer;
var
  LBottom, LTop: Single;
begin
  LBottom := GetInnerRect.Bottom;
  LTop := GetInnerRect.Top;
  Result := 0;

  for var LIndex := FTopIndex to FItems.Count - 1 do
  begin
    LTop := LTop + GetItemHeight(LIndex);

    if LTop > LBottom + 0.01 then
      Break;

    Inc(Result);
  end;

  Result := Max(Result, 1);
end;

function TDatabaseGridPopupList.ItemAtPos(const APoint: TPointF; const AExisting: Boolean): Integer;
var
  LInnerRect: TRectF;
  LTop: Single;
begin
  LInnerRect := GetInnerRect;

  if (APoint.X < LInnerRect.Left) or (APoint.X >= LInnerRect.Right) or (APoint.Y < LInnerRect.Top) then
    Exit(-1);

  LTop := LInnerRect.Top;

  for var LIndex := FTopIndex to FItems.Count - 1 do
  begin
    LTop := LTop + GetItemHeight(LIndex);

    if APoint.Y < LTop then
      Exit(LIndex);

    if LTop >= LInnerRect.Bottom then
      Break;
  end;

  if AExisting then
    Result := -1
  else
    Result := FItems.Count;
end;

function TDatabaseGridPopupList.ItemRect(const AIndex: Integer): TRectF;
var
  LInnerRect: TRectF;
  LTop: Single;
begin
  LInnerRect := GetInnerRect;
  LTop := LInnerRect.Top;

  if AIndex < FTopIndex then
  begin
    for var LIndex := AIndex to FTopIndex - 1 do
      LTop := LTop - GetItemHeight(LIndex);
  end
  else
  for var LIndex := FTopIndex to AIndex - 1 do
    LTop := LTop + GetItemHeight(LIndex);

  Result := TRectF.Create(LInnerRect.Left, LTop, LInnerRect.Right, LTop + GetItemHeight(AIndex));
end;

procedure TDatabaseGridPopupList.ItemsChange(ASender: TObject);
begin
  if FItemIndex >= FItems.Count then
    FItemIndex := -1;

  UpdateScrollBar;
  Repaint;
end;

procedure TDatabaseGridPopupList.KeyDown(var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState);
var
  LCount: Integer;
begin
  inherited KeyDown(AKey, AKeyChar, AShift);

  LCount := FItems.Count;

  if (LCount = 0) or (AShift * [ssAlt, ssCtrl, ssCommand] <> []) then
    Exit;

  case AKey of
    vkUp:
      ItemIndex := Max(FItemIndex - 1, 0);
    vkDown:
      ItemIndex := Min(FItemIndex + 1, LCount - 1);
    vkPrior:
      ItemIndex := Max(FItemIndex - Max(GetVisibleRowCount - 1, 1), 0);
    vkNext:
      ItemIndex := Min(Max(FItemIndex, 0) + Max(GetVisibleRowCount - 1, 1), LCount - 1);
    vkHome:
      ItemIndex := 0;
    vkEnd:
      ItemIndex := LCount - 1;
  else
    Exit;
  end;

  AKey := 0;
end;

procedure TDatabaseGridPopupList.MouseWheel(AShift: TShiftState; AWheelDelta: Integer; var AHandled: Boolean);
begin
  inherited MouseWheel(AShift, AWheelDelta, AHandled);

  if AHandled then
    Exit;

  TopIndex := FTopIndex + (if AWheelDelta > 0 then -POPUP_WHEEL_ROW_COUNT else POPUP_WHEEL_ROW_COUNT);

  AHandled := True;
end;

procedure TDatabaseGridPopupList.Paint;
var
  LBorderWidth: Single;
  LInnerRect, LItemRect, LRect: TRectF;
  LState: TCanvasSaveState;
  LSystemColors: TDatabaseGridSystemColors;
  LTop: Single;
begin
  LRect := LocalRect;
  LBorderWidth := GetBorderWidth;
  LSystemColors := GetDatabaseGridSystemColors(Self);

  Canvas.Fill.Kind := TBrushKind.Solid;
  Canvas.Fill.Color := if FColor = TAlphaColors.Null then LSystemColors.Window else FColor;
  Canvas.FillRect(LRect, 0, 0, [], AbsoluteOpacity);

  if FShowBorder then
  begin
    Canvas.Fill.Color := if FBorderColor = TAlphaColors.Null then LSystemColors.ButtonShadow else FBorderColor;
    Canvas.FillRect(TRectF.Create(LRect.Left, LRect.Top, LRect.Right, LRect.Top + LBorderWidth), 0, 0, [], AbsoluteOpacity);
    Canvas.FillRect(TRectF.Create(LRect.Left, LRect.Bottom - LBorderWidth, LRect.Right, LRect.Bottom), 0, 0, [], AbsoluteOpacity);
    Canvas.FillRect(TRectF.Create(LRect.Left, LRect.Top, LRect.Left + LBorderWidth, LRect.Bottom), 0, 0, [], AbsoluteOpacity);
    Canvas.FillRect(TRectF.Create(LRect.Right - LBorderWidth, LRect.Top, LRect.Right, LRect.Bottom), 0, 0, [], AbsoluteOpacity);
  end;

  LInnerRect := GetInnerRect;

  LState := Canvas.SaveState;
  try
    Canvas.IntersectClipRect(LInnerRect);
    Canvas.Font.Assign(FFont);

    LTop := LInnerRect.Top;

    for var LIndex := FTopIndex to FItems.Count - 1 do
    begin
      if LTop >= LInnerRect.Bottom then
        Break;

      LItemRect := TRectF.Create(LInnerRect.Left, LTop, LInnerRect.Right, LTop + GetItemHeight(LIndex));

      if Assigned(FOnDrawItem) then
        FOnDrawItem(Self, Canvas, LIndex, LItemRect, LIndex = FItemIndex)
      else
      begin
        if LIndex = FItemIndex then
        begin
          Canvas.Fill.Color := LSystemColors.Highlight;
          Canvas.FillRect(LItemRect, 0, 0, [], AbsoluteOpacity);
          Canvas.Fill.Color := LSystemColors.HighlightText;
        end
        else
          Canvas.Fill.Color := LSystemColors.WindowText;

        Canvas.FillText(LItemRect, FItems[LIndex], False, AbsoluteOpacity, [], TTextAlign.Leading, TTextAlign.Center);
      end;

      LTop := LItemRect.Bottom;
    end;
  finally
    Canvas.RestoreState(LState);
  end;
end;

procedure TDatabaseGridPopupList.Resize;
begin
  inherited Resize;

  UpdateScrollBar;
end;

procedure TDatabaseGridPopupList.ScrollBarChange(ASender: TObject);
begin
  if not FUpdatingScrollBar then
    TopIndex := Round(FScrollBar.Value);
end;

procedure TDatabaseGridPopupList.SetBorderColor(const AValue: TAlphaColor);
begin
  if FBorderColor <> AValue then
  begin
    FBorderColor := AValue;

    Repaint;
  end;
end;

procedure TDatabaseGridPopupList.SetColor(const AValue: TAlphaColor);
begin
  if FColor <> AValue then
  begin
    FColor := AValue;

    Repaint;
  end;
end;

procedure TDatabaseGridPopupList.SetFont(const AValue: TFont);
begin
  FFont.Assign(AValue);

  Repaint;
end;

procedure TDatabaseGridPopupList.SetItemHeight(const AValue: Single);
begin
  if (FItemHeight <> AValue) and (AValue > 0) then
  begin
    FItemHeight := AValue;

    UpdateScrollBar;
    Repaint;
  end;
end;

procedure TDatabaseGridPopupList.SetItemIndex(const AValue: Integer);
var
  LValue: Integer;
begin
  LValue := EnsureRange(AValue, -1, FItems.Count - 1);

  if LValue >= 0 then
  begin
    if LValue < FTopIndex then
      TopIndex := LValue
    else
    if LValue >= FTopIndex + GetVisibleRowCount then
    begin
      TopIndex := LValue;

      while (FTopIndex > 0) and (ItemRect(LValue).Bottom <= GetInnerRect.Bottom + 0.01) and
        (ItemRect(LValue).Bottom + GetItemHeight(FTopIndex - 1) <= GetInnerRect.Bottom + 0.01) do
        TopIndex := FTopIndex - 1;
    end;
  end;

  if FItemIndex <> LValue then
  begin
    FItemIndex := LValue;

    Repaint;
  end;
end;

procedure TDatabaseGridPopupList.SetShowBorder(const AValue: Boolean);
begin
  if FShowBorder <> AValue then
  begin
    FShowBorder := AValue;

    UpdateScrollBar;
    Repaint;
  end;
end;

procedure TDatabaseGridPopupList.SetTopIndex(const AValue: Integer);
var
  LValue: Integer;
begin
  LValue := EnsureRange(AValue, 0, GetMaxTopIndex);

  if FTopIndex <> LValue then
  begin
    FTopIndex := LValue;

    UpdateScrollBar;
    Repaint;
  end;
end;

procedure TDatabaseGridPopupList.UpdateScrollBar;
var
  LBorderWidth: Single;
  LMaxTopIndex: Integer;
begin
  if not Assigned(FScrollBar) or FUpdatingScrollBar then
    Exit;

  FUpdatingScrollBar := True;
  try
    LMaxTopIndex := GetMaxTopIndex;
    FTopIndex := EnsureRange(FTopIndex, 0, LMaxTopIndex);
    LBorderWidth := GetBorderWidth;

    FScrollBar.Visible := LMaxTopIndex > 0;

    if FScrollBar.Visible then
    begin
      FScrollBar.SetBounds(Width - LBorderWidth - POPUP_SCROLL_BAR_WIDTH, LBorderWidth, POPUP_SCROLL_BAR_WIDTH,
        Max(Height - 2 * LBorderWidth, 0));
      FScrollBar.Min := 0;
      FScrollBar.Max := FItems.Count;
      FScrollBar.ViewportSize := Max(FItems.Count - LMaxTopIndex, 1);
      FScrollBar.Value := FTopIndex;
    end;
  finally
    FUpdatingScrollBar := False;
  end;
end;

{ TDatabaseGridColumnFilterPopup }

constructor TDatabaseGridColumnFilterPopup.CreatePopup(const AOwner: TComponent; const AColumn: TDatabaseGridColumn;
  const AValues: TStrings; const AFont: TFont; const AOptions: TDatabaseGridColumnFilterOptions; const ASortable: Boolean);
const
  MENU_CAPTIONS: array [0..MENU_ITEM_COUNT - 1] of Pointer = (@SDatabaseGridSortAscending, @SDatabaseGridSortDescending,
    @SDatabaseGridClearSort, nil, @SDatabaseGridColumnFilter, @SDatabaseGridClearColumnFilter, @SDatabaseGridClearAllColumnFilters);
begin
  inherited Create(AOwner);

  FColumn := AColumn;
  FOptions := AOptions;
  FAllValues := TStringList.Create;
  FAllValues.Assign(AValues);
  FCheckedValues := TStringList.Create;
  FCheckedValues.CaseSensitive := False;
  FCheckedValues.Duplicates := dupIgnore;

  if AColumn.Filter.Operator = foValues then
    FCheckedValues.Assign(AColumn.Filter.Values)
  else
    FCheckedValues.Assign(FAllValues);

  FCheckedValues.Sorted := True;

  Font.Assign(AFont);
  Shadow := cfoDropDownShadow in FOptions;
  AutoCapture := True;
  SetBounds(0, 0, TDatabaseGridSize.FilterPopupWidth, TDatabaseGridSize.FilterPopupHeight);
  FMinHeight := TDatabaseGridSize.FilterPopupHeight div 2;

  for var LCommand := 0 to MENU_ITEM_COUNT - 1 do
  if ASortable or (LCommand > MENU_SEPARATOR) then
    FMenuCommands := FMenuCommands + [LCommand];

  FMenuHeight := 0;

  for var LCommand in FMenuCommands do
  if LCommand = MENU_SEPARATOR then
    FMenuHeight := FMenuHeight + TDatabaseGridSize.MenuSeparatorHeight
  else
    FMenuHeight := FMenuHeight + POPUP_CONTROL_HEIGHT;

  FMenuList := TDatabaseGridPopupList.Create(Self);
  FMenuList.Parent := Self;
  FMenuList.ShowBorder := False;
  FMenuList.Color := Color;
  FMenuList.Font := Font;
  FMenuList.ItemHeight := POPUP_CONTROL_HEIGHT;
  FMenuList.OnClick := MenuListClick;
  FMenuList.OnDrawItem := MenuListDrawItem;
  FMenuList.OnKeyDown := MenuListKeyDown;
  FMenuList.OnMeasureItem := MenuListMeasureItem;
  FMenuList.OnMouseLeave := MenuListMouseLeave;
  FMenuList.OnMouseMove := MenuListMouseMove;

  for var LCommand in FMenuCommands do
  if Assigned(MENU_CAPTIONS[LCommand]) then
    FMenuList.Items.Add(LoadResString(MENU_CAPTIONS[LCommand]))
  else
    FMenuList.Items.Add('-');

  ActiveControl := FMenuList;

  if not (cfoShowValueList in FOptions) then
  begin
    FMinHeight := 0;
    ClientHeight := POPUP_MENU_TOP + FMenuHeight + POPUP_MARGIN;

    LayoutControls;

    Exit;
  end;

  FSearchEdit := TDatabaseGridPopupEdit.Create(Self);
  FSearchEdit.Parent := Self;
  FSearchEdit.Stored := False;
  FSearchEdit.TextPrompt := SDatabaseGridSearch;
  FSearchEdit.OnChangeTracking := SearchEditChange;
  ApplyFont(FSearchEdit);

  FValuesList := TDatabaseGridPopupList.Create(Self);
  FValuesList.Parent := Self;
  FValuesList.AutoCapture := True;
  FValuesList.Font := Font;
  FValuesList.ItemHeight := Ceil(GetTextHeight) + 2 * TDatabaseGridSize.RowPadding;
  FValuesList.OnDrawItem := ValuesListDrawItem;
  FValuesList.OnKeyDown := ValuesListKeyDown;
  FValuesList.OnMouseDown := ValuesListMouseDown;
  FValuesList.OnMouseLeave := ValuesListMouseLeave;
  FValuesList.OnMouseMove := ValuesListMouseMove;
  FValuesList.OnMouseUp := ValuesListMouseUp;

  FOKButton := TDatabaseGridPopupButton.Create(Self);
  FOKButton.Parent := Self;
  FOKButton.Stored := False;
  FOKButton.Text := SDatabaseGridOK;
  FOKButton.OnClick := ButtonClick;
  ApplyFont(FOKButton);

  FCancelButton := TDatabaseGridPopupButton.Create(Self);
  FCancelButton.Parent := Self;
  FCancelButton.Stored := False;
  FCancelButton.Text := SDatabaseGridCancel;
  FCancelButton.OnClick := ButtonClick;
  ApplyFont(FCancelButton);

  ActiveControl := FSearchEdit;

  FillValuesList;
  FitHeight;
  LayoutControls;
end;

destructor TDatabaseGridColumnFilterPopup.Destroy;
begin
  TThread.RemoveQueuedEvents(ShowConditionDialog);

  FAllValues.Free;
  FCheckedValues.Free;

  inherited Destroy;
end;

procedure TDatabaseGridColumnFilterPopup.FitHeight;
var
  LListHeight: Single;
begin
  LListHeight := EnsureRange(FValuesList.Items.Count, 1, DATABASE_GRID_FILTER_POPUP_MAX_ROW_COUNT) * FValuesList.ItemHeight +
    2 * GetPixelThickness(FValuesList);

  ClientHeight := GetValuesTop + LListHeight + 2 * POPUP_MARGIN + POPUP_BUTTON_HEIGHT;
end;

function TDatabaseGridColumnFilterPopup.GetHasValueList: Boolean;
begin
  Result := Assigned(FValuesList);
end;

function TDatabaseGridColumnFilterPopup.GetItemValue(const AIndex: Integer): string;
begin
  Result := FValuesList.Items[AIndex];

  if Result = SDatabaseGridEmpty then
    Result := '';
end;

function TDatabaseGridColumnFilterPopup.GetResizeEdgesAt(const AX, AY: Single): TResizeEdges;
var
  LMargin: Single;
begin
  Result := [];

  if not (cfoDropDownSizeable in FOptions) or not (cfoShowValueList in FOptions) then
    Exit;

  LMargin := TDatabaseGridSize.FilterPopupSizingMargin;

  if AX < LMargin then
    Include(Result, reLeft)
  else
  if AX >= Width - LMargin then
    Include(Result, reRight);

  if AY < LMargin then
    Include(Result, reTop)
  else
  if AY >= Height - LMargin then
    Include(Result, reBottom);
end;

function TDatabaseGridColumnFilterPopup.GetTextHeight: Single;
begin
  Result := MeasureDatabaseGridText(Font, 'Wg').Height;
end;

function TDatabaseGridColumnFilterPopup.GetValuesTop: Single;
begin
  Result := POPUP_MENU_TOP + FMenuHeight + POPUP_MARGIN + POPUP_CONTROL_HEIGHT + POPUP_MARGIN;
end;

function TDatabaseGridColumnFilterPopup.IsItemChecked(const AIndex: Integer): Boolean;
var
  LValueIndex: Integer;
begin
  if AIndex = 0 then
  begin
    for var LIndex := 1 to FValuesList.Items.Count - 1 do
    if not FCheckedValues.Find(GetItemValue(LIndex), LValueIndex) then
      Exit(False);

    Result := FValuesList.Items.Count > 1;
  end
  else
    Result := FCheckedValues.Find(GetItemValue(AIndex), LValueIndex);
end;

procedure TDatabaseGridColumnFilterPopup.ButtonClick(ASender: TObject);
begin
  if ASender = FOKButton then
  begin
    if FCheckedValues.Count >= FAllValues.Count then
      FColumn.Filter.Clear
    else
      FColumn.Filter.SetValues(FCheckedValues);
  end;

  Close;
end;

procedure TDatabaseGridColumnFilterPopup.DialogKey(var AKey: Word; AShift: TShiftState);
begin
  if Visible and (AKey = vkReturn) and (AShift * [ssAlt, ssCtrl, ssCommand] = []) and HasValueList and not FMenuList.IsFocused then
  begin
    AKey := 0;

    ButtonClick(if FCancelButton.IsFocused then FCancelButton else FOKButton);

    Exit;
  end;

  inherited DialogKey(AKey, AShift);
end;

procedure TDatabaseGridColumnFilterPopup.DoMouseLeave;
begin
  inherited DoMouseLeave;

  if FResizeEdges = [] then
    Cursor := crDefault;
end;

procedure TDatabaseGridColumnFilterPopup.ExecuteMenuCommand(const AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex > High(FMenuCommands)) then
    Exit;

  case FMenuCommands[AIndex] of
    MENU_SORT_ASCENDING:
      if Assigned(FOnSort) then
        FOnSort(Self, FColumn, TDatabaseGridSortMarker.smAscending);
    MENU_SORT_DESCENDING:
      if Assigned(FOnSort) then
        FOnSort(Self, FColumn, TDatabaseGridSortMarker.smDescending);
    MENU_CLEAR_SORT:
      if Assigned(FOnSort) then
        FOnSort(Self, FColumn, TDatabaseGridSortMarker.smNone);
    MENU_COLUMN_FILTER:
      begin
        TThread.ForceQueue(nil, ShowConditionDialog);

        Exit;
      end;
    MENU_CLEAR_COLUMN_FILTER:
      FColumn.Filter.Clear;
    MENU_CLEAR_ALL_COLUMN_FILTERS:
      if Assigned(FOnClearAllColumnFilters) then
        FOnClearAllColumnFilters(Self);
  else
    Exit;
  end;

  Close;
end;

procedure TDatabaseGridColumnFilterPopup.FillValuesList;
var
  LSearchText, LValue: string;
begin
  FValuesList.Items.BeginUpdate;
  try
    FValuesList.Items.Clear;
    FValuesList.Items.Add(SDatabaseGridSelectAll);

    LSearchText := AnsiUpperCase(Trim(FSearchEdit.Text));

    for var LIndex := 0 to FAllValues.Count - 1 do
    begin
      LValue := FAllValues[LIndex];

      if LSearchText.IsEmpty or AnsiUpperCase(LValue).Contains(LSearchText) then
        FValuesList.Items.Add(if LValue.IsEmpty then SDatabaseGridEmpty else LValue);
    end;
  finally
    FValuesList.Items.EndUpdate;
  end;

  FValuesList.ItemIndex := -1;
  FValuesList.TopIndex := 0;
end;

procedure TDatabaseGridColumnFilterPopup.LayoutControls;
var
  LButtonTop, LClientHeight, LClientWidth, LTop: Single;
begin
  if not Assigned(FMenuList) then
    Exit;

  LClientWidth := ClientWidth;
  LClientHeight := ClientHeight;

  SetClientBounds(FMenuList, 0, POPUP_MENU_TOP, LClientWidth, FMenuHeight);

  if not HasValueList then
    Exit;

  LTop := POPUP_MENU_TOP + FMenuHeight + POPUP_MARGIN;
  SetClientBounds(FSearchEdit, POPUP_MARGIN, LTop, LClientWidth - 2 * POPUP_MARGIN, POPUP_CONTROL_HEIGHT);

  LTop := GetValuesTop;
  LButtonTop := LClientHeight - POPUP_MARGIN - POPUP_BUTTON_HEIGHT;
  SetClientBounds(FValuesList, POPUP_MARGIN, LTop, LClientWidth - 2 * POPUP_MARGIN, LButtonTop - POPUP_MARGIN - LTop);
  SetClientBounds(FOKButton, LClientWidth - 2 * (POPUP_BUTTON_WIDTH + POPUP_MARGIN), LButtonTop, POPUP_BUTTON_WIDTH,
    POPUP_BUTTON_HEIGHT);
  SetClientBounds(FCancelButton, LClientWidth - POPUP_BUTTON_WIDTH - POPUP_MARGIN, LButtonTop, POPUP_BUTTON_WIDTH, POPUP_BUTTON_HEIGHT);
end;

procedure TDatabaseGridColumnFilterPopup.MenuListClick(ASender: TObject);
begin
  ExecuteMenuCommand(FMenuList.ItemIndex);
end;

procedure TDatabaseGridColumnFilterPopup.MenuListDrawItem(ASender: TObject; const ACanvas: TCanvas; const AIndex: Integer;
  const ARect: TRectF; const ASelected: Boolean);
var
  LFontColor: TAlphaColor;
  LGlyphRect: TRectF;
  LGlyphSize, LLineTop, LThickness: Single;
  LSystemColors: TDatabaseGridSystemColors;
begin
  LSystemColors := GetDatabaseGridSystemColors(Self);

  ACanvas.Fill.Kind := TBrushKind.Solid;

  if FMenuCommands[AIndex] = MENU_SEPARATOR then
  begin
    LThickness := GetPixelThickness(FMenuList);
    LLineTop := ARect.Top + Trunc(ARect.Height / 2);

    ACanvas.Fill.Color := BlendDatabaseGridColor(LSystemColors.Window, LSystemColors.WindowText, 35);
    ACanvas.FillRect(TRectF.Create(ARect.Left + POPUP_MARGIN, LLineTop, ARect.Right - POPUP_MARGIN, LLineTop + LThickness), 0, 0, [], 1);

    Exit;
  end;

  if ASelected then
  begin
    ACanvas.Fill.Color := LSystemColors.Highlight;
    ACanvas.FillRect(ARect, 0, 0, [], 1);

    LFontColor := LSystemColors.HighlightText;
  end
  else
    LFontColor := LSystemColors.WindowText;

  LGlyphSize := ARect.Height - 8;
  LGlyphRect := TRectF.Create(ARect.Left + 8, ARect.Top + (ARect.Height - LGlyphSize) / 2, ARect.Left + 8 + LGlyphSize,
    ARect.Top + (ARect.Height + LGlyphSize) / 2);

  ACanvas.Fill.Color := LFontColor;
  ACanvas.FillText(TRectF.Create(LGlyphRect.Right + 8, ARect.Top, ARect.Right, ARect.Bottom), FMenuList.Items[AIndex], False, 1, [],
    TTextAlign.Leading, TTextAlign.Center);

  PaintDatabaseGridGlyph(ACanvas, LGlyphRect, MENU_GLYPHS[FMenuCommands[AIndex]], LFontColor);
end;

procedure TDatabaseGridColumnFilterPopup.MenuListKeyDown(ASender: TObject; var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState);
var
  LDirection, LIndex: Integer;
begin
  if (AKey = vkReturn) or (AKey = 0) and (AKeyChar = TCharacters.Space) then
  begin
    AKey := 0;
    AKeyChar := TControlCharacters.Null;

    ExecuteMenuCommand(FMenuList.ItemIndex);

    Exit;
  end;

  if (AKey <> vkUp) and (AKey <> vkDown) or (AShift * [ssAlt, ssCtrl, ssCommand] <> []) then
    Exit;

  LDirection := if AKey = vkUp then -1 else 1;
  LIndex := FMenuList.ItemIndex;

  if LIndex < 0 then
    LIndex := if LDirection > 0 then -1 else Length(FMenuCommands);

  repeat
    LIndex := LIndex + LDirection;
  until (LIndex < 0) or (LIndex > High(FMenuCommands)) or (FMenuCommands[LIndex] <> MENU_SEPARATOR);

  if (LIndex >= 0) and (LIndex <= High(FMenuCommands)) then
    FMenuList.ItemIndex := LIndex;

  AKey := 0;
end;

procedure TDatabaseGridColumnFilterPopup.MenuListMeasureItem(ASender: TObject; const AIndex: Integer; var AHeight: Single);
begin
  if FMenuCommands[AIndex] = MENU_SEPARATOR then
    AHeight := TDatabaseGridSize.MenuSeparatorHeight;
end;

procedure TDatabaseGridColumnFilterPopup.MenuListMouseLeave(ASender: TObject);
begin
  FMenuList.ItemIndex := -1;
end;

procedure TDatabaseGridColumnFilterPopup.MenuListMouseMove(ASender: TObject; AShift: TShiftState; AX, AY: Single);
var
  LIndex: Integer;
begin
  LIndex := FMenuList.ItemAtPos(TPointF.Create(AX, AY), True);

  if (LIndex >= 0) and (FMenuCommands[LIndex] = MENU_SEPARATOR) then
    LIndex := -1;

  if LIndex <> FMenuList.ItemIndex then
    FMenuList.ItemIndex := LIndex;
end;

procedure TDatabaseGridColumnFilterPopup.MouseDown(AButton: TMouseButton; AShift: TShiftState; AX, AY: Single);
begin
  inherited MouseDown(AButton, AShift, AX, AY);

  if AButton <> TMouseButton.mbLeft then
    Exit;

  FResizeEdges := GetResizeEdgesAt(AX, AY);

  if FResizeEdges <> [] then
  begin
    FResizeStartPoint := LocalToAbsolute(TPointF.Create(AX, AY));
    FResizeStartBounds := BoundsRect;
  end;
end;

procedure TDatabaseGridColumnFilterPopup.MouseMove(AShift: TShiftState; AX, AY: Single);
var
  LBounds, LFormRect: TRectF;
  LDelta: TPointF;
begin
  inherited MouseMove(AShift, AX, AY);

  if FResizeEdges = [] then
  begin
    UpdateResizeCursor(GetResizeEdgesAt(AX, AY));

    Exit;
  end;

  LDelta := LocalToAbsolute(TPointF.Create(AX, AY)) - FResizeStartPoint;
  LBounds := FResizeStartBounds;
  LFormRect := FormClientRect;

  if reLeft in FResizeEdges then
    LBounds.Left := EnsureRange(LBounds.Left + LDelta.X, LFormRect.Left, LBounds.Right - TDatabaseGridSize.FilterPopupWidth)
  else
  if reRight in FResizeEdges then
    LBounds.Right := EnsureRange(LBounds.Right + LDelta.X, LBounds.Left + TDatabaseGridSize.FilterPopupWidth, LFormRect.Right);

  if reTop in FResizeEdges then
    LBounds.Top := EnsureRange(LBounds.Top + LDelta.Y, LFormRect.Top, LBounds.Bottom - FMinHeight)
  else
  if reBottom in FResizeEdges then
    LBounds.Bottom := EnsureRange(LBounds.Bottom + LDelta.Y, LBounds.Top + FMinHeight, LFormRect.Bottom);

  BoundsRect := LBounds;
end;

procedure TDatabaseGridColumnFilterPopup.MouseUp(AButton: TMouseButton; AShift: TShiftState; AX, AY: Single);
begin
  inherited MouseUp(AButton, AShift, AX, AY);

  FResizeEdges := [];
end;

procedure TDatabaseGridColumnFilterPopup.Popup(const APosition: TPoint);
var
  LFormRect: TRectF;
  LLeft, LTop: Single;
  LPosition: TPointF;
begin
  LPosition := OwnerToForm(TPointF.Create(APosition));
  LFormRect := FormClientRect;

  Height := Min(Height, Max(LFormRect.Bottom - LPosition.Y, LPosition.Y - LFormRect.Top));

  LLeft := Max(Min(LPosition.X, LFormRect.Right - Width), LFormRect.Left);
  LTop := LPosition.Y;

  if LTop + Height > LFormRect.Bottom then
    LTop := Max(LPosition.Y - Height, LFormRect.Top);

  PopupAt(LLeft, LTop);
end;

procedure TDatabaseGridColumnFilterPopup.Resize;
begin
  inherited Resize;

  LayoutControls;
end;

procedure TDatabaseGridColumnFilterPopup.SearchEditChange(ASender: TObject);
begin
  FillValuesList;
end;

procedure TDatabaseGridColumnFilterPopup.SetItemChecked(const AIndex: Integer; const AChecked: Boolean);
var
  LValueIndex: Integer;
begin
  if (AIndex <= 0) or (IsItemChecked(AIndex) = AChecked) then
    Exit;

  if AChecked then
    FCheckedValues.Add(GetItemValue(AIndex))
  else
  if FCheckedValues.Find(GetItemValue(AIndex), LValueIndex) then
    FCheckedValues.Delete(LValueIndex);

  FValuesList.Repaint;
end;

procedure TDatabaseGridColumnFilterPopup.ShowConditionDialog;
var
  LDialog: TDatabaseGridColumnFilterDialog;
begin
  Hide;

  LDialog := TDatabaseGridColumnFilterDialog.CreateDialog(Owner, FColumn, Font);
  try
    LDialog.Execute;
  finally
    LDialog.Free;
  end;

  Close;
end;

procedure TDatabaseGridColumnFilterPopup.ToggleItem(const AIndex: Integer);
var
  LValueIndex: Integer;
begin
  if AIndex = 0 then
  begin
    if IsItemChecked(0) then
    for var LIndex := 1 to FValuesList.Items.Count - 1 do
    begin
      if FCheckedValues.Find(GetItemValue(LIndex), LValueIndex) then
        FCheckedValues.Delete(LValueIndex);
    end
    else
    begin
      FCheckedValues.Sorted := False;

      for var LIndex := 1 to FValuesList.Items.Count - 1 do
        FCheckedValues.Add(GetItemValue(LIndex));

      FCheckedValues.Sorted := True;
    end;
  end
  else
  if AIndex > 0 then
  begin
    if FCheckedValues.Find(GetItemValue(AIndex), LValueIndex) then
      FCheckedValues.Delete(LValueIndex)
    else
      FCheckedValues.Add(GetItemValue(AIndex));
  end;

  FValuesList.Repaint;
end;

procedure TDatabaseGridColumnFilterPopup.UpdateResizeCursor(const AEdges: TResizeEdges);
begin
  if (AEdges = [reLeft, reTop]) or (AEdges = [reRight, reBottom]) then
    Cursor := crSizeNWSE
  else
  if (AEdges = [reRight, reTop]) or (AEdges = [reLeft, reBottom]) then
    Cursor := crSizeNESW
  else
  if AEdges * [reLeft, reRight] <> [] then
    Cursor := crSizeWE
  else
  if AEdges * [reTop, reBottom] <> [] then
    Cursor := crSizeNS
  else
    Cursor := crDefault;
end;

procedure TDatabaseGridColumnFilterPopup.ValuesListDrawItem(ASender: TObject; const ACanvas: TCanvas; const AIndex: Integer;
  const ARect: TRectF; const ASelected: Boolean);
var
  LBoxRect: TRectF;
  LFontColor: TAlphaColor;
  LPoints: array [0..2] of TPointF;
  LSize, LThickness: Single;
  LSystemColors: TDatabaseGridSystemColors;
begin
  LSystemColors := GetDatabaseGridSystemColors(Self);

  ACanvas.Fill.Kind := TBrushKind.Solid;

  if ASelected then
  begin
    ACanvas.Fill.Color := LSystemColors.Highlight;
    ACanvas.FillRect(ARect, 0, 0, [], 1);

    LFontColor := LSystemColors.HighlightText;
  end
  else
    LFontColor := LSystemColors.WindowText;

  LSize := Min(TDatabaseGridSize.CheckBox, ARect.Height - 4);
  LBoxRect := TRectF.Create(ARect.Left + 4, ARect.Top + Trunc((ARect.Height - LSize) / 2), ARect.Left + 4 + LSize,
    ARect.Top + Trunc((ARect.Height - LSize) / 2) + LSize);

  ACanvas.Fill.Color := LFontColor;
  ACanvas.FillText(TRectF.Create(LBoxRect.Right + 6, ARect.Top, ARect.Right, ARect.Bottom), FValuesList.Items[AIndex], False, 1, [],
    TTextAlign.Leading, TTextAlign.Center);

  LThickness := GetPixelThickness(FValuesList);

  ACanvas.Fill.Color := LSystemColors.ButtonShadow;
  ACanvas.FillRect(LBoxRect, 0, 0, [], 1);
  ACanvas.Fill.Color := LSystemColors.Window;
  ACanvas.FillRect(TRectF.Create(LBoxRect.Left + LThickness, LBoxRect.Top + LThickness, LBoxRect.Right - LThickness,
    LBoxRect.Bottom - LThickness), 0, 0, [], 1);

  if IsItemChecked(AIndex) then
  begin
    LPoints[0] := TPointF.Create(LBoxRect.Left + LSize * 3 / 13, LBoxRect.Top + LSize * 6.5 / 13);
    LPoints[1] := TPointF.Create(LBoxRect.Left + LSize * 5.5 / 13, LBoxRect.Top + LSize * 9 / 13);
    LPoints[2] := TPointF.Create(LBoxRect.Left + LSize * 10 / 13, LBoxRect.Top + LSize * 3.5 / 13);

    ACanvas.Stroke.Kind := TBrushKind.Solid;
    ACanvas.Stroke.Color := LSystemColors.WindowText;
    ACanvas.Stroke.Thickness := 2;
    ACanvas.Stroke.Cap := TStrokeCap.Flat;
    ACanvas.Stroke.Join := TStrokeJoin.Miter;
    ACanvas.DrawLine(LPoints[0], LPoints[1], 1);
    ACanvas.DrawLine(LPoints[1], LPoints[2], 1);
  end;
end;

procedure TDatabaseGridColumnFilterPopup.ValuesListKeyDown(ASender: TObject; var AKey: Word; var AKeyChar: WideChar;
  AShift: TShiftState);
begin
  if (AKey = 0) and (AKeyChar = TCharacters.Space) then
  begin
    AKeyChar := TControlCharacters.Null;

    ToggleItem(FValuesList.ItemIndex);
  end;
end;

procedure TDatabaseGridColumnFilterPopup.ValuesListMouseDown(ASender: TObject; AButton: TMouseButton; AShift: TShiftState;
  AX, AY: Single);
var
  LIndex: Integer;
begin
  if AButton <> TMouseButton.mbLeft then
    Exit;

  LIndex := FValuesList.ItemAtPos(TPointF.Create(AX, AY), True);

  ToggleItem(LIndex);

  if LIndex > 0 then
  begin
    FDragging := True;
    FDragChecked := IsItemChecked(LIndex);
  end;
end;

procedure TDatabaseGridColumnFilterPopup.ValuesListMouseLeave(ASender: TObject);
begin
  FValuesList.ItemIndex := -1;
end;

procedure TDatabaseGridColumnFilterPopup.ValuesListMouseMove(ASender: TObject; AShift: TShiftState; AX, AY: Single);
var
  LIndex: Integer;
begin
  LIndex := FValuesList.ItemAtPos(TPointF.Create(AX, AY), True);

  if LIndex <> FValuesList.ItemIndex then
    FValuesList.ItemIndex := LIndex;

  if FDragging and (ssLeft in AShift) then
    SetItemChecked(LIndex, FDragChecked);
end;

procedure TDatabaseGridColumnFilterPopup.ValuesListMouseUp(ASender: TObject; AButton: TMouseButton; AShift: TShiftState;
  AX, AY: Single);
begin
  FDragging := False;
end;

{ TDatabaseGridColumnFilterDialog }

constructor TDatabaseGridColumnFilterDialog.CreateDialog(const AOwner: TComponent; const AColumn: TDatabaseGridColumn;
  const AFont: TFont);
var
  LButton: TDatabaseGridPopupButton;
  LLabel: TDatabaseGridPopupLabel;
  LTop: Single;
begin
  inherited CreateNew(AOwner);

  FColumn := AColumn;

  if AOwner is TControl then
    AssignDatabaseGridStyleBook(Self, TControl(AOwner));

  BorderIcons := [TBorderIcon.biSystemMenu];
  BorderStyle := TFmxFormBorderStyle.Single;
  Caption := SDatabaseGridColumnFilterTitle;
  Position := TFormPosition.OwnerFormCenter;
  ClientWidth := 340;
  ClientHeight := 150;

  LLabel := TDatabaseGridPopupLabel.Create(Self);
  LLabel.Parent := Self;
  LLabel.Text := Format(SDatabaseGridShowRowsWhere, [AColumn.Title.DisplayCaption]);
  LLabel.SetBounds(12, 12, ClientWidth - 24, 16);
  ApplyControlFont(LLabel, AFont);

  LTop := 34;

  FOperatorComboBox := TDatabaseGridPopupComboBox.Create(Self);
  FOperatorComboBox.Parent := Self;
  FOperatorComboBox.SetBounds(12, LTop, ClientWidth - 24, 23);
  FOperatorComboBox.OnChange := OperatorComboBoxChange;

  for var LIndex := Low(DIALOG_OPERATORS) to High(DIALOG_OPERATORS) do
    FOperatorComboBox.Items.Add(DatabaseGridFilterOperatorCaption(DIALOG_OPERATORS[LIndex]));

  LTop := LTop + 32;

  FValueEdit := TDatabaseGridPopupEdit.Create(Self);
  FValueEdit.Parent := Self;
  FValueEdit.SetBounds(12, LTop, (ClientWidth - 24 - 40) / 2, 23);
  ApplyControlFont(FValueEdit, AFont);

  FAndLabel := TDatabaseGridPopupLabel.Create(Self);
  FAndLabel.Parent := Self;
  FAndLabel.Text := '-';
  FAndLabel.TextSettings.HorzAlign := TTextAlign.Center;
  FAndLabel.SetBounds(FValueEdit.Position.X + FValueEdit.Width, LTop + 4, 40, 16);
  ApplyControlFont(FAndLabel, AFont);

  FValue2Edit := TDatabaseGridPopupEdit.Create(Self);
  FValue2Edit.Parent := Self;
  FValue2Edit.SetBounds(FAndLabel.Position.X + FAndLabel.Width, LTop, FValueEdit.Width, 23);
  ApplyControlFont(FValue2Edit, AFont);

  LButton := TDatabaseGridPopupButton.Create(Self);
  LButton.Parent := Self;
  LButton.Text := SDatabaseGridOK;
  LButton.Default := True;
  LButton.ModalResult := mrOk;
  LButton.SetBounds(ClientWidth - 12 - 2 * 75 - 6, ClientHeight - 12 - 25, 75, 25);
  ApplyControlFont(LButton, AFont);

  LButton := TDatabaseGridPopupButton.Create(Self);
  LButton.Parent := Self;
  LButton.Text := SDatabaseGridCancel;
  LButton.Cancel := True;
  LButton.ModalResult := mrCancel;
  LButton.SetBounds(ClientWidth - 12 - 75, ClientHeight - 12 - 25, 75, 25);
  ApplyControlFont(LButton, AFont);

  FOperatorComboBox.ItemIndex := 0;

  for var LIndex := Low(DIALOG_OPERATORS) to High(DIALOG_OPERATORS) do
  if DIALOG_OPERATORS[LIndex] = AColumn.Filter.Operator then
  begin
    FOperatorComboBox.ItemIndex := LIndex;
    FValueEdit.Text := AColumn.Filter.Value;
    FValue2Edit.Text := AColumn.Filter.Value2;
  end;

  OperatorComboBoxChange(nil);

  ActiveControl := FValueEdit;
end;

function TDatabaseGridColumnFilterDialog.Execute: Boolean;
begin
  Result := ShowModal = mrOk;

  if Result then
    FColumn.Filter.SetCondition(GetOperator, FValueEdit.Text, FValue2Edit.Text);
end;

function TDatabaseGridColumnFilterDialog.GetOperator: TDatabaseGridColumnFilterOperator;
begin
  if FOperatorComboBox.ItemIndex >= 0 then
    Result := DIALOG_OPERATORS[FOperatorComboBox.ItemIndex]
  else
    Result := foNone;
end;

procedure TDatabaseGridColumnFilterDialog.OperatorComboBoxChange(ASender: TObject);
begin
  FValueEdit.Enabled := not (GetOperator in [foEmpty, foNotEmpty]);
  FValue2Edit.Visible := GetOperator = foBetween;
  FAndLabel.Visible := FValue2Edit.Visible;
end;

end.
