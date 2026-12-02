unit FMX.DatabaseGrid.Colors;

interface

uses
  System.Classes, System.UITypes, FMX.Controls, FMX.DatabaseGrid.Consts;

type
  TDatabaseGridBaseColors = record
    GrayText: TAlphaColor;
    Grid: TAlphaColor;
    GridLine: TAlphaColor;
    GroupRowLine: TAlphaColor;
    HeaderBackground: TAlphaColor;
    HeaderBackgroundHot: TAlphaColor;
    HeaderBackgroundPressed: TAlphaColor;
    HeaderForeground: TAlphaColor;
    Highlight: TAlphaColor;
    HighlightForeground: TAlphaColor;
    HighlightForegroundUnfocused: TAlphaColor;
    HighlightUnfocused: TAlphaColor;
    Line: TAlphaColor;
    Text: TAlphaColor;
    TitleBottomLine: TAlphaColor;
    TitleTopLine: TAlphaColor;
  end;

  { The FMX counterpart of the Windows system colors, read from the style of the scene a control is on. CustomStyle is False
    when the style gives the same colors as the built-in defaults; nothing is mapped then. }
  TDatabaseGridSystemColors = record
    Border: TAlphaColor;
    ButtonFace: TAlphaColor;
    ButtonShadow: TAlphaColor;
    ButtonText: TAlphaColor;
    CustomStyle: Boolean;
    GrayText: TAlphaColor;
    GridLine: TAlphaColor;
    Highlight: TAlphaColor;
    HighlightText: TAlphaColor;
    Window: TAlphaColor;
    WindowText: TAlphaColor;
  end;

  TDatabaseGridColors = class(TPersistent)
  strict private
    FActiveRowBackground: TAlphaColor;
    FActiveRowBackgroundUnfocused: TAlphaColor;
    FActiveRowForeground: TAlphaColor;
    FActiveRowForegroundUnfocused: TAlphaColor;
    FCurrentCellBorder: TAlphaColor;
    FCurrentRowBackground: TAlphaColor;
    FDataBackground: TAlphaColor;
    FDataBackgroundAlternate: TAlphaColor;
    FDataForeground: TAlphaColor;
    FEditButtonBackground: TAlphaColor;
    FEditButtonGlyph: TAlphaColor;
    FFooterBackground: TAlphaColor;
    FFooterForeground: TAlphaColor;
    FFooterLine: TAlphaColor;
    FGridBackground: TAlphaColor;
    FGroupRowBackground: TAlphaColor;
    FGroupRowExpander: TAlphaColor;
    FGroupRowForeground: TAlphaColor;
    FGroupRowLine: TAlphaColor;
    FHorizontalLine: TAlphaColor;
    FIndicatorArrow: TAlphaColor;
    FIndicatorBackground: TAlphaColor;
    FIndicatorCheckBoxBackground: TAlphaColor;
    FIndicatorCheckBoxBorder: TAlphaColor;
    FIndicatorCheckBoxMark: TAlphaColor;
    FIndicatorDropDownSign: TAlphaColor;
    FIndicatorLine: TAlphaColor;
    FOnChange: TNotifyEvent;
    FReadOnlyBackground: TAlphaColor;
    FReadOnlyForeground: TAlphaColor;
    FSearchMatchBackground: TAlphaColor;
    FSearchMatchForeground: TAlphaColor;
    FSearchPanelBackground: TAlphaColor;
    FSearchPanelBackgroundFocused: TAlphaColor;
    FSearchPanelBorder: TAlphaColor;
    FSearchPanelClearGlyph: TAlphaColor;
    FSearchPanelDefaultItemForeground: TAlphaColor;
    FSearchPanelFilterBackground: TAlphaColor;
    FSearchPanelGlyph: TAlphaColor;
    FSelectionBackground: TAlphaColor;
    FSelectionBackgroundUnfocused: TAlphaColor;
    FSelectionForeground: TAlphaColor;
    FSelectionForegroundUnfocused: TAlphaColor;
    FTitleBackground: TAlphaColor;
    FTitleBackgroundPressed: TAlphaColor;
    FTitleBackgroundSorted: TAlphaColor;
    FTitleBottomLine: TAlphaColor;
    FTitleForeground: TAlphaColor;
    FTitleSortMarker: TAlphaColor;
    FTitleSubCaptionForeground: TAlphaColor;
    FTitleTopLine: TAlphaColor;
    FTitleVerticalLine: TAlphaColor;
    FVerticalLine: TAlphaColor;
    procedure DoChange;
    procedure ResolveBaseColors(const ASource: TDatabaseGridColors; const ABaseColors: TDatabaseGridBaseColors);
    procedure SetActiveRowBackground(const AValue: TAlphaColor);
    procedure SetActiveRowBackgroundUnfocused(const AValue: TAlphaColor);
    procedure SetActiveRowForeground(const AValue: TAlphaColor);
    procedure SetActiveRowForegroundUnfocused(const AValue: TAlphaColor);
    procedure SetColor(var AColor: TAlphaColor; const AValue: TAlphaColor);
    procedure SetCurrentCellBorder(const AValue: TAlphaColor);
    procedure SetCurrentRowBackground(const AValue: TAlphaColor);
    procedure SetDataBackground(const AValue: TAlphaColor);
    procedure SetDataBackgroundAlternate(const AValue: TAlphaColor);
    procedure SetDataForeground(const AValue: TAlphaColor);
    procedure SetEditButtonBackground(const AValue: TAlphaColor);
    procedure SetEditButtonGlyph(const AValue: TAlphaColor);
    procedure SetFooterBackground(const AValue: TAlphaColor);
    procedure SetFooterForeground(const AValue: TAlphaColor);
    procedure SetFooterLine(const AValue: TAlphaColor);
    procedure SetGridBackground(const AValue: TAlphaColor);
    procedure SetGroupRowBackground(const AValue: TAlphaColor);
    procedure SetGroupRowExpander(const AValue: TAlphaColor);
    procedure SetGroupRowForeground(const AValue: TAlphaColor);
    procedure SetGroupRowLine(const AValue: TAlphaColor);
    procedure SetHorizontalLine(const AValue: TAlphaColor);
    procedure SetIndicatorArrow(const AValue: TAlphaColor);
    procedure SetIndicatorBackground(const AValue: TAlphaColor);
    procedure SetIndicatorCheckBoxBackground(const AValue: TAlphaColor);
    procedure SetIndicatorCheckBoxBorder(const AValue: TAlphaColor);
    procedure SetIndicatorCheckBoxMark(const AValue: TAlphaColor);
    procedure SetIndicatorDropDownSign(const AValue: TAlphaColor);
    procedure SetIndicatorLine(const AValue: TAlphaColor);
    procedure SetReadOnlyBackground(const AValue: TAlphaColor);
    procedure SetReadOnlyForeground(const AValue: TAlphaColor);
    procedure SetSearchMatchBackground(const AValue: TAlphaColor);
    procedure SetSearchMatchForeground(const AValue: TAlphaColor);
    procedure SetSearchPanelBackground(const AValue: TAlphaColor);
    procedure SetSearchPanelBackgroundFocused(const AValue: TAlphaColor);
    procedure SetSearchPanelBorder(const AValue: TAlphaColor);
    procedure SetSearchPanelClearGlyph(const AValue: TAlphaColor);
    procedure SetSearchPanelDefaultItemForeground(const AValue: TAlphaColor);
    procedure SetSearchPanelFilterBackground(const AValue: TAlphaColor);
    procedure SetSearchPanelGlyph(const AValue: TAlphaColor);
    procedure SetSelectionBackground(const AValue: TAlphaColor);
    procedure SetSelectionBackgroundUnfocused(const AValue: TAlphaColor);
    procedure SetSelectionForeground(const AValue: TAlphaColor);
    procedure SetSelectionForegroundUnfocused(const AValue: TAlphaColor);
    procedure SetTitleBackground(const AValue: TAlphaColor);
    procedure SetTitleBackgroundPressed(const AValue: TAlphaColor);
    procedure SetTitleBackgroundSorted(const AValue: TAlphaColor);
    procedure SetTitleBottomLine(const AValue: TAlphaColor);
    procedure SetTitleForeground(const AValue: TAlphaColor);
    procedure SetTitleSortMarker(const AValue: TAlphaColor);
    procedure SetTitleSubCaptionForeground(const AValue: TAlphaColor);
    procedure SetTitleTopLine(const AValue: TAlphaColor);
    procedure SetTitleVerticalLine(const AValue: TAlphaColor);
    procedure SetVerticalLine(const AValue: TAlphaColor);
  public
    constructor Create;
    procedure Assign(ASource: TPersistent); override;
    procedure ResolveStyle(const ASource: TDatabaseGridColors; const AControl: TControl);
    procedure SetDefaults;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  published
    property ActiveRowBackground: TAlphaColor read FActiveRowBackground write SetActiveRowBackground default TDatabaseGridColor.Highlight;
    property ActiveRowBackgroundUnfocused: TAlphaColor read FActiveRowBackgroundUnfocused write SetActiveRowBackgroundUnfocused default TDatabaseGridColor.ButtonFace;
    property ActiveRowForeground: TAlphaColor read FActiveRowForeground write SetActiveRowForeground default TAlphaColors.White;
    property ActiveRowForegroundUnfocused: TAlphaColor read FActiveRowForegroundUnfocused write SetActiveRowForegroundUnfocused default TAlphaColors.Black;
    property CurrentCellBorder: TAlphaColor read FCurrentCellBorder write SetCurrentCellBorder default TAlphaColors.Null;
    property CurrentRowBackground: TAlphaColor read FCurrentRowBackground write SetCurrentRowBackground default TDatabaseGridColor.CurrentRowBackground;
    property DataBackground: TAlphaColor read FDataBackground write SetDataBackground default TAlphaColors.White;
    property DataBackgroundAlternate: TAlphaColor read FDataBackgroundAlternate write SetDataBackgroundAlternate default TAlphaColors.Null;
    property DataForeground: TAlphaColor read FDataForeground write SetDataForeground default TAlphaColors.Black;
    property EditButtonBackground: TAlphaColor read FEditButtonBackground write SetEditButtonBackground default TDatabaseGridColor.ButtonFace;
    property EditButtonGlyph: TAlphaColor read FEditButtonGlyph write SetEditButtonGlyph default TAlphaColors.Black;
    property FooterBackground: TAlphaColor read FFooterBackground write SetFooterBackground default TDatabaseGridColor.ButtonFace;
    property FooterForeground: TAlphaColor read FFooterForeground write SetFooterForeground default TAlphaColors.Black;
    property FooterLine: TAlphaColor read FFooterLine write SetFooterLine default TDatabaseGridColor.ButtonShadow;
    property GridBackground: TAlphaColor read FGridBackground write SetGridBackground default TAlphaColors.White;
    property GroupRowBackground: TAlphaColor read FGroupRowBackground write SetGroupRowBackground default TDatabaseGridColor.GroupRowBackground;
    property GroupRowExpander: TAlphaColor read FGroupRowExpander write SetGroupRowExpander default TDatabaseGridColor.GrayText;
    property GroupRowForeground: TAlphaColor read FGroupRowForeground write SetGroupRowForeground default TAlphaColors.Black;
    property GroupRowLine: TAlphaColor read FGroupRowLine write SetGroupRowLine default TDatabaseGridColor.GroupRowLine;
    property HorizontalLine: TAlphaColor read FHorizontalLine write SetHorizontalLine default TDatabaseGridColor.ButtonFace;
    property IndicatorArrow: TAlphaColor read FIndicatorArrow write SetIndicatorArrow default TAlphaColors.Black;
    property IndicatorBackground: TAlphaColor read FIndicatorBackground write SetIndicatorBackground default TAlphaColors.White;
    property IndicatorCheckBoxBackground: TAlphaColor read FIndicatorCheckBoxBackground write SetIndicatorCheckBoxBackground default TAlphaColors.White;
    property IndicatorCheckBoxBorder: TAlphaColor read FIndicatorCheckBoxBorder write SetIndicatorCheckBoxBorder default TDatabaseGridColor.MediumGray;
    property IndicatorCheckBoxMark: TAlphaColor read FIndicatorCheckBoxMark write SetIndicatorCheckBoxMark default TAlphaColors.Black;
    property IndicatorDropDownSign: TAlphaColor read FIndicatorDropDownSign write SetIndicatorDropDownSign default TAlphaColors.Black;
    property IndicatorLine: TAlphaColor read FIndicatorLine write SetIndicatorLine default TDatabaseGridColor.ButtonFace;
    property ReadOnlyBackground: TAlphaColor read FReadOnlyBackground write SetReadOnlyBackground default TDatabaseGridColor.ReadOnlyBackground;
    property ReadOnlyForeground: TAlphaColor read FReadOnlyForeground write SetReadOnlyForeground default TDatabaseGridColor.GrayText;
    property SearchMatchBackground: TAlphaColor read FSearchMatchBackground write SetSearchMatchBackground default TDatabaseGridColor.SearchMatchBackground;
    property SearchMatchForeground: TAlphaColor read FSearchMatchForeground write SetSearchMatchForeground default TAlphaColors.Black;
    property SearchPanelBackground: TAlphaColor read FSearchPanelBackground write SetSearchPanelBackground default TDatabaseGridColor.ButtonFace;
    property SearchPanelBackgroundFocused: TAlphaColor read FSearchPanelBackgroundFocused write SetSearchPanelBackgroundFocused default TDatabaseGridColor.SearchPanelBackgroundFocused;
    property SearchPanelBorder: TAlphaColor read FSearchPanelBorder write SetSearchPanelBorder default TDatabaseGridColor.SearchPanelBorder;
    property SearchPanelClearGlyph: TAlphaColor read FSearchPanelClearGlyph write SetSearchPanelClearGlyph default TDatabaseGridColor.SearchPanelClearGlyph;
    property SearchPanelDefaultItemForeground: TAlphaColor read FSearchPanelDefaultItemForeground write SetSearchPanelDefaultItemForeground default TDatabaseGridColor.GrayText;
    property SearchPanelFilterBackground: TAlphaColor read FSearchPanelFilterBackground write SetSearchPanelFilterBackground default TDatabaseGridColor.SearchPanelFilterBackground;
    property SearchPanelGlyph: TAlphaColor read FSearchPanelGlyph write SetSearchPanelGlyph default TAlphaColors.Black;
    property SelectionBackground: TAlphaColor read FSelectionBackground write SetSelectionBackground default TDatabaseGridColor.SelectionBackground;
    property SelectionBackgroundUnfocused: TAlphaColor read FSelectionBackgroundUnfocused write SetSelectionBackgroundUnfocused default TDatabaseGridColor.SelectionBackgroundUnfocused;
    property SelectionForeground: TAlphaColor read FSelectionForeground write SetSelectionForeground default TAlphaColors.Black;
    property SelectionForegroundUnfocused: TAlphaColor read FSelectionForegroundUnfocused write SetSelectionForegroundUnfocused default TAlphaColors.Black;
    property TitleBackground: TAlphaColor read FTitleBackground write SetTitleBackground default TDatabaseGridColor.ButtonFace;
    property TitleBackgroundPressed: TAlphaColor read FTitleBackgroundPressed write SetTitleBackgroundPressed default TDatabaseGridColor.TitleBackgroundPressed;
    property TitleBackgroundSorted: TAlphaColor read FTitleBackgroundSorted write SetTitleBackgroundSorted default TDatabaseGridColor.TitleBackgroundSorted;
    property TitleBottomLine: TAlphaColor read FTitleBottomLine write SetTitleBottomLine default TDatabaseGridColor.ButtonShadow;
    property TitleForeground: TAlphaColor read FTitleForeground write SetTitleForeground default TAlphaColors.Black;
    property TitleSortMarker: TAlphaColor read FTitleSortMarker write SetTitleSortMarker default TDatabaseGridColor.ButtonShadow;
    property TitleSubCaptionForeground: TAlphaColor read FTitleSubCaptionForeground write SetTitleSubCaptionForeground default TDatabaseGridColor.GrayText;
    property TitleTopLine: TAlphaColor read FTitleTopLine write SetTitleTopLine default TDatabaseGridColor.ButtonFace;
    property TitleVerticalLine: TAlphaColor read FTitleVerticalLine write SetTitleVerticalLine default TDatabaseGridColor.ButtonShadow;
    property VerticalLine: TAlphaColor read FVerticalLine write SetVerticalLine default TDatabaseGridColor.ButtonFace;
  end;

function BlendDatabaseGridColor(const AColor, AWithColor: TAlphaColor; const APercent: Integer): TAlphaColor;
function GetDatabaseGridSystemColors(const AControl: TControl): TDatabaseGridSystemColors;

implementation

uses
  System.Math, System.Messaging, System.Types, FMX.Graphics, FMX.MultiResBitmap, FMX.Objects, FMX.Styles, FMX.Styles.Objects, FMX.Types;

const
  DARK_LUMINANCE_LIMIT = 128;
  FRAME_OPAQUE_ALPHA = 200;
  FRAME_SEARCH_WIDTH = 8;
  SIMILAR_COLOR_DISTANCE = 24;

var
  GStyleChangedSubscription: TMessageSubscriptionId;
  GSystemColors: TDatabaseGridSystemColors;
  GSystemColorsStyle: TFmxObject;
  GSystemColorsValid: Boolean;

function BlendDatabaseGridColor(const AColor, AWithColor: TAlphaColor; const APercent: Integer): TAlphaColor;
var
  LColor, LWithColor: TAlphaColorRec;
  LResult: TAlphaColorRec;
begin
  LColor.Color := AColor;
  LWithColor.Color := AWithColor;

  LResult.R := LColor.R + (LWithColor.R - LColor.R) * APercent div 100;
  LResult.G := LColor.G + (LWithColor.G - LColor.G) * APercent div 100;
  LResult.B := LColor.B + (LWithColor.B - LColor.B) * APercent div 100;
  LResult.A := LColor.A + (LWithColor.A - LColor.A) * APercent div 100;

  Result := LResult.Color;
end;

function ColorLuminance(const AColor: TAlphaColor): Integer;
begin
  Result := (TAlphaColorRec(AColor).R * 299 + TAlphaColorRec(AColor).G * 587 + TAlphaColorRec(AColor).B * 114) div 1000;
end;

function ContrastColor(const AColor: TAlphaColor): TAlphaColor;
begin
  Result := if ColorLuminance(AColor) < DARK_LUMINANCE_LIMIT then TAlphaColors.White else TAlphaColors.Black;
end;

function DefaultSystemColors: TDatabaseGridSystemColors;
begin
  Result.Border := TDatabaseGridColor.Border;
  Result.ButtonFace := TDatabaseGridColor.ButtonFace;
  Result.ButtonShadow := TDatabaseGridColor.ButtonShadow;
  Result.ButtonText := TAlphaColors.Black;
  Result.CustomStyle := False;
  Result.GrayText := TDatabaseGridColor.GrayText;
  Result.GridLine := TDatabaseGridColor.ButtonFace;
  Result.Highlight := TDatabaseGridColor.Highlight;
  Result.HighlightText := TAlphaColors.White;
  Result.Window := TAlphaColors.White;
  Result.WindowText := TAlphaColors.Black;
end;

function IsReadable(const ABackground, AForeground: TAlphaColor): Boolean;
begin
  Result := Abs(ColorLuminance(ABackground) - ColorLuminance(AForeground)) >= DARK_LUMINANCE_LIMIT div 2;
end;

function IsSimilarColor(const AColor, AOtherColor: TAlphaColor): Boolean;
begin
  Result := Abs(TAlphaColorRec(AColor).R - TAlphaColorRec(AOtherColor).R) + Abs(TAlphaColorRec(AColor).G - TAlphaColorRec(AOtherColor).G) +
    Abs(TAlphaColorRec(AColor).B - TAlphaColorRec(AOtherColor).B) <= SIMILAR_COLOR_DISTANCE;
end;

{ Style colors can be translucent because the style draws them over its own background (a selection, for instance); the grid
  needs the plain color. Bitmap based style objects have no color to read and are skipped. }
function TryGetSolidColor(const AObject: TFmxObject; out AColor: TAlphaColor): Boolean;
begin
  AColor := TAlphaColors.Null;

  if AObject is TBrushObject then
  begin
    if TBrushObject(AObject).Brush.Kind = TBrushKind.Solid then
      AColor := TBrushObject(AObject).Brush.Color;
  end
  else
  if AObject is TShape then
  begin
    if TShape(AObject).Fill.Kind = TBrushKind.Solid then
      AColor := TShape(AObject).Fill.Color;
  end
  else
  if AObject is TText then
    AColor := TText(AObject).TextSettings.FontColor;

  Result := TAlphaColorRec(AColor).A <> 0;

  if Result then
    TAlphaColorRec(AColor).A := High(Byte);
end;

function TryGetStrokeColor(const AObject: TFmxObject; out AColor: TAlphaColor): Boolean;
begin
  AColor := TAlphaColors.Null;

  if (AObject is TShape) and (TShape(AObject).Stroke.Kind = TBrushKind.Solid) then
    AColor := TShape(AObject).Stroke.Color;

  Result := TAlphaColorRec(AColor).A <> 0;

  if Result then
    TAlphaColorRec(AColor).A := High(Byte);
end;

{ Most styles draw the frame of a grid from a bitmap. The frame color is then the first opaque pixel on the left edge of the
  bitmap's source rectangle; pixels before it are the transparent margin of a shadow or a glow. }
function TryGetFrameColor(const AStyle, AObject: TFmxObject; out AColor: TAlphaColor): Boolean;
var
  LBitmapItem: TCustomBitmapItem;
  LData: TBitmapData;
  LFirstColumn, LRow: Integer;
  LImage: TFmxObject;
  LLink: TBitmapLink;
  LPixel: TAlphaColor;
  LRect: TRectF;
  LStyleObject: TStyleObject;
begin
  AColor := TAlphaColors.Null;

  if not (AObject is TStyleObject) then
    Exit(False);

  LStyleObject := TStyleObject(AObject);

  if LStyleObject.SourceLink.Count = 0 then
    Exit(False);

  LImage := LStyleObject.Source;

  if not Assigned(LImage) then
    LImage := AStyle.FindStyleResource(LStyleObject.SourceLookup);

  if not (LImage is TImage) then
    Exit(False);

  LLink := LStyleObject.SourceLink.Links[0];
  LBitmapItem := TImage(LImage).MultiResBitmap.ItemByScale(LLink.Scale, True, False);

  if not Assigned(LBitmapItem) or LBitmapItem.Bitmap.IsEmpty or not LBitmapItem.Bitmap.Map(TMapAccess.Read, LData) then
    Exit(False);

  try
    LRect := LLink.SourceRect.Rect;
    LFirstColumn := Max(Trunc(LRect.Left), 0);
    LRow := Trunc((LRect.Top + LRect.Bottom) / 2);

    if (LRow >= 0) and (LRow < LData.Height) then
    for var LColumn := LFirstColumn to Min(LFirstColumn + FRAME_SEARCH_WIDTH, LData.Width) - 1 do
    begin
      LPixel := LData.GetPixel(LColumn, LRow);

      if TAlphaColorRec(LPixel).A >= FRAME_OPAQUE_ALPHA then
      begin
        AColor := LPixel;
        TAlphaColorRec(AColor).A := High(Byte);

        Exit(True);
      end;
    end;
  finally
    LBitmapItem.Bitmap.Unmap(LData);
  end;

  Result := False;
end;

function FindStyleColor(const AParent: TFmxObject; const AName: string; out AColor: TAlphaColor): Boolean;
begin
  Result := Assigned(AParent) and TryGetSolidColor(AParent.FindStyleResource(AName), AColor);
end;

function ReadStyleSystemColors(const AStyle: TFmxObject): TDatabaseGridSystemColors;
var
  LColor: TAlphaColor;
  LDefaults: TDatabaseGridSystemColors;
  LEditStyle, LGridBackground, LGridStyle: TFmxObject;
  LHasButtonFace, LHasButtonText, LHasGridLine, LHasWindow, LHasWindowText: Boolean;
begin
  LDefaults := DefaultSystemColors;

  if not Assigned(AStyle) then
    Exit(LDefaults);

  Result := LDefaults;

  LEditStyle := AStyle.FindStyleResource('editstyle');
  LGridStyle := AStyle.FindStyleResource('gridstyle');

  LHasButtonFace := TryGetSolidColor(AStyle.FindStyleResource('backgroundstyle'), LColor);

  if LHasButtonFace then
    Result.ButtonFace := LColor;

  LHasButtonText := FindStyleColor(AStyle.FindStyleResource('labelstyle'), 'text', LColor);

  if LHasButtonText then
    Result.ButtonText := LColor;

  LHasWindowText := FindStyleColor(LEditStyle, 'foreground', LColor);

  if LHasWindowText then
    Result.WindowText := LColor;

  LHasWindow := FindStyleColor(LGridStyle, 'editorbackground', LColor) or FindStyleColor(LGridStyle, 'background', LColor) or
    FindStyleColor(LEditStyle, 'background', LColor);

  if LHasWindow then
    Result.Window := LColor;

  LHasGridLine := FindStyleColor(LGridStyle, 'linefill', LColor);

  if LHasGridLine then
    Result.GridLine := LColor;

  if FindStyleColor(LGridStyle, 'selection', LColor) or FindStyleColor(LEditStyle, 'selection', LColor) then
    Result.Highlight := LColor;

  if not (LHasButtonFace or LHasButtonText or LHasWindow or LHasWindowText) then
    Exit(LDefaults);

  { A style does not always give every color, so the missing ones follow the ones that were found instead of staying light. }
  if not LHasButtonFace then
  begin
    if LHasWindow then
      Result.ButtonFace := Result.Window
    else
    if LHasButtonText then
      Result.ButtonFace := BlendDatabaseGridColor(ContrastColor(Result.ButtonText), Result.ButtonText, 12)
    else
      Result.ButtonFace := BlendDatabaseGridColor(ContrastColor(Result.WindowText), Result.WindowText, 12);
  end;

  if not LHasWindow then
    Result.Window := if ColorLuminance(Result.ButtonFace) < DARK_LUMINANCE_LIMIT then Result.ButtonFace else TAlphaColors.White;

  if not LHasButtonText or not IsReadable(Result.ButtonFace, Result.ButtonText) then
    Result.ButtonText := ContrastColor(Result.ButtonFace);

  if not LHasWindowText or not IsReadable(Result.Window, Result.WindowText) then
    Result.WindowText := ContrastColor(Result.Window);

  if not LHasGridLine then
    Result.GridLine := BlendDatabaseGridColor(Result.Window, Result.WindowText, 12);

  Result.CustomStyle := (Result.ButtonFace <> LDefaults.ButtonFace) or (Result.ButtonText <> LDefaults.ButtonText) or
    (Result.GridLine <> LDefaults.GridLine) or (Result.Highlight <> LDefaults.Highlight) or (Result.Window <> LDefaults.Window) or
    (Result.WindowText <> LDefaults.WindowText);

  if not Result.CustomStyle then
    Exit(LDefaults);

  Result.ButtonShadow := BlendDatabaseGridColor(Result.ButtonFace, Result.ButtonText, 35);
  Result.GrayText := BlendDatabaseGridColor(Result.Window, Result.WindowText, 55);
  Result.HighlightText := ContrastColor(Result.Highlight);

  LGridBackground := if Assigned(LGridStyle) then LGridStyle.FindStyleResource('background') else nil;

  if TryGetFrameColor(AStyle, LGridBackground, LColor) or TryGetStrokeColor(LGridBackground, LColor) or
    TryGetStrokeColor(AStyle.FindStyleResource('panelstyle'), LColor) then
    Result.Border := LColor
  else
    Result.Border := BlendDatabaseGridColor(Result.Window, Result.WindowText, 20);
end;

function GetDatabaseGridSystemColors(const AControl: TControl): TDatabaseGridSystemColors;
var
  LStyle: TFmxObject;
begin
  if Assigned(AControl) and Assigned(AControl.Scene) then
    LStyle := TStyleManager.ActiveStyleForScene(AControl.Scene)
  else
    LStyle := TStyleManager.ActiveStyle(nil);

  if not GSystemColorsValid or (LStyle <> GSystemColorsStyle) then
  begin
    GSystemColors := ReadStyleSystemColors(LStyle);
    GSystemColorsStyle := LStyle;
    GSystemColorsValid := True;
  end;

  Result := GSystemColors;
end;

constructor TDatabaseGridColors.Create;
begin
  inherited Create;

  SetDefaults;
end;

procedure TDatabaseGridColors.Assign(ASource: TPersistent);
begin
  if Assigned(ASource) and (ASource is TDatabaseGridColors) then
  with ASource as TDatabaseGridColors do
  begin
    Self.FActiveRowBackground := FActiveRowBackground;
    Self.FActiveRowBackgroundUnfocused := FActiveRowBackgroundUnfocused;
    Self.FActiveRowForeground := FActiveRowForeground;
    Self.FActiveRowForegroundUnfocused := FActiveRowForegroundUnfocused;
    Self.FCurrentCellBorder := FCurrentCellBorder;
    Self.FCurrentRowBackground := FCurrentRowBackground;
    Self.FDataBackground := FDataBackground;
    Self.FDataBackgroundAlternate := FDataBackgroundAlternate;
    Self.FDataForeground := FDataForeground;
    Self.FEditButtonBackground := FEditButtonBackground;
    Self.FEditButtonGlyph := FEditButtonGlyph;
    Self.FFooterBackground := FFooterBackground;
    Self.FFooterForeground := FFooterForeground;
    Self.FFooterLine := FFooterLine;
    Self.FGridBackground := FGridBackground;
    Self.FGroupRowBackground := FGroupRowBackground;
    Self.FGroupRowExpander := FGroupRowExpander;
    Self.FGroupRowForeground := FGroupRowForeground;
    Self.FGroupRowLine := FGroupRowLine;
    Self.FHorizontalLine := FHorizontalLine;
    Self.FIndicatorArrow := FIndicatorArrow;
    Self.FIndicatorBackground := FIndicatorBackground;
    Self.FIndicatorCheckBoxBackground := FIndicatorCheckBoxBackground;
    Self.FIndicatorCheckBoxBorder := FIndicatorCheckBoxBorder;
    Self.FIndicatorCheckBoxMark := FIndicatorCheckBoxMark;
    Self.FIndicatorDropDownSign := FIndicatorDropDownSign;
    Self.FIndicatorLine := FIndicatorLine;
    Self.FReadOnlyBackground := FReadOnlyBackground;
    Self.FReadOnlyForeground := FReadOnlyForeground;
    Self.FSearchMatchBackground := FSearchMatchBackground;
    Self.FSearchMatchForeground := FSearchMatchForeground;
    Self.FSearchPanelBackground := FSearchPanelBackground;
    Self.FSearchPanelBackgroundFocused := FSearchPanelBackgroundFocused;
    Self.FSearchPanelBorder := FSearchPanelBorder;
    Self.FSearchPanelClearGlyph := FSearchPanelClearGlyph;
    Self.FSearchPanelDefaultItemForeground := FSearchPanelDefaultItemForeground;
    Self.FSearchPanelFilterBackground := FSearchPanelFilterBackground;
    Self.FSearchPanelGlyph := FSearchPanelGlyph;
    Self.FSelectionBackground := FSelectionBackground;
    Self.FSelectionBackgroundUnfocused := FSelectionBackgroundUnfocused;
    Self.FSelectionForeground := FSelectionForeground;
    Self.FSelectionForegroundUnfocused := FSelectionForegroundUnfocused;
    Self.FTitleBackground := FTitleBackground;
    Self.FTitleBackgroundPressed := FTitleBackgroundPressed;
    Self.FTitleBackgroundSorted := FTitleBackgroundSorted;
    Self.FTitleBottomLine := FTitleBottomLine;
    Self.FTitleForeground := FTitleForeground;
    Self.FTitleSortMarker := FTitleSortMarker;
    Self.FTitleSubCaptionForeground := FTitleSubCaptionForeground;
    Self.FTitleTopLine := FTitleTopLine;
    Self.FTitleVerticalLine := FTitleVerticalLine;
    Self.FVerticalLine := FVerticalLine;

    Self.DoChange;
  end
  else
    inherited Assign(ASource);
end;

procedure TDatabaseGridColors.ResolveBaseColors(const ASource: TDatabaseGridColors; const ABaseColors: TDatabaseGridBaseColors);
var
  LDefaults: TDatabaseGridColors;

  function Mapped(const AColor, ADefault, ABaseColor: TAlphaColor): TAlphaColor;
  begin
    Result := if AColor = ADefault then ABaseColor else AColor;
  end;

begin
  LDefaults := TDatabaseGridColors.Create;
  try
    FActiveRowBackground := Mapped(ASource.FActiveRowBackground, LDefaults.FActiveRowBackground, ABaseColors.Highlight);
    FActiveRowBackgroundUnfocused := Mapped(ASource.FActiveRowBackgroundUnfocused, LDefaults.FActiveRowBackgroundUnfocused,
      ABaseColors.HighlightUnfocused);
    FActiveRowForeground := Mapped(ASource.FActiveRowForeground, LDefaults.FActiveRowForeground, ABaseColors.HighlightForeground);
    FActiveRowForegroundUnfocused := Mapped(ASource.FActiveRowForegroundUnfocused, LDefaults.FActiveRowForegroundUnfocused,
      ABaseColors.HighlightForegroundUnfocused);
    FCurrentCellBorder := ASource.FCurrentCellBorder;
    FCurrentRowBackground := Mapped(ASource.FCurrentRowBackground, LDefaults.FCurrentRowBackground,
      BlendDatabaseGridColor(ABaseColors.Grid, ABaseColors.Highlight, 20));
    FDataBackground := Mapped(ASource.FDataBackground, LDefaults.FDataBackground, ABaseColors.Grid);
    FDataBackgroundAlternate := ASource.FDataBackgroundAlternate;
    FDataForeground := Mapped(ASource.FDataForeground, LDefaults.FDataForeground, ABaseColors.Text);
    FEditButtonBackground := Mapped(ASource.FEditButtonBackground, LDefaults.FEditButtonBackground, ABaseColors.HeaderBackground);
    FEditButtonGlyph := Mapped(ASource.FEditButtonGlyph, LDefaults.FEditButtonGlyph, ABaseColors.HeaderForeground);
    FFooterBackground := Mapped(ASource.FFooterBackground, LDefaults.FFooterBackground, ABaseColors.HeaderBackground);
    FFooterForeground := Mapped(ASource.FFooterForeground, LDefaults.FFooterForeground, ABaseColors.HeaderForeground);
    FFooterLine := Mapped(ASource.FFooterLine, LDefaults.FFooterLine, ABaseColors.Line);
    FGridBackground := Mapped(ASource.FGridBackground, LDefaults.FGridBackground, ABaseColors.Grid);
    FGroupRowBackground := Mapped(ASource.FGroupRowBackground, LDefaults.FGroupRowBackground,
      BlendDatabaseGridColor(ABaseColors.Grid, ABaseColors.HeaderBackground, 50));
    FGroupRowExpander := Mapped(ASource.FGroupRowExpander, LDefaults.FGroupRowExpander, ABaseColors.GrayText);
    FGroupRowForeground := Mapped(ASource.FGroupRowForeground, LDefaults.FGroupRowForeground, ABaseColors.Text);
    FGroupRowLine := Mapped(ASource.FGroupRowLine, LDefaults.FGroupRowLine, ABaseColors.GroupRowLine);
    FHorizontalLine := Mapped(ASource.FHorizontalLine, LDefaults.FHorizontalLine, ABaseColors.GridLine);
    FIndicatorArrow := Mapped(ASource.FIndicatorArrow, LDefaults.FIndicatorArrow, ABaseColors.HeaderForeground);
    FIndicatorBackground := Mapped(ASource.FIndicatorBackground, LDefaults.FIndicatorBackground, ABaseColors.Grid);
    FIndicatorCheckBoxBackground := Mapped(ASource.FIndicatorCheckBoxBackground, LDefaults.FIndicatorCheckBoxBackground,
      ABaseColors.Grid);
    FIndicatorCheckBoxBorder := Mapped(ASource.FIndicatorCheckBoxBorder, LDefaults.FIndicatorCheckBoxBorder, ABaseColors.Line);
    FIndicatorCheckBoxMark := Mapped(ASource.FIndicatorCheckBoxMark, LDefaults.FIndicatorCheckBoxMark, ABaseColors.Text);
    FIndicatorDropDownSign := Mapped(ASource.FIndicatorDropDownSign, LDefaults.FIndicatorDropDownSign, ABaseColors.HeaderForeground);
    FIndicatorLine := Mapped(ASource.FIndicatorLine, LDefaults.FIndicatorLine, ABaseColors.GridLine);
    FReadOnlyBackground := Mapped(ASource.FReadOnlyBackground, LDefaults.FReadOnlyBackground,
      BlendDatabaseGridColor(ABaseColors.Grid, ABaseColors.HeaderBackground, 50));
    FReadOnlyForeground := Mapped(ASource.FReadOnlyForeground, LDefaults.FReadOnlyForeground, ABaseColors.GrayText);
    FSearchMatchBackground := ASource.FSearchMatchBackground;
    FSearchMatchForeground := ASource.FSearchMatchForeground;
    FSearchPanelBackground := Mapped(ASource.FSearchPanelBackground, LDefaults.FSearchPanelBackground, ABaseColors.Grid);
    FSearchPanelBackgroundFocused := Mapped(ASource.FSearchPanelBackgroundFocused, LDefaults.FSearchPanelBackgroundFocused,
      BlendDatabaseGridColor(ABaseColors.Grid, ABaseColors.Highlight, 20));
    FSearchPanelBorder := Mapped(ASource.FSearchPanelBorder, LDefaults.FSearchPanelBorder, ABaseColors.Line);
    FSearchPanelClearGlyph := ASource.FSearchPanelClearGlyph;
    FSearchPanelDefaultItemForeground := Mapped(ASource.FSearchPanelDefaultItemForeground, LDefaults.FSearchPanelDefaultItemForeground,
      ABaseColors.GrayText);
    FSearchPanelFilterBackground := Mapped(ASource.FSearchPanelFilterBackground, LDefaults.FSearchPanelFilterBackground,
      BlendDatabaseGridColor(ABaseColors.Grid, TAlphaColors.Yellow, 20));
    FSearchPanelGlyph := Mapped(ASource.FSearchPanelGlyph, LDefaults.FSearchPanelGlyph, ABaseColors.HeaderForeground);
    FSelectionBackground := Mapped(ASource.FSelectionBackground, LDefaults.FSelectionBackground,
      BlendDatabaseGridColor(ABaseColors.Grid, ABaseColors.Highlight, 35));
    FSelectionBackgroundUnfocused := Mapped(ASource.FSelectionBackgroundUnfocused, LDefaults.FSelectionBackgroundUnfocused,
      BlendDatabaseGridColor(ABaseColors.Grid, ABaseColors.HighlightUnfocused, 60));
    FSelectionForeground := Mapped(ASource.FSelectionForeground, LDefaults.FSelectionForeground, ABaseColors.Text);
    FSelectionForegroundUnfocused := Mapped(ASource.FSelectionForegroundUnfocused, LDefaults.FSelectionForegroundUnfocused,
      ABaseColors.Text);
    FTitleBackground := Mapped(ASource.FTitleBackground, LDefaults.FTitleBackground, ABaseColors.HeaderBackground);
    FTitleBackgroundPressed := Mapped(ASource.FTitleBackgroundPressed, LDefaults.FTitleBackgroundPressed,
      ABaseColors.HeaderBackgroundPressed);
    FTitleBackgroundSorted := Mapped(ASource.FTitleBackgroundSorted, LDefaults.FTitleBackgroundSorted, ABaseColors.HeaderBackgroundHot);
    FTitleBottomLine := Mapped(ASource.FTitleBottomLine, LDefaults.FTitleBottomLine, ABaseColors.TitleBottomLine);
    FTitleForeground := Mapped(ASource.FTitleForeground, LDefaults.FTitleForeground, ABaseColors.HeaderForeground);
    FTitleSortMarker := Mapped(ASource.FTitleSortMarker, LDefaults.FTitleSortMarker, ABaseColors.HeaderForeground);
    FTitleSubCaptionForeground := Mapped(ASource.FTitleSubCaptionForeground, LDefaults.FTitleSubCaptionForeground, ABaseColors.GrayText);
    FTitleTopLine := Mapped(ASource.FTitleTopLine, LDefaults.FTitleTopLine, ABaseColors.TitleTopLine);
    FTitleVerticalLine := Mapped(ASource.FTitleVerticalLine, LDefaults.FTitleVerticalLine, ABaseColors.Line);
    FVerticalLine := Mapped(ASource.FVerticalLine, LDefaults.FVerticalLine, ABaseColors.GridLine);
  finally
    LDefaults.Free;
  end;

  DoChange;
end;

procedure TDatabaseGridColors.ResolveStyle(const ASource: TDatabaseGridColors; const AControl: TControl);
var
  LBaseColors: TDatabaseGridBaseColors;
  LSystemColors: TDatabaseGridSystemColors;
begin
  LSystemColors := GetDatabaseGridSystemColors(AControl);

  if not LSystemColors.CustomStyle then
  begin
    Assign(ASource);
    Exit;
  end;

  LBaseColors.Grid := LSystemColors.Window;
  LBaseColors.Text := LSystemColors.WindowText;
  LBaseColors.GrayText := LSystemColors.GrayText;
  LBaseColors.Highlight := LSystemColors.Highlight;
  LBaseColors.HighlightForeground := LSystemColors.HighlightText;
  LBaseColors.Line := BlendDatabaseGridColor(LBaseColors.Grid, LSystemColors.ButtonShadow, 60);
  LBaseColors.GridLine := LSystemColors.GridLine;
  LBaseColors.HeaderForeground := LSystemColors.ButtonText;

  { Some styles use one color for the form and the grid; the titles, footer and group rows would then melt into the data. }
  if IsSimilarColor(LSystemColors.ButtonFace, LSystemColors.Window) then
    LBaseColors.HeaderBackground := BlendDatabaseGridColor(LSystemColors.ButtonFace, LSystemColors.ButtonText, 12)
  else
    LBaseColors.HeaderBackground := LSystemColors.ButtonFace;

  LBaseColors.HeaderBackgroundHot := BlendDatabaseGridColor(LBaseColors.HeaderBackground, LBaseColors.Highlight, 20);
  LBaseColors.HeaderBackgroundPressed := BlendDatabaseGridColor(LBaseColors.HeaderBackground, LBaseColors.HeaderForeground, 20);
  LBaseColors.HighlightUnfocused := BlendDatabaseGridColor(LBaseColors.Grid, LBaseColors.Text, 20);
  LBaseColors.HighlightForegroundUnfocused := LBaseColors.Text;
  LBaseColors.GroupRowLine := LBaseColors.GridLine;
  LBaseColors.TitleBottomLine := LBaseColors.Line;
  LBaseColors.TitleTopLine := LBaseColors.GridLine;

  ResolveBaseColors(ASource, LBaseColors);
end;

procedure TDatabaseGridColors.SetDefaults;
begin
  FActiveRowBackground := TDatabaseGridColor.Highlight;
  FActiveRowBackgroundUnfocused := TDatabaseGridColor.ButtonFace;
  FActiveRowForeground := TAlphaColors.White;
  FActiveRowForegroundUnfocused := TAlphaColors.Black;
  FCurrentCellBorder := TAlphaColors.Null;
  FCurrentRowBackground := TDatabaseGridColor.CurrentRowBackground;
  FDataBackground := TAlphaColors.White;
  FDataBackgroundAlternate := TAlphaColors.Null;
  FDataForeground := TAlphaColors.Black;
  FEditButtonBackground := TDatabaseGridColor.ButtonFace;
  FEditButtonGlyph := TAlphaColors.Black;
  FFooterBackground := TDatabaseGridColor.ButtonFace;
  FFooterForeground := TAlphaColors.Black;
  FFooterLine := TDatabaseGridColor.ButtonShadow;
  FGridBackground := TAlphaColors.White;
  FGroupRowBackground := TDatabaseGridColor.GroupRowBackground;
  FGroupRowExpander := TDatabaseGridColor.GrayText;
  FGroupRowForeground := TAlphaColors.Black;
  FGroupRowLine := TDatabaseGridColor.GroupRowLine;
  FHorizontalLine := TDatabaseGridColor.ButtonFace;
  FIndicatorArrow := TAlphaColors.Black;
  FIndicatorBackground := TAlphaColors.White;
  FIndicatorCheckBoxBackground := TAlphaColors.White;
  FIndicatorCheckBoxBorder := TDatabaseGridColor.MediumGray;
  FIndicatorCheckBoxMark := TAlphaColors.Black;
  FIndicatorDropDownSign := TAlphaColors.Black;
  FIndicatorLine := TDatabaseGridColor.ButtonFace;
  FReadOnlyBackground := TDatabaseGridColor.ReadOnlyBackground;
  FReadOnlyForeground := TDatabaseGridColor.GrayText;
  FSearchMatchBackground := TDatabaseGridColor.SearchMatchBackground;
  FSearchMatchForeground := TAlphaColors.Black;
  FSearchPanelBackground := TDatabaseGridColor.ButtonFace;
  FSearchPanelBackgroundFocused := TDatabaseGridColor.SearchPanelBackgroundFocused;
  FSearchPanelBorder := TDatabaseGridColor.SearchPanelBorder;
  FSearchPanelClearGlyph := TDatabaseGridColor.SearchPanelClearGlyph;
  FSearchPanelDefaultItemForeground := TDatabaseGridColor.GrayText;
  FSearchPanelFilterBackground := TDatabaseGridColor.SearchPanelFilterBackground;
  FSearchPanelGlyph := TAlphaColors.Black;
  FSelectionBackground := TDatabaseGridColor.SelectionBackground;
  FSelectionBackgroundUnfocused := TDatabaseGridColor.SelectionBackgroundUnfocused;
  FSelectionForeground := TAlphaColors.Black;
  FSelectionForegroundUnfocused := TAlphaColors.Black;
  FTitleBackground := TDatabaseGridColor.ButtonFace;
  FTitleBackgroundPressed := TDatabaseGridColor.TitleBackgroundPressed;
  FTitleBackgroundSorted := TDatabaseGridColor.TitleBackgroundSorted;
  FTitleBottomLine := TDatabaseGridColor.ButtonShadow;
  FTitleForeground := TAlphaColors.Black;
  FTitleSortMarker := TDatabaseGridColor.ButtonShadow;
  FTitleSubCaptionForeground := TDatabaseGridColor.GrayText;
  FTitleTopLine := TDatabaseGridColor.ButtonFace;
  FTitleVerticalLine := TDatabaseGridColor.ButtonShadow;
  FVerticalLine := TDatabaseGridColor.ButtonFace;

  DoChange;
end;

procedure TDatabaseGridColors.DoChange;
begin
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TDatabaseGridColors.SetColor(var AColor: TAlphaColor; const AValue: TAlphaColor);
begin
  if AColor <> AValue then
  begin
    AColor := AValue;

    DoChange;
  end;
end;

procedure TDatabaseGridColors.SetActiveRowBackground(const AValue: TAlphaColor);
begin
  SetColor(FActiveRowBackground, AValue);
end;

procedure TDatabaseGridColors.SetActiveRowBackgroundUnfocused(const AValue: TAlphaColor);
begin
  SetColor(FActiveRowBackgroundUnfocused, AValue);
end;

procedure TDatabaseGridColors.SetActiveRowForeground(const AValue: TAlphaColor);
begin
  SetColor(FActiveRowForeground, AValue);
end;

procedure TDatabaseGridColors.SetActiveRowForegroundUnfocused(const AValue: TAlphaColor);
begin
  SetColor(FActiveRowForegroundUnfocused, AValue);
end;

procedure TDatabaseGridColors.SetCurrentCellBorder(const AValue: TAlphaColor);
begin
  SetColor(FCurrentCellBorder, AValue);
end;

procedure TDatabaseGridColors.SetCurrentRowBackground(const AValue: TAlphaColor);
begin
  SetColor(FCurrentRowBackground, AValue);
end;

procedure TDatabaseGridColors.SetDataBackground(const AValue: TAlphaColor);
begin
  SetColor(FDataBackground, AValue);
end;

procedure TDatabaseGridColors.SetDataBackgroundAlternate(const AValue: TAlphaColor);
begin
  SetColor(FDataBackgroundAlternate, AValue);
end;

procedure TDatabaseGridColors.SetDataForeground(const AValue: TAlphaColor);
begin
  SetColor(FDataForeground, AValue);
end;

procedure TDatabaseGridColors.SetEditButtonBackground(const AValue: TAlphaColor);
begin
  SetColor(FEditButtonBackground, AValue);
end;

procedure TDatabaseGridColors.SetEditButtonGlyph(const AValue: TAlphaColor);
begin
  SetColor(FEditButtonGlyph, AValue);
end;

procedure TDatabaseGridColors.SetFooterBackground(const AValue: TAlphaColor);
begin
  SetColor(FFooterBackground, AValue);
end;

procedure TDatabaseGridColors.SetFooterForeground(const AValue: TAlphaColor);
begin
  SetColor(FFooterForeground, AValue);
end;

procedure TDatabaseGridColors.SetFooterLine(const AValue: TAlphaColor);
begin
  SetColor(FFooterLine, AValue);
end;

procedure TDatabaseGridColors.SetGridBackground(const AValue: TAlphaColor);
begin
  SetColor(FGridBackground, AValue);
end;

procedure TDatabaseGridColors.SetGroupRowBackground(const AValue: TAlphaColor);
begin
  SetColor(FGroupRowBackground, AValue);
end;

procedure TDatabaseGridColors.SetGroupRowExpander(const AValue: TAlphaColor);
begin
  SetColor(FGroupRowExpander, AValue);
end;

procedure TDatabaseGridColors.SetGroupRowForeground(const AValue: TAlphaColor);
begin
  SetColor(FGroupRowForeground, AValue);
end;

procedure TDatabaseGridColors.SetGroupRowLine(const AValue: TAlphaColor);
begin
  SetColor(FGroupRowLine, AValue);
end;

procedure TDatabaseGridColors.SetHorizontalLine(const AValue: TAlphaColor);
begin
  SetColor(FHorizontalLine, AValue);
end;

procedure TDatabaseGridColors.SetIndicatorArrow(const AValue: TAlphaColor);
begin
  SetColor(FIndicatorArrow, AValue);
end;

procedure TDatabaseGridColors.SetIndicatorBackground(const AValue: TAlphaColor);
begin
  SetColor(FIndicatorBackground, AValue);
end;

procedure TDatabaseGridColors.SetIndicatorCheckBoxBackground(const AValue: TAlphaColor);
begin
  SetColor(FIndicatorCheckBoxBackground, AValue);
end;

procedure TDatabaseGridColors.SetIndicatorCheckBoxBorder(const AValue: TAlphaColor);
begin
  SetColor(FIndicatorCheckBoxBorder, AValue);
end;

procedure TDatabaseGridColors.SetIndicatorCheckBoxMark(const AValue: TAlphaColor);
begin
  SetColor(FIndicatorCheckBoxMark, AValue);
end;

procedure TDatabaseGridColors.SetIndicatorDropDownSign(const AValue: TAlphaColor);
begin
  SetColor(FIndicatorDropDownSign, AValue);
end;

procedure TDatabaseGridColors.SetIndicatorLine(const AValue: TAlphaColor);
begin
  SetColor(FIndicatorLine, AValue);
end;

procedure TDatabaseGridColors.SetReadOnlyBackground(const AValue: TAlphaColor);
begin
  SetColor(FReadOnlyBackground, AValue);
end;

procedure TDatabaseGridColors.SetReadOnlyForeground(const AValue: TAlphaColor);
begin
  SetColor(FReadOnlyForeground, AValue);
end;

procedure TDatabaseGridColors.SetSearchMatchBackground(const AValue: TAlphaColor);
begin
  SetColor(FSearchMatchBackground, AValue);
end;

procedure TDatabaseGridColors.SetSearchMatchForeground(const AValue: TAlphaColor);
begin
  SetColor(FSearchMatchForeground, AValue);
end;

procedure TDatabaseGridColors.SetSearchPanelBackground(const AValue: TAlphaColor);
begin
  SetColor(FSearchPanelBackground, AValue);
end;

procedure TDatabaseGridColors.SetSearchPanelBackgroundFocused(const AValue: TAlphaColor);
begin
  SetColor(FSearchPanelBackgroundFocused, AValue);
end;

procedure TDatabaseGridColors.SetSearchPanelBorder(const AValue: TAlphaColor);
begin
  SetColor(FSearchPanelBorder, AValue);
end;

procedure TDatabaseGridColors.SetSearchPanelClearGlyph(const AValue: TAlphaColor);
begin
  SetColor(FSearchPanelClearGlyph, AValue);
end;

procedure TDatabaseGridColors.SetSearchPanelDefaultItemForeground(const AValue: TAlphaColor);
begin
  SetColor(FSearchPanelDefaultItemForeground, AValue);
end;

procedure TDatabaseGridColors.SetSearchPanelFilterBackground(const AValue: TAlphaColor);
begin
  SetColor(FSearchPanelFilterBackground, AValue);
end;

procedure TDatabaseGridColors.SetSearchPanelGlyph(const AValue: TAlphaColor);
begin
  SetColor(FSearchPanelGlyph, AValue);
end;

procedure TDatabaseGridColors.SetSelectionBackground(const AValue: TAlphaColor);
begin
  SetColor(FSelectionBackground, AValue);
end;

procedure TDatabaseGridColors.SetSelectionBackgroundUnfocused(const AValue: TAlphaColor);
begin
  SetColor(FSelectionBackgroundUnfocused, AValue);
end;

procedure TDatabaseGridColors.SetSelectionForeground(const AValue: TAlphaColor);
begin
  SetColor(FSelectionForeground, AValue);
end;

procedure TDatabaseGridColors.SetSelectionForegroundUnfocused(const AValue: TAlphaColor);
begin
  SetColor(FSelectionForegroundUnfocused, AValue);
end;

procedure TDatabaseGridColors.SetTitleBackground(const AValue: TAlphaColor);
begin
  SetColor(FTitleBackground, AValue);
end;

procedure TDatabaseGridColors.SetTitleBackgroundPressed(const AValue: TAlphaColor);
begin
  SetColor(FTitleBackgroundPressed, AValue);
end;

procedure TDatabaseGridColors.SetTitleBackgroundSorted(const AValue: TAlphaColor);
begin
  SetColor(FTitleBackgroundSorted, AValue);
end;

procedure TDatabaseGridColors.SetTitleBottomLine(const AValue: TAlphaColor);
begin
  SetColor(FTitleBottomLine, AValue);
end;

procedure TDatabaseGridColors.SetTitleForeground(const AValue: TAlphaColor);
begin
  SetColor(FTitleForeground, AValue);
end;

procedure TDatabaseGridColors.SetTitleTopLine(const AValue: TAlphaColor);
begin
  SetColor(FTitleTopLine, AValue);
end;

procedure TDatabaseGridColors.SetTitleSortMarker(const AValue: TAlphaColor);
begin
  SetColor(FTitleSortMarker, AValue);
end;

procedure TDatabaseGridColors.SetTitleSubCaptionForeground(const AValue: TAlphaColor);
begin
  SetColor(FTitleSubCaptionForeground, AValue);
end;

procedure TDatabaseGridColors.SetTitleVerticalLine(const AValue: TAlphaColor);
begin
  SetColor(FTitleVerticalLine, AValue);
end;

procedure TDatabaseGridColors.SetVerticalLine(const AValue: TAlphaColor);
begin
  SetColor(FVerticalLine, AValue);
end;

initialization
  GStyleChangedSubscription := TMessageManager.DefaultManager.SubscribeToMessage(TStyleChangedMessage,
    procedure(const ASender: TObject; const AMessage: TMessage)
    begin
      GSystemColorsValid := False;
    end);

finalization
  TMessageManager.DefaultManager.Unsubscribe(TStyleChangedMessage, GStyleChangedSubscription);

end.
