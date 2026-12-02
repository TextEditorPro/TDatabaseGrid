unit DatabaseGridDemo.Images;

interface

uses
  System.SysUtils, System.Types, System.UITypes, FMX.Graphics, FMX.ImgList;

const
  DEMO_IMAGE_DESIGN_SIZE = 16;

procedure AddDemoImage(const AImageList: TImageList; const AName: string; const APaint: TProc<TCanvas>);
procedure DrawDemoEllipse(const ACanvas: TCanvas; const ARect: TRectF; const ALineColor, AFillColor: TAlphaColor);
procedure DrawDemoLine(const ACanvas: TCanvas; const AFrom, ATo: TPointF; const AColor: TAlphaColor);
procedure DrawDemoPolygon(const ACanvas: TCanvas; const APoints: array of TPointF; const ALineColor, AFillColor: TAlphaColor);
procedure DrawDemoRectangle(const ACanvas: TCanvas; const ARect: TRectF; const ALineColor, AFillColor: TAlphaColor);
procedure FillDemoRectangle(const ACanvas: TCanvas; const ARect: TRectF; const AColor: TAlphaColor);

implementation

uses
  System.Math, System.Math.Vectors, FMX.MultiResBitmap, FMX.Types;

const
  DEMO_IMAGE_SCALES: array [0..4] of Single = (1, 1.5, 2, 3, 4);
  HALF_LINE = 0.5;

{ The drawing routines give the same picture as the GDI calls of the VCL demo: a line is one design unit wide and centered on
  the given coordinates. Straight edges are moved to whole device pixels, so they stay sharp at every scale. }

function GetDeviceScale(const ACanvas: TCanvas): Single;
begin
  Result := ACanvas.Matrix.m11 * ACanvas.Scale;
end;

function GetDeviceLineWidth(const ACanvas: TCanvas): Single;
var
  LDeviceScale: Single;
begin
  LDeviceScale := GetDeviceScale(ACanvas);

  Result := Max(Floor(LDeviceScale + HALF_LINE), 1) / LDeviceScale;
end;

function SnapToDevice(const ACanvas: TCanvas; const AValue: Single): Single;
var
  LDeviceScale: Single;
begin
  LDeviceScale := GetDeviceScale(ACanvas);

  Result := Floor(AValue * LDeviceScale + HALF_LINE) / LDeviceScale;
end;

function SnapRectToDevice(const ACanvas: TCanvas; const ARect: TRectF): TRectF;
begin
  Result := TRectF.Create(SnapToDevice(ACanvas, ARect.Left), SnapToDevice(ACanvas, ARect.Top), SnapToDevice(ACanvas, ARect.Right),
    SnapToDevice(ACanvas, ARect.Bottom));
end;

procedure SetDemoFill(const ACanvas: TCanvas; const AColor: TAlphaColor);
begin
  ACanvas.Fill.Kind := TBrushKind.Solid;
  ACanvas.Fill.Color := AColor;
end;

procedure SetDemoStroke(const ACanvas: TCanvas; const AColor: TAlphaColor);
begin
  ACanvas.Stroke.Kind := TBrushKind.Solid;
  ACanvas.Stroke.Dash := TStrokeDash.Solid;
  ACanvas.Stroke.Cap := TStrokeCap.Round;
  ACanvas.Stroke.Join := TStrokeJoin.Round;
  ACanvas.Stroke.Thickness := 1;
  ACanvas.Stroke.Color := AColor;
end;

{ The image is drawn once per scale straight from the vector description, so every size the grid asks for (DPI and zoom) gets
  a sharp bitmap instead of a resampled one. }
procedure AddDemoImage(const AImageList: TImageList; const AName: string; const APaint: TProc<TCanvas>);
var
  LBitmap: TBitmap;
  LBitmapItem: TCustomBitmapItem;
  LCanvasScale: Single;
  LLayer: TLayer;
  LSize: Integer;
  LSource: TCustomSourceItem;
begin
  LSource := AImageList.Source.Add;
  LSource.Name := AName;
  LSource.MultiResBitmap.SizeKind := TSizeKind.Custom;
  LSource.MultiResBitmap.Width := DEMO_IMAGE_DESIGN_SIZE;
  LSource.MultiResBitmap.Height := DEMO_IMAGE_DESIGN_SIZE;

  for var LScale in DEMO_IMAGE_SCALES do
  begin
    LSize := Round(DEMO_IMAGE_DESIGN_SIZE * LScale);

    LBitmapItem := LSource.MultiResBitmap.ItemByScale(LScale, True, True);

    if not Assigned(LBitmapItem) then
    begin
      LBitmapItem := LSource.MultiResBitmap.Add;
      LBitmapItem.Scale := LScale;
    end;

    LBitmap := LBitmapItem.Bitmap;
    LBitmap.SetSize(LSize, LSize);
    LBitmap.Clear(TAlphaColors.Null);

    { A multi-resolution item's bitmap can carry the item's scale as its own BitmapScale; the canvas then already works in
      scaled units. }
    LCanvasScale := LScale / LBitmap.BitmapScale;

    if LBitmap.Canvas.BeginScene then
    try
      LBitmap.Canvas.SetMatrix(TMatrix.CreateScaling(LCanvasScale, LCanvasScale));

      APaint(LBitmap.Canvas);
    finally
      LBitmap.Canvas.EndScene;
    end;
  end;

  LLayer := AImageList.Destination.Add.Layers.Add;
  LLayer.Name := AName;
  LLayer.SourceRect.Rect := TRectF.Create(0, 0, DEMO_IMAGE_DESIGN_SIZE, DEMO_IMAGE_DESIGN_SIZE);
end;

procedure DrawDemoEllipse(const ACanvas: TCanvas; const ARect: TRectF; const ALineColor, AFillColor: TAlphaColor);
begin
  if AFillColor <> TAlphaColors.Null then
  begin
    SetDemoFill(ACanvas, AFillColor);
    ACanvas.FillEllipse(ARect, 1);
  end;

  SetDemoStroke(ACanvas, ALineColor);
  ACanvas.DrawEllipse(ARect, 1);
end;

procedure DrawDemoLine(const ACanvas: TCanvas; const AFrom, ATo: TPointF; const AColor: TAlphaColor);
var
  LLineWidth: Single;
  LRect: TRectF;
begin
  if (AFrom.X <> ATo.X) and (AFrom.Y <> ATo.Y) then
  begin
    SetDemoStroke(ACanvas, AColor);
    ACanvas.DrawLine(AFrom, ATo, 1);

    Exit;
  end;

  LLineWidth := GetDeviceLineWidth(ACanvas);

  LRect := TRectF.Create(Min(AFrom.X, ATo.X), Min(AFrom.Y, ATo.Y), Max(AFrom.X, ATo.X), Max(AFrom.Y, ATo.Y));
  LRect.Inflate(HALF_LINE, HALF_LINE);
  LRect := SnapRectToDevice(ACanvas, LRect);

  if AFrom.X = ATo.X then
    LRect.Right := LRect.Left + LLineWidth
  else
    LRect.Bottom := LRect.Top + LLineWidth;

  SetDemoFill(ACanvas, AColor);
  ACanvas.FillRect(LRect, 1);
end;

procedure DrawDemoPolygon(const ACanvas: TCanvas; const APoints: array of TPointF; const ALineColor, AFillColor: TAlphaColor);
var
  LPolygon: TPolygon;
begin
  SetLength(LPolygon, Length(APoints));

  for var LIndex := 0 to High(APoints) do
    LPolygon[LIndex] := APoints[LIndex];

  SetDemoFill(ACanvas, AFillColor);
  ACanvas.FillPolygon(LPolygon, 1);

  SetDemoStroke(ACanvas, ALineColor);
  ACanvas.DrawPolygon(LPolygon, 1);
end;

procedure DrawDemoRectangle(const ACanvas: TCanvas; const ARect: TRectF; const ALineColor, AFillColor: TAlphaColor);
var
  LInnerRect, LOuterRect: TRectF;
  LLineWidth: Single;
begin
  LLineWidth := GetDeviceLineWidth(ACanvas);

  LOuterRect := ARect;
  LOuterRect.Inflate(HALF_LINE, HALF_LINE);
  LOuterRect := SnapRectToDevice(ACanvas, LOuterRect);

  SetDemoFill(ACanvas, ALineColor);
  ACanvas.FillRect(LOuterRect, 1);

  LInnerRect := LOuterRect;
  LInnerRect.Inflate(-LLineWidth, -LLineWidth);

  if (AFillColor <> ALineColor) and (LInnerRect.Width > 0) and (LInnerRect.Height > 0) then
  begin
    SetDemoFill(ACanvas, AFillColor);
    ACanvas.FillRect(LInnerRect, 1);
  end;
end;

procedure FillDemoRectangle(const ACanvas: TCanvas; const ARect: TRectF; const AColor: TAlphaColor);
begin
  SetDemoFill(ACanvas, AColor);
  ACanvas.FillRect(SnapRectToDevice(ACanvas, ARect), 1);
end;

end.
