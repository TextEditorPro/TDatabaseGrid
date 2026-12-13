unit FMX.DatabaseGrid.Glyphs;

interface

uses
  System.Types, System.UITypes, FMX.DatabaseGrid.Types, FMX.Graphics;

procedure PaintDatabaseGridGlyph(const ACanvas: TCanvas; const ARect: TRectF; const AGlyph: TDatabaseGridGlyph; const AColor: TAlphaColor;
  const AOpacity: Single = 1);

implementation

uses
  System.Math, System.Math.Vectors;

procedure PaintDatabaseGridGlyph(const ACanvas: TCanvas; const ARect: TRectF; const AGlyph: TDatabaseGridGlyph; const AColor: TAlphaColor;
  const AOpacity: Single = 1);
var
  LLeft, LScale, LSize, LTop: Single;
  LSaveState: TCanvasSaveState;

  function PointAt(const AX, AY: Single): TPointF;
  begin
    Result := TPointF.Create(LLeft + AX * LScale, LTop + AY * LScale);
  end;

  procedure FillPolygon(const APoints: array of TPointF);
  var
    LPolygon: TPolygon;
  begin
    SetLength(LPolygon, Length(APoints));

    for var LIndex := 0 to High(APoints) do
      LPolygon[LIndex] := APoints[LIndex];

    ACanvas.FillPolygon(LPolygon, AOpacity);
  end;

  procedure DrawPolyline(const APoints: array of TPointF);
  var
    LPath: TPathData;
  begin
    LPath := TPathData.Create;
    try
      LPath.MoveTo(APoints[0]);

      for var LIndex := 1 to High(APoints) do
        LPath.LineTo(APoints[LIndex]);

      ACanvas.DrawPath(LPath, AOpacity);
    finally
      LPath.Free;
    end;
  end;

  procedure PaintClear;
  begin
    ACanvas.DrawLine(PointAt(3.5, 3.5), PointAt(12.5, 12.5), AOpacity);
    ACanvas.DrawLine(PointAt(12.5, 3.5), PointAt(3.5, 12.5), AOpacity);
  end;

  procedure PaintChevron(const AX1, AY1, AX2, AY2, AX3, AY3: Single);
  begin
    ACanvas.Stroke.Thickness := 1.8 * LScale;

    DrawPolyline([PointAt(AX1, AY1), PointAt(AX2, AY2), PointAt(AX3, AY3)]);
  end;

  procedure PaintDropDown;
  begin
    PaintChevron(3, 5.5, 8, 10.5, 13, 5.5);
  end;

  procedure PaintGroupCollapsed;
  begin
    PaintChevron(5.5, 3, 10.5, 8, 5.5, 13);
  end;

  procedure PaintEditRow;
  begin
    FillPolygon([PointAt(1, 15), PointAt(2, 10.6), PointAt(5.4, 14)]);
    FillPolygon([PointAt(3, 9.6), PointAt(10.6, 2), PointAt(14, 5.4), PointAt(6.4, 13)]);
    FillPolygon([PointAt(11.6, 1), PointAt(12.6, 0), PointAt(16, 3.4), PointAt(15, 4.4)]);
  end;

  procedure PaintEllipsis;
  var
    LDotLeft: Single;
  begin
    for var LDot := 0 to 2 do
    begin
      LDotLeft := PointAt(2 + 5 * LDot, 0).X;

      ACanvas.FillEllipse(TRectF.Create(LDotLeft, PointAt(0, 6.8).Y, LDotLeft + 2.4 * LScale, PointAt(0, 6.8).Y + 2.4 * LScale),
        AOpacity);
    end;
  end;

  procedure PaintFilter;
  begin
    FillPolygon([PointAt(1, 2), PointAt(15, 2), PointAt(10, 8.5), PointAt(10, 14), PointAt(6, 12), PointAt(6, 8.5)]);
  end;

  procedure PaintInsertRow;
  begin
    ACanvas.DrawLine(PointAt(8, 2.5), PointAt(8, 13.5), AOpacity);
    ACanvas.DrawLine(PointAt(3.2, 5.2), PointAt(12.8, 10.8), AOpacity);
    ACanvas.DrawLine(PointAt(12.8, 5.2), PointAt(3.2, 10.8), AOpacity);
  end;

  procedure PaintMouseScroll;

    procedure PaintArrow(const ATipX, ATipY, ABaseX, ABaseY: Single);
    begin
      FillPolygon([PointAt(ATipX, ATipY), PointAt(ABaseX + (ATipY - ABaseY), ABaseY + (ABaseX - ATipX)),
        PointAt(ABaseX - (ATipY - ABaseY), ABaseY - (ABaseX - ATipX))]);
    end;

  begin
    ACanvas.Stroke.Thickness := LScale;

    ACanvas.DrawEllipse(TRectF.Create(PointAt(0.5, 0.5), PointAt(15.5, 15.5)), AOpacity);
    ACanvas.FillEllipse(TRectF.Create(PointAt(6.75, 6.75), PointAt(9.25, 9.25)), AOpacity);

    PaintArrow(8, 2.5, 8, 5);
    PaintArrow(8, 13.5, 8, 11);
    PaintArrow(2.5, 8, 5, 8);
    PaintArrow(13.5, 8, 11, 8);
  end;

  procedure PaintSort(const AAscending: Boolean);
  var
    LBarGap, LBarLength, LBarStep, LBarThickness, LBlockHeight, LBlockTop, LHeadHeight, LHeadLeft, LHeadWing, LMaxBarLength,
      LStemLeft: Single;
    LPixelSize: Integer;
  begin
    LPixelSize := Round(LSize);
    LBarThickness := Max(1, Round(LSize / 8));
    LBarGap := Max(1, LPixelSize div 4 - LBarThickness);
    LBlockHeight := 4 * LBarThickness + 3 * LBarGap;
    LBlockTop := LTop + Trunc((LSize - LBlockHeight) / 2);
    LHeadWing := Max(1, Round(LSize / 8));
    LHeadLeft := LLeft + LSize - 2 * LHeadWing - LBarThickness;
    LHeadHeight := Round(0.75 * (2 * LHeadWing + LBarThickness));
    LStemLeft := LHeadLeft + LHeadWing;
    LMaxBarLength := LHeadLeft - LLeft - Max(1, LPixelSize div 16);
    LBarStep := Max(1, Trunc(LMaxBarLength / 4));

    for var LBar := 0 to 3 do
    begin
      LBarLength := LMaxBarLength - LBarStep * (if AAscending then 3 - LBar else LBar);

      ACanvas.FillRect(TRectF.Create(LLeft, LBlockTop + LBar * (LBarThickness + LBarGap), LLeft + LBarLength,
        LBlockTop + LBar * (LBarThickness + LBarGap) + LBarThickness), 0, 0, [], AOpacity);
    end;

    ACanvas.FillRect(TRectF.Create(LStemLeft, LBlockTop, LStemLeft + LBarThickness, LBlockTop + LBlockHeight - LHeadHeight), 0, 0, [],
      AOpacity);

    FillPolygon([TPointF.Create(LHeadLeft, LBlockTop + LBlockHeight - LHeadHeight),
      TPointF.Create(LLeft + LSize, LBlockTop + LBlockHeight - LHeadHeight),
      TPointF.Create(LStemLeft + LBarThickness / 2, LBlockTop + LBlockHeight)]);
  end;

  procedure PaintRefresh;
  const
    ARC_START_ANGLE = 40;
    ARROW_ANGLE = -42;
    CENTER_X = 7.75;
    CENTER_Y = 8;
    HEAD_HALF_WIDTH = 4;
    HEAD_LENGTH = 4;
    RADIUS = 5.75;
  var
    LBaseX, LBaseY, LDirectionX, LDirectionY: Single;
    LPath: TPathData;
  begin
    ACanvas.Stroke.Cap := TStrokeCap.Flat;

    LPath := TPathData.Create;
    try
      LPath.AddArc(PointAt(CENTER_X, CENTER_Y), TPointF.Create(RADIUS * LScale, RADIUS * LScale), ARC_START_ANGLE,
        360 + ARROW_ANGLE + 2 - ARC_START_ANGLE);

      ACanvas.DrawPath(LPath, AOpacity);
    finally
      LPath.Free;
    end;

    LDirectionX := -Sin(DegToRad(ARROW_ANGLE));
    LDirectionY := Cos(DegToRad(ARROW_ANGLE));
    LBaseX := CENTER_X + RADIUS * LDirectionY;
    LBaseY := CENTER_Y - RADIUS * LDirectionX;

    FillPolygon([PointAt(LBaseX + HEAD_HALF_WIDTH * LDirectionY, LBaseY - HEAD_HALF_WIDTH * LDirectionX),
      PointAt(LBaseX - HEAD_HALF_WIDTH * LDirectionY, LBaseY + HEAD_HALF_WIDTH * LDirectionX),
      PointAt(LBaseX + HEAD_LENGTH * LDirectionX, LBaseY + HEAD_LENGTH * LDirectionY)]);
  end;

  procedure PaintRowPanelBox(const AExpanded: Boolean);
  var
    LBoxLeft, LBoxSize, LBoxTop, LGap, LLineLength, LMiddle, LThickness: Integer;

    procedure FillBar(const ALeft, ATop, AWidth, AHeight: Integer);
    begin
      ACanvas.FillRect(TRectF.Create(LBoxLeft + ALeft, LBoxTop + ATop, LBoxLeft + ALeft + AWidth, LBoxTop + ATop + AHeight), 0, 0, [],
        AOpacity);
    end;

  begin
    LThickness := Max(1, Trunc(LSize / 16));
    LBoxSize := Trunc(LSize * 11 / 16);

    if Odd(LBoxSize - LThickness) then
      Inc(LBoxSize);

    LBoxLeft := Floor(LLeft + (LSize - LBoxSize) / 2);
    LBoxTop := Floor(LTop + (LSize - LBoxSize) / 2);
    LGap := Max(1, (LBoxSize - 2 * LThickness) div 5);
    LLineLength := LBoxSize - 2 * (LThickness + LGap);
    LMiddle := (LBoxSize - LThickness) div 2;

    FillBar(0, 0, LBoxSize, LThickness);
    FillBar(0, LBoxSize - LThickness, LBoxSize, LThickness);
    FillBar(0, LThickness, LThickness, LBoxSize - 2 * LThickness);
    FillBar(LBoxSize - LThickness, LThickness, LThickness, LBoxSize - 2 * LThickness);
    FillBar(LThickness + LGap, LMiddle, LLineLength, LThickness);

    if not AExpanded then
      FillBar(LMiddle, LThickness + LGap, LThickness, LLineLength);
  end;

begin
  LSize := Min(ARect.Width, ARect.Height);

  if LSize <= 0 then
    Exit;

  LLeft := ARect.Left + (ARect.Width - LSize) / 2;
  LTop := ARect.Top + (ARect.Height - LSize) / 2;
  LScale := LSize / 16;

  LSaveState := ACanvas.SaveState;
  try
    ACanvas.Fill.Kind := TBrushKind.Solid;
    ACanvas.Fill.Color := AColor;
    ACanvas.Stroke.Kind := TBrushKind.Solid;
    ACanvas.Stroke.Color := AColor;
    ACanvas.Stroke.Thickness := 2.2 * LScale;
    ACanvas.Stroke.Cap := TStrokeCap.Round;
    ACanvas.Stroke.Join := TStrokeJoin.Round;
    ACanvas.Stroke.Dash := TStrokeDash.Solid;

    case AGlyph of
      glClear:
        PaintClear;
      glDropDown, glGroupExpanded, glRowPanelChevronCollapsed:
        PaintDropDown;
      glEditRow:
        PaintEditRow;
      glEllipsis:
        PaintEllipsis;
      glFilter:
        PaintFilter;
      glGroupCollapsed:
        PaintGroupCollapsed;
      glInsertRow:
        PaintInsertRow;
      glMouseScroll:
        PaintMouseScroll;
      glRefresh:
        PaintRefresh;
      glRowPanelBoxCollapsed:
        PaintRowPanelBox(False);
      glRowPanelBoxExpanded:
        PaintRowPanelBox(True);
      glRowPanelChevronExpanded:
        PaintChevron(3, 10.5, 8, 5.5, 13, 10.5);
      glSortAscending:
        PaintSort(True);
      glSortDescending:
        PaintSort(False);
    end;
  finally
    ACanvas.RestoreState(LSaveState);
  end;
end;

end.
