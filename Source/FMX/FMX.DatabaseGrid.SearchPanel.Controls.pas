unit FMX.DatabaseGrid.SearchPanel.Controls;

interface

uses
  System.Classes, System.Generics.Collections, System.Types, System.UITypes, FMX.ComboEdit, FMX.Controls, FMX.DatabaseGrid.Colors,
  FMX.DatabaseGrid.SearchPanel, FMX.DatabaseGrid.Types, FMX.Edit, FMX.Graphics, FMX.Types;

type
  TDatabaseGridSearchPanelComboBox = class(TComboEdit)
  strict private
    FBorderColor: TAlphaColor;
    FCustomBackground: TAlphaColor;
    FCustomForeground: TAlphaColor;
    procedure SetBorderColor(const AValue: TAlphaColor);
    procedure SetCustomBackground(const AValue: TAlphaColor);
    procedure SetCustomForeground(const AValue: TAlphaColor);
    procedure StyleLookupApplied(ASender: TObject);
    procedure UpdateCustomColors;
  public
    constructor Create(AOwner: TComponent); override;
    property BorderColor: TAlphaColor read FBorderColor write SetBorderColor;
    property CustomBackground: TAlphaColor read FCustomBackground write SetCustomBackground;
    property CustomForeground: TAlphaColor read FCustomForeground write SetCustomForeground;
  end;

  TDatabaseGridSearchPanelEdit = class(TEdit)
  strict private
    FBorderColor: TAlphaColor;
    FCustomBackground: TAlphaColor;
    FCustomForeground: TAlphaColor;
    procedure SetBorderColor(const AValue: TAlphaColor);
    procedure SetCustomBackground(const AValue: TAlphaColor);
    procedure SetCustomForeground(const AValue: TAlphaColor);
    procedure StyleLookupApplied(ASender: TObject);
    procedure UpdateCustomColors;
  public
    constructor Create(AOwner: TComponent); override;
    property BorderColor: TAlphaColor read FBorderColor write SetBorderColor;
    property CustomBackground: TAlphaColor read FCustomBackground write SetCustomBackground;
    property CustomForeground: TAlphaColor read FCustomForeground write SetCustomForeground;
  end;

  TDatabaseGridSearchPanelButton = class(TControl)
  strict private
    FGlyph: TDatabaseGridGlyph;
    FGlyphColor: TAlphaColor;
    FMouseInside: Boolean;
    FPressed: Boolean;
    procedure SetGlyph(const AValue: TDatabaseGridGlyph);
    procedure SetGlyphColor(const AValue: TAlphaColor);
  protected
    procedure DoMouseEnter; override;
    procedure DoMouseLeave; override;
    procedure EnabledChanged; override;
    procedure MouseDown(AButton: TMouseButton; AShift: TShiftState; AX, AY: Single); override;
    procedure MouseUp(AButton: TMouseButton; AShift: TShiftState; AX, AY: Single); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    property Glyph: TDatabaseGridGlyph read FGlyph write SetGlyph;
    property GlyphColor: TAlphaColor read FGlyphColor write SetGlyphColor;
  end;

  TDatabaseGridSearchPanelControls = class(TObject)
  strict private
    FAppliedText: string;
    FColors: TDatabaseGridColors;
    FComboBoxes: TList<TDatabaseGridSearchPanelComboBox>;
    FDestroying: Boolean;
    FEdit: TDatabaseGridSearchPanelEdit;
    FFilterButton: TDatabaseGridSearchPanelButton;
    FFocusedControl: TControl;
    FFont: TFont;
    FOnApplyFilter: TNotifyEvent;
    FOnHighlightChange: TNotifyEvent;
    FOnRefresh: TNotifyEvent;
    FParent: TControl;
    FRefreshButton: TDatabaseGridSearchPanelButton;
    FSearchPanel: TDatabaseGridSearchPanel;
    FTimer: TTimer;
    FUpdating: Boolean;
    function CreateButton(const AGlyph: TDatabaseGridGlyph; const AOnClick: TNotifyEvent): TDatabaseGridSearchPanelButton;
    function GetComboBoxItem(const AComboBox: TObject): TDatabaseGridSearchPanelItem;
    function HasFocus(const AControl: TControl): Boolean;
    function HasSomethingToClear: Boolean;
    procedure AcceptItem(const AItem: TDatabaseGridSearchPanelItem);
    procedure ApplyFilter;
    procedure ApplyFont(const AEdit: TCustomEdit);
    procedure ComboBoxChange(ASender: TObject);
    procedure ComboBoxCloseUp(ASender: TObject);
    procedure ComboBoxExit(ASender: TObject);
    procedure ComboBoxKeyDown(ASender: TObject; var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState);
    procedure ControlEnter(ASender: TObject);
    procedure ControlExit(ASender: TObject);
    procedure CreateControls;
    procedure EditChange(ASender: TObject);
    procedure EditKeyDown(ASender: TObject; var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState);
    procedure FilterButtonClick(ASender: TObject);
    procedure FocusChanged;
    procedure FocusParent;
    procedure FontChanged(ASender: TObject);
    procedure RefreshButtonClick(ASender: TObject);
    procedure ResetItems;
    procedure SetAppliedText(const AValue: string);
    procedure SetFont(const AValue: TFont);
    procedure SynchronizeComboBoxes;
    procedure TimerTimer(ASender: TObject);
    procedure UpdateComboBoxColors(const AIndex: Integer);
    procedure UpdateControlColors;
    procedure UpdateEditColors;
    procedure UpdateFilterButton;
  public
    constructor Create(const AParent: TControl; const ASearchPanel: TDatabaseGridSearchPanel; const AColors: TDatabaseGridColors);
    destructor Destroy; override;
    function GetFocusedControl: TControl;
    function IsHighlighted: Boolean;
    procedure BeginSearch(const AText: string);
    procedure Realign(const ARect: TRect; const AControlHeight: Integer);
    procedure Synchronize;
    property AppliedText: string read FAppliedText write SetAppliedText;
    property Font: TFont read FFont write SetFont;
    property OnApplyFilter: TNotifyEvent read FOnApplyFilter write FOnApplyFilter;
    property OnHighlightChange: TNotifyEvent read FOnHighlightChange write FOnHighlightChange;
    property OnRefresh: TNotifyEvent read FOnRefresh write FOnRefresh;
    property Updating: Boolean read FUpdating;
  end;

implementation

uses
  System.Math, System.SysUtils, FMX.DatabaseGrid.Consts, FMX.DatabaseGrid.Glyphs, FMX.DatabaseGrid.Language;

type
  TDatabaseGridSearchPanelBackground = class(TControl)
  strict private
    FBorderColor: TAlphaColor;
    FFillColor: TAlphaColor;
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetColors(const AFillColor, ABorderColor: TAlphaColor);
  end;

{ TDatabaseGridSearchPanelBackground }

constructor TDatabaseGridSearchPanelBackground.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  Align := TAlignLayout.Contents;
  HitTest := False;
  Locked := True;
  Stored := False;
end;

procedure TDatabaseGridSearchPanelBackground.Paint;
var
  LBottom, LLeft, LLineWidth, LRight, LScale, LTop: Single;
  LOrigin: TPointF;

  function SnapToPixel(const AValue, AOffset: Single): Single;
  begin
    Result := Round((AValue + AOffset) * LScale) / LScale - AOffset;
  end;

  procedure FillArea(const ALeft, ATop, ARight, ABottom: Single; const AColor: TAlphaColor);
  begin
    Canvas.Fill.Color := AColor;
    Canvas.FillRect(TRectF.Create(ALeft, ATop, ARight, ABottom), 0, 0, [], AbsoluteOpacity);
  end;

begin
  LScale := if Assigned(Scene) then Scene.GetSceneScale else 1;
  LOrigin := LocalToAbsolute(TPointF.Zero);
  LLeft := SnapToPixel(0, LOrigin.X);
  LTop := SnapToPixel(0, LOrigin.Y);
  LRight := SnapToPixel(Width, LOrigin.X);
  LBottom := SnapToPixel(Height, LOrigin.Y);

  Canvas.Fill.Kind := TBrushKind.Solid;

  FillArea(LLeft, LTop, LRight, LBottom, FFillColor);

  if FBorderColor = TAlphaColors.Null then
    Exit;

  LLineWidth := Max(1, Round(LScale)) / LScale;

  FillArea(LLeft, LTop, LRight, LTop + LLineWidth, FBorderColor);
  FillArea(LLeft, LBottom - LLineWidth, LRight, LBottom, FBorderColor);
  FillArea(LLeft, LTop, LLeft + LLineWidth, LBottom, FBorderColor);
  FillArea(LRight - LLineWidth, LTop, LRight, LBottom, FBorderColor);
end;

procedure TDatabaseGridSearchPanelBackground.SetColors(const AFillColor, ABorderColor: TAlphaColor);
begin
  if (FFillColor <> AFillColor) or (FBorderColor <> ABorderColor) then
  begin
    FFillColor := AFillColor;
    FBorderColor := ABorderColor;

    Repaint;
  end;
end;

function FindStyleBackground(const AEdit: TCustomEdit): TControl;
var
  LChild: TFmxObject;
  LContent: TFmxObject;
begin
  LContent := AEdit.FindStyleResource('content');

  if not Assigned(LContent) or not Assigned(LContent.Parent) then
    Exit(nil);

  for var LIndex := 0 to LContent.Parent.ChildrenCount - 1 do
  begin
    LChild := LContent.Parent.Children[LIndex];

    if (LChild is TControl) and SameText(LChild.StyleName, 'background') then
      Exit(TControl(LChild));
  end;

  Result := nil;
end;

function FindCustomBackground(const AStyleBackground: TControl): TDatabaseGridSearchPanelBackground;
begin
  for var LIndex := 0 to AStyleBackground.ChildrenCount - 1 do
  if AStyleBackground.Children[LIndex] is TDatabaseGridSearchPanelBackground then
    Exit(TDatabaseGridSearchPanelBackground(AStyleBackground.Children[LIndex]));

  Result := nil;
end;

procedure ApplyCustomColors(const AEdit: TCustomEdit; const ABackground, ABorderColor, AForeground: TAlphaColor);
var
  LBackground: TDatabaseGridSearchPanelBackground;
  LStyleBackground: TControl;
begin
  if AForeground = TAlphaColors.Null then
    AEdit.StyledSettings := AEdit.StyledSettings + [TStyledSetting.FontColor]
  else
  begin
    AEdit.StyledSettings := AEdit.StyledSettings - [TStyledSetting.FontColor];
    AEdit.FontColor := AForeground;
  end;

  LStyleBackground := FindStyleBackground(AEdit);

  if not Assigned(LStyleBackground) then
    Exit;

  LBackground := FindCustomBackground(LStyleBackground);

  if ABackground = TAlphaColors.Null then
  begin
    if Assigned(LBackground) then
      LBackground.Visible := False;

    Exit;
  end;

  if not Assigned(LBackground) then
  begin
    LBackground := TDatabaseGridSearchPanelBackground.Create(nil);
    LStyleBackground.InsertObject(0, LBackground);
  end;

  LBackground.SetColors(ABackground, ABorderColor);
  LBackground.Visible := True;
end;

{ TDatabaseGridSearchPanelComboBox }

constructor TDatabaseGridSearchPanelComboBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FBorderColor := TAlphaColors.Null;
  FCustomBackground := TAlphaColors.Null;
  FCustomForeground := TAlphaColors.Null;
  Stored := False;
  OnApplyStyleLookup := StyleLookupApplied;
end;

procedure TDatabaseGridSearchPanelComboBox.SetBorderColor(const AValue: TAlphaColor);
begin
  if FBorderColor <> AValue then
  begin
    FBorderColor := AValue;

    UpdateCustomColors;
  end;
end;

procedure TDatabaseGridSearchPanelComboBox.SetCustomBackground(const AValue: TAlphaColor);
begin
  if FCustomBackground <> AValue then
  begin
    FCustomBackground := AValue;

    UpdateCustomColors;
  end;
end;

procedure TDatabaseGridSearchPanelComboBox.SetCustomForeground(const AValue: TAlphaColor);
begin
  if FCustomForeground <> AValue then
  begin
    FCustomForeground := AValue;

    UpdateCustomColors;
  end;
end;

procedure TDatabaseGridSearchPanelComboBox.StyleLookupApplied(ASender: TObject);
begin
  UpdateCustomColors;
end;

procedure TDatabaseGridSearchPanelComboBox.UpdateCustomColors;
begin
  ApplyCustomColors(Self, FCustomBackground, FBorderColor, FCustomForeground);
end;

{ TDatabaseGridSearchPanelEdit }

constructor TDatabaseGridSearchPanelEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FBorderColor := TAlphaColors.Null;
  FCustomBackground := TAlphaColors.Null;
  FCustomForeground := TAlphaColors.Null;
  Stored := False;
  OnApplyStyleLookup := StyleLookupApplied;
end;

procedure TDatabaseGridSearchPanelEdit.SetBorderColor(const AValue: TAlphaColor);
begin
  if FBorderColor <> AValue then
  begin
    FBorderColor := AValue;

    UpdateCustomColors;
  end;
end;

procedure TDatabaseGridSearchPanelEdit.SetCustomBackground(const AValue: TAlphaColor);
begin
  if FCustomBackground <> AValue then
  begin
    FCustomBackground := AValue;

    UpdateCustomColors;
  end;
end;

procedure TDatabaseGridSearchPanelEdit.SetCustomForeground(const AValue: TAlphaColor);
begin
  if FCustomForeground <> AValue then
  begin
    FCustomForeground := AValue;

    UpdateCustomColors;
  end;
end;

procedure TDatabaseGridSearchPanelEdit.StyleLookupApplied(ASender: TObject);
begin
  UpdateCustomColors;
end;

procedure TDatabaseGridSearchPanelEdit.UpdateCustomColors;
begin
  ApplyCustomColors(Self, FCustomBackground, FBorderColor, FCustomForeground);
end;

{ TDatabaseGridSearchPanelButton }

constructor TDatabaseGridSearchPanelButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  AutoCapture := True;
  CanFocus := False;
  FGlyphColor := TAlphaColors.Black;
  ShowHint := True;
  Stored := False;
  TabStop := False;
end;

procedure TDatabaseGridSearchPanelButton.DoMouseEnter;
begin
  inherited DoMouseEnter;

  FMouseInside := True;

  Repaint;
end;

procedure TDatabaseGridSearchPanelButton.DoMouseLeave;
begin
  inherited DoMouseLeave;

  FMouseInside := False;

  Repaint;
end;

procedure TDatabaseGridSearchPanelButton.EnabledChanged;
begin
  inherited EnabledChanged;

  Repaint;
end;

procedure TDatabaseGridSearchPanelButton.MouseDown(AButton: TMouseButton; AShift: TShiftState; AX, AY: Single);
begin
  inherited MouseDown(AButton, AShift, AX, AY);

  if AButton = TMouseButton.mbLeft then
  begin
    FPressed := True;

    Repaint;
  end;
end;

procedure TDatabaseGridSearchPanelButton.MouseUp(AButton: TMouseButton; AShift: TShiftState; AX, AY: Single);
begin
  FPressed := False;

  Repaint;

  inherited MouseUp(AButton, AShift, AX, AY);
end;

procedure TDatabaseGridSearchPanelButton.Paint;
var
  LAlpha: Byte;
  LGlyphColor: TAlphaColor;
  LSize: Integer;
  LSystemColors: TDatabaseGridSystemColors;
begin
  LSystemColors := GetDatabaseGridSystemColors(Self);

  if AbsoluteEnabled and (FPressed or FMouseInside) then
  begin
    LAlpha := if FPressed then TDatabaseGridButton.PressedAlpha else TDatabaseGridButton.HotAlpha;

    Canvas.Fill.Kind := TBrushKind.Solid;
    Canvas.Fill.Color := LSystemColors.WindowText;
    Canvas.FillRect(LocalRect, 0, 0, [], AbsoluteOpacity * LAlpha / 255);
  end;

  LGlyphColor := if AbsoluteEnabled then FGlyphColor else LSystemColors.GrayText;
  LSize := Trunc(Min(Width, Height)) * TDatabaseGridButton.GlyphPercent div 100;

  PaintDatabaseGridGlyph(Canvas, TRectF.Create(Bounds((Trunc(Width) - LSize) div 2, (Trunc(Height) - LSize) div 2, LSize, LSize)), FGlyph,
    LGlyphColor, AbsoluteOpacity);
end;

procedure TDatabaseGridSearchPanelButton.SetGlyph(const AValue: TDatabaseGridGlyph);
begin
  if FGlyph <> AValue then
  begin
    FGlyph := AValue;

    Repaint;
  end;
end;

procedure TDatabaseGridSearchPanelButton.SetGlyphColor(const AValue: TAlphaColor);
begin
  if FGlyphColor <> AValue then
  begin
    FGlyphColor := AValue;

    Repaint;
  end;
end;

{ TDatabaseGridSearchPanelControls }

constructor TDatabaseGridSearchPanelControls.Create(const AParent: TControl; const ASearchPanel: TDatabaseGridSearchPanel;
  const AColors: TDatabaseGridColors);
begin
  inherited Create;

  FColors := AColors;
  FParent := AParent;
  FSearchPanel := ASearchPanel;
  FComboBoxes := TList<TDatabaseGridSearchPanelComboBox>.Create;
  FFont := TFont.Create;
  FFont.OnChanged := FontChanged;
end;

destructor TDatabaseGridSearchPanelControls.Destroy;
begin
  FDestroying := True;

  TThread.RemoveQueuedEvents(FocusParent);

  for var LIndex := FComboBoxes.Count - 1 downto 0 do
    FComboBoxes[LIndex].Free;

  FComboBoxes.Free;
  FTimer.Free;
  FEdit.Free;
  FFilterButton.Free;
  FRefreshButton.Free;
  FFont.Free;

  inherited Destroy;
end;

function TDatabaseGridSearchPanelControls.CreateButton(const AGlyph: TDatabaseGridGlyph;
  const AOnClick: TNotifyEvent): TDatabaseGridSearchPanelButton;
begin
  Result := TDatabaseGridSearchPanelButton.Create(FParent);
  Result.Visible := False;
  Result.Parent := FParent;
  Result.Glyph := AGlyph;
  Result.OnClick := AOnClick;
end;

function TDatabaseGridSearchPanelControls.GetComboBoxItem(const AComboBox: TObject): TDatabaseGridSearchPanelItem;
var
  LIndex: Integer;
begin
  LIndex := FComboBoxes.IndexOf(AComboBox as TDatabaseGridSearchPanelComboBox);

  if (LIndex < 0) or (LIndex >= FSearchPanel.Items.Count) then
    Exit(nil);

  Result := FSearchPanel.Items[LIndex];
end;

function TDatabaseGridSearchPanelControls.GetFocusedControl: TControl;
begin
  if Assigned(FEdit) and FEdit.IsFocused then
    Exit(FEdit);

  for var LComboBox in FComboBoxes do
  if LComboBox.IsFocused then
    Exit(LComboBox);

  Result := nil;
end;

function TDatabaseGridSearchPanelControls.HasFocus(const AControl: TControl): Boolean;
begin
  Result := Assigned(AControl) and (FFocusedControl = AControl);
end;

function TDatabaseGridSearchPanelControls.HasSomethingToClear: Boolean;
begin
  Result := not FSearchPanel.Text.IsEmpty or (spoClearResetsItems in FSearchPanel.Options) and FSearchPanel.IsAnyItemFiltering;
end;

function TDatabaseGridSearchPanelControls.IsHighlighted: Boolean;
begin
  Result := Assigned(FFocusedControl) and (spoHighlightOnFocus in FSearchPanel.Options);
end;

procedure TDatabaseGridSearchPanelControls.AcceptItem(const AItem: TDatabaseGridSearchPanelItem);
begin
  AItem.AcceptedText := AItem.Text;

  if Assigned(AItem.OnAccept) then
    AItem.OnAccept(FParent, AItem);
end;

procedure TDatabaseGridSearchPanelControls.ApplyFilter;
begin
  if Assigned(FTimer) then
    FTimer.Enabled := False;

  if Assigned(FOnApplyFilter) then
    FOnApplyFilter(Self);
end;

procedure TDatabaseGridSearchPanelControls.ApplyFont(const AEdit: TCustomEdit);
begin
  AEdit.StyledSettings := AEdit.StyledSettings - [TStyledSetting.Family, TStyledSetting.Size, TStyledSetting.Style];
  AEdit.Font.Assign(FFont);
end;

procedure TDatabaseGridSearchPanelControls.BeginSearch(const AText: string);
begin
  if not Assigned(FEdit) or not FEdit.Visible or not FEdit.ParentedVisible or not FEdit.AbsoluteEnabled then
    Exit;

  if not AText.IsEmpty then
    FEdit.Text := AText;

  FEdit.SetFocus;

  if AText.IsEmpty then
    FEdit.SelectAll
  else
    FEdit.GoToTextEnd;
end;

procedure TDatabaseGridSearchPanelControls.ComboBoxChange(ASender: TObject);
var
  LComboBox: TDatabaseGridSearchPanelComboBox;
  LIndex: Integer;
  LItem: TDatabaseGridSearchPanelItem;
  LItemIndex: Integer;
begin
  LIndex := FComboBoxes.IndexOf(ASender as TDatabaseGridSearchPanelComboBox);

  if FUpdating or (LIndex < 0) or (LIndex >= FSearchPanel.Items.Count) then
    Exit;

  LComboBox := FComboBoxes[LIndex];
  LItem := FSearchPanel.Items[LIndex];

  LItemIndex := LComboBox.ItemIndex;

  if (LItemIndex >= 0) and ((LItemIndex >= LComboBox.Items.Count) or (LComboBox.Items[LItemIndex] <> LComboBox.Text)) then
    LItemIndex := -1;

  FUpdating := True;
  try
    LItem.ItemIndex := LItemIndex;
    LItem.Text := LComboBox.Text;
  finally
    FUpdating := False;
  end;

  UpdateComboBoxColors(LIndex);
  UpdateFilterButton;

  if Assigned(LItem.OnChange) then
    LItem.OnChange(FParent, LItem);
end;

procedure TDatabaseGridSearchPanelControls.ComboBoxCloseUp(ASender: TObject);
var
  LItem: TDatabaseGridSearchPanelItem;
begin
  TThread.ForceQueue(nil, FocusParent);

  LItem := GetComboBoxItem(ASender);

  if Assigned(LItem) and Assigned(LItem.OnAccept) and ((ASender as TDatabaseGridSearchPanelComboBox).ItemIndex >= 0) then
    AcceptItem(LItem);
end;

procedure TDatabaseGridSearchPanelControls.ComboBoxExit(ASender: TObject);
var
  LItem: TDatabaseGridSearchPanelItem;
begin
  if FDestroying then
    Exit;

  ControlExit(ASender);

  LItem := GetComboBoxItem(ASender);

  if Assigned(LItem) and Assigned(LItem.OnAccept) and LItem.Text.IsEmpty and not LItem.AcceptedText.IsEmpty then
    AcceptItem(LItem);
end;

procedure TDatabaseGridSearchPanelControls.ComboBoxKeyDown(ASender: TObject; var AKey: Word; var AKeyChar: WideChar;
  AShift: TShiftState);
var
  LItem: TDatabaseGridSearchPanelItem;
begin
  LItem := GetComboBoxItem(ASender);

  if not Assigned(LItem) then
    Exit;

  if ((AKey = vkSpace) or (AKeyChar = TCharacters.Space)) and (AShift = [ssCtrl]) and Assigned(LItem.OnCompletion) then
  begin
    AKey := 0;
    AKeyChar := TControlCharacters.Null;

    LItem.OnCompletion(FParent, LItem);
  end
  else
  if ((AKey = vkReturn) or (AKey = 0) and (AKeyChar = TControlCharacters.CarriageReturn)) and Assigned(LItem.OnAccept) and
    not (ASender as TDatabaseGridSearchPanelComboBox).DroppedDown then
  begin
    AKey := 0;
    AKeyChar := TControlCharacters.Null;

    AcceptItem(LItem);
  end;
end;

procedure TDatabaseGridSearchPanelControls.ControlEnter(ASender: TObject);
begin
  if FDestroying then
    Exit;

  FFocusedControl := ASender as TControl;

  FocusChanged;
end;

procedure TDatabaseGridSearchPanelControls.ControlExit(ASender: TObject);
begin
  if FDestroying then
    Exit;

  if FFocusedControl = ASender then
    FFocusedControl := nil;

  FocusChanged;
end;

procedure TDatabaseGridSearchPanelControls.CreateControls;
begin
  FEdit := TDatabaseGridSearchPanelEdit.Create(FParent);
  FEdit.Visible := False;
  FEdit.Parent := FParent;
  FEdit.OnChangeTracking := EditChange;
  FEdit.OnEnter := ControlEnter;
  FEdit.OnExit := ControlExit;
  FEdit.OnKeyDown := EditKeyDown;

  ApplyFont(FEdit);

  FFilterButton := CreateButton(glFilter, FilterButtonClick);
  FRefreshButton := CreateButton(glRefresh, RefreshButtonClick);
  FRefreshButton.Hint := SDatabaseGridRefresh;

  FTimer := TTimer.Create(nil);
  FTimer.Enabled := False;
  FTimer.OnTimer := TimerTimer;
end;

procedure TDatabaseGridSearchPanelControls.EditChange(ASender: TObject);
begin
  if FUpdating then
    Exit;

  FUpdating := True;
  try
    FSearchPanel.Text := FEdit.Text;
  finally
    FUpdating := False;
  end;

  UpdateEditColors;
  UpdateFilterButton;

  if spoFilterOnTyping in FSearchPanel.Options then
  begin
    FTimer.Enabled := False;

    if FSearchPanel.FilterDelay = 0 then
      ApplyFilter
    else
    begin
      FTimer.Interval := FSearchPanel.FilterDelay;
      FTimer.Enabled := True;
    end;
  end;
end;

procedure TDatabaseGridSearchPanelControls.EditKeyDown(ASender: TObject; var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState);
begin
  if (AKey = vkDown) and (AShift = []) and FParent.CanFocus then
  begin
    AKey := 0;

    FParent.SetFocus;
  end
  else
  if (AKey = vkReturn) or (AKey = 0) and (AKeyChar = TControlCharacters.CarriageReturn) then
  begin
    AKey := 0;
    AKeyChar := TControlCharacters.Null;

    ApplyFilter;
  end
  else
  if ((AKey = vkEscape) or (AKey = 0) and (AKeyChar = TControlCharacters.Escape)) and (not FEdit.Text.IsEmpty or not FAppliedText.IsEmpty) then
  begin
    AKey := 0;
    AKeyChar := TControlCharacters.Null;

    FEdit.Text := '';

    ApplyFilter;
  end;
end;

procedure TDatabaseGridSearchPanelControls.FilterButtonClick(ASender: TObject);
begin
  if FFilterButton.Glyph = glClear then
  begin
    if spoClearResetsItems in FSearchPanel.Options then
      ResetItems;

    FEdit.Text := '';
  end;

  ApplyFilter;
end;

procedure TDatabaseGridSearchPanelControls.FocusChanged;
begin
  UpdateControlColors;

  if (spoHighlightOnFocus in FSearchPanel.Options) and Assigned(FOnHighlightChange) then
    FOnHighlightChange(Self);
end;

procedure TDatabaseGridSearchPanelControls.FocusParent;
begin
  if FParent.CanFocus then
    FParent.SetFocus;
end;

procedure TDatabaseGridSearchPanelControls.FontChanged(ASender: TObject);
begin
  if Assigned(FEdit) then
    ApplyFont(FEdit);

  for var LComboBox in FComboBoxes do
    ApplyFont(LComboBox);
end;

procedure TDatabaseGridSearchPanelControls.Realign(const ARect: TRect; const AControlHeight: Integer);
var
  LLeft, LRight, LSpacing, LTop, LWidth: Integer;
  LVisible: Boolean;

  procedure PlaceControl(const AControl: TControl; const AShown: Boolean; const ABounds: TRect);
  begin
    if AShown then
    begin
      AControl.SetBounds(ABounds.Left, ABounds.Top, ABounds.Width, ABounds.Height);
      AControl.Visible := True;
    end
    else
      AControl.Visible := False;
  end;

  procedure AlignButton(const AButton: TDatabaseGridSearchPanelButton; const AShown: Boolean);
  begin
    if LVisible and AShown then
    begin
      Dec(LRight, AControlHeight);

      PlaceControl(AButton, True, Bounds(LRight, LTop, AControlHeight, AControlHeight));

      Dec(LRight, LSpacing);
    end
    else
      PlaceControl(AButton, False, TRect.Empty);
  end;

begin
  if not Assigned(FEdit) then
    Exit;

  LVisible := not ARect.IsEmpty;
  LSpacing := TDatabaseGridSize.SearchPanelSpacing;
  LLeft := ARect.Left + LSpacing;
  LRight := ARect.Right - LSpacing;
  LTop := ARect.Top + (ARect.Height - AControlHeight) div 2;

  FEdit.BorderColor := FColors.SearchPanelBorder;

  for var LIndex := 0 to FComboBoxes.Count - 1 do
  begin
    FComboBoxes[LIndex].BorderColor := FColors.SearchPanelBorder;

    if LVisible and FSearchPanel.Items[LIndex].Visible then
    begin
      LWidth := FSearchPanel.Items[LIndex].Width;

      PlaceControl(FComboBoxes[LIndex], True, Bounds(LLeft, LTop, LWidth, AControlHeight));

      Inc(LLeft, LWidth + LSpacing);
    end
    else
      PlaceControl(FComboBoxes[LIndex], False, TRect.Empty);
  end;

  AlignButton(FRefreshButton, spoShowRefreshButton in FSearchPanel.Options);
  AlignButton(FFilterButton, True);

  PlaceControl(FEdit, LVisible, Bounds(LLeft, LTop, Max(LRight - LLeft, 0), AControlHeight));

  UpdateControlColors;
  UpdateFilterButton;
end;

procedure TDatabaseGridSearchPanelControls.RefreshButtonClick(ASender: TObject);
begin
  if Assigned(FOnRefresh) then
    FOnRefresh(Self);
end;

procedure TDatabaseGridSearchPanelControls.ResetItems;
var
  LResetItems: TArray<TDatabaseGridSearchPanelItem>;
begin
  FUpdating := True;
  try
    for var LIndex := 0 to FSearchPanel.Items.Count - 1 do
    if FSearchPanel.Items[LIndex].IsFiltering then
    begin
      FSearchPanel.Items[LIndex].Reset;

      LResetItems := LResetItems + [FSearchPanel.Items[LIndex]];
    end;

    SynchronizeComboBoxes;
  finally
    FUpdating := False;
  end;

  UpdateControlColors;
  UpdateFilterButton;

  for var LItem in LResetItems do
  begin
    if Assigned(LItem.OnChange) then
      LItem.OnChange(FParent, LItem);

    AcceptItem(LItem);
  end;
end;

procedure TDatabaseGridSearchPanelControls.SetAppliedText(const AValue: string);
begin
  if FAppliedText = AValue then
    Exit;

  FAppliedText := AValue;

  if Assigned(FEdit) then
  begin
    UpdateEditColors;
    UpdateFilterButton;
  end;
end;

procedure TDatabaseGridSearchPanelControls.SetFont(const AValue: TFont);
begin
  FFont.Assign(AValue);
end;

procedure TDatabaseGridSearchPanelControls.Synchronize;
begin
  if FUpdating or not Assigned(FEdit) and not FSearchPanel.Visible then
    Exit;

  FUpdating := True;
  try
    if not Assigned(FEdit) then
      CreateControls;

    SynchronizeComboBoxes;

    if FEdit.Text <> FSearchPanel.Text then
      FEdit.Text := FSearchPanel.Text;

    FEdit.TextPrompt := if FSearchPanel.TextHint.IsEmpty then SDatabaseGridSearch else FSearchPanel.TextHint;

    UpdateControlColors;
    UpdateFilterButton;
  finally
    FUpdating := False;
  end;
end;

procedure TDatabaseGridSearchPanelControls.SynchronizeComboBoxes;
var
  LComboBox: TDatabaseGridSearchPanelComboBox;
  LItem: TDatabaseGridSearchPanelItem;
begin
  while FComboBoxes.Count > FSearchPanel.Items.Count do
  begin
    LComboBox := FComboBoxes.Last;
    FComboBoxes.Delete(FComboBoxes.Count - 1);

    if FFocusedControl = LComboBox then
      FFocusedControl := nil;

    LComboBox.Free;
  end;

  while FComboBoxes.Count < FSearchPanel.Items.Count do
  begin
    LComboBox := TDatabaseGridSearchPanelComboBox.Create(FParent);
    LComboBox.Visible := False;
    LComboBox.Parent := FParent;
    LComboBox.TabOrder := FComboBoxes.Count;
    LComboBox.OnChangeTracking := ComboBoxChange;
    LComboBox.OnClosePopup := ComboBoxCloseUp;
    LComboBox.OnEnter := ControlEnter;
    LComboBox.OnExit := ComboBoxExit;
    LComboBox.OnKeyDown := ComboBoxKeyDown;

    ApplyFont(LComboBox);

    FComboBoxes.Add(LComboBox);
  end;

  for var LIndex := 0 to FComboBoxes.Count - 1 do
  begin
    LComboBox := FComboBoxes[LIndex];
    LItem := FSearchPanel.Items[LIndex];

    if LComboBox.Items.Text <> LItem.Items.Text then
      LComboBox.Items.Assign(LItem.Items);

    LComboBox.TextPrompt := LItem.TextHint;
    LComboBox.ItemIndex := Min(LItem.ItemIndex, LComboBox.Items.Count - 1);

    if LComboBox.ItemIndex >= 0 then
      LComboBox.Text := LComboBox.Items[LComboBox.ItemIndex]
    else
    if LComboBox.Text <> LItem.Text then
      LComboBox.Text := LItem.Text;
  end;
end;

procedure TDatabaseGridSearchPanelControls.TimerTimer(ASender: TObject);
begin
  ApplyFilter;
end;

procedure TDatabaseGridSearchPanelControls.UpdateComboBoxColors(const AIndex: Integer);
var
  LComboBox: TDatabaseGridSearchPanelComboBox;
  LItem: TDatabaseGridSearchPanelItem;
begin
  LComboBox := FComboBoxes[AIndex];
  LItem := FSearchPanel.Items[AIndex];

  LComboBox.CustomBackground := if (spoHighlightFiltering in FSearchPanel.Options) and LItem.IsFiltering and not HasFocus(LComboBox) then
    FColors.SearchPanelFilterBackground else TAlphaColors.Null;
  LComboBox.CustomForeground := if LItem.IsDefaultItemSelected then FColors.SearchPanelDefaultItemForeground else TAlphaColors.Null;
end;

procedure TDatabaseGridSearchPanelControls.UpdateControlColors;
begin
  for var LIndex := 0 to Min(FComboBoxes.Count, FSearchPanel.Items.Count) - 1 do
    UpdateComboBoxColors(LIndex);

  if Assigned(FEdit) then
    UpdateEditColors;
end;

procedure TDatabaseGridSearchPanelControls.UpdateEditColors;
begin
  FEdit.CustomBackground := if (spoHighlightFiltering in FSearchPanel.Options) and not FAppliedText.IsEmpty and not HasFocus(FEdit) then
    FColors.SearchPanelFilterBackground else TAlphaColors.Null;
end;

procedure TDatabaseGridSearchPanelControls.UpdateFilterButton;
begin
  FRefreshButton.GlyphColor := FColors.SearchPanelGlyph;

  FFilterButton.Enabled := not (spoFilterOnTyping in FSearchPanel.Options) or HasSomethingToClear;

  if (spoFilterOnTyping in FSearchPanel.Options) or HasSomethingToClear and (Trim(FSearchPanel.Text) = FAppliedText) then
  begin
    FFilterButton.Glyph := glClear;
    FFilterButton.GlyphColor := FColors.SearchPanelClearGlyph;
    FFilterButton.Hint := SDatabaseGridClear;
  end
  else
  begin
    FFilterButton.Glyph := glFilter;
    FFilterButton.GlyphColor := FColors.SearchPanelGlyph;
    FFilterButton.Hint := SDatabaseGridFilter;
  end;
end;

end.
