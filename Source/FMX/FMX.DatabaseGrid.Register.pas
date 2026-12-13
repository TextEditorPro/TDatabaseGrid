unit FMX.DatabaseGrid.Register;

interface

uses
  System.Classes, DesignIntf, FMX.DatabaseGrid, FMX.DatabaseGrid.Columns, FMX.DatabaseGrid.Design.Editors, FMX.DatabaseGrid.RowPanel;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('DatabaseGrid', [TDatabaseGrid]);
  RegisterNoIcon([TDatabaseGridRowPanelControl]);
  RegisterComponentEditor(TDatabaseGrid, TDatabaseGridComponentEditor);
  RegisterPropertyEditor(TypeInfo(TDatabaseGridColumns), TCustomDatabaseGrid, 'Columns', TDatabaseGridColumnsProperty);
end;

end.
