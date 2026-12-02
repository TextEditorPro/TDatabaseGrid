unit FMX.DatabaseGrid.Design.ComponentImages;

interface

uses
  Winapi.Windows, System.Classes, FMX.Graphics;

function LoadComponentImage(const AClass: TClass; const ASize: Integer): TBitmap;
function TryLoadComponentImage(const AModule: HMODULE; const AClass: TClass; const ASize: Integer; out AImage: TBitmap): Boolean;

implementation

uses
  System.SysUtils, System.UITypes, Vcl.Graphics;

function ConvertBitmap(const ASource: Vcl.Graphics.TBitmap): FMX.Graphics.TBitmap;
var
  LAlpha: Boolean;
  LBitmapData: TBitmapData;
  LColor: TAlphaColorRec;
  LPixel: PRGBQuad;
  LTransparentColor: TColor;
begin
  LAlpha := ASource.PixelFormat = pf32bit;
  LTransparentColor := ASource.Canvas.Pixels[0, ASource.Height - 1];

  ASource.PixelFormat := pf32bit;

  Result := FMX.Graphics.TBitmap.Create(ASource.Width, ASource.Height);
  try
    if Result.Map(TMapAccess.Write, LBitmapData) then
    try
      for var LRow := 0 to ASource.Height - 1 do
      begin
        LPixel := ASource.ScanLine[LRow];

        for var LColumn := 0 to ASource.Width - 1 do
        begin
          LColor.R := LPixel.rgbRed;
          LColor.G := LPixel.rgbGreen;
          LColor.B := LPixel.rgbBlue;

          if LAlpha then
            LColor.A := LPixel.rgbReserved
          else
          if RGB(LPixel.rgbRed, LPixel.rgbGreen, LPixel.rgbBlue) = COLORREF(ColorToRGB(LTransparentColor)) then
            LColor.A := 0
          else
            LColor.A := 255;

          LBitmapData.SetPixel(LColumn, LRow, LColor.Color);

          Inc(LPixel);
        end;
      end;
    finally
      Result.Unmap(LBitmapData);
    end;
  except
    Result.Free;

    raise;
  end;
end;

function TryLoadComponentImage(const AModule: HMODULE; const AClass: TClass; const ASize: Integer;
  out AImage: FMX.Graphics.TBitmap): Boolean;
var
  LBitmap: Vcl.Graphics.TBitmap;
  LName, LSizedName: string;
begin
  AImage := nil;

  LName := UpperCase(AClass.ClassName);

  if ASize >= 32 then
    LSizedName := LName + '32'
  else
  if ASize <= 16 then
    LSizedName := LName + '16'
  else
    LSizedName := LName;

  if FindResource(AModule, PChar(LSizedName), RT_BITMAP) <> 0 then
    LName := LSizedName
  else
  if (LSizedName = LName) or (FindResource(AModule, PChar(LName), RT_BITMAP) = 0) then
    Exit(False);

  LBitmap := Vcl.Graphics.TBitmap.Create;
  try
    try
      LBitmap.LoadFromResourceName(AModule, LName);

      AImage := ConvertBitmap(LBitmap);
    except
      Exit(False);
    end;
  finally
    LBitmap.Free;
  end;

  Result := True;
end;

function LoadComponentImage(const AClass: TClass; const ASize: Integer): FMX.Graphics.TBitmap;
var
  LClass: TClass;
  LModule: PLibModule;
begin
  LClass := AClass;

  while Assigned(LClass) and LClass.InheritsFrom(TComponent) do
  begin
    LModule := LibModuleList;

    while Assigned(LModule) do
    begin
      if TryLoadComponentImage(LModule.Instance, LClass, ASize, Result) then
        Exit;

      LModule := LModule.Next;
    end;

    LClass := LClass.ClassParent;
  end;

  Result := nil;
end;

end.
