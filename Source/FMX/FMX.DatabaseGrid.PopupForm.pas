unit FMX.DatabaseGrid.PopupForm;

interface

uses
  System.Classes, System.Types, System.UITypes, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Types;

type
  TDatabaseGridPopupForm = class(TControl)
  strict private
    FActiveControl: TControl;
    FBorderColor: TAlphaColor;
    FClosedByDeactivation: Boolean;
    FClosing: Boolean;
    FColor: TAlphaColor;
    FFont: TFont;
    FOnClose: TCloseEvent;
    FOverlay: TControl;
    FPreviousFocused: TControl;
    FReleased: Boolean;
    FShadow: Boolean;
    function GetClientHeight: Single;
    function GetClientWidth: Single;
    function GetFocusedChildIndex: Integer;
    procedure FocusNextControl(const AForward: Boolean);
    procedure FreeDeferred;
    procedure HideOverlay;
    procedure OverlayMouseDown(ASender: TObject; AButton: TMouseButton; AShift: TShiftState; AX, AY: Single);
    procedure RestoreFocus;
    procedure SetActiveControl(const AValue: TControl);
    procedure SetBorderColor(const AValue: TAlphaColor);
    procedure SetClientHeight(const AValue: Single);
    procedure SetClientWidth(const AValue: Single);
    procedure SetColor(const AValue: TAlphaColor);
    procedure SetFont(const AValue: TFont);
    procedure SetPreviousFocused(const AValue: TControl);
    procedure SetShadow(const AValue: Boolean);
  protected
    function DoGetUpdateRect: TRectF; override;
    function GetPopupForm: TCommonCustomForm;
    function OwnerToForm(const APoint: TPointF): TPointF;
    procedure ApplyFont(const AControl: TControl);
    procedure DialogKey(var AKey: Word; AShift: TShiftState); override;
    procedure DoClose(var AAction: TCloseAction); virtual;
    procedure Notification(AComponent: TComponent; AOperation: TOperation); override;
    procedure Paint; override;
    procedure PopupAt(const ALeft, ATop: Single);
    procedure SetClientBounds(const AControl: TControl; const ALeft, ATop, AWidth, AHeight: Single);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    class function IsPopupObject(const AObject: TFmxObject): Boolean;
    function FormClientRect: TRectF;
    procedure Close;
    procedure Hide; reintroduce;
    procedure Show; reintroduce;
    property ActiveControl: TControl read FActiveControl write SetActiveControl;
    property BorderColor: TAlphaColor read FBorderColor write SetBorderColor;
    property ClientHeight: Single read GetClientHeight write SetClientHeight;
    property ClientWidth: Single read GetClientWidth write SetClientWidth;
    property ClosedByDeactivation: Boolean read FClosedByDeactivation;
    property Color: TAlphaColor read FColor write SetColor;
    property Font: TFont read FFont write SetFont;
    property Shadow: Boolean read FShadow write SetShadow;
    property OnClose: TCloseEvent read FOnClose write FOnClose;
  end;

const
  DATABASE_GRID_POPUP_BORDER_WIDTH = 1;
  DATABASE_GRID_POPUP_SHADOW_OFFSET = 2;
  DATABASE_GRID_POPUP_SHADOW_SIZE = 4;

function GetDatabaseGridPopupShadowRect(const AControl: TControl): TRectF;
function MeasureDatabaseGridText(const AFont: TFont; const AText: string): TSizeF;
procedure AssignDatabaseGridStyleBook(const AForm: TCustomForm; const AControl: TControl);
procedure PaintDatabaseGridPopupFrame(const AControl: TControl; const ACanvas: TCanvas; const AColor, ABorderColor: TAlphaColor;
  const AShadow: Boolean);
procedure SnapDatabaseGridPopupPosition(const AControl: TControl; const ALeft, ATop: Single);

implementation

uses
  System.Math, System.SysUtils, FMX.DatabaseGrid.Colors, FMX.TextLayout;

type
  TDatabaseGridPopupOverlay = class(TControl)
  protected
    procedure MouseWheel(AShift: TShiftState; AWheelDelta: Integer; var AHandled: Boolean); override;
  end;

function GetSceneScale(const AControl: TControl): Single;
begin
  if Assigned(AControl.Scene) then
    Result := AControl.Scene.GetSceneScale
  else
    Result := 1;

  if Result <= 0 then
    Result := 1;
end;

function GetDatabaseGridPopupShadowRect(const AControl: TControl): TRectF;
begin
  Result := AControl.LocalRect;
  Result.Offset(DATABASE_GRID_POPUP_SHADOW_OFFSET, DATABASE_GRID_POPUP_SHADOW_OFFSET);
  Result.Inflate(DATABASE_GRID_POPUP_SHADOW_SIZE, DATABASE_GRID_POPUP_SHADOW_SIZE);
end;

function MeasureDatabaseGridText(const AFont: TFont; const AText: string): TSizeF;
var
  LLayout: TTextLayout;
begin
  LLayout := TTextLayoutManager.DefaultTextLayout.Create;
  try
    LLayout.BeginUpdate;
    try
      LLayout.Font.Assign(AFont);
      LLayout.WordWrap := False;
      LLayout.Text := AText;
    finally
      LLayout.EndUpdate;
    end;

    Result := TSizeF.Create(LLayout.TextWidth, LLayout.TextHeight);
  finally
    LLayout.Free;
  end;
end;

procedure AssignDatabaseGridStyleBook(const AForm: TCustomForm; const AControl: TControl);
begin
  if Assigned(AControl) and Assigned(AControl.Scene) then
    AForm.StyleBook := AControl.Scene.StyleBook;
end;

procedure PaintDatabaseGridPopupFrame(const AControl: TControl; const ACanvas: TCanvas; const AColor, ABorderColor: TAlphaColor;
  const AShadow: Boolean);
var
  LRect, LShadowRect: TRectF;
  LScale, LThickness: Single;
begin
  LRect := AControl.LocalRect;
  ACanvas.Fill.Kind := TBrushKind.Solid;

  if AShadow then
  begin
    ACanvas.Fill.Color := TAlphaColors.Black;

    for var LStep := DATABASE_GRID_POPUP_SHADOW_SIZE downto 1 do
    begin
      LShadowRect := LRect;
      LShadowRect.Offset(DATABASE_GRID_POPUP_SHADOW_OFFSET, DATABASE_GRID_POPUP_SHADOW_OFFSET);
      LShadowRect.Inflate(LStep, LStep);
      ACanvas.FillRect(LShadowRect, LStep, LStep, AllCorners, 0.045);
    end;
  end;

  ACanvas.Fill.Color := AColor;
  ACanvas.FillRect(LRect, 0, 0, [], 1);

  LScale := GetSceneScale(AControl);
  LThickness := Max(1, Round(LScale)) / LScale;

  ACanvas.Fill.Color := ABorderColor;
  ACanvas.FillRect(TRectF.Create(LRect.Left, LRect.Top, LRect.Right, LRect.Top + LThickness), 0, 0, [], 1);
  ACanvas.FillRect(TRectF.Create(LRect.Left, LRect.Bottom - LThickness, LRect.Right, LRect.Bottom), 0, 0, [], 1);
  ACanvas.FillRect(TRectF.Create(LRect.Left, LRect.Top, LRect.Left + LThickness, LRect.Bottom), 0, 0, [], 1);
  ACanvas.FillRect(TRectF.Create(LRect.Right - LThickness, LRect.Top, LRect.Right, LRect.Bottom), 0, 0, [], 1);
end;

procedure SnapDatabaseGridPopupPosition(const AControl: TControl; const ALeft, ATop: Single);
var
  LScale: Single;
begin
  LScale := GetSceneScale(AControl);

  AControl.Position.Point := TPointF.Create(Round(ALeft * LScale) / LScale, Round(ATop * LScale) / LScale);
end;

{ TDatabaseGridPopupOverlay }

procedure TDatabaseGridPopupOverlay.MouseWheel(AShift: TShiftState; AWheelDelta: Integer; var AHandled: Boolean);
begin
  AHandled := True;
end;

{ TDatabaseGridPopupForm }

constructor TDatabaseGridPopupForm.Create(AOwner: TComponent);
var
  LForm: TCommonCustomForm;
begin
  inherited Create(AOwner);

  { Null = the color of the active style, resolved when painting. }
  FBorderColor := TAlphaColors.Null;
  FColor := TAlphaColors.Null;
  FFont := TFont.Create;
  FShadow := True;

  Visible := False;
  Stored := False;

  FOverlay := TDatabaseGridPopupOverlay.Create(Self);
  FOverlay.Stored := False;
  FOverlay.Visible := False;
  FOverlay.HitTest := True;
  FOverlay.OnMouseDown := OverlayMouseDown;

  LForm := GetPopupForm;

  if Assigned(LForm) then
  begin
    FOverlay.Parent := LForm;
    Parent := LForm;
  end;
end;

destructor TDatabaseGridPopupForm.Destroy;
begin
  TThread.RemoveQueuedEvents(FreeDeferred);

  SetPreviousFocused(nil);
  FFont.Free;

  inherited Destroy;
end;

class function TDatabaseGridPopupForm.IsPopupObject(const AObject: TFmxObject): Boolean;
var
  LObject: TFmxObject;
begin
  LObject := AObject;

  while Assigned(LObject) do
  begin
    if LObject is TDatabaseGridPopupForm then
      Exit(True);

    LObject := LObject.Parent;
  end;

  Result := False;
end;

function TDatabaseGridPopupForm.FormClientRect: TRectF;
var
  LForm: TCommonCustomForm;
begin
  LForm := GetPopupForm;

  if Assigned(LForm) then
    Result := TRectF.Create(0, 0, LForm.ClientWidth, LForm.ClientHeight)
  else
    Result := TRectF.Create(0, 0, Width, Height);
end;

function TDatabaseGridPopupForm.GetClientHeight: Single;
begin
  Result := Height - 2 * DATABASE_GRID_POPUP_BORDER_WIDTH;
end;

function TDatabaseGridPopupForm.GetClientWidth: Single;
begin
  Result := Width - 2 * DATABASE_GRID_POPUP_BORDER_WIDTH;
end;

function TDatabaseGridPopupForm.GetFocusedChildIndex: Integer;
var
  LFocused: IControl;
  LObject: TFmxObject;
begin
  if not Assigned(Root) then
    Exit(-1);

  LFocused := Root.Focused;

  if not Assigned(LFocused) then
    Exit(-1);

  LObject := LFocused.GetObject;

  while Assigned(LObject) and (LObject.Parent <> Self) do
    LObject := LObject.Parent;

  if LObject is TControl then
    Result := Controls.IndexOf(TControl(LObject))
  else
    Result := -1;
end;

function TDatabaseGridPopupForm.GetPopupForm: TCommonCustomForm;
var
  LRoot: IRoot;
begin
  if Owner is TCommonCustomForm then
    Exit(TCommonCustomForm(Owner));

  LRoot := nil;

  if Owner is TControl then
    LRoot := TControl(Owner).Root
  else
  if Assigned(Parent) then
    LRoot := Root;

  if Assigned(LRoot) and (LRoot.GetObject is TCommonCustomForm) then
    Result := TCommonCustomForm(LRoot.GetObject)
  else
    Result := nil;
end;

function TDatabaseGridPopupForm.OwnerToForm(const APoint: TPointF): TPointF;
begin
  if Owner is TControl then
    Result := TControl(Owner).LocalToAbsolute(APoint)
  else
    Result := APoint;
end;

function TDatabaseGridPopupForm.DoGetUpdateRect: TRectF;
var
  LShadowRect: TRectF;
begin
  Result := inherited DoGetUpdateRect;

  if FShadow and not Result.IsEmpty then
  begin
    LShadowRect := GetDatabaseGridPopupShadowRect(Self);
    Result := TRectF.Union(Result, TRectF.Create(LocalToAbsolute(LShadowRect.TopLeft), LocalToAbsolute(LShadowRect.BottomRight)));
  end;
end;

procedure TDatabaseGridPopupForm.ApplyFont(const AControl: TControl);
var
  LTextSettings: ITextSettings;
begin
  if not Supports(AControl, ITextSettings, LTextSettings) then
    Exit;

  LTextSettings.TextSettings.Font.Assign(FFont);
  LTextSettings.StyledSettings := LTextSettings.StyledSettings - [TStyledSetting.Family, TStyledSetting.Size, TStyledSetting.Style];
end;

procedure TDatabaseGridPopupForm.Close;
var
  LAction: TCloseAction;
begin
  if FClosing or FReleased then
    Exit;

  FClosing := True;
  try
    LAction := TCloseAction.caHide;

    DoClose(LAction);

    if LAction = TCloseAction.caNone then
      Exit;

    Hide;

    if LAction = TCloseAction.caFree then
    begin
      FReleased := True;

      TThread.ForceQueue(nil, FreeDeferred);
    end;
  finally
    FClosing := False;
  end;
end;

procedure TDatabaseGridPopupForm.DialogKey(var AKey: Word; AShift: TShiftState);
begin
  if not Visible then
    Exit;

  case AKey of
    vkEscape:
      begin
        AKey := 0;

        Close;

        Exit;
      end;
    vkTab:
      if AShift * [ssAlt, ssCtrl, ssCommand] = [] then
      begin
        AKey := 0;

        FocusNextControl(not (ssShift in AShift));

        Exit;
      end;
  end;

  inherited DialogKey(AKey, AShift);
end;

procedure TDatabaseGridPopupForm.DoClose(var AAction: TCloseAction);
begin
  if Assigned(FOnClose) then
    FOnClose(Self, AAction);
end;

procedure TDatabaseGridPopupForm.FocusNextControl(const AForward: Boolean);
var
  LControl: TControl;
  LCount, LIndex: Integer;
begin
  LCount := ControlsCount;

  if LCount = 0 then
    Exit;

  LIndex := GetFocusedChildIndex;

  if LIndex < 0 then
    LIndex := if AForward then -1 else LCount;

  for var LStep := 1 to LCount do
  begin
    LIndex := (LIndex + (if AForward then 1 else -1) + LCount) mod LCount;
    LControl := Controls[LIndex];

    if LControl.Visible and LControl.Enabled and LControl.CanFocus then
    begin
      LControl.SetFocus;

      Exit;
    end;
  end;
end;

procedure TDatabaseGridPopupForm.FreeDeferred;
begin
  Free;
end;

procedure TDatabaseGridPopupForm.Hide;
var
  LWasFocused: Boolean;
begin
  LWasFocused := GetFocusedChildIndex >= 0;

  Visible := False;

  HideOverlay;

  if LWasFocused or Assigned(Root) and not Assigned(Root.Focused) then
    RestoreFocus;
end;

procedure TDatabaseGridPopupForm.HideOverlay;
begin
  if Assigned(FOverlay) then
    FOverlay.Visible := False;
end;

procedure TDatabaseGridPopupForm.Notification(AComponent: TComponent; AOperation: TOperation);
begin
  inherited Notification(AComponent, AOperation);

  if AOperation <> opRemove then
    Exit;

  if AComponent = FPreviousFocused then
    FPreviousFocused := nil;

  if AComponent = FActiveControl then
    FActiveControl := nil;

  if AComponent = FOverlay then
    FOverlay := nil;
end;

procedure TDatabaseGridPopupForm.OverlayMouseDown(ASender: TObject; AButton: TMouseButton; AShift: TShiftState; AX, AY: Single);
begin
  if not Visible then
    Exit;

  FClosedByDeactivation := True;

  Close;
end;

procedure TDatabaseGridPopupForm.Paint;
var
  LSystemColors: TDatabaseGridSystemColors;
begin
  LSystemColors := GetDatabaseGridSystemColors(Self);

  PaintDatabaseGridPopupFrame(Self, Canvas, if FColor = TAlphaColors.Null then LSystemColors.Window else FColor,
    if FBorderColor = TAlphaColors.Null then LSystemColors.ButtonShadow else FBorderColor, FShadow);
end;

procedure TDatabaseGridPopupForm.PopupAt(const ALeft, ATop: Single);
begin
  SnapDatabaseGridPopupPosition(Self, ALeft, ATop);

  Show;
end;

procedure TDatabaseGridPopupForm.RestoreFocus;
begin
  if Assigned(FPreviousFocused) and FPreviousFocused.Visible and FPreviousFocused.CanFocus then
    FPreviousFocused.SetFocus;

  SetPreviousFocused(nil);
end;

procedure TDatabaseGridPopupForm.SetActiveControl(const AValue: TControl);
begin
  if FActiveControl = AValue then
    Exit;

  if Assigned(FActiveControl) then
    FActiveControl.RemoveFreeNotification(Self);

  FActiveControl := AValue;

  if Assigned(FActiveControl) then
    FActiveControl.FreeNotification(Self);
end;

procedure TDatabaseGridPopupForm.SetBorderColor(const AValue: TAlphaColor);
begin
  if FBorderColor <> AValue then
  begin
    FBorderColor := AValue;

    Repaint;
  end;
end;

procedure TDatabaseGridPopupForm.SetClientBounds(const AControl: TControl; const ALeft, ATop, AWidth, AHeight: Single);
begin
  AControl.SetBounds(ALeft + DATABASE_GRID_POPUP_BORDER_WIDTH, ATop + DATABASE_GRID_POPUP_BORDER_WIDTH, Max(AWidth, 0), Max(AHeight, 0));
end;

procedure TDatabaseGridPopupForm.SetClientHeight(const AValue: Single);
begin
  Height := AValue + 2 * DATABASE_GRID_POPUP_BORDER_WIDTH;
end;

procedure TDatabaseGridPopupForm.SetClientWidth(const AValue: Single);
begin
  Width := AValue + 2 * DATABASE_GRID_POPUP_BORDER_WIDTH;
end;

procedure TDatabaseGridPopupForm.SetColor(const AValue: TAlphaColor);
begin
  if FColor <> AValue then
  begin
    FColor := AValue;

    Repaint;
  end;
end;

procedure TDatabaseGridPopupForm.SetFont(const AValue: TFont);
begin
  FFont.Assign(AValue);
end;

procedure TDatabaseGridPopupForm.SetPreviousFocused(const AValue: TControl);
begin
  if FPreviousFocused = AValue then
    Exit;

  if Assigned(FPreviousFocused) then
    FPreviousFocused.RemoveFreeNotification(Self);

  FPreviousFocused := AValue;

  if Assigned(FPreviousFocused) then
    FPreviousFocused.FreeNotification(Self);
end;

procedure TDatabaseGridPopupForm.SetShadow(const AValue: Boolean);
begin
  if FShadow <> AValue then
  begin
    FShadow := AValue;

    Repaint;
  end;
end;

procedure TDatabaseGridPopupForm.Show;
var
  LFocused: IControl;
  LForm: TCommonCustomForm;
begin
  LForm := GetPopupForm;

  if Assigned(LForm) then
  begin
    if Parent <> LForm then
      Parent := LForm;

    if Assigned(FOverlay) and (FOverlay.Parent <> LForm) then
      FOverlay.Parent := LForm;
  end;

  if Assigned(FOverlay) and Assigned(LForm) then
  begin
    FOverlay.SetBounds(0, 0, LForm.ClientWidth, LForm.ClientHeight);
    FOverlay.Visible := True;
    FOverlay.BringToFront;
  end;

  FClosedByDeactivation := False;

  if Assigned(Root) and (GetFocusedChildIndex < 0) then
  begin
    LFocused := Root.Focused;

    if Assigned(LFocused) and (LFocused.GetObject is TControl) then
      SetPreviousFocused(TControl(LFocused.GetObject))
    else
      SetPreviousFocused(nil);
  end;

  Visible := True;
  BringToFront;
  Repaint;

  if Assigned(FActiveControl) and FActiveControl.Visible and FActiveControl.CanFocus then
    FActiveControl.SetFocus
  else
    FocusNextControl(True);
end;

end.
