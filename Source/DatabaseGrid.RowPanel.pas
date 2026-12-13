unit DatabaseGrid.RowPanel;

{$I DatabaseGrid.Defines.inc}

interface

uses
  Winapi.Messages, Winapi.Windows, System.Classes, Vcl.Controls, Vcl.Forms, DatabaseGrid.Consts, DatabaseGrid.Types;

type
  TDatabaseGridRowPanelAvailableEvent = procedure(ASender: TObject; var AAvailable: Boolean) of object;
  TDatabaseGridRowPanelChangingEvent = procedure(ASender: TObject; const AExpanded: Boolean; var AAllow: Boolean) of object;
  TDatabaseGridRowPanelQueryEvent = procedure(ASender: TObject; var AAllow: Boolean) of object;

  TDatabaseGridRowPanelControl = class(TScrollingWinControl)
  strict private
    FOnReturnFocus: TNotifyEvent;
    FParentPopupMenu: Boolean;
    procedure CMChildKey(var AMessage: TCMChildKey); message CM_CHILDKEY;
    procedure WMContextMenu(var AMessage: TWMContextMenu); message WM_CONTEXTMENU;
  protected
{$IFDEF ALPHASKINS}
    procedure WndProc(var AMessage: TMessage); override;
{$ENDIF}
  public
    constructor Create(AOwner: TComponent); override;
    property Color;
    property OnReturnFocus: TNotifyEvent read FOnReturnFocus write FOnReturnFocus;
    property ParentPopupMenu: Boolean read FParentPopupMenu write FParentPopupMenu;
  published
    property Height stored False;
    property Left stored False;
    property Top stored False;
    property Width stored False;
  end;

  TDatabaseGridRowPanelControlReader = class(TObject)
  strict private
    FGrid: TComponent;
    FOnAncestorNotFound: TAncestorNotFoundEvent;
    FOnCreateComponent: TCreateComponentEvent;
    FControl: TDatabaseGridRowPanelControl;
    FReader: TReader;
    function IsRowPanelControl(const AReader: TReader; const AComponentClass: TPersistentClass): Boolean;
    procedure ReaderAncestorNotFound(AReader: TReader; const AComponentName: string; AComponentClass: TPersistentClass;
      var AComponent: TComponent);
    procedure ReaderCreateComponent(AReader: TReader; AComponentClass: TComponentClass; var AComponent: TComponent);
  public
    constructor Create(const AReader: TReader; const AGrid: TComponent; const AControl: TDatabaseGridRowPanelControl);
    destructor Destroy; override;
  end;

  TDatabaseGridRowPanel = class(TPersistent)
  strict private
    FActive: Boolean;
    FActiveControl: TWinControl;
    FExpanded: Boolean;
    FHeight: Integer;
    FMaxHeight: Integer;
    FMinHeight: Integer;
    FOnChange: TNotifyEvent;
    FOnExpandedChange: TNotifyEvent;
    FOnExpandedChanging: TDatabaseGridRowPanelChangingEvent;
    FOptions: TDatabaseGridRowPanelOptions;
    FControl: TDatabaseGridRowPanelControl;
    FSign: TDatabaseGridRowPanelSign;
    FWidth: Integer;
    function ConstrainHeight(const AValue: Integer): Integer;
    procedure ChangeExpanded(const AValue, AForce: Boolean);
    procedure DoChange;
    procedure SetActive(const AValue: Boolean);
    procedure SetActiveControl(const AValue: TWinControl);
    procedure SetExpanded(const AValue: Boolean);
    procedure SetHeight(const AValue: Integer);
    procedure SetMaxHeight(const AValue: Integer);
    procedure SetMinHeight(const AValue: Integer);
    procedure SetOptions(const AValue: TDatabaseGridRowPanelOptions);
    procedure SetSign(const AValue: TDatabaseGridRowPanelSign);
    procedure SetWidth(const AValue: Integer);
  public
    constructor Create(const AGrid: TWinControl);
    function FocusControl: Boolean;
    function IsFocused: Boolean;
    procedure Assign(ASource: TPersistent); override;
    procedure ChangeScale(const AMultiplier, ADivider: Integer);
    procedure Collapse;
    property Expanded: Boolean read FExpanded write SetExpanded;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnExpandedChange: TNotifyEvent read FOnExpandedChange write FOnExpandedChange;
    property OnExpandedChanging: TDatabaseGridRowPanelChangingEvent read FOnExpandedChanging write FOnExpandedChanging;
    property Control: TDatabaseGridRowPanelControl read FControl;
  published
    property Active: Boolean read FActive write SetActive default False;
    property ActiveControl: TWinControl read FActiveControl write SetActiveControl;
    property Height: Integer read FHeight write SetHeight default TDatabaseGridDefault.RowPanelHeight;
    property MaxHeight: Integer read FMaxHeight write SetMaxHeight default 0;
    property MinHeight: Integer read FMinHeight write SetMinHeight default 0;
    property Options: TDatabaseGridRowPanelOptions read FOptions write SetOptions default TDatabaseGridDefault.RowPanelOptions;
    property Sign: TDatabaseGridRowPanelSign read FSign write SetSign default TDatabaseGridDefault.RowPanelSign;
    property Width: Integer read FWidth write SetWidth default 0;
  end;

implementation

uses
  System.Math
{$IFDEF ALPHASKINS}
  , System.Types, Vcl.Graphics, sConst, sGraphUtils, sMessages
{$ENDIF};

const
  DATABASE_GRID_ROW_PANEL_CONTROL_NAME = 'RowPanelControl';

{ TDatabaseGridRowPanelControl }

constructor TDatabaseGridRowPanelControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  ControlStyle := [csAcceptsControls, csCaptureMouse, csClickEvents, csDoubleClicks, csReplicatable];
  FParentPopupMenu := True;
  Visible := False;
end;

procedure TDatabaseGridRowPanelControl.CMChildKey(var AMessage: TCMChildKey);
begin
  if (AMessage.CharCode = VK_UP) and (GetKeyState(VK_CONTROL) < 0) and (GetKeyState(VK_MENU) >= 0) and
    not (csDesigning in ComponentState) and Assigned(FOnReturnFocus) then
  begin
    FOnReturnFocus(Self);

    AMessage.Result := 1;
  end
  else
    inherited;
end;

procedure TDatabaseGridRowPanelControl.WMContextMenu(var AMessage: TWMContextMenu);
begin
  if FParentPopupMenu then
    inherited;
end;

{$IFDEF ALPHASKINS}
procedure TDatabaseGridRowPanelControl.WndProc(var AMessage: TMessage);
begin
  if (AMessage.Msg = SM_ALPHACMD) and (AMessage.WParamHi = AC_GETBG) then
  begin
    with PacBGInfo(AMessage.LParam)^ do
    begin
      Bmp := nil;
      BgType := btFill;
      Color := ColorToRGB(Self.Color);
      Offset := Point(0, 0);

      if PleaseDraw then
        FillDC(DrawDC, R, Color);
    end;

    Exit;
  end;

  inherited WndProc(AMessage);
end;
{$ENDIF}

{ TDatabaseGridRowPanelControlReader }

constructor TDatabaseGridRowPanelControlReader.Create(const AReader: TReader; const AGrid: TComponent;
  const AControl: TDatabaseGridRowPanelControl);
begin
  inherited Create;

  FGrid := AGrid;
  FControl := AControl;
  FReader := AReader;
  FOnAncestorNotFound := AReader.OnAncestorNotFound;
  FOnCreateComponent := AReader.OnCreateComponent;

  AReader.OnAncestorNotFound := ReaderAncestorNotFound;
  AReader.OnCreateComponent := ReaderCreateComponent;
end;

destructor TDatabaseGridRowPanelControlReader.Destroy;
begin
  FReader.OnAncestorNotFound := FOnAncestorNotFound;
  FReader.OnCreateComponent := FOnCreateComponent;

  inherited Destroy;
end;

function TDatabaseGridRowPanelControlReader.IsRowPanelControl(const AReader: TReader; const AComponentClass: TPersistentClass): Boolean;
begin
  Result := (AReader.Parent = FGrid) and Assigned(AComponentClass) and AComponentClass.InheritsFrom(TDatabaseGridRowPanelControl);
end;

procedure TDatabaseGridRowPanelControlReader.ReaderAncestorNotFound(AReader: TReader; const AComponentName: string;
  AComponentClass: TPersistentClass; var AComponent: TComponent);
begin
  if IsRowPanelControl(AReader, AComponentClass) then
    AComponent := FControl
  else
  if Assigned(FOnAncestorNotFound) then
    FOnAncestorNotFound(AReader, AComponentName, AComponentClass, AComponent);
end;

procedure TDatabaseGridRowPanelControlReader.ReaderCreateComponent(AReader: TReader; AComponentClass: TComponentClass;
  var AComponent: TComponent);
begin
  if IsRowPanelControl(AReader, AComponentClass) then
    AComponent := FControl
  else
  if Assigned(FOnCreateComponent) then
    FOnCreateComponent(AReader, AComponentClass, AComponent);
end;

{ TDatabaseGridRowPanel }

constructor TDatabaseGridRowPanel.Create(const AGrid: TWinControl);
begin
  inherited Create;

  FHeight := TDatabaseGridDefault.RowPanelHeight;
  FOptions := TDatabaseGridDefault.RowPanelOptions;
  FSign := TDatabaseGridDefault.RowPanelSign;

  FControl := TDatabaseGridRowPanelControl.Create(AGrid);
  FControl.Name := DATABASE_GRID_ROW_PANEL_CONTROL_NAME;
  FControl.SetBounds(0, 0, 0, 0);
  FControl.Parent := AGrid;
end;

function TDatabaseGridRowPanel.ConstrainHeight(const AValue: Integer): Integer;
begin
  Result := Max(AValue, Max(FMinHeight, 0));

  if FMaxHeight > 0 then
    Result := Min(Result, FMaxHeight);
end;

function TDatabaseGridRowPanel.FocusControl: Boolean;
var
  LControl: TWinControl;
  LControls: TList;
begin
  if Assigned(FActiveControl) and FActiveControl.CanFocus then
  begin
    FActiveControl.SetFocus;

    Exit(True);
  end;

  LControls := TList.Create;
  try
    FControl.GetTabOrderList(LControls);

    for var LIndex := 0 to LControls.Count - 1 do
    begin
      LControl := TWinControl(LControls[LIndex]);

      if LControl.TabStop and LControl.CanFocus then
      begin
        LControl.SetFocus;

        Exit(True);
      end;
    end;
  finally
    LControls.Free;
  end;

  Result := False;
end;

function TDatabaseGridRowPanel.IsFocused: Boolean;
var
  LForm: TCustomForm;
begin
  LForm := GetParentForm(FControl);

  Result := Assigned(LForm) and Assigned(LForm.ActiveControl) and FControl.ContainsControl(LForm.ActiveControl) or
    FControl.HandleAllocated and IsChild(FControl.Handle, GetFocus);
end;

procedure TDatabaseGridRowPanel.Assign(ASource: TPersistent);
begin
  if Assigned(ASource) and (ASource is TDatabaseGridRowPanel) then
  with ASource as TDatabaseGridRowPanel do
  begin
    Self.FHeight := FHeight;
    Self.FMaxHeight := FMaxHeight;
    Self.FMinHeight := FMinHeight;
    Self.FOptions := FOptions;
    Self.FSign := FSign;
    Self.FWidth := FWidth;
    Self.Active := FActive;

    Self.DoChange;
  end
  else
    inherited Assign(ASource);
end;

procedure TDatabaseGridRowPanel.ChangeExpanded(const AValue, AForce: Boolean);
var
  LAllow: Boolean;
begin
  if FExpanded = AValue then
    Exit;

  LAllow := True;

  if Assigned(FOnExpandedChanging) then
    FOnExpandedChanging(Self, AValue, LAllow);

  if (not LAllow and not AForce) or (FExpanded = AValue) then
    Exit;

  FExpanded := AValue;

  if Assigned(FOnExpandedChange) then
    FOnExpandedChange(Self);
end;

procedure TDatabaseGridRowPanel.ChangeScale(const AMultiplier, ADivider: Integer);
begin
  FHeight := MulDiv(FHeight, AMultiplier, ADivider);
  FMaxHeight := MulDiv(FMaxHeight, AMultiplier, ADivider);
  FMinHeight := MulDiv(FMinHeight, AMultiplier, ADivider);
  FWidth := MulDiv(FWidth, AMultiplier, ADivider);
end;

procedure TDatabaseGridRowPanel.Collapse;
begin
  ChangeExpanded(False, True);
end;

procedure TDatabaseGridRowPanel.DoChange;
begin
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TDatabaseGridRowPanel.SetActive(const AValue: Boolean);
begin
  if FActive = AValue then
    Exit;

  FActive := AValue;

  if not FActive then
    Collapse;

  DoChange;
end;

procedure TDatabaseGridRowPanel.SetActiveControl(const AValue: TWinControl);
begin
  if FActiveControl <> AValue then
  begin
    FActiveControl := AValue;

    DoChange;
  end;
end;

procedure TDatabaseGridRowPanel.SetExpanded(const AValue: Boolean);
begin
  ChangeExpanded(AValue, False);
end;

procedure TDatabaseGridRowPanel.SetHeight(const AValue: Integer);
var
  LValue: Integer;
begin
  LValue := ConstrainHeight(AValue);

  if FHeight <> LValue then
  begin
    FHeight := LValue;

    DoChange;
  end;
end;

procedure TDatabaseGridRowPanel.SetMaxHeight(const AValue: Integer);
begin
  if FMaxHeight <> AValue then
  begin
    FMaxHeight := AValue;
    FHeight := ConstrainHeight(FHeight);

    DoChange;
  end;
end;

procedure TDatabaseGridRowPanel.SetMinHeight(const AValue: Integer);
begin
  if FMinHeight <> AValue then
  begin
    FMinHeight := AValue;
    FHeight := ConstrainHeight(FHeight);

    DoChange;
  end;
end;

procedure TDatabaseGridRowPanel.SetOptions(const AValue: TDatabaseGridRowPanelOptions);
begin
  if FOptions <> AValue then
  begin
    FOptions := AValue;
    FControl.ParentPopupMenu := rpoParentPopupMenu in FOptions;

    DoChange;
  end;
end;

procedure TDatabaseGridRowPanel.SetSign(const AValue: TDatabaseGridRowPanelSign);
begin
  if FSign <> AValue then
  begin
    FSign := AValue;

    DoChange;
  end;
end;

procedure TDatabaseGridRowPanel.SetWidth(const AValue: Integer);
begin
  if FWidth <> AValue then
  begin
    FWidth := AValue;

    DoChange;
  end;
end;

initialization
  RegisterClass(TDatabaseGridRowPanelControl);

end.
