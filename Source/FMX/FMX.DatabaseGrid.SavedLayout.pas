unit FMX.DatabaseGrid.SavedLayout;

interface

uses
  System.IniFiles, FMX.DatabaseGrid.Types;

type
  TDatabaseGridSavedColumn = record
    FieldName: string;
    Index: Integer;
    Search: Boolean;
    SortIndex: Integer;
    SortMarker: TDatabaseGridSortMarker;
    Visible: Boolean;
    Width: Integer;
  end;

  TDatabaseGridSavedLayout = record
    AutoFitColumns: Boolean;
    Columns: TArray<TDatabaseGridSavedColumn>;
    FilterOnTyping: Boolean;
    HasOptions: Boolean;
  end;

function IsDatabaseGridColumnVisible(const AIniFile: TCustomIniFile; const ASection, AGridName, AFieldName: string;
  const ADefault: Boolean = True): Boolean;
function ReadDatabaseGridLayout(const AIniFile: TCustomIniFile; const ASection, AGridName: string;
  out ALayout: TDatabaseGridSavedLayout): Boolean;
procedure EraseDatabaseGridLayout(const AIniFile: TCustomIniFile; const ASection, AGridName: string);
procedure WriteDatabaseGridLayout(const AIniFile: TCustomIniFile; const ASection, AGridName: string;
  const ALayout: TDatabaseGridSavedLayout);

implementation

uses
  System.Classes, System.Math, System.SysUtils;

const
  PART_INDEX = 0;
  PART_WIDTH = 1;
  PART_SORT_MARKER = 2;
  PART_VISIBLE = 3;
  PART_SORT_INDEX = 4;
  PART_SEARCH = 5;
  PART_WRAPPER_SEARCH = 9;
  PART_SEPARATOR = ',';
  NAME_SEPARATOR = '.';

function GetPart(const AParts: TArray<string>; const AIndex, ADefault: Integer): Integer;
begin
  if AIndex > High(AParts) then
    Exit(ADefault);

  Result := StrToIntDef(Trim(AParts[AIndex]), ADefault);
end;

function TryParseColumn(const AFieldName, AValue: string; out AColumn: TDatabaseGridSavedColumn): Boolean;
var
  LParts: TArray<string>;
begin
  AColumn := Default(TDatabaseGridSavedColumn);
  LParts := AValue.Split([PART_SEPARATOR]);

  if Length(LParts) <= PART_VISIBLE then
    Exit(False);

  AColumn.FieldName := AFieldName;
  AColumn.Index := GetPart(LParts, PART_INDEX, 0);
  AColumn.Width := GetPart(LParts, PART_WIDTH, 0);
  AColumn.SortMarker := TDatabaseGridSortMarker(EnsureRange(GetPart(LParts, PART_SORT_MARKER, 0), Ord(Low(TDatabaseGridSortMarker)),
    Ord(High(TDatabaseGridSortMarker))));
  AColumn.Visible := GetPart(LParts, PART_VISIBLE, 1) <> 0;
  AColumn.SortIndex := GetPart(LParts, PART_SORT_INDEX, 0);
  AColumn.Search := GetPart(LParts, if Length(LParts) > PART_WRAPPER_SEARCH then PART_WRAPPER_SEARCH else PART_SEARCH, 1) <> 0;

  Result := True;
end;

function IsDatabaseGridColumnVisible(const AIniFile: TCustomIniFile; const ASection, AGridName, AFieldName: string;
  const ADefault: Boolean = True): Boolean;
var
  LColumn: TDatabaseGridSavedColumn;
begin
  if TryParseColumn(AFieldName, AIniFile.ReadString(ASection, AGridName + NAME_SEPARATOR + AFieldName, ''), LColumn) then
    Result := LColumn.Visible
  else
    Result := ADefault;
end;

function ReadDatabaseGridLayout(const AIniFile: TCustomIniFile; const ASection, AGridName: string;
  out ALayout: TDatabaseGridSavedLayout): Boolean;
var
  LColumn: TDatabaseGridSavedColumn;
  LIdents: TStringList;
  LParts: TArray<string>;
  LPrefix: string;
begin
  ALayout := Default(TDatabaseGridSavedLayout);
  LPrefix := AGridName + NAME_SEPARATOR;

  LIdents := TStringList.Create;
  try
    AIniFile.ReadSection(ASection, LIdents);

    for var LIndex := 0 to LIdents.Count - 1 do
    if SameText(LIdents[LIndex], AGridName) then
    begin
      LParts := AIniFile.ReadString(ASection, LIdents[LIndex], '').Split([PART_SEPARATOR]);

      ALayout.AutoFitColumns := GetPart(LParts, 0, 0) <> 0;
      ALayout.FilterOnTyping := GetPart(LParts, 1, 0) <> 0;
      ALayout.HasOptions := Length(LParts) >= 2;
    end
    else
    if LIdents[LIndex].StartsWith(LPrefix, True) and
      TryParseColumn(LIdents[LIndex].Substring(LPrefix.Length), AIniFile.ReadString(ASection, LIdents[LIndex], ''), LColumn) then
      ALayout.Columns := ALayout.Columns + [LColumn];
  finally
    LIdents.Free;
  end;

  Result := Length(ALayout.Columns) > 0;
end;

procedure EraseDatabaseGridLayout(const AIniFile: TCustomIniFile; const ASection, AGridName: string);
var
  LIdents: TStringList;
  LPrefix: string;
begin
  LPrefix := AGridName + NAME_SEPARATOR;

  LIdents := TStringList.Create;
  try
    AIniFile.ReadSection(ASection, LIdents);

    for var LIndex := 0 to LIdents.Count - 1 do
    if SameText(LIdents[LIndex], AGridName) or LIdents[LIndex].StartsWith(LPrefix, True) then
      AIniFile.DeleteKey(ASection, LIdents[LIndex]);
  finally
    LIdents.Free;
  end;
end;

procedure WriteDatabaseGridLayout(const AIniFile: TCustomIniFile; const ASection, AGridName: string;
  const ALayout: TDatabaseGridSavedLayout);
var
  LColumn: TDatabaseGridSavedColumn;
begin
  EraseDatabaseGridLayout(AIniFile, ASection, AGridName);

  if ALayout.HasOptions then
    AIniFile.WriteString(ASection, AGridName, Ord(ALayout.AutoFitColumns).ToString + PART_SEPARATOR +
      Ord(ALayout.FilterOnTyping).ToString);

  for var LIndex := 0 to High(ALayout.Columns) do
  begin
    LColumn := ALayout.Columns[LIndex];

    AIniFile.WriteString(ASection, AGridName + NAME_SEPARATOR + LColumn.FieldName, string.Join(PART_SEPARATOR, [LColumn.Index.ToString,
      LColumn.Width.ToString, Ord(LColumn.SortMarker).ToString, Ord(LColumn.Visible).ToString, LColumn.SortIndex.ToString,
      Ord(LColumn.Search).ToString]));
  end;
end;

end.
