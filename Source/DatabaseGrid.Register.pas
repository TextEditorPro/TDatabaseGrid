unit DatabaseGrid.Register;

interface

uses
  System.Classes, DesignIntf, DatabaseGrid, DatabaseGrid.Columns, DatabaseGrid.Design.Editors, DatabaseGrid.RowPanel;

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
