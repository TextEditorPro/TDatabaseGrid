unit FMX.DatabaseGrid.ZoomedImages;

interface

uses
  System.Classes, FMX.Graphics, FMX.ImgList;

type
  TDatabaseGridZoomedImages = class(TObject)
  strict private
    FZoomPercentage: Integer;
  public
    constructor Create;
    function GetHeight(const AImages: TCustomImageList): Integer;
    function GetWidth(const AImages: TCustomImageList): Integer;
    procedure Draw(const ACanvas: TCanvas; const AImages: TCustomImageList; const AImageIndex, ALeft, ATop: Integer;
      const AOpacity: Single = 1);
    property ZoomPercentage: Integer read FZoomPercentage write FZoomPercentage;
  end;

implementation

uses
  System.Types, FMX.DatabaseGrid.Consts;

constructor TDatabaseGridZoomedImages.Create;
begin
  inherited Create;

  FZoomPercentage := TDatabaseGridDefault.ZoomPercentage;
end;

function TDatabaseGridZoomedImages.GetHeight(const AImages: TCustomImageList): Integer;
begin
  if not Assigned(AImages) then
    Exit(0);

  Result := Round(DATABASE_GRID_IMAGE_SIZE * FZoomPercentage / 100);
end;

function TDatabaseGridZoomedImages.GetWidth(const AImages: TCustomImageList): Integer;
begin
  Result := GetHeight(AImages);
end;

procedure TDatabaseGridZoomedImages.Draw(const ACanvas: TCanvas; const AImages: TCustomImageList; const AImageIndex, ALeft, ATop: Integer;
  const AOpacity: Single = 1);
begin
  if not Assigned(AImages) or (AImageIndex < 0) or (AImageIndex >= AImages.Count) then
    Exit;

  AImages.Draw(ACanvas, TRectF.Create(ALeft, ATop, ALeft + GetWidth(AImages), ATop + GetHeight(AImages)), AImageIndex, AOpacity);
end;

end.
