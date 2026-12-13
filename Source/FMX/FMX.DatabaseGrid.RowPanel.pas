unit FMX.DatabaseGrid.RowPanel;

interface

uses
  System.Classes, System.Types, System.UITypes, FMX.Controls, FMX.DatabaseGrid.Consts, FMX.DatabaseGrid.Types, FMX.Types;

type
  TDatabaseGridRowPanelAvailableEvent = procedure(ASender: TObject; var AAvailable: Boolean) of object;
  TDatabaseGridRowPanelChangingEvent = procedure(ASender: TObject; const AExpanded: Boolean; var AAllow: Boolean) of object;
  TDatabaseGridRowPanelQueryEvent = procedure(ASender: TObject; var AAllow: Boolean) of object;

  TDatabaseGridRowPanelControl = class(TControl)
  strict private
    FColor: TAlphaColor;
    FOnReturnFocus: TNotifyEvent;
    FParentPopupMenu: Boolean;
    procedure SetColor(const AValue: TAlphaColor);
  protected
    function ShowContextMenu(const AScreenPosition: TPointF): Boolean; override;
    procedure DialogKey(var AKey: Word; AShift: TShiftState); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    function ContainsFocus: Boolean;
    property Color: TAlphaColor read FColor write SetColor;
    property OnReturnFocus: TNotifyEvent read FOnReturnFocus write FOnReturnFocus;
    property ParentPopupMenu: Boolean read FParentPopupMenu write FParentPopupMenu;
  end;

  TDatabaseGridRowPanelControlReader = class(TObject)
  strict private
    FControl: TDatabaseGridRowPanelControl;
    FGrid: TComponent;
    FOnAncestorNotFound: TAncestorNotFoundEvent;
    FOnCreateComponent: TCreateComponentEvent;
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
    FActiveControl: TControl;
    FControl: TDatabaseGridRowPanelControl;
    FExpanded: Boolean;
    FHeight: Integer;
    FMaxHeight: Integer;
    FMinHeight: Integer;
    FOnChange: TNotifyEvent;
    FOnExpandedChange: TNotifyEvent;
    FOnExpandedChanging: TDatabaseGridRowPanelChangingEvent;
    FOptions: TDatabaseGridRowPanelOptions;
    FSign: TDatabaseGridRowPanelSign;
    FWidth: Integer;
    function ConstrainHeight(const AValue: Integer): Integer;
    procedure ChangeExpanded(const AValue, AForce: Boolean);
    procedure DoChange;
    procedure SetActive(const AValue: Boolean);
    procedure SetActiveControl(const AValue: TControl);
    procedure SetExpanded(const AValue: Boolean);
    procedure SetHeight(const AValue: Integer);
    procedure SetMaxHeight(const AValue: Integer);
    procedure SetMinHeight(const AValue: Integer);
    procedure SetOptions(const AValue: TDatabaseGridRowPanelOptions);
    procedure SetSign(const AValue: TDatabaseGridRowPanelSign);
    procedure SetWidth(const AValue: Integer);
  public
    constructor Create(const AGrid: TControl);
    function FocusControl: Boolean;
    function IsFocused: Boolean;
    procedure Assign(ASource: TPersistent); override;
    procedure Collapse;
    property Control: TDatabaseGridRowPanelControl read FControl;
    property Expanded: Boolean read FExpanded write SetExpanded;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnExpandedChange: TNotifyEvent read FOnExpandedChange write FOnExpandedChange;
    property OnExpandedChanging: TDatabaseGridRowPanelChangingEvent read FOnExpandedChanging write FOnExpandedChanging;
  published
    property Active: Boolean read FActive write SetActive default False;
    property ActiveControl: TControl read FActiveControl write SetActiveControl;
    property Height: Integer read FHeight write SetHeight default TDatabaseGridDefault.RowPanelHeight;
    property MaxHeight: Integer read FMaxHeight write SetMaxHeight default 0;
    property MinHeight: Integer read FMinHeight write SetMinHeight default 0;
    property Options: TDatabaseGridRowPanelOptions read FOptions write SetOptions default TDatabaseGridDefault.RowPanelOptions;
    property Sign: TDatabaseGridRowPanelSign read FSign write SetSign default TDatabaseGridDefault.RowPanelSign;
    property Width: Integer read FWidth write SetWidth default 0;
  end;

implementation

uses
  System.Math, FMX.Graphics;

const
  DATABASE_GRID_ROW_PANEL_CONTROL_NAME = 'RowPanelControl';

{ TDatabaseGridRowPanelControl }

constructor TDatabaseGridRowPanelControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  ClipChildren := True;
  HitTest := True;
  FColor := TDatabaseGridColor.ButtonFace;
  FParentPopupMenu := True;
  Visible := False;
end;

function TDatabaseGridRowPanelControl.ContainsFocus: Boolean;
var
  LObject: TFmxObject;
begin
  if not Assigned(Root) or not Assigned(Root.Focused) then
    Exit(False);

  LObject := Root.Focused.GetObject;

  while Assigned(LObject) and (LObject <> Self) do
    LObject := LObject.Parent;

  Result := Assigned(LObject);
end;

function TDatabaseGridRowPanelControl.ShowContextMenu(const AScreenPosition: TPointF): Boolean;
begin
  Result := inherited ShowContextMenu(AScreenPosition) or not FParentPopupMenu;
end;

procedure TDatabaseGridRowPanelControl.DialogKey(var AKey: Word; AShift: TShiftState);
begin
  if (AKey = vkUp) and (AShift = [ssCtrl]) and not (csDesigning in ComponentState) and Assigned(FOnReturnFocus) and ContainsFocus then
  begin
    FOnReturnFocus(Self);

    AKey := 0;
  end
  else
    inherited DialogKey(AKey, AShift);
end;

procedure TDatabaseGridRowPanelControl.Paint;
begin
  Canvas.Fill.Kind := TBrushKind.Solid;
  Canvas.Fill.Color := FColor;
  Canvas.FillRect(LocalRect, 0, 0, [], AbsoluteOpacity);

  if (csDesigning in ComponentState) and not Locked then
    DrawDesignBorder;
end;

procedure TDatabaseGridRowPanelControl.SetColor(const AValue: TAlphaColor);
begin
  if FColor <> AValue then
  begin
    FColor := AValue;

    Repaint;
  end;
end;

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

constructor TDatabaseGridRowPanel.Create(const AGrid: TControl);
begin
  inherited Create;

  FHeight := TDatabaseGridDefault.RowPanelHeight;
  FOptions := TDatabaseGridDefault.RowPanelOptions;
  FSign := TDatabaseGridDefault.RowPanelSign;

  FControl := TDatabaseGridRowPanelControl.Create(AGrid);
  FControl.Name := DATABASE_GRID_ROW_PANEL_CONTROL_NAME;
  FControl.Stored := False;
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
  LTabStop: IControl;
begin
  if Assigned(FActiveControl) and FActiveControl.CanFocus and FActiveControl.ParentedVisible and FActiveControl.AbsoluteEnabled then
  begin
    FActiveControl.SetFocus;

    Exit(True);
  end;

  LTabStop := FControl.GetTabList.FindNextTabStop(nil, True, False);

  Result := Assigned(LTabStop);

  if Result then
    LTabStop.SetFocus;
end;

function TDatabaseGridRowPanel.IsFocused: Boolean;
begin
  Result := FControl.ContainsFocus;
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

procedure TDatabaseGridRowPanel.SetActiveControl(const AValue: TControl);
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
  RegisterFmxClasses([TDatabaseGridRowPanelControl]);

end.
