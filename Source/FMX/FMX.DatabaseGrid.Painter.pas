unit FMX.DatabaseGrid.Painter;

interface

uses
  System.Classes, System.Generics.Collections, System.Math.Vectors, System.Types, System.UITypes, Data.DB, FMX.DatabaseGrid.Colors,
  FMX.DatabaseGrid.Columns, FMX.DatabaseGrid.DataLink, FMX.DatabaseGrid.Groups, FMX.DatabaseGrid.Indicator, FMX.DatabaseGrid.Layout,
  FMX.DatabaseGrid.SelectedRows, FMX.DatabaseGrid.Types, FMX.Graphics, FMX.ImgList, FMX.TextLayout;

type
  TDatabaseGridDrawCellCallback = procedure(const AColumn: TDatabaseGridColumn; const ACanvas: TCanvas; const ARect: TRect;
    const AState: TDatabaseGridDrawCellStates; var AParams: TDatabaseGridDrawCellParams) of object;
  TDatabaseGridDrawGroupRowCallback = procedure(const ANode: TDatabaseGridGroupNode; const ACanvas: TCanvas; const ARect: TRect;
    const AState: TDatabaseGridDrawCellStates; var AParams: TDatabaseGridDrawGroupRowParams) of object;
  TDatabaseGridColumnPredicate = function(const AColumn: TDatabaseGridColumn): Boolean of object;
  TDatabaseGridRowPredicate = function: Boolean of object;

  TDatabaseGridRowPanelPaintState = record
    ControlRect: TRect;
    Height: Integer;
    IsAvailable: TDatabaseGridRowPredicate;
    Sign: TDatabaseGridRowPanelSign;
    SignWidth: Integer;
    SizingBarHeight: Integer;
    SizingBarHot: Boolean;
  end;

  TDatabaseGridPaintState = record
    BackgroundText: string;
    ClientRect: TRect;
    ColumnDropIndex: Integer;
    CurrentColumn: TDatabaseGridColumn;
    DrawColumnCell: TDatabaseGridDrawCellCallback;
    DrawFooterCell: TDatabaseGridDrawCellCallback;
    DrawGroupRow: TDatabaseGridDrawGroupRowCallback;
    DropRow: Integer;
    EditButtonGlyph: TDatabaseGridGlyph;
    EditingColumn: TDatabaseGridColumn;
    Focused: Boolean;
    FooterVerticalLines: Boolean;
    GroupImages: TCustomImageList;
    IsReadOnlyColumn: TDatabaseGridColumnPredicate;
    Options: TDatabaseGridOptions;
    PressedTitleColumn: TDatabaseGridColumn;
    RangeEnd: TBookmark;
    RangeFirstColumn: Integer;
    RangeLastColumn: Integer;
    RangeStart: TBookmark;
    RowPanel: TDatabaseGridRowPanelPaintState;
    SearchPanelHighlighted: Boolean;
    SearchWords: TArray<string>;
    ShowEditButton: Boolean;
    TitleImages: TCustomImageList;
    TitleVerticalLines: Boolean;
    TopRow: Integer;
  end;

  TDatabaseGridPainter = class(TObject)
  strict private type
    TDatabaseGridCutCell = record
      Rect: TRect;
      Text: string;
    end;

    TDatabaseGridPaintCell = record
      Column: TDatabaseGridColumn;
      Indent: Integer;
      Params: TDatabaseGridDrawCellParams;
      Prepared: Boolean;
      Rect: TRect;
      State: TDatabaseGridDrawCellStates;
    end;
  strict private
    FBaseFont: TFont;
    FCanvas: TCanvas;
    FCells: TArray<TDatabaseGridPaintCell>;
    FColors: TDatabaseGridColors;
    FCutCells: TList<TDatabaseGridCutCell>;
    FDataLink: TDatabaseGridDataLink;
    FDeviceScale: Single;
    FGroups: TDatabaseGridGroups;
    FIndicator: TDatabaseGridIndicator;
    FLayout: TDatabaseGridLayout;
    FMatrix: TMatrix;
    FSceneScale: Single;
    FSelectedRows: TDatabaseGridSelectedRows;
    FSortMarkedColumns: TList<TDatabaseGridColumn>;
    FState: TDatabaseGridPaintState;
    FTextLayout: TTextLayout;
    FTextLayoutCanvasClass: TClass;
    FTextLayoutClips: Boolean;
    function CanOverflowInto(const AIndex, ANextIndex: Integer): Boolean;
    function FindSearchMatches(const AText: string; out AMatches: TArray<Boolean>): Boolean;
    function GetCellText(const AColumn: TDatabaseGridColumn): string;
    function GetCellTextRects(const ARect: TRect; const ARightIndent, ALeftIndent: Integer; out AClipRect, ATextRect: TRect): Boolean;
    function GetLineColor(const ALine, ABackground: TAlphaColor): TAlphaColor;
    function GetTextWidth(const AText: string): Integer;
    function IsCheckBoxCell(const AIndex: Integer): Boolean;
    function IsEmptyCell(const AIndex: Integer): Boolean;
    function IsRowInRange: Boolean;
    function PrepareTextLayout(const AText: string): TTextLayout;
    function SnapRect(const ARect: TRect): TRectF;
    function SnapX(const AX: Single): Single;
    function SnapY(const AY: Single): Single;
    procedure CallDrawCell(const ACallback: TDatabaseGridDrawCellCallback; var ACell: TDatabaseGridPaintCell;
      const AState: TDatabaseGridDrawCellStates);
    procedure CallDrawGroupRow(const ANode: TDatabaseGridGroupNode; const ARect: TRect; const AState: TDatabaseGridDrawCellStates;
      var AParams: TDatabaseGridDrawGroupRowParams);
    procedure FillGradient(const ARect: TRect; const ATopColor, ABottomColor: TAlphaColor);
    procedure FillRectangle(const ARect: TRect; const AColor: TAlphaColor);
    procedure FillRows(const ALeft, ARight: Integer; const ATop, ABottom: Single; const AColor: TAlphaColor);
    procedure FrameRectangle(const ARect: TRect; const AColor: TAlphaColor);
    procedure PaintArrow(const ACenter: TPoint; const ADirection: TDatabaseGridArrowDirection; const AColor: TAlphaColor);
    procedure PaintBackgroundText;
    procedure PaintCell(const ARect: TRect; const AText: string; const AAlignment: TAlignment; const ABackground, AForeground,
      AHorizontalLine, AVerticalLine: TAlphaColor; const ARightIndent: Integer = 0; const ALeftIndent: Integer = 0;
      const ALastColumn: Boolean = False);
    procedure PaintCellBackground(const ACell: TDatabaseGridPaintCell; const AHorizontalLine, AVerticalLine: TAlphaColor);
    procedure PaintCellCheckBox(const AIndex: Integer);
    procedure PaintCellImage(const AIndex: Integer);
    procedure PaintCells(const AHorizontalLine, AVerticalLine: TAlphaColor; const ADataRow: Boolean;
      const AHideLastVerticalLine: Boolean = False);
    procedure PaintCellText(const AIndex: Integer; const ADataRow: Boolean);
    procedure PaintCheckBox(const ARect: TRect; const AChecked: Boolean);
    procedure PaintColumnDropLine;
    procedure PaintDropLine;
    procedure PaintEditButton(const AIndex: Integer);
    procedure PaintEmptyCell(const ALeft, ARight, ATop: Integer);
    procedure PaintEmptyRow(const ATop: Integer);
    procedure PaintEmptyRows(const ATop: Integer);
    procedure PaintFooter;
    procedure PaintGroupedRow(const ARow, ATop: Integer; const AActive: Boolean);
    procedure PaintGroupRow(const ANode: TDatabaseGridGroupNode; const ATop: Integer; const AActive, ATopLine: Boolean);
    procedure PaintHighlightedText(const AClipRect: TRect; const ALeft, ATop: Integer; const AText: string; const AMatches: TArray<Boolean>;
      const AForeground: TAlphaColor);
    procedure PaintImage(const AImages: TCustomImageList; const AImageIndex, AX, AY: Integer; const AClipRect: TRect);
    procedure PaintIndicatorBackground(const ARect: TRect; const ABackground, ABottomLine, ARightLine: TAlphaColor);
    procedure PaintIndicatorCell(const ATop, AHeight: Integer; const AActive, ACheckBox, ASelected: Boolean;
      const AExtraHeight: Integer = 0);
    procedure PaintIndicatorTitle;
    procedure PaintLeftLine(const ATop, ABottom: Integer; const ALine, ABackground: TAlphaColor);
    procedure PaintRow(const ARowNumber, ATop: Integer; const AActive: Boolean);
    procedure PaintRowPanel(const ATop: Integer);
    procedure PaintRowPanelSign(const ATop: Integer; const AExpanded: Boolean);
    procedure PaintRows(const AClipRect: TRect);
    procedure PaintSearchPanel;
    procedure PaintText(const AClipRect: TRectF; const ALeft, ATop: Single; const AText: string; const AColor: TAlphaColor);
    procedure PaintTextLine(const AClipRect, ATextRect: TRect; const AText: string; const AAlignment: TAlignment; const ATop: Integer;
      const ABackground, AForeground: TAlphaColor);
    procedure PaintTitle;
    procedure PaintTitleGroups(const AVerticalLine: TAlphaColor);
    procedure PrepareCellPlaces(const ATop, AHeight: Integer);
    procedure PrepareFooterCells;
    procedure PrepareRowCells(const ABackground, AForeground: TAlphaColor; const AState: TDatabaseGridDrawCellStates; const APlainRow,
      AShowCurrentCell, AInRange: Boolean);
    procedure RenderLayout(const ALayout: TTextLayout; const ALeft, ATop: Single; const AColor: TAlphaColor);
    procedure RenderText(const ALeft, ATop: Single; const AText: string; const AColor: TAlphaColor);
  public
    constructor Create(const AColors: TDatabaseGridColors; const ADataLink: TDatabaseGridDataLink; const AGroups: TDatabaseGridGroups;
      const AIndicator: TDatabaseGridIndicator; const ALayout: TDatabaseGridLayout; const ASelectedRows: TDatabaseGridSelectedRows;
      const ASortMarkedColumns: TList<TDatabaseGridColumn>);
    destructor Destroy; override;
    function TryGetCutCellText(const APoint: TPoint; out AText: string; out ARect: TRect): Boolean;
    procedure Paint(const ACanvas: TCanvas; const AState: TDatabaseGridPaintState);
    property SceneScale: Single read FSceneScale write FSceneScale;
  end;

implementation

uses
  System.Generics.Defaults, System.Math, System.SysUtils, {$IFDEF MSWINDOWS}FMX.Canvas.D2D, {$ENDIF}FMX.DatabaseGrid.Consts,
  FMX.DatabaseGrid.Glyphs, FMX.Types;

const
  BACKGROUND_TEXT_ANGLE = 30;
  BACKGROUND_TEXT_FONT_SCALE = 3;
  BACKGROUND_TEXT_OPACITY = 0.12;

constructor TDatabaseGridPainter.Create(const AColors: TDatabaseGridColors; const ADataLink: TDatabaseGridDataLink;
  const AGroups: TDatabaseGridGroups; const AIndicator: TDatabaseGridIndicator; const ALayout: TDatabaseGridLayout;
  const ASelectedRows: TDatabaseGridSelectedRows; const ASortMarkedColumns: TList<TDatabaseGridColumn>);
begin
  inherited Create;

  FColors := AColors;
  FDataLink := ADataLink;
  FGroups := AGroups;
  FIndicator := AIndicator;
  FLayout := ALayout;
  FSelectedRows := ASelectedRows;
  FSortMarkedColumns := ASortMarkedColumns;
  FBaseFont := TFont.Create;
  FCutCells := TList<TDatabaseGridCutCell>.Create;
  FDeviceScale := 1;
  FMatrix := TMatrix.Identity;
end;

destructor TDatabaseGridPainter.Destroy;
begin
  FTextLayout.Free;
  FCutCells.Free;
  FBaseFont.Free;

  inherited Destroy;
end;

function TDatabaseGridPainter.TryGetCutCellText(const APoint: TPoint; out AText: string; out ARect: TRect): Boolean;
begin
  for var LCutCell in FCutCells do
  if LCutCell.Rect.Contains(APoint) then
  begin
    AText := LCutCell.Text;
    ARect := LCutCell.Rect;

    Exit(True);
  end;

  AText := '';
  ARect := TRect.Empty;
  Result := False;
end;

function TDatabaseGridPainter.CanOverflowInto(const AIndex, ANextIndex: Integer): Boolean;
begin
  Result := IsEmptyCell(ANextIndex) and
    ((dcHighlighted in FCells[AIndex].State) = (dcHighlighted in FCells[ANextIndex].State));
end;

function TDatabaseGridPainter.FindSearchMatches(const AText: string; out AMatches: TArray<Boolean>): Boolean;
var
  LPosition: Integer;
  LText: string;
begin
  AMatches := nil;
  Result := False;

  LText := AnsiUpperCase(AText);

  if Length(LText) <> Length(AText) then
    Exit;

  for var LWord in FState.SearchWords do
  begin
    LPosition := Pos(LWord, LText);

    while LPosition > 0 do
    begin
      if not Result then
      begin
        SetLength(AMatches, Length(AText));

        Result := True;
      end;

      for var LIndex := LPosition - 1 to LPosition + Length(LWord) - 2 do
        AMatches[LIndex] := True;

      LPosition := Pos(LWord, LText, LPosition + 1);
    end;
  end;
end;

function TDatabaseGridPainter.GetCellText(const AColumn: TDatabaseGridColumn): string;
var
  LLineBreak: Integer;
begin
  if not Assigned(AColumn.Field) then
    Exit('');

  if not (AColumn.Field.DataType in [ftMemo, ftWideMemo, ftFmtMemo]) or (AColumn.GetEditorKind <> ekMemo) and
    not (dgoShowMemoText in FState.Options) then
    Exit(AColumn.Field.DisplayText);

  Result := AColumn.Field.AsString;
  LLineBreak := Result.IndexOfAny([TControlCharacters.CarriageReturn, TControlCharacters.LineFeed]);

  if LLineBreak >= 0 then
    Result := Result.Substring(0, LLineBreak) + ' '#$2026;
end;

function TDatabaseGridPainter.GetCellTextRects(const ARect: TRect; const ARightIndent, ALeftIndent: Integer;
  out AClipRect, ATextRect: TRect): Boolean;
begin
  ATextRect := Rect(ARect.Left + ALeftIndent, ARect.Top, ARect.Right - ARightIndent - 1, ARect.Bottom - 1);
  AClipRect := Rect(Max(ARect.Left, FLayout.DataLeft), ARect.Top, ATextRect.Right, ARect.Bottom - 1);

  Result := AClipRect.Right > AClipRect.Left;
end;

function TDatabaseGridPainter.GetLineColor(const ALine, ABackground: TAlphaColor): TAlphaColor;
begin
  Result := if ALine = TAlphaColors.Null then ABackground else ALine;
end;

function TDatabaseGridPainter.GetTextWidth(const AText: string): Integer;
begin
  if AText.IsEmpty then
    Exit(0);

  Result := Ceil(PrepareTextLayout(AText).TextWidth);
end;

function TDatabaseGridPainter.IsCheckBoxCell(const AIndex: Integer): Boolean;
begin
  Result := (FCells[AIndex].Column.GetEditorKind = ekCheckBox) and (FCells[AIndex].Column.Field is TBooleanField);
end;

function TDatabaseGridPainter.IsEmptyCell(const AIndex: Integer): Boolean;
begin
  Result := (AIndex >= 0) and (AIndex <= High(FCells)) and FCells[AIndex].Prepared and FCells[AIndex].Params.DefaultDrawing and
    FCells[AIndex].Params.Text.IsEmpty;
end;

function TDatabaseGridPainter.IsRowInRange: Boolean;
var
  LBookmark: TBookmark;
  LDataSet: TDataSet;
begin
  if not Assigned(FState.RangeStart) then
    Exit(False);

  LDataSet := FDataLink.DataSet;
  LBookmark := LDataSet.Bookmark;

  Result := (LDataSet.CompareBookmarks(FState.RangeStart, LBookmark) <= 0) and
    (LDataSet.CompareBookmarks(LBookmark, FState.RangeEnd) <= 0);
end;

function TDatabaseGridPainter.PrepareTextLayout(const AText: string): TTextLayout;
begin
  if not Assigned(FTextLayout) or (FTextLayoutCanvasClass <> FCanvas.ClassType) then
  begin
    FreeAndNil(FTextLayout);

    FTextLayout := TTextLayoutManager.TextLayoutByCanvas(FCanvas.ClassType).Create(FCanvas);
    FTextLayoutCanvasClass := FCanvas.ClassType;
  end;

  FTextLayout.BeginUpdate;
  try
    FTextLayout.Font := FCanvas.Font;
    FTextLayout.HorizontalAlign := TTextAlign.Leading;
    FTextLayout.MaxSize := TTextLayout.MaxLayoutSize;
    FTextLayout.Text := AText;
    FTextLayout.Trimming := TTextTrimming.None;
    FTextLayout.VerticalAlign := TTextAlign.Leading;
    FTextLayout.WordWrap := False;
  finally
    FTextLayout.EndUpdate;
  end;

  Result := FTextLayout;
end;

function TDatabaseGridPainter.SnapRect(const ARect: TRect): TRectF;
begin
  Result := TRectF.Create(SnapX(ARect.Left), SnapY(ARect.Top), SnapX(ARect.Right), SnapY(ARect.Bottom));

  if (Result.Right <= Result.Left) and (ARect.Right > ARect.Left) and (FMatrix.m11 <> 0) then
    Result.Right := Result.Left + 1 / (FDeviceScale * Abs(FMatrix.m11));

  if (Result.Bottom <= Result.Top) and (ARect.Bottom > ARect.Top) and (FMatrix.m22 <> 0) then
    Result.Bottom := Result.Top + 1 / (FDeviceScale * Abs(FMatrix.m22));
end;

function TDatabaseGridPainter.SnapX(const AX: Single): Single;
begin
  if FMatrix.m11 = 0 then
    Exit(AX);

  Result := (Round((AX * FMatrix.m11 + FMatrix.m31) * FDeviceScale) / FDeviceScale - FMatrix.m31) / FMatrix.m11;
end;

function TDatabaseGridPainter.SnapY(const AY: Single): Single;
begin
  if FMatrix.m22 = 0 then
    Exit(AY);

  Result := (Round((AY * FMatrix.m22 + FMatrix.m32) * FDeviceScale) / FDeviceScale - FMatrix.m32) / FMatrix.m22;
end;

procedure TDatabaseGridPainter.CallDrawCell(const ACallback: TDatabaseGridDrawCellCallback; var ACell: TDatabaseGridPaintCell;
  const AState: TDatabaseGridDrawCellStates);
var
  LContentRect, LVisibleRect: TRect;
  LSaveState: TCanvasSaveState;
begin
  LContentRect := Rect(ACell.Rect.Left, ACell.Rect.Top, ACell.Rect.Right - 1, ACell.Rect.Bottom - 1);
  LVisibleRect := Rect(Max(LContentRect.Left, FLayout.DataLeft), LContentRect.Top, Min(LContentRect.Right, FState.ClientRect.Right),
    LContentRect.Bottom);
  LSaveState := FCanvas.SaveState;
  try
    if LVisibleRect <> LContentRect then
      FCanvas.IntersectClipRect(SnapRect(LVisibleRect));

    ACallback(ACell.Column, FCanvas, LContentRect, AState, ACell.Params);
  finally
    FCanvas.RestoreState(LSaveState);
    FCanvas.Font.Assign(FBaseFont);
  end;
end;

procedure TDatabaseGridPainter.CallDrawGroupRow(const ANode: TDatabaseGridGroupNode; const ARect: TRect;
  const AState: TDatabaseGridDrawCellStates; var AParams: TDatabaseGridDrawGroupRowParams);
var
  LSaveState: TCanvasSaveState;
begin
  LSaveState := FCanvas.SaveState;
  try
    FState.DrawGroupRow(ANode, FCanvas, ARect, AState, AParams);
  finally
    FCanvas.RestoreState(LSaveState);
    FCanvas.Font.Assign(FBaseFont);
  end;
end;

procedure TDatabaseGridPainter.FillGradient(const ARect: TRect; const ATopColor, ABottomColor: TAlphaColor);
var
  LBrush: TBrush;
begin
  if (ARect.Right <= ARect.Left) or (ARect.Bottom <= ARect.Top) then
    Exit;

  if (ATopColor = TAlphaColors.Null) and (ABottomColor = TAlphaColors.Null) then
    Exit;

  LBrush := TBrush.Create(TBrushKind.Gradient, TAlphaColors.Null);
  try
    LBrush.Gradient.Style := TGradientStyle.Linear;
    LBrush.Gradient.StartPosition.Point := TPointF.Create(0, 0);
    LBrush.Gradient.StopPosition.Point := TPointF.Create(0, 1);
    LBrush.Gradient.Color := ATopColor;
    LBrush.Gradient.Color1 := ABottomColor;

    FCanvas.FillRect(SnapRect(ARect), 0, 0, [], 1, LBrush);
  finally
    LBrush.Free;
  end;
end;

procedure TDatabaseGridPainter.FillRectangle(const ARect: TRect; const AColor: TAlphaColor);
begin
  if (AColor = TAlphaColors.Null) or (ARect.Right <= ARect.Left) or (ARect.Bottom <= ARect.Top) then
    Exit;

  FCanvas.Fill.Kind := TBrushKind.Solid;
  FCanvas.Fill.Color := AColor;
  FCanvas.FillRect(SnapRect(ARect), 0, 0, [], 1);
end;

procedure TDatabaseGridPainter.FillRows(const ALeft, ARight: Integer; const ATop, ABottom: Single; const AColor: TAlphaColor);
begin
  if (AColor = TAlphaColors.Null) or (ARight <= ALeft) or (ABottom <= ATop) then
    Exit;

  FCanvas.Fill.Kind := TBrushKind.Solid;
  FCanvas.Fill.Color := AColor;
  FCanvas.FillRect(TRectF.Create(SnapX(ALeft), ATop, SnapX(ARight), ABottom), 0, 0, [], 1);
end;

procedure TDatabaseGridPainter.FrameRectangle(const ARect: TRect; const AColor: TAlphaColor);
begin
  if (ARect.Right <= ARect.Left) or (ARect.Bottom <= ARect.Top) then
    Exit;

  FillRectangle(Rect(ARect.Left, ARect.Top, ARect.Right, ARect.Top + 1), AColor);
  FillRectangle(Rect(ARect.Left, ARect.Bottom - 1, ARect.Right, ARect.Bottom), AColor);
  FillRectangle(Rect(ARect.Left, ARect.Top + 1, ARect.Left + 1, ARect.Bottom - 1), AColor);
  FillRectangle(Rect(ARect.Right - 1, ARect.Top + 1, ARect.Right, ARect.Bottom - 1), AColor);
end;

procedure TDatabaseGridPainter.Paint(const ACanvas: TCanvas; const AState: TDatabaseGridPaintState);
var
  LClipRect: TRect;
begin
  FCanvas := ACanvas;
  FState := AState;
  FMatrix := FCanvas.Matrix;
  FTextLayoutClips := {$IFDEF MSWINDOWS}FCanvas is TCustomCanvasD2D{$ELSE}False{$ENDIF};
  FDeviceScale := FSceneScale;

  if FDeviceScale <= 0 then
    FDeviceScale := FCanvas.Scale;

  if FDeviceScale <= 0 then
    FDeviceScale := 1;

  if FLayout.FontSize > 0 then
    FCanvas.Font.Size := FLayout.FontSize;

  FBaseFont.Assign(FCanvas.Font);
  try
    LClipRect := FState.ClientRect;

    FCutCells.Clear;

    if LClipRect.Top < FLayout.DataTop then
    begin
      PaintSearchPanel;

      if FLayout.TitleHeight > 0 then
      begin
        PaintIndicatorTitle;
        PaintTitle;
      end;
    end;

    PaintRows(LClipRect);
    PaintBackgroundText;
    PaintDropLine;
    PaintColumnDropLine;

    if FLayout.FooterVisible and (LClipRect.Bottom > FLayout.FooterTop) then
      PaintFooter;
  finally
    FCanvas.Font.Assign(FBaseFont);
    FCanvas := nil;
  end;
end;

procedure TDatabaseGridPainter.PaintArrow(const ACenter: TPoint; const ADirection: TDatabaseGridArrowDirection; const AColor: TAlphaColor);
var
  LCenterX, LCenterY: Single;
  LHalfSize, LSize: Integer;
  LPolygon: TPolygon;
begin
  if AColor = TAlphaColors.Null then
    Exit;

  LSize := FLayout.ScaleMetric(TDatabaseGridSize.Arrow);
  LHalfSize := LSize div 2;
  LCenterX := ACenter.X;
  LCenterY := ACenter.Y;

  case ADirection of
    adUp:
      LPolygon := [TPointF.Create(LCenterX - LSize, LCenterY + LHalfSize + 1),
        TPointF.Create(LCenterX + LSize + 1, LCenterY + LHalfSize + 1),
        TPointF.Create(LCenterX + 0.5, LCenterY - LHalfSize)];
    adDown:
      LPolygon := [TPointF.Create(LCenterX - LSize, LCenterY - LHalfSize), TPointF.Create(LCenterX + LSize + 1, LCenterY - LHalfSize),
        TPointF.Create(LCenterX + 0.5, LCenterY + LHalfSize + 1)];
    adRight:
      LPolygon := [TPointF.Create(LCenterX - LHalfSize, LCenterY - LSize), TPointF.Create(LCenterX - LHalfSize, LCenterY + LSize + 1),
        TPointF.Create(LCenterX + LHalfSize + 1, LCenterY + 0.5)];
  end;

  FCanvas.Fill.Kind := TBrushKind.Solid;
  FCanvas.Fill.Color := AColor;
  FCanvas.FillPolygon(LPolygon, 1);
end;

procedure TDatabaseGridPainter.PaintBackgroundText;
var
  LLeft, LTop: Single;
  LMatrix, LRotation: TMatrix;
  LRect: TRect;
  LRise, LStepX, LStepY: Single;
  LRow: Integer;
  LSaveState: TCanvasSaveState;
  LSize: TSizeF;
begin
  LRect := FLayout.DataRect;

  if FState.BackgroundText.IsEmpty or LRect.IsEmpty then
    Exit;

  LSaveState := FCanvas.SaveState;
  try
    FCanvas.IntersectClipRect(TRectF.Create(LRect));
    FCanvas.Font.Size := FCanvas.Font.Size * BACKGROUND_TEXT_FONT_SCALE;
    FCanvas.Font.Style := [TFontStyle.fsBold];
    FCanvas.Fill.Kind := TBrushKind.Solid;
    FCanvas.Fill.Color := FColors.DataForeground;

    LSize := TSizeF.Create(FCanvas.TextWidth(FState.BackgroundText), FCanvas.TextHeight(FState.BackgroundText));

    LMatrix := FCanvas.Matrix;
    LRotation := TMatrix.CreateRotation(-DegToRad(BACKGROUND_TEXT_ANGLE));
    LRise := LSize.cx / 2;
    LStepX := LSize.cx + 4 * LSize.cy;
    LStepY := LRise + 2 * LSize.cy;
    LRow := 0;
    LTop := LRect.Top + LRise;

    while LTop - LRise < LRect.Bottom do
    begin
      LLeft := LRect.Left + LSize.cy - (LRow mod 2) * (LStepX / 2);

      while LLeft < LRect.Right do
      begin
        FCanvas.SetMatrix(LRotation * TMatrix.CreateTranslation(LLeft, LTop) * LMatrix);
        FCanvas.FillText(TRectF.Create(0, 0, LSize.cx, LSize.cy), FState.BackgroundText, False, BACKGROUND_TEXT_OPACITY, [],
          TTextAlign.Leading, TTextAlign.Leading);

        LLeft := LLeft + LStepX;
      end;

      Inc(LRow);
      LTop := LTop + LStepY;
    end;
  finally
    FCanvas.RestoreState(LSaveState);
  end;
end;

procedure TDatabaseGridPainter.PaintCell(const ARect: TRect; const AText: string; const AAlignment: TAlignment; const ABackground,
  AForeground, AHorizontalLine, AVerticalLine: TAlphaColor; const ARightIndent: Integer = 0; const ALeftIndent: Integer = 0;
  const ALastColumn: Boolean = False);
var
  LClipRect, LTextRect: TRect;
  LLeft: Integer;
  LVerticalLine: TAlphaColor;
begin
  LLeft := Max(ARect.Left, FLayout.DataLeft);

  if ARect.Right <= LLeft then
    Exit;

  FillRectangle(Rect(LLeft, ARect.Bottom - 1, ARect.Right, ARect.Bottom), GetLineColor(AHorizontalLine, ABackground));

  LVerticalLine := AVerticalLine;

  if ALastColumn and (dgoAutoFitColumns in FState.Options) then
    LVerticalLine := ABackground;

  FillRectangle(Rect(ARect.Right - 1, ARect.Top, ARect.Right, ARect.Bottom - 1), GetLineColor(LVerticalLine, ABackground));

  GetCellTextRects(ARect, ARightIndent, ALeftIndent, LClipRect, LTextRect);

  if ARightIndent > 0 then
    FillRectangle(Rect(Max(LTextRect.Right, LLeft), ARect.Top, ARect.Right - 1, ARect.Bottom - 1), ABackground);

  PaintTextLine(LClipRect, LTextRect, AText, AAlignment, LTextRect.Top + (LTextRect.Height - FLayout.TextHeight) div 2, ABackground,
    AForeground);
end;

procedure TDatabaseGridPainter.PaintCellBackground(const ACell: TDatabaseGridPaintCell; const AHorizontalLine,
  AVerticalLine: TAlphaColor);
var
  LLeft: Integer;
begin
  LLeft := Max(ACell.Rect.Left, FLayout.DataLeft);

  if ACell.Rect.Right <= LLeft then
    Exit;

  FillRectangle(Rect(LLeft, ACell.Rect.Bottom - 1, ACell.Rect.Right, ACell.Rect.Bottom),
    GetLineColor(AHorizontalLine, ACell.Params.Background));
  FillRectangle(Rect(ACell.Rect.Right - 1, ACell.Rect.Top, ACell.Rect.Right, ACell.Rect.Bottom - 1),
    GetLineColor(AVerticalLine, ACell.Params.Background));

  if ACell.Params.DefaultDrawing then
    FillRectangle(Rect(LLeft, ACell.Rect.Top, ACell.Rect.Right - 1, ACell.Rect.Bottom - 1), ACell.Params.Background);
end;

procedure TDatabaseGridPainter.PaintCellCheckBox(const AIndex: Integer);
var
  LCell: TDatabaseGridPaintCell;
  LRect: TRect;
  LSize: Integer;
begin
  LCell := FCells[AIndex];
  LSize := Min(FLayout.ScaleMetric(TDatabaseGridSize.CheckBox), LCell.Rect.Height - 5);
  LRect := Bounds(LCell.Rect.Left + LCell.Indent + (LCell.Rect.Width - LCell.Indent - 1 - LSize) div 2,
    LCell.Rect.Top + (LCell.Rect.Height - 1 - LSize) div 2, LSize, LSize);

  if (LSize > 0) and (LRect.Left >= FLayout.DataLeft) then
    PaintCheckBox(LRect, not LCell.Column.Field.IsNull and LCell.Column.Field.AsBoolean);
end;

procedure TDatabaseGridPainter.PaintCellImage(const AIndex: Integer);
var
  LCell: TDatabaseGridPaintCell;
  LClipRect: TRect;
  LImages: TCustomImageList;
  LImageTop, LImageWidth, LLeft, LPadding: Integer;
begin
  LCell := FCells[AIndex];
  LImages := LCell.Column.Images;
  LImageTop := LCell.Rect.Top + (LCell.Rect.Height - 1 - FLayout.ZoomedImages.GetHeight(LImages)) div 2;
  LImageWidth := FLayout.ZoomedImages.GetWidth(LImages);
  LPadding := FLayout.ScaleMetric(TDatabaseGridSize.CellPadding);
  LClipRect := Rect(Max(LCell.Rect.Left + LCell.Indent, FLayout.DataLeft), LCell.Rect.Top, LCell.Rect.Right - 1, LCell.Rect.Bottom - 1);

  if LClipRect.Right <= LClipRect.Left then
    Exit;

  if not (coShowImageAndText in LCell.Column.Options) then
  begin
    PaintImage(LImages, LCell.Params.ImageIndex, LCell.Rect.Left + LCell.Indent + (LCell.Rect.Width - LCell.Indent - 1 - LImageWidth) div 2,
      LImageTop, LClipRect);

    Exit;
  end;

  LLeft := LCell.Rect.Left + LCell.Indent + LPadding;

  PaintImage(LImages, LCell.Params.ImageIndex, LLeft, LImageTop, LClipRect);

  FCanvas.Font.Style := LCell.Params.FontStyle;

  PaintText(SnapRect(LClipRect), LLeft + LImageWidth + FLayout.ScaleMetric(TDatabaseGridSize.ImageTextSpacing),
    LCell.Rect.Top + (LCell.Rect.Height - 1 - FLayout.TextHeight) div 2, LCell.Params.Text, LCell.Params.FontColor);
end;

procedure TDatabaseGridPainter.PaintCells(const AHorizontalLine, AVerticalLine: TAlphaColor; const ADataRow: Boolean;
  const AHideLastVerticalLine: Boolean = False);
begin
  for var LIndex := 0 to High(FCells) do
  if FCells[LIndex].Prepared then
    PaintCellBackground(FCells[LIndex], AHorizontalLine,
      if AHideLastVerticalLine and (LIndex = High(FCells)) then TAlphaColors.Null else AVerticalLine);

  for var LIndex := 0 to High(FCells) do
  if FCells[LIndex].Prepared and FCells[LIndex].Params.DefaultDrawing then
  begin
    if ADataRow and (FCells[LIndex].Params.ImageIndex >= 0) and Assigned(FCells[LIndex].Column.Images) then
      PaintCellImage(LIndex)
    else
    if ADataRow and IsCheckBoxCell(LIndex) then
      PaintCellCheckBox(LIndex)
    else
    if not FCells[LIndex].Params.Text.IsEmpty then
      PaintCellText(LIndex, ADataRow);
  end;

  FCanvas.Font.Style := FBaseFont.Style;
end;

procedure TDatabaseGridPainter.PaintCellText(const AIndex: Integer; const ADataRow: Boolean);
var
  LCell: TDatabaseGridPaintCell;
  LClipLeft, LClipRight, LLeft, LNext, LPadding, LTextWidth, LTop: Integer;
  LClipRect, LShownRect: TRect;
  LCutCell: TDatabaseGridCutCell;
  LMatches: TArray<Boolean>;

  procedure HideLine(const AX: Integer; const AColor: TAlphaColor);
  begin
    if AX >= FLayout.DataLeft then
      FillRectangle(Rect(AX, LCell.Rect.Top, AX + 1, LCell.Rect.Bottom - 1), AColor);
  end;

begin
  LCell := FCells[AIndex];

  FCanvas.Font.Style := LCell.Params.FontStyle;

  LPadding := FLayout.ScaleMetric(TDatabaseGridSize.CellPadding);
  LTextWidth := GetTextWidth(LCell.Params.Text);
  LClipLeft := LCell.Rect.Left + LCell.Indent;
  LClipRight := LCell.Rect.Right - 1;

  case LCell.Params.Alignment of
    taRightJustify:
      LLeft := LClipRight - LPadding - LTextWidth;
    taCenter:
      LLeft := LClipLeft + (LClipRight - LClipLeft - LTextWidth) div 2;
  else
    LLeft := LClipLeft + LPadding;
  end;

  if dgoTextOverflow in FState.Options then
  begin
    LNext := AIndex + 1;

    while (LLeft + LTextWidth + LPadding > LClipRight) and CanOverflowInto(AIndex, LNext) do
    begin
      HideLine(LClipRight, FCells[LNext].Params.Background);

      LClipRight := FCells[LNext].Rect.Right - 1;
      Inc(LNext);
    end;

    LNext := AIndex - 1;

    while (LLeft - LPadding < LClipLeft) and CanOverflowInto(AIndex, LNext) do
    begin
      HideLine(FCells[LNext].Rect.Right - 1, FCells[LNext].Params.Background);

      LClipLeft := FCells[LNext].Rect.Left + FCells[LNext].Indent;
      Dec(LNext);
    end;
  end;

  LLeft := Max(LLeft, LClipLeft + LPadding);
  LTop := LCell.Rect.Top + (LCell.Rect.Height - 1 - FLayout.TextHeight) div 2;
  LClipRect := Rect(Max(LClipLeft, FLayout.DataLeft), LCell.Rect.Top, LClipRight, LCell.Rect.Bottom - 1);

  if ADataRow and (Length(FState.SearchWords) > 0) and (coSearch in LCell.Column.Options) and
    FindSearchMatches(LCell.Params.Text, LMatches) then
    PaintHighlightedText(LClipRect, LLeft, LTop, LCell.Params.Text, LMatches, LCell.Params.FontColor)
  else
    PaintText(SnapRect(LClipRect), LLeft, LTop, LCell.Params.Text, LCell.Params.FontColor);

  LShownRect := LClipRect;
  LShownRect.Right := Min(LShownRect.Right, FState.ClientRect.Right);

  if ADataRow and not LShownRect.IsEmpty and ((LLeft < LShownRect.Left) or (LLeft + LTextWidth > LShownRect.Right)) then
  begin
    LCutCell.Rect := LShownRect;
    LCutCell.Text := LCell.Params.Text;

    FCutCells.Add(LCutCell);
  end;
end;

procedure TDatabaseGridPainter.PaintCheckBox(const ARect: TRect; const AChecked: Boolean);
var
  LPath: TPathData;
  LSize: Single;
  LThickness: Integer;
begin
  FrameRectangle(ARect, FColors.IndicatorCheckBoxBorder);
  FillRectangle(Rect(ARect.Left + 1, ARect.Top + 1, ARect.Right - 1, ARect.Bottom - 1), FColors.IndicatorCheckBoxBackground);

  if not AChecked or (FColors.IndicatorCheckBoxMark = TAlphaColors.Null) then
    Exit;

  LSize := ARect.Width;
  LThickness := Max(FLayout.ScaleMetric(2), 2);

  LPath := TPathData.Create;
  try
    LPath.MoveTo(TPointF.Create(ARect.Left + LSize * 3 / 13 + 0.5, ARect.Top + LSize * 6 / 13 + LThickness / 2));
    LPath.LineTo(TPointF.Create(ARect.Left + LSize * 5 / 13 + 0.5, ARect.Top + LSize * 8 / 13 + LThickness / 2));
    LPath.LineTo(TPointF.Create(ARect.Left + LSize * 10 / 13 + 0.5, ARect.Top + LSize * 3 / 13 + LThickness / 2));

    FCanvas.Stroke.Kind := TBrushKind.Solid;
    FCanvas.Stroke.Color := FColors.IndicatorCheckBoxMark;
    FCanvas.Stroke.Thickness := LThickness * 0.8;
    FCanvas.Stroke.Cap := TStrokeCap.Flat;
    FCanvas.Stroke.Join := TStrokeJoin.Miter;
    FCanvas.Stroke.Dash := TStrokeDash.Solid;
    FCanvas.DrawPath(LPath, 1);
  finally
    LPath.Free;
  end;
end;

procedure TDatabaseGridPainter.PaintColumnDropLine;
var
  LLeft, LWidth: Integer;
begin
  if (FState.ColumnDropIndex < 0) or (FState.ColumnDropIndex > FLayout.VisibleColumnCount) then
    Exit;

  LWidth := FLayout.ScaleMetric(TDatabaseGridSize.ColumnDropLineWidth);
  LLeft := FLayout.GetColumnDropLeft(FState.ColumnDropIndex) - LWidth div 2;

  if (LLeft + LWidth <= FLayout.DataLeft) or (LLeft > FState.ClientRect.Right) then
    Exit;

  LLeft := Max(Min(LLeft, FState.ClientRect.Right - LWidth), FLayout.DataLeft);

  FillRectangle(Rect(LLeft, FLayout.TitleTop, LLeft + LWidth, FLayout.DataRect.Bottom), FColors.ActiveRowBackground);
end;

procedure TDatabaseGridPainter.PaintDropLine;
var
  LTop: Integer;
begin
  if FState.DropRow < 0 then
    Exit;

  LTop := FLayout.DataTop + (FState.DropRow - FState.TopRow) * FLayout.RowHeight - 1;

  if (FDataLink.ActiveRecord >= FState.TopRow) and (FState.DropRow > FDataLink.ActiveRecord) then
    Inc(LTop, FState.RowPanel.Height);

  if (LTop < FLayout.DataTop - 1) or (LTop > FLayout.DataRect.Bottom) then
    Exit;

  FillRectangle(Rect(0, LTop - 1, Max(FLayout.ColumnsRight, FLayout.DataLeft), LTop + 1), FColors.ActiveRowBackground);
end;

procedure TDatabaseGridPainter.PaintEditButton(const AIndex: Integer);
var
  LGlyphRect, LRect: TRect;
  LPadding: Integer;
begin
  LRect := FCells[AIndex].Rect;
  LRect := Rect(LRect.Right - 1 - FLayout.GetEditButtonWidth, LRect.Top, LRect.Right - 1, LRect.Bottom - 1);

  if LRect.Left < FLayout.DataLeft then
    Exit;

  FillRectangle(LRect, FColors.EditButtonBackground);

  LPadding := FLayout.ScaleMetric(TDatabaseGridSize.FilterButtonPadding) + 1;
  LGlyphRect := LRect;
  LGlyphRect.Inflate(-LPadding, -LPadding);

  PaintDatabaseGridGlyph(FCanvas, TRectF.Create(LGlyphRect), FState.EditButtonGlyph, FColors.EditButtonGlyph);
end;

procedure TDatabaseGridPainter.PaintEmptyCell(const ALeft, ARight, ATop: Integer);
begin
  if (ARight > FLayout.DataLeft) and (ALeft < FState.ClientRect.Right) then
    PaintCell(Rect(ALeft, ATop, ARight, ATop + FLayout.RowHeight), '', taLeftJustify, FColors.DataBackground,
      FColors.DataForeground, FColors.HorizontalLine, FColors.VerticalLine);
end;

procedure TDatabaseGridPainter.PaintEmptyRow(const ATop: Integer);
var
  LRight: Integer;
begin
  for var LIndex := 0 to FLayout.VisibleColumnCount - 1 do
    PaintEmptyCell(FLayout.GetVisibleColumnLeft(LIndex), FLayout.GetVisibleColumnRight(LIndex), ATop);

  LRight := FLayout.ColumnsRight;

  if FLayout.VisibleColumnCount = 0 then
  begin
    PaintEmptyCell(LRight, LRight + FLayout.ScaleMetric(TDatabaseGridDefault.ColumnWidth), ATop);

    Inc(LRight, FLayout.ScaleMetric(TDatabaseGridDefault.ColumnWidth));
  end;

  FillRectangle(Rect(Max(LRight, FLayout.DataLeft), ATop, FState.ClientRect.Right, ATop + FLayout.RowHeight),
    FColors.GridBackground);

  PaintIndicatorBackground(Rect(0, ATop, FLayout.IndicatorWidth, ATop + FLayout.RowHeight), FColors.IndicatorBackground,
    FColors.IndicatorLine, FColors.IndicatorLine);
  PaintLeftLine(ATop, ATop + FLayout.RowHeight, FColors.VerticalLine, FColors.DataBackground);
end;

procedure TDatabaseGridPainter.PaintEmptyRows(const ATop: Integer);
var
  LBottom, LRight, LWidth: Integer;

  procedure PaintLine(const AX: Integer);
  begin
    if dgoFadeExtendedLines in FState.Options then
      FillGradient(Rect(AX, ATop, AX + 1, LBottom), FColors.VerticalLine, FColors.GridBackground)
    else
      FillRectangle(Rect(AX, ATop, AX + 1, LBottom), FColors.VerticalLine);
  end;

begin
  LBottom := if FLayout.FooterVisible then FLayout.FooterTop else FState.ClientRect.Bottom;
  LWidth := FState.ClientRect.Right;

  if ATop >= LBottom then
    Exit;

  if FLayout.IndicatorWidth > 0 then
  begin
    FillRectangle(Rect(0, ATop, FLayout.IndicatorWidth - 1, LBottom), FColors.IndicatorBackground);

    if dgoFadeExtendedLines in FState.Options then
      FillGradient(Rect(FLayout.IndicatorWidth - 1, ATop, FLayout.IndicatorWidth, LBottom), FColors.IndicatorLine,
        FColors.IndicatorBackground)
    else
      FillRectangle(Rect(FLayout.IndicatorWidth - 1, ATop, FLayout.IndicatorWidth, LBottom), FColors.IndicatorLine);
  end;

  FillRectangle(Rect(FLayout.IndicatorWidth, ATop, LWidth, LBottom), FColors.GridBackground);

  if not (dgoExtendVerticalLines in FState.Options) or (FColors.VerticalLine = TAlphaColors.Null) then
    Exit;

  if FLayout.LeftLineWidth > 0 then
    PaintLine(FLayout.IndicatorWidth);

  for var LIndex := 0 to FLayout.VisibleColumnCount - 1 do
  begin
    if (dgoAutoFitColumns in FState.Options) and (LIndex = FLayout.VisibleColumnCount - 1) then
      Break;

    LRight := FLayout.GetVisibleColumnRight(LIndex);

    if (LRight > FLayout.DataLeft) and (LRight <= LWidth) then
      PaintLine(LRight - 1);
  end;

  if FLayout.VisibleColumnCount = 0 then
    PaintLine(FLayout.ColumnsRight + FLayout.ScaleMetric(TDatabaseGridDefault.ColumnWidth) - 1);
end;

procedure TDatabaseGridPainter.PaintFooter;
var
  LBottom, LRight, LTop: Integer;
begin
  LTop := FLayout.FooterTop;
  LBottom := FState.ClientRect.Bottom;
  LRight := Max(FLayout.ColumnsRight, FLayout.DataLeft);

  if FLayout.IndicatorWidth > 0 then
  begin
    FillRectangle(Rect(0, LTop, FLayout.IndicatorWidth, LTop + 1), FColors.FooterLine);

    PaintIndicatorBackground(Rect(0, LTop + 1, FLayout.IndicatorWidth, LBottom + 1), FColors.FooterBackground, FColors.IndicatorLine,
      FColors.IndicatorLine);
  end;

  FillRectangle(Rect(FLayout.IndicatorWidth, LTop, LRight, LTop + 1), FColors.FooterLine);
  FillRectangle(Rect(FLayout.IndicatorWidth, LTop + 1, FLayout.DataLeft, LBottom), FColors.FooterBackground);
  PaintLeftLine(LTop + 1, LBottom, if FState.FooterVerticalLines then FColors.FooterLine else TAlphaColors.Null, FColors.FooterBackground);

  PrepareCellPlaces(LTop + 1, LBottom - LTop);
  PrepareFooterCells;
  PaintCells(FColors.FooterLine, if FState.FooterVerticalLines then FColors.FooterLine else TAlphaColors.Null, False,
    dgoAutoFitColumns in FState.Options);

  FillRectangle(Rect(LRight, LTop, FState.ClientRect.Right, LBottom), FColors.GridBackground);
end;

procedure TDatabaseGridPainter.PaintGroupedRow(const ARow, ATop: Integer; const AActive: Boolean);
var
  LGroupRow: TDatabaseGridGroupRow;
begin
  LGroupRow := FGroups.Rows[ARow];

  if LGroupRow.RecordIndex >= FDataLink.RecordCount then
  begin
    PaintEmptyRow(ATop);

    Exit;
  end;

  FDataLink.ActiveRecord := LGroupRow.RecordIndex;

  if Assigned(LGroupRow.Node) then
    PaintGroupRow(LGroupRow.Node, ATop, AActive, (ARow > 0) and not Assigned(FGroups.Rows[ARow - 1].Node) and
      (FColors.HorizontalLine = TAlphaColors.Null))
  else
    PaintRow(ARow, ATop, AActive);
end;

procedure TDatabaseGridPainter.PaintGroupRow(const ANode: TDatabaseGridGroupNode; const ATop: Integer; const AActive, ATopLine: Boolean);
var
  LBottom, LExpanderLeft, LGlyphTop, LHeight, LLeft: Integer;
  LCellState: TDatabaseGridDrawCellStates;
  LExpanderColor, LLineColor: TAlphaColor;
  LParams: TDatabaseGridDrawGroupRowParams;
  LRect: TRect;
begin
  LHeight := FLayout.GroupRowHeight;
  LBottom := ATop + LHeight - 1;
  LExpanderLeft := FLayout.RowsLeft + ANode.Level * FLayout.GroupLevelWidth;
  LRect := Rect(LExpanderLeft, ATop, FState.ClientRect.Right, LBottom);

  if ATopLine then
    LRect.Top := ATop + 1;

  LParams.Background := FColors.GroupRowBackground;
  LParams.DefaultDrawing := True;
  LParams.FontColor := FColors.GroupRowForeground;
  LParams.FontStyle := FBaseFont.Style + [TFontStyle.fsBold];
  LParams.ImageIndex := -1;
  LParams.Text := Format('%s (%d)', [ANode.Text, ANode.RecordCount]);
  LExpanderColor := FColors.GroupRowExpander;

  if AActive and (FState.Focused or (dgoAlwaysShowSelection in FState.Options)) then
  begin
    LParams.Background := if FState.Focused then FColors.ActiveRowBackground else FColors.ActiveRowBackgroundUnfocused;
    LParams.FontColor := if FState.Focused then FColors.ActiveRowForeground else FColors.ActiveRowForegroundUnfocused;
    LExpanderColor := LParams.FontColor;
  end;

  LCellState := [];

  if AActive then
    Include(LCellState, dcActiveRow);

  if FState.Focused then
    Include(LCellState, dcFocused);

  if Assigned(FState.DrawGroupRow) then
    CallDrawGroupRow(ANode, LRect, LCellState, LParams);

  LLineColor := GetLineColor(FColors.GroupRowLine, FColors.GroupRowBackground);

  FillRectangle(Rect(FLayout.IndicatorWidth, ATop, LExpanderLeft, ATop + LHeight), FColors.GroupRowBackground);
  PaintLeftLine(ATop, ATop + LHeight, FColors.VerticalLine, FColors.GroupRowBackground);
  FillRectangle(Rect(LExpanderLeft, LBottom, FState.ClientRect.Right, LBottom + 1), LLineColor);

  if ATopLine then
    FillRectangle(Rect(LExpanderLeft, ATop, FState.ClientRect.Right, ATop + 1), LLineColor);

  if LParams.DefaultDrawing then
  begin
    FillRectangle(LRect, LParams.Background);

    LGlyphTop := LRect.Top + (LRect.Height - FLayout.GroupLevelWidth) div 2;

    PaintDatabaseGridGlyph(FCanvas, TRectF.Create(LExpanderLeft, LGlyphTop, LExpanderLeft + FLayout.GroupLevelWidth,
      LGlyphTop + FLayout.GroupLevelWidth), if ANode.Expanded then glGroupExpanded else glGroupCollapsed, LExpanderColor);

    LLeft := LExpanderLeft + FLayout.GroupLevelWidth + FLayout.ScaleMetric(TDatabaseGridSize.CellPadding);

    if Assigned(FState.GroupImages) and (LParams.ImageIndex >= 0) then
    begin
      FLayout.ZoomedImages.Draw(FCanvas, FState.GroupImages, LParams.ImageIndex, LLeft,
        LRect.Top + (LRect.Height - FLayout.ZoomedImages.GetHeight(FState.GroupImages)) div 2);

      Inc(LLeft, FLayout.ZoomedImages.GetWidth(FState.GroupImages) + FLayout.ScaleMetric(TDatabaseGridSize.ImageTextSpacing));
    end;

    FCanvas.Font.Style := LParams.FontStyle;

    if LRect.Right > LLeft then
      PaintText(SnapRect(Rect(LLeft, LRect.Top, LRect.Right, LBottom)), LLeft, LRect.Top + (LRect.Height - FLayout.TextHeight) div 2,
        LParams.Text, LParams.FontColor);

    FCanvas.Font.Style := FBaseFont.Style;
  end;

  PaintIndicatorCell(ATop, LHeight, AActive, False, False);
end;

procedure TDatabaseGridPainter.PaintHighlightedText(const AClipRect: TRect; const ALeft, ATop: Integer; const AText: string;
  const AMatches: TArray<Boolean>; const AForeground: TAlphaColor);
var
  LClipRect: TRectF;
  LCount, LIndex, LRangeStart: Integer;
  LLayout: TTextLayout;
  LMatchRects: TArray<TRectF>;
  LRunLeft: Single;
  LSingleColor: Boolean;

  procedure PaintRun(const ARunLeft, ARunRight: Single; const AColor: TAlphaColor);
  begin
    if Min(ARunRight, LClipRect.Right) <= Max(ARunLeft, LClipRect.Left) then
      Exit;

    PaintText(TRectF.Create(Max(ARunLeft, LClipRect.Left), LClipRect.Top, Min(ARunRight, LClipRect.Right), LClipRect.Bottom), ALeft,
      ATop, AText, AColor);
  end;

begin
  LClipRect := SnapRect(AClipRect);
  LLayout := PrepareTextLayout(AText);
  LLayout.TopLeft := TPointF.Create(ALeft, ATop);
  LMatchRects := nil;
  LIndex := 0;

  while LIndex <= High(AMatches) do
  begin
    if not AMatches[LIndex] then
    begin
      Inc(LIndex);

      Continue;
    end;

    LRangeStart := LIndex;

    while (LIndex <= High(AMatches)) and AMatches[LIndex] do
      Inc(LIndex);

    for var LRegionRect in LLayout.RegionForRange(TTextRange.Create(LRangeStart, LIndex - LRangeStart)) do
    if LRegionRect.Right > LRegionRect.Left then
      LMatchRects := LMatchRects + [TRectF.Create(SnapX(LRegionRect.Left), ATop, SnapX(LRegionRect.Right), ATop + FLayout.TextHeight)];
  end;

  TArray.Sort<TRectF>(LMatchRects, TComparer<TRectF>.Construct(
    function(const ALeftRect, ARightRect: TRectF): Integer
    begin
      Result := CompareValue(ALeftRect.Left, ARightRect.Left);
    end));

  LCount := 0;

  for LIndex := 0 to High(LMatchRects) do
  if (LCount > 0) and (LMatchRects[LIndex].Left <= LMatchRects[LCount - 1].Right) then
    LMatchRects[LCount - 1].Right := Max(LMatchRects[LCount - 1].Right, LMatchRects[LIndex].Right)
  else
  begin
    LMatchRects[LCount] := LMatchRects[LIndex];
    Inc(LCount);
  end;

  LSingleColor := FColors.SearchMatchForeground = AForeground;
  LRunLeft := LClipRect.Left;

  for LIndex := 0 to LCount - 1 do
  begin
    if not LSingleColor then
      PaintRun(LRunLeft, LMatchRects[LIndex].Left, AForeground);

    if FColors.SearchMatchBackground <> TAlphaColors.Null then
    begin
      FCanvas.Fill.Kind := TBrushKind.Solid;
      FCanvas.Fill.Color := FColors.SearchMatchBackground;
      FCanvas.FillRect(TRectF.Create(Max(LMatchRects[LIndex].Left, LClipRect.Left), Max(SnapY(ATop), LClipRect.Top),
        Min(LMatchRects[LIndex].Right, LClipRect.Right), Min(SnapY(LMatchRects[LIndex].Bottom), LClipRect.Bottom)), 0, 0, [], 1);
    end;

    if not LSingleColor then
      PaintRun(LMatchRects[LIndex].Left, LMatchRects[LIndex].Right, FColors.SearchMatchForeground);

    LRunLeft := LMatchRects[LIndex].Right;
  end;

  if LSingleColor then
    PaintText(LClipRect, ALeft, ATop, AText, AForeground)
  else
    PaintRun(LRunLeft, LClipRect.Right, AForeground);
end;

procedure TDatabaseGridPainter.PaintImage(const AImages: TCustomImageList; const AImageIndex, AX, AY: Integer; const AClipRect: TRect);
var
  LImageRect: TRect;
  LSaveState: TCanvasSaveState;
begin
  if (AImageIndex < 0) or (AImageIndex >= AImages.Count) then
    Exit;

  LImageRect := Bounds(AX, AY, FLayout.ZoomedImages.GetWidth(AImages), FLayout.ZoomedImages.GetHeight(AImages));

  if AClipRect.Contains(LImageRect) then
  begin
    FLayout.ZoomedImages.Draw(FCanvas, AImages, AImageIndex, AX, AY);

    Exit;
  end;

  LSaveState := FCanvas.SaveState;
  try
    FCanvas.IntersectClipRect(SnapRect(AClipRect));

    FLayout.ZoomedImages.Draw(FCanvas, AImages, AImageIndex, AX, AY);
  finally
    FCanvas.RestoreState(LSaveState);
  end;
end;

procedure TDatabaseGridPainter.PaintIndicatorBackground(const ARect: TRect; const ABackground, ABottomLine, ARightLine: TAlphaColor);
begin
  if ARect.IsEmpty then
    Exit;

  FillRectangle(Rect(ARect.Left, ARect.Top, ARect.Right, ARect.Bottom - 1), ABackground);
  FillRectangle(Rect(ARect.Left, ARect.Bottom - 1, ARect.Right, ARect.Bottom), GetLineColor(ABottomLine, ABackground));

  if ARightLine <> TAlphaColors.Null then
    FillRectangle(Rect(ARect.Right - 1, ARect.Top, ARect.Right, ARect.Bottom - 1), ARightLine);
end;

procedure TDatabaseGridPainter.PaintIndicatorCell(const ATop, AHeight: Integer; const AActive, ACheckBox, ASelected: Boolean;
  const AExtraHeight: Integer = 0);
var
  LGlyphRect: TRect;
  LRowIndicatorLeft, LRowIndicatorWidth: Integer;
begin
  if FLayout.IndicatorWidth = 0 then
    Exit;

  PaintIndicatorBackground(Rect(0, ATop, FLayout.IndicatorWidth, ATop + AHeight + AExtraHeight), FColors.IndicatorBackground,
    FColors.IndicatorLine, FColors.IndicatorLine);

  if AActive and (ioShowRowIndicator in FIndicator.Options) then
  begin
    LRowIndicatorWidth := FLayout.ScaleMetric(TDatabaseGridSize.RowIndicatorWidth);
    LRowIndicatorLeft := 0;

    if ioShowCheckBox in FIndicator.Options then
      LRowIndicatorLeft := FLayout.RowHeight;

    LGlyphRect := Bounds(LRowIndicatorLeft, ATop + (AHeight - LRowIndicatorWidth) div 2, LRowIndicatorWidth - 1,
      LRowIndicatorWidth - 1);

    case FDataLink.DataSet.State of
      dsEdit:
        PaintDatabaseGridGlyph(FCanvas, TRectF.Create(LGlyphRect), glEditRow, FColors.IndicatorArrow);
      dsInsert:
        PaintDatabaseGridGlyph(FCanvas, TRectF.Create(LGlyphRect), glInsertRow, FColors.IndicatorArrow);
    else
      PaintArrow(Point(LRowIndicatorLeft + LRowIndicatorWidth div 2, ATop + (AHeight - 1) div 2), adRight,
        FColors.IndicatorArrow);
    end;
  end;

  if ACheckBox and (ioShowCheckBox in FIndicator.Options) then
    PaintCheckBox(FLayout.GetCheckBoxRect(ATop), ASelected);
end;

procedure TDatabaseGridPainter.PaintIndicatorTitle;
var
  LRect: TRect;
begin
  if FLayout.IndicatorWidth = 0 then
    Exit;

  LRect := Rect(0, FLayout.TitleTop, FLayout.IndicatorWidth, FLayout.DataTop);

  PaintIndicatorBackground(LRect, FColors.TitleBackground, FColors.TitleBottomLine,
    if FState.TitleVerticalLines then FColors.TitleVerticalLine else TAlphaColors.Null);

  if tmoShowDropDownSign in FIndicator.TitleMenu.Options then
    PaintArrow(Point((LRect.Right - 1) div 2, (LRect.Top + LRect.Bottom - 1) div 2), adDown, FColors.IndicatorDropDownSign);
end;

procedure TDatabaseGridPainter.PaintLeftLine(const ATop, ABottom: Integer; const ALine, ABackground: TAlphaColor);
begin
  if FLayout.LeftLineWidth > 0 then
    FillRectangle(Rect(FLayout.IndicatorWidth, ATop, FLayout.RowsLeft, ABottom), GetLineColor(ALine, ABackground));
end;

procedure TDatabaseGridPainter.PaintRow(const ARowNumber, ATop: Integer; const AActive: Boolean);
var
  LBackground, LForeground, LPlainBackground: TAlphaColor;
  LCellMode, LPlainRow, LSelected, LShowSelection: Boolean;
  LCellState: TDatabaseGridDrawCellStates;
  LPanelHeight: Integer;
begin
  LCellMode := dgoEditing in FState.Options;
  LPanelHeight := if AActive then FState.RowPanel.Height else 0;
  LShowSelection := FState.Focused or (dgoAlwaysShowSelection in FState.Options);
  LSelected := (FSelectedRows.Count > 0) and FSelectedRows.IsSelected(FDataLink.DataSet.Bookmark);
  LPlainRow := False;
  LPlainBackground := if (FColors.DataBackgroundAlternate <> TAlphaColors.Null) and Odd(ARowNumber) then FColors.DataBackgroundAlternate
    else FColors.DataBackground;

  if AActive and LShowSelection and LCellMode then
  begin
    LBackground := FColors.CurrentRowBackground;
    LForeground := FColors.DataForeground;
  end
  else
  if AActive and LShowSelection then
  begin
    LBackground := if FState.Focused then FColors.ActiveRowBackground else FColors.ActiveRowBackgroundUnfocused;
    LForeground := if FState.Focused then FColors.ActiveRowForeground else FColors.ActiveRowForegroundUnfocused;
  end
  else
  if LSelected and LShowSelection then
  begin
    LBackground := if FState.Focused then FColors.SelectionBackground else FColors.SelectionBackgroundUnfocused;
    LForeground := if FState.Focused then FColors.SelectionForeground else FColors.SelectionForegroundUnfocused;
  end
  else
  begin
    LBackground := LPlainBackground;
    LForeground := FColors.DataForeground;
    LPlainRow := True;
  end;

  LCellState := [];

  if AActive then
    Include(LCellState, dcActiveRow);

  if FState.Focused then
    Include(LCellState, dcFocused);

  if LSelected then
    Include(LCellState, dcSelected);

  if not LPlainRow and not (AActive and LCellMode) then
    Include(LCellState, dcHighlighted);

  PrepareCellPlaces(ATop, FLayout.RowHeight);

  if (FState.RowPanel.SignWidth > 0) and (Length(FCells) > 0) then
    FCells[0].Indent := FState.RowPanel.SignWidth;

  PrepareRowCells(LBackground, LForeground, LCellState, LPlainRow, LCellMode and AActive and LShowSelection,
    LCellMode and LShowSelection and IsRowInRange);
  PaintCells(FColors.HorizontalLine, FColors.VerticalLine, True);
  PaintRowPanelSign(ATop, LPanelHeight > 0);

  if AActive and FState.Focused and (dgoEditing in FState.Options) and (FColors.CurrentCellBorder <> TAlphaColors.Null) then
    for var LIndex := 0 to High(FCells) do
    if FCells[LIndex].Prepared and (FCells[LIndex].Column = FState.CurrentColumn) and
      (FCells[LIndex].Rect.Left >= FLayout.DataLeft) then
      FrameRectangle(Rect(FCells[LIndex].Rect.Left, ATop, FCells[LIndex].Rect.Right - 1, ATop + FLayout.RowHeight - 1),
        FColors.CurrentCellBorder);

  if AActive and FState.ShowEditButton then
    for var LIndex := 0 to High(FCells) do
    if FCells[LIndex].Prepared and (FCells[LIndex].Column = FState.CurrentColumn) then
      PaintEditButton(LIndex);

  FillRectangle(Rect(Max(FLayout.ColumnsRight, FLayout.DataLeft), ATop, FState.ClientRect.Right, ATop + FLayout.RowHeight),
    FColors.GridBackground);

  if LPanelHeight > 0 then
    PaintRowPanel(ATop + FLayout.RowHeight);

  FillRectangle(Rect(FLayout.IndicatorWidth, ATop, FLayout.DataLeft, ATop + FLayout.RowHeight + LPanelHeight), LPlainBackground);
  PaintLeftLine(ATop, ATop + FLayout.RowHeight + LPanelHeight, FColors.VerticalLine, LPlainBackground);

  PaintIndicatorCell(ATop, FLayout.RowHeight, AActive, True, LSelected, LPanelHeight);
end;

procedure TDatabaseGridPainter.PaintRowPanel(const ATop: Integer);
var
  LBarPixels, LBottom, LColumnsRight, LGripLeft, LGripPixels, LGripWidth, LLinePixels: Integer;
  LLine: TAlphaColor;
  LBarBottom, LBarTop, LGripTop, LPixel, LScale: Single;
  LBarRect, LControlRect: TRect;
begin
  LBottom := ATop + FState.RowPanel.Height;
  LColumnsRight := Max(FLayout.ColumnsRight, FLayout.DataLeft);
  LControlRect := FState.RowPanel.ControlRect;

  FillRectangle(Rect(FLayout.DataLeft, ATop, LColumnsRight, LBottom - 1), FColors.DataBackground);
  FillRectangle(Rect(FLayout.DataLeft, LBottom - 1, LColumnsRight, LBottom),
    GetLineColor(FColors.HorizontalLine, FColors.DataBackground));
  FillRectangle(Rect(LColumnsRight, ATop, FState.ClientRect.Right, LBottom), FColors.GridBackground);

  if LControlRect.IsEmpty then
    Exit;

  LLine := GetLineColor(FColors.VerticalLine, FColors.DataBackground);

  FillRectangle(Rect(LControlRect.Left - 1, ATop, LControlRect.Left, LControlRect.Bottom), LLine);
  FillRectangle(Rect(LControlRect.Right, ATop, LControlRect.Right + 1, LControlRect.Bottom), LLine);
  FillRectangle(Rect(LControlRect.Left - 1, LBottom - 1, LControlRect.Right + 1, LBottom),
    GetLineColor(FColors.HorizontalLine, FColors.DataBackground));
  FillRectangle(LControlRect, FColors.RowPanelBackground);

  if FState.RowPanel.SizingBarHeight = 0 then
    Exit;

  LBarRect := Rect(LControlRect.Left - 1, LControlRect.Bottom + 1, LControlRect.Right + 1, LBottom - 1);
  LGripWidth := Min(FLayout.ScaleMetric(TDatabaseGridSize.RowPanelGripWidth), LBarRect.Width);
  LGripLeft := LBarRect.Left + (LBarRect.Width - LGripWidth) div 2;

  LScale := FDeviceScale * Abs(FMatrix.m22);

  if LScale <= 0 then
    LScale := 1;

  LPixel := 1 / LScale;
  LLinePixels := Max(Trunc(LScale + 0.001), 1);
  LBarPixels := Max(Trunc((LBottom - LControlRect.Bottom) * LScale + 0.001) - 2 * LLinePixels, 1);
  LBarBottom := SnapY(LBottom) - LLinePixels * LPixel;
  LBarTop := LBarBottom - LBarPixels * LPixel;
  LGripPixels := Min(Max(Round(FLayout.ScaleMetric(2) * LScale), 2), LBarPixels);
  LGripTop := LBarTop + (LBarPixels - LGripPixels) div 2 * LPixel;

  FillRows(LBarRect.Left, LBarRect.Right, SnapY(LControlRect.Bottom), LBarTop, LLine);
  FillRows(LBarRect.Left, LBarRect.Right, LBarTop, LBarBottom,
    if FState.RowPanel.SizingBarHot then FColors.SelectionBackground else FColors.DataBackground);
  FillRows(LGripLeft, LGripLeft + LGripWidth, LGripTop, LGripTop + LGripPixels * LPixel,
    if FState.RowPanel.SizingBarHot then FColors.SelectionForeground else FColors.GroupRowExpander);
end;

procedure TDatabaseGridPainter.PaintRowPanelSign(const ATop: Integer; const AExpanded: Boolean);
var
  LGlyph: TDatabaseGridGlyph;
  LRect: TRect;
  LSize: Integer;
begin
  if (FState.RowPanel.SignWidth = 0) or (Length(FCells) = 0) or not FCells[0].Prepared then
    Exit;

  LSize := FLayout.GroupLevelWidth;

  LRect := Bounds(FCells[0].Rect.Left + (FState.RowPanel.SignWidth - LSize) div 2,
    ATop + (FLayout.RowHeight - 1) div 2 - LSize div 2 + 1, LSize, LSize);

  if (LRect.Left < FLayout.DataLeft) or (LRect.Right > FCells[0].Rect.Right - 1) then
    Exit;

  if Assigned(FState.RowPanel.IsAvailable) and not FState.RowPanel.IsAvailable() then
    Exit;

  if FState.RowPanel.Sign = rpsChevron then
    LGlyph := if AExpanded then glRowPanelChevronExpanded else glRowPanelChevronCollapsed
  else
    LGlyph := if AExpanded then glRowPanelBoxExpanded else glRowPanelBoxCollapsed;

  PaintDatabaseGridGlyph(FCanvas, TRectF.Create(LRect), LGlyph, FCells[0].Params.FontColor);
end;

procedure TDatabaseGridPainter.PaintRows(const AClipRect: TRect);
var
  LActiveRecord, LActiveRow, LBottom, LHeight, LRow, LRowCount, LTop: Integer;
begin
  LBottom := if FLayout.FooterVisible then FLayout.FooterTop else FState.ClientRect.Bottom;
  LTop := FLayout.DataTop;

  if not FDataLink.Active then
  begin
    PaintEmptyRow(LTop);

    Inc(LTop, FLayout.RowHeight);
  end
  else
  begin
    LActiveRecord := FDataLink.ActiveRecord;
    try
      if FGroups.Active then
      begin
        LActiveRow := FGroups.FocusedRow;
        LRowCount := FGroups.RowCount;
      end
      else
      begin
        LActiveRow := LActiveRecord;
        LRowCount := FDataLink.RecordCount;
      end;

      LRow := FState.TopRow;

      while (LRow < LRowCount) and (LTop < LBottom) do
      begin
        LHeight := if FGroups.Active and Assigned(FGroups.Rows[LRow].Node) then FLayout.GroupRowHeight else FLayout.RowHeight;

        if LRow = LActiveRow then
          Inc(LHeight, FState.RowPanel.Height);

        if (LTop < AClipRect.Bottom) and (LTop + LHeight > AClipRect.Top) then
        begin
          if FGroups.Active then
            PaintGroupedRow(LRow, LTop, LRow = LActiveRow)
          else
          begin
            FDataLink.ActiveRecord := LRow;

            PaintRow(FDataLink.FirstBufferedRow + LRow, LTop, LRow = LActiveRow);
          end;
        end;

        Inc(LRow);
        Inc(LTop, LHeight);
      end;
    finally
      FDataLink.ActiveRecord := LActiveRecord;
    end;
  end;

  PaintEmptyRows(LTop);
end;

procedure TDatabaseGridPainter.PaintSearchPanel;
var
  LRight: Integer;
begin
  if FLayout.TitleTop = 0 then
    Exit;

  FillRectangle(Rect(0, 0, FState.ClientRect.Right, FLayout.TitleTop - 1),
    if FState.SearchPanelHighlighted then FColors.SearchPanelBackgroundFocused else FColors.SearchPanelBackground);

  if FLayout.TitleHeight = 0 then
    FillRectangle(Rect(0, FLayout.TitleTop - 1, FState.ClientRect.Right, FLayout.TitleTop), FColors.TitleTopLine)
  else
  begin
    LRight := Max(FLayout.ColumnsRight, FLayout.DataLeft);

    FillRectangle(Rect(0, FLayout.TitleTop - 1, LRight, FLayout.TitleTop), FColors.TitleTopLine);
    FillRectangle(Rect(LRight, FLayout.TitleTop - 1, FState.ClientRect.Right, FLayout.TitleTop), FColors.GridBackground);
  end;
end;

procedure TDatabaseGridPainter.PaintText(const AClipRect: TRectF; const ALeft, ATop: Single; const AText: string;
  const AColor: TAlphaColor);
var
  LLayout: TTextLayout;
  LSaveState: TCanvasSaveState;
  LStartsInside: Boolean;
begin
  if AText.IsEmpty or (AColor = TAlphaColors.Null) or (AClipRect.Right <= AClipRect.Left) or (AClipRect.Bottom <= AClipRect.Top) then
    Exit;

  LLayout := PrepareTextLayout(AText);
  LStartsInside := (ALeft >= AClipRect.Left) and (ATop >= AClipRect.Top);

  if LStartsInside and (ALeft + LLayout.TextWidth <= AClipRect.Right) and (ATop + LLayout.TextHeight <= AClipRect.Bottom) then
  begin
    RenderLayout(LLayout, ALeft, ATop, AColor);

    Exit;
  end;

  if LStartsInside and FTextLayoutClips then
  begin
    LLayout.MaxSize := TPointF.Create(AClipRect.Right - ALeft, AClipRect.Bottom - ATop);

    RenderLayout(LLayout, ALeft, ATop, AColor);

    Exit;
  end;

  LSaveState := FCanvas.SaveState;
  try
    FCanvas.IntersectClipRect(AClipRect);

    RenderText(ALeft, ATop, AText, AColor);
  finally
    FCanvas.RestoreState(LSaveState);
  end;
end;

procedure TDatabaseGridPainter.PaintTextLine(const AClipRect, ATextRect: TRect; const AText: string; const AAlignment: TAlignment;
  const ATop: Integer; const ABackground, AForeground: TAlphaColor);
var
  LLeft, LPadding: Integer;
begin
  if (AClipRect.Right <= AClipRect.Left) or (AClipRect.Bottom <= AClipRect.Top) then
    Exit;

  LPadding := FLayout.ScaleMetric(TDatabaseGridSize.CellPadding);
  LLeft := ATextRect.Left + LPadding;

  case AAlignment of
    taRightJustify:
      LLeft := Max(ATextRect.Right - LPadding - GetTextWidth(AText), LLeft);
    taCenter:
      LLeft := Max(ATextRect.Left + (ATextRect.Width - GetTextWidth(AText)) div 2, LLeft);
  end;

  FillRectangle(AClipRect, ABackground);
  PaintText(SnapRect(AClipRect), LLeft, ATop, AText, AForeground);
end;

procedure TDatabaseGridPainter.PaintTitle;
var
  LBackground, LVerticalLine: TAlphaColor;
  LRightIndent: Integer;
  LColumn: TDatabaseGridColumn;
  LRect: TRect;
  LLines: TArray<string>;

  procedure PaintTitleCell(const ALeftIndent: Integer; const ALastColumn: Boolean);
  var
    LLineClipRect, LTextClipRect, LTextRect: TRect;
    LSubCaptionLine: Boolean;
    LTop: Integer;
  begin
    if FLayout.TitleLineCount = 1 then
    begin
      FCanvas.Font.Style := FBaseFont.Style + LColumn.Title.FontStyle;

      PaintCell(LRect, LLines[0], LColumn.Title.Alignment, LBackground, FColors.TitleForeground, FColors.TitleBottomLine, LVerticalLine,
        LRightIndent, ALeftIndent, ALastColumn);

      FCanvas.Font.Style := FBaseFont.Style;

      Exit;
    end;

    PaintCell(LRect, '', LColumn.Title.Alignment, LBackground, FColors.TitleForeground, FColors.TitleBottomLine, LVerticalLine,
      LRightIndent, ALeftIndent, ALastColumn);

    if not GetCellTextRects(LRect, LRightIndent, ALeftIndent, LTextClipRect, LTextRect) then
      Exit;

    if not LColumn.Title.SubCaption.IsEmpty then
      LLines := LLines + [LColumn.Title.SubCaption];

    LTop := LTextRect.Top + (LTextRect.Height - FLayout.TitleLineCount * FLayout.TextHeight) div 2;
    LLineClipRect := LTextClipRect;

    for var LLine := 0 to High(LLines) do
    begin
      if LLine > 0 then
        LLineClipRect.Top := LLineClipRect.Bottom;

      LLineClipRect.Bottom := if LLine = High(LLines) then LTextClipRect.Bottom else LTop + (LLine + 1) * FLayout.TextHeight;
      LSubCaptionLine := not LColumn.Title.SubCaption.IsEmpty and (LLine = High(LLines));

      FCanvas.Font.Style := if LSubCaptionLine then FBaseFont.Style else FBaseFont.Style + LColumn.Title.FontStyle;

      PaintTextLine(LLineClipRect, LTextRect, LLines[LLine], LColumn.Title.Alignment, LTop + LLine * FLayout.TextHeight, LBackground,
        if LSubCaptionLine then FColors.TitleSubCaptionForeground else FColors.TitleForeground);
    end;

    FCanvas.Font.Style := FBaseFont.Style;
  end;

var
  LLastColumn: Boolean;
  LButtonPadding, LButtonWidth, LIconPadding, LImageIndex, LImageTop, LImageWidth, LRight, LSortMarkerWidth, LSortNumberWidth: Integer;
  LClipRect, LGlyphRect: TRect;
  LFontSize: Single;
  LSortNumber: string;
  LSortNumberLayout: TTextLayout;
begin
  LVerticalLine := if FState.TitleVerticalLines then FColors.TitleVerticalLine else TAlphaColors.Null;
  LFontSize := FCanvas.Font.Size;
  LButtonPadding := FLayout.ScaleMetric(TDatabaseGridSize.FilterButtonPadding);
  LIconPadding := FLayout.ScaleMetric(TDatabaseGridSize.FilterIconPadding);

  PaintTitleGroups(LVerticalLine);

  for var LIndex := 0 to FLayout.VisibleColumnCount - 1 do
  begin
    LRect := Rect(FLayout.GetVisibleColumnLeft(LIndex), FLayout.GetTitleTop(LIndex), FLayout.GetVisibleColumnRight(LIndex),
      FLayout.DataTop);
    LLines := FLayout.GetTitleLines(LIndex);

    if (LRect.Right <= FLayout.DataLeft) or (LRect.Left >= FState.ClientRect.Right) then
      Continue;

    LColumn := FLayout.VisibleColumns[LIndex];
    LButtonWidth := FLayout.GetTitleButtonsWidth(LColumn);
    LSortMarkerWidth := if LColumn.Title.SortMarker = smNone then 0 else FLayout.ScaleMetric(TDatabaseGridSize.SortMarkerWidth);

    LSortNumber := '';
    LSortNumberWidth := 0;

    if (LSortMarkerWidth > 0) and (FSortMarkedColumns.Count > 1) then
    begin
      LSortNumber := IntToStr(FSortMarkedColumns.IndexOf(LColumn) + 1);

      FCanvas.Font.Size := FLayout.SortNumberFontSize;
      LSortNumberWidth := GetTextWidth(LSortNumber) + FLayout.ScaleMetric(TDatabaseGridSize.CellPadding);
      FCanvas.Font.Size := LFontSize;
    end;

    LRightIndent := LButtonWidth + LSortNumberWidth + LSortMarkerWidth;

    if LColumn = FState.PressedTitleColumn then
      LBackground := FColors.TitleBackgroundPressed
    else
    if LSortMarkerWidth > 0 then
      LBackground := FColors.TitleBackgroundSorted
    else
      LBackground := FColors.TitleBackground;

    LImageIndex := LColumn.Title.ImageIndex;
    LLastColumn := LIndex = FLayout.VisibleColumnCount - 1;

    if not Assigned(FState.TitleImages) or (LImageIndex < 0) or (LImageIndex >= FState.TitleImages.Count) then
      PaintTitleCell(0, LLastColumn)
    else
    begin
      LImageTop := LRect.Top + (LRect.Height - 1 - FLayout.ZoomedImages.GetHeight(FState.TitleImages)) div 2;
      LImageWidth := FLayout.ZoomedImages.GetWidth(FState.TitleImages);
      LClipRect := Rect(Max(LRect.Left, FLayout.DataLeft), LRect.Top, LRect.Right - 1 - LRightIndent, LRect.Bottom - 1);

      if toShowImageAndText in LColumn.Title.Options then
      begin
        PaintTitleCell(LImageWidth + FLayout.ScaleMetric(TDatabaseGridSize.ImageTextSpacing), LLastColumn);
        PaintImage(FState.TitleImages, LImageIndex, LRect.Left + FLayout.ScaleMetric(TDatabaseGridSize.CellPadding), LImageTop, LClipRect);
      end
      else
      begin
        PaintCell(LRect, '', LColumn.Title.Alignment, LBackground, FColors.TitleForeground, FColors.TitleBottomLine, LVerticalLine,
          LRightIndent, 0, LLastColumn);
        PaintImage(FState.TitleImages, LImageIndex, LRect.Left + (LRect.Width - 1 - LRightIndent - LImageWidth) div 2, LImageTop,
          LClipRect);
      end;
    end;

    if (LSortMarkerWidth > 0) and (LRect.Right - LRightIndent > FLayout.DataLeft) then
    begin
      PaintArrow(Point(LRect.Right - 1 - LButtonWidth - LSortNumberWidth - LSortMarkerWidth div 2, (LRect.Top + LRect.Bottom - 1) div 2),
        if LColumn.Title.SortMarker = smAscending then adUp else adDown, FColors.TitleSortMarker);

      if LSortNumberWidth > 0 then
      begin
        FCanvas.Font.Size := FLayout.SortNumberFontSize;
        LSortNumberLayout := PrepareTextLayout(LSortNumber);

        RenderText(LRect.Right - 1 - LButtonWidth - LSortNumberWidth,
          LRect.Top + (LRect.Height - 1 - Ceil(LSortNumberLayout.TextHeight)) div 2,
          LSortNumber, FColors.TitleForeground);

        FCanvas.Font.Size := LFontSize;
      end;
    end;

    if (LButtonWidth > 0) and (LRect.Right - LButtonWidth > FLayout.DataLeft) then
    begin
      LGlyphRect := FLayout.GetTitleButtonsRect(LColumn, LRect);
      LGlyphRect.Left := LGlyphRect.Right - FLayout.ScaleMetric(TDatabaseGridSize.FilterButtonWidth);

      if FLayout.ShowsFilterDropDown(LColumn) then
      begin
        LGlyphRect.Inflate(-LButtonPadding, -LButtonPadding);

        PaintDatabaseGridGlyph(FCanvas, TRectF.Create(LGlyphRect), glDropDown, FColors.TitleForeground);

        LGlyphRect.Inflate(LButtonPadding, LButtonPadding);
        LGlyphRect.Offset(-FLayout.ScaleMetric(TDatabaseGridSize.FilterButtonWidth), 0);
      end;

      if FLayout.ShowsFilterIcon(LColumn) then
      begin
        LGlyphRect.Inflate(-LIconPadding, -LIconPadding);

        PaintDatabaseGridGlyph(FCanvas, TRectF.Create(LGlyphRect), glFilter, FColors.SearchPanelClearGlyph);
      end;
    end;
  end;

  LRight := FLayout.ColumnsRight;

  if FLayout.VisibleColumnCount = 0 then
  begin
    PaintCell(Rect(LRight, FLayout.TitleTop, LRight + FLayout.ScaleMetric(TDatabaseGridDefault.ColumnWidth), FLayout.DataTop), '',
      taLeftJustify, FColors.TitleBackground, FColors.TitleForeground, FColors.TitleBottomLine, LVerticalLine);

    Inc(LRight, FLayout.ScaleMetric(TDatabaseGridDefault.ColumnWidth));
  end;

  FillRectangle(Rect(Max(LRight, FLayout.DataLeft), FLayout.TitleTop, FState.ClientRect.Right, FLayout.DataTop),
    FColors.GridBackground);

  FillRectangle(Rect(FLayout.IndicatorWidth, FLayout.TitleTop, FLayout.DataLeft, FLayout.DataTop - 1), FColors.TitleBackground);
  FillRectangle(Rect(FLayout.IndicatorWidth, FLayout.DataTop - 1, FLayout.DataLeft, FLayout.DataTop), FColors.TitleBottomLine);
  PaintLeftLine(FLayout.TitleTop, FLayout.DataTop - 1, LVerticalLine, FColors.TitleBackground);
end;

procedure TDatabaseGridPainter.PaintTitleGroups(const AVerticalLine: TAlphaColor);
var
  LIndex, LLastIndex, LTop: Integer;
  LParts: TArray<string>;
  LRect: TRect;

  function IsInGroup(const AColumnIndex, ALevel: Integer): Boolean;
  var
    LColumnParts: TArray<string>;
  begin
    LColumnParts := FLayout.GetTitleParts(AColumnIndex);

    if High(LColumnParts) <= ALevel then
      Exit(False);

    for var LPart := 0 to ALevel do
    if LColumnParts[LPart] <> LParts[LPart] then
      Exit(False);

    Result := True;
  end;

begin
  for var LLevel := 0 to FLayout.TitleLevelCount - 2 do
  begin
    LTop := FLayout.TitleTop + LLevel * FLayout.TitleLevelHeight;
    LIndex := 0;

    while LIndex < FLayout.VisibleColumnCount do
    begin
      LParts := FLayout.GetTitleParts(LIndex);
      LLastIndex := LIndex;

      if High(LParts) > LLevel then
      begin
        while (LLastIndex < FLayout.VisibleColumnCount - 1) and IsInGroup(LLastIndex + 1, LLevel) do
          Inc(LLastIndex);

        LRect := Rect(FLayout.GetVisibleColumnLeft(LIndex), LTop, FLayout.GetVisibleColumnRight(LLastIndex),
          LTop + FLayout.TitleLevelHeight);

        if (LRect.Right > FLayout.DataLeft) and (LRect.Left < FState.ClientRect.Right) then
          PaintCell(LRect, LParts[LLevel], taCenter, FColors.TitleBackground, FColors.TitleForeground, FColors.TitleBottomLine,
            AVerticalLine);
      end;

      LIndex := LLastIndex + 1;
    end;
  end;
end;

procedure TDatabaseGridPainter.PrepareCellPlaces(const ATop, AHeight: Integer);
var
  LOverflow: Boolean;
begin
  LOverflow := dgoTextOverflow in FState.Options;

  SetLength(FCells, FLayout.VisibleColumnCount);

  for var LIndex := 0 to High(FCells) do
  begin
    FCells[LIndex].Column := FLayout.VisibleColumns[LIndex];
    FCells[LIndex].Indent := 0;
    FCells[LIndex].Rect := Rect(FLayout.GetVisibleColumnLeft(LIndex), ATop, FLayout.GetVisibleColumnRight(LIndex), ATop + AHeight);
    FCells[LIndex].Prepared := LOverflow or (FCells[LIndex].Rect.Right > FLayout.DataLeft) and
      (FCells[LIndex].Rect.Left < FState.ClientRect.Right);
  end;
end;

procedure TDatabaseGridPainter.PrepareFooterCells;
var
  LColumn: TDatabaseGridColumn;
begin
  for var LIndex := 0 to High(FCells) do
  if FCells[LIndex].Prepared then
  begin
    LColumn := FCells[LIndex].Column;

    FCells[LIndex].Params.Alignment := LColumn.Footer.Alignment;
    FCells[LIndex].Params.Background := FColors.FooterBackground;
    FCells[LIndex].Params.DefaultDrawing := True;
    FCells[LIndex].Params.FontColor := FColors.FooterForeground;
    FCells[LIndex].Params.FontStyle := FBaseFont.Style;
    FCells[LIndex].Params.ImageIndex := -1;
    FCells[LIndex].Params.Text := LColumn.Footer.GetDisplayText;
    FCells[LIndex].State := [];

    if Assigned(FState.DrawFooterCell) then
      CallDrawCell(FState.DrawFooterCell, FCells[LIndex], []);
  end;
end;

procedure TDatabaseGridPainter.PrepareRowCells(const ABackground, AForeground: TAlphaColor; const AState: TDatabaseGridDrawCellStates;
  const APlainRow, AShowCurrentCell, AInRange: Boolean);
var
  LCellState: TDatabaseGridDrawCellStates;
  LColumn: TDatabaseGridColumn;
  LCurrentCell: Boolean;
begin
  for var LIndex := 0 to High(FCells) do
  begin
    if not FCells[LIndex].Prepared then
      Continue;

    LColumn := FCells[LIndex].Column;
    LCurrentCell := (dcActiveRow in AState) and (LColumn = FState.CurrentColumn);
    LCellState := AState;

    FCells[LIndex].Params.Alignment := LColumn.Alignment;
    FCells[LIndex].Params.Background := ABackground;
    FCells[LIndex].Params.DefaultDrawing := True;
    FCells[LIndex].Params.FontColor := AForeground;
    FCells[LIndex].Params.FontStyle := FBaseFont.Style;
    FCells[LIndex].Params.ImageIndex := LColumn.GetImageIndex;
    FCells[LIndex].Params.Text := GetCellText(LColumn);

    if LCurrentCell then
      Include(LCellState, dcCurrentCell);

    if LCurrentCell and AShowCurrentCell then
    begin
      FCells[LIndex].Params.Background := if FState.Focused then FColors.ActiveRowBackground else FColors.SelectionBackground;
      FCells[LIndex].Params.FontColor := if FState.Focused then FColors.ActiveRowForeground else FColors.SelectionForeground;

      Include(LCellState, dcHighlighted);
    end
    else
    if AInRange and (LIndex >= FState.RangeFirstColumn) and (LIndex <= FState.RangeLastColumn) then
    begin
      FCells[LIndex].Params.Background := if FState.Focused then FColors.SelectionBackground else FColors.SelectionBackgroundUnfocused;
      FCells[LIndex].Params.FontColor := if FState.Focused then FColors.SelectionForeground else FColors.SelectionForegroundUnfocused;

      Include(LCellState, dcHighlighted);
      Include(LCellState, dcSelected);
    end
    else
    if (APlainRow or AShowCurrentCell) and Assigned(FState.IsReadOnlyColumn) and FState.IsReadOnlyColumn(LColumn) then
    begin
      if APlainRow then
        FCells[LIndex].Params.Background := if LColumn.Color <> TAlphaColors.Null then LColumn.Color else FColors.ReadOnlyBackground;

      FCells[LIndex].Params.FontColor := FColors.ReadOnlyForeground;
    end
    else
    if APlainRow and (LColumn.Color <> TAlphaColors.Null) then
      FCells[LIndex].Params.Background := LColumn.Color;

    FCells[LIndex].State := LCellState;

    if LCurrentCell and (LColumn = FState.EditingColumn) then
    begin
      FCells[LIndex].Params.Background := FColors.DataBackground;
      FCells[LIndex].Params.ImageIndex := -1;
      FCells[LIndex].Params.Text := '';

      Continue;
    end;

    if Assigned(FState.DrawColumnCell) then
      CallDrawCell(FState.DrawColumnCell, FCells[LIndex], LCellState);
  end;
end;

procedure TDatabaseGridPainter.RenderLayout(const ALayout: TTextLayout; const ALeft, ATop: Single; const AColor: TAlphaColor);
begin
  ALayout.Color := AColor;
  ALayout.TopLeft := TPointF.Create(ALeft, ATop);
  ALayout.RenderLayout(FCanvas);
end;

procedure TDatabaseGridPainter.RenderText(const ALeft, ATop: Single; const AText: string; const AColor: TAlphaColor);
begin
  if AText.IsEmpty or (AColor = TAlphaColors.Null) then
    Exit;

  RenderLayout(PrepareTextLayout(AText), ALeft, ATop, AColor);
end;

end.
