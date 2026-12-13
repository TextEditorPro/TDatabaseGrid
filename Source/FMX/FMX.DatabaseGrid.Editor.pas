unit FMX.DatabaseGrid.Editor;

interface

uses
  System.Classes, System.Types, System.UITypes, FMX.Controls, FMX.Edit, FMX.Graphics, FMX.Types;

type
  TDatabaseGridEditorCharEvent = function(const AKey: Char): Boolean of object;
  TDatabaseGridEditorKeyEvent = procedure(var AKey: Word; const AShift: TShiftState) of object;
  TDatabaseGridEditorModifyEvent = function: Boolean of object;

  TDatabaseGridEditor = class(TCustomEdit)
  strict private
    FBackgroundColor: TAlphaColor;
    FLeftMargin: Integer;
    FModified: Boolean;
    FOnBeginModify: TDatabaseGridEditorModifyEvent;
    FOnChange: TNotifyEvent;
    FOnKeyCommand: TDatabaseGridEditorKeyEvent;
    FOnValidateChar: TDatabaseGridEditorCharEvent;
    FRightMargin: Integer;
    FSettingText: Boolean;
    function BeginModify: Boolean;
    function GetAlignment: TAlignment;
    function IsModifyingKey(const AKey: Word; const AKeyChar: WideChar; const AShift: TShiftState): Boolean;
    procedure ApplyMargins;
    procedure EditorApplyStyleLookup(ASender: TObject);
    procedure EditorChangeTracking(ASender: TObject);
    procedure SetAlignment(const AValue: TAlignment);
    procedure SetBackgroundColor(const AValue: TAlphaColor);
  protected
    function GetAdjustType: TAdjustType; override;
    function GetDefaultStyleLookupName: string; override;
    procedure DialogKey(var AKey: Word; AShift: TShiftState); override;
    procedure KeyDown(var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState); override;
    procedure Paint; override;
    procedure SetText(const AValue: string); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure InsertCharacter(const AChar: Char);
    procedure PasteFromClipboard;
    procedure SetMargins(const ALeft, ARight: Integer);
    property Alignment: TAlignment read GetAlignment write SetAlignment;
    property BackgroundColor: TAlphaColor read FBackgroundColor write SetBackgroundColor;
    property Font;
    property FontColor;
    property MaxLength;
    property Modified: Boolean read FModified write FModified;
    property OnBeginModify: TDatabaseGridEditorModifyEvent read FOnBeginModify write FOnBeginModify;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnExit;
    property OnKeyCommand: TDatabaseGridEditorKeyEvent read FOnKeyCommand write FOnKeyCommand;
    property OnValidateChar: TDatabaseGridEditorCharEvent read FOnValidateChar write FOnValidateChar;
  end;

implementation

uses
  FMX.DatabaseGrid.Consts;

constructor TDatabaseGridEditor.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FBackgroundColor := TAlphaColors.White;
  FLeftMargin := 0;
  FRightMargin := 0;

  Stored := False;
  StyledSettings := [];
  TabStop := False;
  Visible := False;

  OnApplyStyleLookup := EditorApplyStyleLookup;
  OnChangeTracking := EditorChangeTracking;
end;

function TDatabaseGridEditor.BeginModify: Boolean;
begin
  Result := not Assigned(FOnBeginModify) or FOnBeginModify;
end;

function TDatabaseGridEditor.GetAdjustType: TAdjustType;
begin
  Result := TAdjustType.None;
end;

function TDatabaseGridEditor.GetAlignment: TAlignment;
begin
  case TextAlign of
    TTextAlign.Center:
      Result := taCenter;
    TTextAlign.Trailing:
      Result := taRightJustify;
  else
    Result := taLeftJustify;
  end;
end;

function TDatabaseGridEditor.GetDefaultStyleLookupName: string;
begin
  Result := 'editstyle';
end;

function TDatabaseGridEditor.IsModifyingKey(const AKey: Word; const AKeyChar: WideChar; const AShift: TShiftState): Boolean;
var
  LControlShift: TShiftState;
begin
  if AKeyChar >= TCharacters.Space then
    Exit(AKeyChar <> TCharacters.CtrlBackspace);

  LControlShift := AShift * [ssCtrl, ssCommand];

  case AKey of
    vkBack:
      Result := True;
    vkDelete:
      Result := LControlShift = [];
    vkInsert:
      Result := AShift * [ssShift, ssCtrl, ssCommand] = [ssShift];
    vkV, vkX, vkY, vkZ:
      Result := LControlShift <> [];
  else
    Result := False;
  end;
end;

procedure TDatabaseGridEditor.ApplyMargins;
var
  LContent: TFmxObject;
begin
  LContent := FindStyleResource('content');

  if LContent is TControl then
    TControl(LContent).Margins.Rect := TRectF.Create(FLeftMargin, 0, FRightMargin, 0);
end;

procedure TDatabaseGridEditor.DialogKey(var AKey: Word; AShift: TShiftState);
begin
  if AKey = vkTab then
  begin
    if Assigned(FOnKeyCommand) then
      FOnKeyCommand(AKey, AShift);

    AKey := 0;

    Exit;
  end;

  inherited DialogKey(AKey, AShift);
end;

procedure TDatabaseGridEditor.EditorApplyStyleLookup(ASender: TObject);
var
  LBackground, LContent, LObject: TFmxObject;
  LContainsContent: Boolean;
begin
  LBackground := FindStyleResource('background');
  LContent := FindStyleResource('content');

  if LBackground is TControl then
  begin
    LContainsContent := False;
    LObject := LContent;

    while Assigned(LObject) do
    begin
      if LObject = LBackground then
      begin
        LContainsContent := True;

        Break;
      end;

      LObject := LObject.Parent;
    end;

    if not LContainsContent then
      TControl(LBackground).Visible := False;
  end;

  ApplyMargins;
end;

procedure TDatabaseGridEditor.EditorChangeTracking(ASender: TObject);
begin
  if not FSettingText then
    FModified := True;

  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TDatabaseGridEditor.InsertCharacter(const AChar: Char);
var
  LKey: Word;
  LKeyChar: WideChar;
begin
  LKey := 0;
  LKeyChar := AChar;

  KeyDown(LKey, LKeyChar, []);
end;

procedure TDatabaseGridEditor.KeyDown(var AKey: Word; var AKeyChar: WideChar; AShift: TShiftState);
begin
  if (AKey <> 0) and Assigned(FOnKeyCommand) then
  begin
    FOnKeyCommand(AKey, AShift);

    if AKey = 0 then
    begin
      AKeyChar := TControlCharacters.Null;

      Exit;
    end;
  end;

  case AKeyChar of
    TControlCharacters.Tab, TControlCharacters.CarriageReturn, TControlCharacters.Escape, TCharacters.CtrlBackspace:
      AKeyChar := TControlCharacters.Null;
  end;

  if (AKeyChar >= TCharacters.Space) and Assigned(FOnValidateChar) and not FOnValidateChar(AKeyChar) or
    IsModifyingKey(AKey, AKeyChar, AShift) and not BeginModify then
  begin
    AKey := 0;
    AKeyChar := TControlCharacters.Null;

    Exit;
  end;

  if (AKey <> 0) or (AKeyChar <> TControlCharacters.Null) then
    inherited KeyDown(AKey, AKeyChar, AShift);
end;

procedure TDatabaseGridEditor.Paint;
begin
  Canvas.Fill.Kind := TBrushKind.Solid;
  Canvas.Fill.Color := FBackgroundColor;
  Canvas.FillRect(LocalRect, 0, 0, [], AbsoluteOpacity);

  inherited Paint;
end;

procedure TDatabaseGridEditor.PasteFromClipboard;
begin
  if BeginModify then
    inherited PasteFromClipboard;
end;

procedure TDatabaseGridEditor.SetAlignment(const AValue: TAlignment);
begin
  case AValue of
    taCenter:
      TextAlign := TTextAlign.Center;
    taRightJustify:
      TextAlign := TTextAlign.Trailing;
  else
    TextAlign := TTextAlign.Leading;
  end;
end;

procedure TDatabaseGridEditor.SetBackgroundColor(const AValue: TAlphaColor);
begin
  if FBackgroundColor <> AValue then
  begin
    FBackgroundColor := AValue;

    Repaint;
  end;
end;

procedure TDatabaseGridEditor.SetMargins(const ALeft, ARight: Integer);
begin
  if (FLeftMargin = ALeft) and (FRightMargin = ARight) then
    Exit;

  FLeftMargin := ALeft;
  FRightMargin := ARight;

  ApplyMargins;
end;

procedure TDatabaseGridEditor.SetText(const AValue: string);
begin
  FSettingText := True;
  try
    inherited SetText(AValue);
  finally
    FSettingText := False;
  end;

  FModified := False;
end;

end.
