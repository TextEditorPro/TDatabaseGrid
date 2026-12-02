unit FMX.DatabaseGrid.Editor.Popups;

interface

uses
  System.Classes, System.Types, System.UITypes, FMX.Calendar, FMX.Controls, FMX.DatabaseGrid.ColumnFilter.Popup, FMX.DatabaseGrid.PopupForm,
  FMX.DatabaseGrid.Types, FMX.DateTimeCtrls, FMX.Forms, FMX.Graphics, FMX.Memo, FMX.StdCtrls, FMX.Types;

type
  TDatabaseGridPopupCalendar = FMX.Calendar.TCalendar;
  TDatabaseGridPopupMemo = FMX.Memo.TMemo;
  TDatabaseGridPopupTimePicker = FMX.DateTimeCtrls.TTimeEdit;

  TDatabaseGridDateTimeEvent = procedure(ASender: TObject; const AValue: TDateTime) of object;
  TDatabaseGridTextEvent = procedure(ASender: TObject; const AText: string) of object;

  TDatabaseGridDropDownList = class(TControl)
  strict private
    FCellRect: TRect;
    FDropped: Boolean;
    FFilter: string;
    FFont: TFont;
    FItemHeight: Single;
    FItemIndex: Integer;
    FItems: TStringList;
    FMatchBackground: TAlphaColor;
    FMaxRowCount: Integer;
    FOnAccept: TNotifyEvent;
    FScrollBar: TScrollBar;
    FTopIndex: Integer;
    FUpdatingScrollBar: Boolean;
    FVisibleItems: TArray<Integer>;
    function GetInnerRect: TRectF;
    function GetItemAt(const AY: Single): Integer;
    function GetSelectedItem: Integer;
    function GetVisibleRowCount: Integer;
    procedure ScrollBarChange(ASender: TObject);
    procedure SetFont(const AValue: TFont);
    procedure SetItemIndex(const AValue: Integer);
    procedure UpdateBounds;
    procedure UpdateScrollBar;
  protected
    function DoGetUpdateRect: TRectF; override;
    procedure MouseMove(AShift: TShiftState; AX, AY: Single); override;
    procedure MouseUp(AButton: TMouseButton; AShift: TShiftState; AX, AY: Single); override;
    procedure MouseWheel(AShift: TShiftState; AWheelDelta: Integer; var AHandled: Boolean); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure CloseUp;
    procedure DropDown(const ACellRect: TRect; const AMaxRowCount: Integer);
    procedure MoveSelection(const ADistance: Integer);
    procedure ScrollBy(const ARowCount: Integer);
    procedure SelectText(const AText: string);
    procedure SetFilter(const AText: string; const ASelectFirst: Boolean);
    property Dropped: Boolean read FDropped;
    property Font: TFont read FFont write SetFont;
    property Items: TStringList read FItems;
    property MatchBackground: TAlphaColor read FMatchBackground write FMatchBackground;
    property OnAccept: TNotifyEvent read FOnAccept write FOnAccept;
    property SelectedItem: Integer read GetSelectedItem;
  end;

  TDatabaseGridEditorPopup = class(TDatabaseGridPopupForm)
  protected
    procedure DoClose(var AAction: TCloseAction); override;
  public
    constructor CreatePopup(const AOwner: TComponent; const AFont: TFont);
    procedure Popup(const ACellRect: TRect);
  end;

  TDatabaseGridMonthCalendar = class(TDatabaseGridPopupCalendar)
  strict private
    FDaysMouseUp: TMouseEvent;
    FMouseSelecting: Boolean;
    FOnDateDoubleClick: TNotifyEvent;
    FOnSelect: TNotifyEvent;
    procedure CalendarApplyStyleLookup(ASender: TObject);
    procedure CalendarDateSelected(ASender: TObject);
    procedure CalendarDayClick(ASender: TObject);
    procedure DaysDoubleClick(ASender: TObject);
    procedure DaysMouseUp(ASender: TObject; AButton: TMouseButton; AShift: TShiftState; AX, AY: Single);
    procedure DoSelect;
  protected
    function DefinePresentationName: string; override;
    function GetDefaultStyleLookupName: string; override;
  public
    constructor Create(AOwner: TComponent); override;
    property OnDateDoubleClick: TNotifyEvent read FOnDateDoubleClick write FOnDateDoubleClick;
    property OnSelect: TNotifyEvent read FOnSelect write FOnSelect;
  end;

  TDatabaseGridCalendarPopup = class(TDatabaseGridEditorPopup)
  strict private
    FAccepted: Boolean;
    FCalendar: TDatabaseGridMonthCalendar;
    FKind: TDatabaseGridEditorKind;
    FOKButton: TDatabaseGridPopupButton;
    FOnAccept: TDatabaseGridDateTimeEvent;
    FTimePicker: TDatabaseGridPopupTimePicker;
    function GetValue: TDateTime;
    procedure Accept;
    procedure CalendarDateDoubleClick(ASender: TObject);
    procedure CalendarSelect(ASender: TObject);
    procedure OKButtonClick(ASender: TObject);
  protected
    procedure DialogKey(var AKey: Word; AShift: TShiftState); override;
  public
    constructor CreateCalendar(const AOwner: TComponent; const AFont: TFont; const AKind: TDatabaseGridEditorKind;
      const AValue: TDateTime);
    property OnAccept: TDatabaseGridDateTimeEvent read FOnAccept write FOnAccept;
  end;

  TDatabaseGridMemoPopup = class(TDatabaseGridEditorPopup)
  strict private
    FCancelButton: TDatabaseGridPopupButton;
    FMemo: TDatabaseGridPopupMemo;
    FOKButton: TDatabaseGridPopupButton;
    FOnAccept: TDatabaseGridTextEvent;
    procedure Accept;
    procedure ButtonClick(ASender: TObject);
  protected
    procedure DialogKey(var AKey: Word; AShift: TShiftState); override;
  public
    constructor CreateMemo(const AOwner: TComponent; const AFont: TFont; const AText: string; const AMinWidth: Integer);
    property OnAccept: TDatabaseGridTextEvent read FOnAccept write FOnAccept;
  end;

implementation

uses
  System.Math, System.SysUtils, FMX.DatabaseGrid.Colors, FMX.DatabaseGrid.Consts, FMX.DatabaseGrid.Language, FMX.Presentation.Factory;

const
  BUTTON_HEIGHT = 25;
  BUTTON_WIDTH = 75;
  CALENDAR_BUTTON_WIDTH = 64;
  CALENDAR_TIME_WIDTH = 80;
  CONTROL_HEIGHT = 23;
  MARGIN = 6;
  MEMO_HEIGHT = 240;
  MEMO_WIDTH = 420;
  SCROLL_BAR_WIDTH = 16;
  WHEEL_ROW_COUNT = 3;

function GetOwnerForm(const AOwner: TComponent): TCommonCustomForm;
var
  LRoot: IRoot;
begin
  if AOwner is TCommonCustomForm then
    Exit(TCommonCustomForm(AOwner));

  if not (AOwner is TControl) then
    Exit(nil);

  LRoot := TControl(AOwner).Root;

  if Assigned(LRoot) and (LRoot.GetObject is TCommonCustomForm) then
    Result := TCommonCustomForm(LRoot.GetObject)
  else
    Result := nil;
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

{ TDatabaseGridDropDownList }

constructor TDatabaseGridDropDownList.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  CanFocus := False;
  HitTest := True;
  Stored := False;
  Visible := False;

  FFont := TFont.Create;
  FItems := TStringList.Create;
  FItemIndex := -1;
  FMatchBackground := TDatabaseGridColor.SearchMatchBackground;

  FScrollBar := TScrollBar.Create(Self);
  FScrollBar.Stored := False;
  FScrollBar.Parent := Self;
  FScrollBar.Orientation := TOrientation.Vertical;
  FScrollBar.Cursor := crArrow;
  FScrollBar.SmallChange := 1;
  FScrollBar.Visible := False;
  FScrollBar.OnChange := ScrollBarChange;
end;

destructor TDatabaseGridDropDownList.Destroy;
begin
  FItems.Free;
  FFont.Free;

  inherited Destroy;
end;

function TDatabaseGridDropDownList.DoGetUpdateRect: TRectF;
var
  LShadowRect: TRectF;
begin
  Result := inherited DoGetUpdateRect;

  if not Result.IsEmpty then
  begin
    LShadowRect := GetDatabaseGridPopupShadowRect(Self);
    Result := TRectF.Union(Result, TRectF.Create(LocalToAbsolute(LShadowRect.TopLeft), LocalToAbsolute(LShadowRect.BottomRight)));
  end;
end;

function TDatabaseGridDropDownList.GetInnerRect: TRectF;
var
  LBorderWidth: Single;
begin
  LBorderWidth := GetPixelThickness(Self);

  Result := LocalRect;
  Result.Inflate(-LBorderWidth, -LBorderWidth);

  if FScrollBar.Visible then
    Result.Right := Result.Right - FScrollBar.Width;
end;

function TDatabaseGridDropDownList.GetItemAt(const AY: Single): Integer;
var
  LY: Single;
begin
  LY := AY - GetInnerRect.Top;
  Result := FTopIndex + Trunc(LY / Max(FItemHeight, 1));

  if (LY < 0) or (Result >= Length(FVisibleItems)) then
    Result := -1;
end;

function TDatabaseGridDropDownList.GetSelectedItem: Integer;
begin
  if (FItemIndex >= 0) and (FItemIndex < Length(FVisibleItems)) then
    Result := FVisibleItems[FItemIndex]
  else
    Result := -1;
end;

function TDatabaseGridDropDownList.GetVisibleRowCount: Integer;
begin
  Result := Max(Trunc(GetInnerRect.Height / Max(FItemHeight, 1) + 0.01), 1);
end;

procedure TDatabaseGridDropDownList.CloseUp;
begin
  if not FDropped then
    Exit;

  FDropped := False;

  Visible := False;
end;

procedure TDatabaseGridDropDownList.DropDown(const ACellRect: TRect; const AMaxRowCount: Integer);
var
  LForm: TCommonCustomForm;
  LTextHeight: Single;
begin
  FCellRect := ACellRect;
  FMaxRowCount := AMaxRowCount;

  LForm := GetOwnerForm(Owner);

  if Assigned(LForm) and (Parent <> LForm) then
    Parent := LForm;

  LTextHeight := MeasureDatabaseGridText(FFont, 'Wg').Height;
  FItemHeight := Ceil(LTextHeight + Max(LTextHeight / 4, 2));
  FDropped := True;

  UpdateBounds;
end;

procedure TDatabaseGridDropDownList.MouseMove(AShift: TShiftState; AX, AY: Single);
var
  LIndex: Integer;
begin
  inherited MouseMove(AShift, AX, AY);

  LIndex := GetItemAt(AY);

  if (LIndex >= 0) and (LIndex <> FItemIndex) then
  begin
    FItemIndex := LIndex;

    Repaint;
  end;
end;

procedure TDatabaseGridDropDownList.MouseUp(AButton: TMouseButton; AShift: TShiftState; AX, AY: Single);
var
  LIndex: Integer;
begin
  inherited MouseUp(AButton, AShift, AX, AY);

  LIndex := GetItemAt(AY);

  if (AButton = TMouseButton.mbLeft) and (LIndex >= 0) and (AX >= 0) and (AX < GetInnerRect.Right) then
  begin
    FItemIndex := LIndex;

    if Assigned(FOnAccept) then
      FOnAccept(Self);
  end;
end;

procedure TDatabaseGridDropDownList.MouseWheel(AShift: TShiftState; AWheelDelta: Integer; var AHandled: Boolean);
begin
  inherited MouseWheel(AShift, AWheelDelta, AHandled);

  if AHandled then
    Exit;

  ScrollBy(if AWheelDelta > 0 then -WHEEL_ROW_COUNT else WHEEL_ROW_COUNT);

  AHandled := True;
end;

procedure TDatabaseGridDropDownList.MoveSelection(const ADistance: Integer);
var
  LCount: Integer;
begin
  LCount := Length(FVisibleItems);

  if LCount = 0 then
    Exit;

  if FItemIndex < 0 then
    SetItemIndex(if ADistance > 0 then 0 else LCount - 1)
  else
    SetItemIndex(EnsureRange(FItemIndex + ADistance, 0, LCount - 1));
end;

procedure TDatabaseGridDropDownList.Paint;
var
  LInnerRect, LRect: TRectF;
  LMatchPosition: Integer;
  LPadding, LTop: Single;
  LState: TCanvasSaveState;
  LSystemColors: TDatabaseGridSystemColors;
  LText: string;
begin
  LSystemColors := GetDatabaseGridSystemColors(Self);

  PaintDatabaseGridPopupFrame(Self, Canvas, LSystemColors.Window, LSystemColors.ButtonShadow, True);

  LInnerRect := GetInnerRect;

  LState := Canvas.SaveState;
  try
    Canvas.IntersectClipRect(LInnerRect);
    Canvas.Font.Assign(FFont);
    Canvas.Fill.Kind := TBrushKind.Solid;

    LPadding := Canvas.TextWidth('0') / 2 + 2;

    for var LRow := 0 to GetVisibleRowCount do
    begin
      if FTopIndex + LRow >= Length(FVisibleItems) then
        Break;

      LTop := LInnerRect.Top + LRow * FItemHeight;
      LRect := TRectF.Create(LInnerRect.Left, LTop, LInnerRect.Right, LTop + FItemHeight);
      LText := FItems[FVisibleItems[FTopIndex + LRow]];

      if FTopIndex + LRow = FItemIndex then
      begin
        Canvas.Fill.Color := LSystemColors.Highlight;
        Canvas.FillRect(LRect, 0, 0, [], AbsoluteOpacity);
      end;

      LMatchPosition := if FFilter.IsEmpty then 0 else Pos(FFilter, AnsiUpperCase(LText));

      if (LMatchPosition > 0) and (FTopIndex + LRow <> FItemIndex) then
      begin
        Canvas.Fill.Color := FMatchBackground;
        Canvas.FillRect(TRectF.Create(LRect.Left + LPadding + Canvas.TextWidth(Copy(LText, 1, LMatchPosition - 1)), LTop + 1,
          LRect.Left + LPadding + Canvas.TextWidth(Copy(LText, 1, LMatchPosition + Length(FFilter) - 1)), LTop + FItemHeight - 1), 0, 0,
          [], AbsoluteOpacity);
      end;

      Canvas.Fill.Color := if FTopIndex + LRow = FItemIndex then LSystemColors.HighlightText else LSystemColors.WindowText;
      Canvas.FillText(TRectF.Create(LRect.Left + LPadding, LRect.Top, LRect.Right, LRect.Bottom), LText, False, AbsoluteOpacity, [],
        TTextAlign.Leading, TTextAlign.Center);
    end;
  finally
    Canvas.RestoreState(LState);
  end;
end;

procedure TDatabaseGridDropDownList.ScrollBarChange(ASender: TObject);
begin
  if not FUpdatingScrollBar then
    ScrollBy(Round(FScrollBar.Value) - FTopIndex);
end;

procedure TDatabaseGridDropDownList.ScrollBy(const ARowCount: Integer);
begin
  FTopIndex := EnsureRange(FTopIndex + ARowCount, 0, Max(Length(FVisibleItems) - GetVisibleRowCount, 0));

  UpdateScrollBar;
  Repaint;
end;

procedure TDatabaseGridDropDownList.SelectText(const AText: string);
begin
  for var LIndex := 0 to High(FVisibleItems) do
  if SameText(FItems[FVisibleItems[LIndex]], AText) then
  begin
    SetItemIndex(LIndex);

    Exit;
  end;
end;

procedure TDatabaseGridDropDownList.SetFilter(const AText: string; const ASelectFirst: Boolean);
begin
  FFilter := AnsiUpperCase(AText);
  FVisibleItems := nil;

  for var LIndex := 0 to FItems.Count - 1 do
  if FFilter.IsEmpty or AnsiUpperCase(FItems[LIndex]).Contains(FFilter) then
    FVisibleItems := FVisibleItems + [LIndex];

  FTopIndex := 0;
  FItemIndex := if ASelectFirst and (Length(FVisibleItems) > 0) then 0 else -1;

  if FDropped then
    UpdateBounds;
end;

procedure TDatabaseGridDropDownList.SetFont(const AValue: TFont);
begin
  FFont.Assign(AValue);
end;

procedure TDatabaseGridDropDownList.SetItemIndex(const AValue: Integer);
begin
  FItemIndex := AValue;

  if FItemIndex >= 0 then
  begin
    if FItemIndex < FTopIndex then
      FTopIndex := FItemIndex
    else
    if FItemIndex >= FTopIndex + GetVisibleRowCount then
      FTopIndex := FItemIndex - GetVisibleRowCount + 1;
  end;

  UpdateScrollBar;
  Repaint;
end;

procedure TDatabaseGridDropDownList.UpdateBounds;
var
  LBorderWidth, LHeight, LLeft, LTop, LWidth, LZeroWidth: Single;
  LCellRect, LFormRect: TRectF;
  LForm: TCommonCustomForm;
  LTopLeft: TPointF;
begin
  if not FDropped then
    Exit;

  LForm := GetOwnerForm(Owner);

  if Assigned(LForm) then
    LFormRect := TRectF.Create(0, 0, LForm.ClientWidth, LForm.ClientHeight)
  else
    LFormRect := TRectF.Create(0, 0, MaxInt, MaxInt);

  LCellRect := TRectF.Create(FCellRect);

  if Owner is TControl then
  begin
    LTopLeft := TControl(Owner).LocalToAbsolute(LCellRect.TopLeft);
    LCellRect.SetLocation(LTopLeft);
  end;

  LBorderWidth := GetPixelThickness(Self);
  LZeroWidth := MeasureDatabaseGridText(FFont, '0').Width;
  LWidth := LCellRect.Width;

  for var LIndex := 0 to FItems.Count - 1 do
    LWidth := Max(LWidth, MeasureDatabaseGridText(FFont, FItems[LIndex]).Width + LZeroWidth + 4 + SCROLL_BAR_WIDTH + 2 * LBorderWidth);

  LWidth := Ceil(Min(LWidth, LFormRect.Width / 2));
  LHeight := EnsureRange(Length(FVisibleItems), 1, FMaxRowCount) * FItemHeight + 2 * LBorderWidth;
  LLeft := Max(Min(LCellRect.Left, LFormRect.Right - LWidth), LFormRect.Left);
  LTop := LCellRect.Bottom;

  if LTop + LHeight > LFormRect.Bottom then
    LTop := Max(LCellRect.Top - LHeight, LFormRect.Top);

  SetBounds(0, 0, LWidth, LHeight);
  SnapDatabaseGridPopupPosition(Self, LLeft, LTop);

  Visible := True;
  BringToFront;

  if FItemIndex >= 0 then
    SetItemIndex(FItemIndex)
  else
    UpdateScrollBar;

  Repaint;
end;

procedure TDatabaseGridDropDownList.UpdateScrollBar;
var
  LBorderWidth: Single;
  LMaxTopIndex: Integer;
begin
  if FUpdatingScrollBar then
    Exit;

  FUpdatingScrollBar := True;
  try
    LBorderWidth := GetPixelThickness(Self);

    FScrollBar.Visible := Length(FVisibleItems) * FItemHeight > Height - 2 * LBorderWidth + 0.01;

    if not FScrollBar.Visible then
      Exit;

    LMaxTopIndex := Max(Length(FVisibleItems) - GetVisibleRowCount, 0);

    FScrollBar.SetBounds(Width - LBorderWidth - SCROLL_BAR_WIDTH, LBorderWidth, SCROLL_BAR_WIDTH, Max(Height - 2 * LBorderWidth, 0));
    FScrollBar.Min := 0;
    FScrollBar.Max := Length(FVisibleItems);
    FScrollBar.ViewportSize := Max(Length(FVisibleItems) - LMaxTopIndex, 1);
    FScrollBar.Value := FTopIndex;
  finally
    FUpdatingScrollBar := False;
  end;
end;

{ TDatabaseGridEditorPopup }

constructor TDatabaseGridEditorPopup.CreatePopup(const AOwner: TComponent; const AFont: TFont);
begin
  inherited Create(AOwner);

  Font.Assign(AFont);
end;

procedure TDatabaseGridEditorPopup.DoClose(var AAction: TCloseAction);
begin
  inherited DoClose(AAction);

  AAction := TCloseAction.caFree;
end;

procedure TDatabaseGridEditorPopup.Popup(const ACellRect: TRect);
var
  LCellRect, LFormRect: TRectF;
  LLeft, LTop: Single;
begin
  LCellRect := TRectF.Create(OwnerToForm(TPointF.Create(ACellRect.Left, ACellRect.Top)), ACellRect.Width, ACellRect.Height);
  LFormRect := FormClientRect;
  LLeft := Max(Min(LCellRect.Left, LFormRect.Right - Width), LFormRect.Left);
  LTop := LCellRect.Bottom;

  if LTop + Height > LFormRect.Bottom then
    LTop := Max(LCellRect.Top - Height, LFormRect.Top);

  PopupAt(LLeft, LTop);
end;

{ TDatabaseGridMonthCalendar }

constructor TDatabaseGridMonthCalendar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  Stored := False;

  OnApplyStyleLookup := CalendarApplyStyleLookup;
  OnDateSelected := CalendarDateSelected;
  OnDayClick := CalendarDayClick;
end;

function TDatabaseGridMonthCalendar.DefinePresentationName: string;
begin
  Result := TPresentationProxyFactory.GeneratePresentationName(TCalendar, ControlType);
end;

function TDatabaseGridMonthCalendar.GetDefaultStyleLookupName: string;
begin
  Result := 'calendarstyle';
end;

procedure TDatabaseGridMonthCalendar.CalendarApplyStyleLookup(ASender: TObject);
var
  LDays: TFmxObject;
  LMouseUp: TMouseEvent;
begin
  LDays := FindStyleResource('days');

  if not (LDays is TControl) then
    Exit;

  TControl(LDays).OnDblClick := DaysDoubleClick;

  LMouseUp := TControl(LDays).OnMouseUp;

  if TMethod(LMouseUp).Data <> Pointer(Self) then
  begin
    FDaysMouseUp := LMouseUp;
    TControl(LDays).OnMouseUp := DaysMouseUp;
  end;
end;

procedure TDatabaseGridMonthCalendar.CalendarDateSelected(ASender: TObject);
begin
  if FMouseSelecting then
    DoSelect;
end;

procedure TDatabaseGridMonthCalendar.CalendarDayClick(ASender: TObject);
begin
  DoSelect;
end;

procedure TDatabaseGridMonthCalendar.DaysMouseUp(ASender: TObject; AButton: TMouseButton; AShift: TShiftState; AX, AY: Single);
begin
  FMouseSelecting := AButton = TMouseButton.mbLeft;
  try
    if Assigned(FDaysMouseUp) then
      FDaysMouseUp(ASender, AButton, AShift, AX, AY);
  finally
    FMouseSelecting := False;
  end;
end;

procedure TDatabaseGridMonthCalendar.DoSelect;
begin
  if Assigned(FOnSelect) then
    FOnSelect(Self);
end;

procedure TDatabaseGridMonthCalendar.DaysDoubleClick(ASender: TObject);
begin
  if Assigned(FOnDateDoubleClick) then
    FOnDateDoubleClick(Self);
end;

{ TDatabaseGridCalendarPopup }

constructor TDatabaseGridCalendarPopup.CreateCalendar(const AOwner: TComponent; const AFont: TFont; const AKind: TDatabaseGridEditorKind;
  const AValue: TDateTime);
var
  LTop, LWidth: Single;
begin
  inherited CreatePopup(AOwner, AFont);

  FKind := AKind;

  LTop := 0;
  LWidth := 0;

  if FKind <> ekTime then
  begin
    FCalendar := TDatabaseGridMonthCalendar.Create(Self);
    FCalendar.Parent := Self;
    FCalendar.OnDateDoubleClick := CalendarDateDoubleClick;
    FCalendar.OnSelect := CalendarSelect;
    FCalendar.Date := if AValue = 0 then System.SysUtils.Date else Trunc(AValue);

    SetClientBounds(FCalendar, 0, 0, FCalendar.Width, FCalendar.Height);

    LTop := FCalendar.Height;
    LWidth := FCalendar.Width;

    ActiveControl := FCalendar;
  end;

  if FKind in [ekDateTime, ekTime] then
  begin
    LWidth := Max(LWidth, CALENDAR_TIME_WIDTH + CALENDAR_BUTTON_WIDTH + 3 * MARGIN);
    LTop := LTop + MARGIN;

    FTimePicker := TDatabaseGridPopupTimePicker.Create(Self);
    FTimePicker.Parent := Self;
    FTimePicker.Stored := False;
    FTimePicker.Format := FormatSettings.LongTimeFormat;
    FTimePicker.Time := Frac(AValue);
    SetClientBounds(FTimePicker, MARGIN, LTop, LWidth - CALENDAR_BUTTON_WIDTH - 3 * MARGIN, CONTROL_HEIGHT);
    ApplyFont(FTimePicker);

    FOKButton := TDatabaseGridPopupButton.Create(Self);
    FOKButton.Parent := Self;
    FOKButton.Stored := False;
    FOKButton.Text := SDatabaseGridOK;
    FOKButton.OnClick := OKButtonClick;
    SetClientBounds(FOKButton, LWidth - MARGIN - CALENDAR_BUTTON_WIDTH, LTop, CALENDAR_BUTTON_WIDTH, BUTTON_HEIGHT);
    ApplyFont(FOKButton);

    LTop := LTop + BUTTON_HEIGHT + MARGIN;

    if not Assigned(FCalendar) then
      ActiveControl := FTimePicker;
  end;

  ClientWidth := LWidth;
  ClientHeight := LTop;
end;

function TDatabaseGridCalendarPopup.GetValue: TDateTime;
begin
  Result := 0;

  if Assigned(FCalendar) then
    Result := Trunc(FCalendar.Date);

  if Assigned(FTimePicker) then
    Result := Result + Frac(FTimePicker.Time);
end;

procedure TDatabaseGridCalendarPopup.Accept;
begin
  if FAccepted then
    Exit;

  FAccepted := True;

  if Assigned(FOnAccept) then
    FOnAccept(Self, GetValue);

  Close;
end;

procedure TDatabaseGridCalendarPopup.CalendarDateDoubleClick(ASender: TObject);
begin
  Accept;
end;

procedure TDatabaseGridCalendarPopup.CalendarSelect(ASender: TObject);
begin
  if FKind = ekDate then
    Accept;
end;

procedure TDatabaseGridCalendarPopup.DialogKey(var AKey: Word; AShift: TShiftState);
begin
  if Visible and (AKey = vkReturn) then
  begin
    AKey := 0;

    Accept;

    Exit;
  end;

  inherited DialogKey(AKey, AShift);
end;

procedure TDatabaseGridCalendarPopup.OKButtonClick(ASender: TObject);
begin
  Accept;
end;

{ TDatabaseGridMemoPopup }

constructor TDatabaseGridMemoPopup.CreateMemo(const AOwner: TComponent; const AFont: TFont; const AText: string;
  const AMinWidth: Integer);
begin
  inherited CreatePopup(AOwner, AFont);

  ClientWidth := Max(MEMO_WIDTH, AMinWidth);
  ClientHeight := MEMO_HEIGHT;

  FMemo := TDatabaseGridPopupMemo.Create(Self);
  FMemo.Parent := Self;
  FMemo.Stored := False;
  FMemo.WordWrap := True;
  FMemo.Text := AText;
  SetClientBounds(FMemo, MARGIN, MARGIN, ClientWidth - 2 * MARGIN, ClientHeight - 3 * MARGIN - BUTTON_HEIGHT);
  ApplyFont(FMemo);

  FCancelButton := TDatabaseGridPopupButton.Create(Self);
  FCancelButton.Parent := Self;
  FCancelButton.Stored := False;
  FCancelButton.Text := SDatabaseGridCancel;
  FCancelButton.OnClick := ButtonClick;
  SetClientBounds(FCancelButton, ClientWidth - MARGIN - BUTTON_WIDTH, ClientHeight - MARGIN - BUTTON_HEIGHT, BUTTON_WIDTH,
    BUTTON_HEIGHT);
  ApplyFont(FCancelButton);

  FOKButton := TDatabaseGridPopupButton.Create(Self);
  FOKButton.Parent := Self;
  FOKButton.Stored := False;
  FOKButton.Text := SDatabaseGridOK;
  FOKButton.OnClick := ButtonClick;
  SetClientBounds(FOKButton, ClientWidth - 2 * (MARGIN + BUTTON_WIDTH), ClientHeight - MARGIN - BUTTON_HEIGHT, BUTTON_WIDTH,
    BUTTON_HEIGHT);
  ApplyFont(FOKButton);

  ActiveControl := FMemo;
end;

procedure TDatabaseGridMemoPopup.Accept;
begin
  if Assigned(FOnAccept) then
    FOnAccept(Self, FMemo.Text);

  Close;
end;

procedure TDatabaseGridMemoPopup.ButtonClick(ASender: TObject);
begin
  if ASender = FOKButton then
    Accept
  else
    Close;
end;

procedure TDatabaseGridMemoPopup.DialogKey(var AKey: Word; AShift: TShiftState);
begin
  if Visible and (AKey = vkReturn) and (AShift * [ssCtrl, ssCommand] <> []) and (AShift * [ssAlt, ssShift] = []) then
  begin
    AKey := 0;

    Accept;

    Exit;
  end;

  inherited DialogKey(AKey, AShift);
end;

end.
