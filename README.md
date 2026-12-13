# TDatabaseGrid

A data-aware grid control for Delphi VCL/FMX.

The development environment is RAD Studio 13+, older Delphi versions are not supported.

![TDatabaseGrid showing a screenshot](https://github.com/TextEditorPro/TDatabaseGrid/blob/main/Assetts/screenshot.png)

## Features

- Background text
- Border
  - Colored edges
- Cell editing
  - Cell mode with block selection, cut, copy, paste and delete
  - Editors: check box, date, date and time, time, ellipsis button, lookup, memo, pick list and text
  - Enter as Tab
  - Number cells accept only the characters of the field and one decimal separator
  - Read-only columns
  - Record delete confirmation
- Check box row selection
  - Multi-select with Ctrl and Shift
  - Dragging scrolls and selects
  - Events for allowing the selection of a row and for a custom select all
- Clipboard copy (TSV, HTML and XML Spreadsheet)
- Colors
  - Column color
  - VCL style support
  - FMX style support
  - AlphaSkins support
- Column auto-fit
- Column filters
  - Value list
  - Equals, contains, begins with, ends with, greater, less, between, empty and their opposites
  - Popup menu: sort ascending, sort descending, clear sort, clear column filter and clear all column filters
- Column images and image values
- Column move
- Column resize
- Column show or hide dialog
- Data grouping
  - Multiple levels
  - Group row images and custom drawing
- Design-time column selection
- Draw events for cells, footer cells and group rows
- Export (TXT, CSV, HTML, JSON, RTF and XLSX)
  - A dataset that has not fetched all of its rows is exported through a forward-only copy of the query
- Filtering by the application (`OnApplyFilter`)
- Footer
  - Count, sum and average values
- Hints for cut cell text
- Indicator
  - Row indicator and check boxes
  - Edit and insert state
  - Title menu: auto-fit columns, export, filter on typing, jump to column, restore default layout, search columns, selection,
    show or hide columns and zoom
- Jump to column
- Layout saving and restoring
  - Column order, width, visibility, sort markers and search columns
  - INI file or registry (`TCustomIniFile`), readable without the form
  - Restore default layout
- Memo text
- Middle-click autoscroll
- Record moving by dragging the indicator
- Row panel
  - A panel with any controls under the current row
  - Plus/minus or chevron sign
  - Resize
- Scrolling without moving the current record
- Search panel
  - Combo box items with default item
  - Filter on typing
  - Highlight matches
  - Highlight on focus
  - Filter indication
  - Refresh button
  - Clear resets the combo box items
  - Search columns
  - Numbers match from the start
  - Rows that always stay visible
- Sort marking
  - Multiple columns
- Text overflow
- Titles
  - Multi-level titles (`|` in the caption)
  - Sub captions
  - Title buttons and images
  - Word wrap
- Vertical lines
  - Extended and faded
- Zoom

## Supports

- AlphaSkins (native) - https://www.alphaskins.com/
- Devart Data Access Components (IBDAC, UniDAC, ...) - https://www.devart.com/dac.html
- JEDI Visual Component Library (TJvMemoryData) - https://github.com/project-jedi/jvcl

## Defines

- [DatabaseGrid.Defines.inc](Source/DatabaseGrid.Defines.inc)
  - `ALPHASKINS` - native AlphaSkins support
  - `DATABASE_GRID_VCL_STYLES` - the colors follow the active VCL style and the scroll bars are styled

## Dataset features

The grid sorts a dataset through a dataset features class. Filters, column filter value lists and footer values work without
one, but a features class can do them on the server instead. Add the unit of your dataset to a uses clause of the project:

- `DatabaseGrid.DataSetFeatures.ClientDataSet` - TClientDataSet
- `DatabaseGrid.DataSetFeatures.DAC` - Devart DAC datasets: sorting, column filter value lists and footer values on the server
- `DatabaseGrid.DataSetFeatures.IBDAC` - IBDAC datasets (Firebird, InterBase): as DAC, plus search and column filters on the
  server
- `DatabaseGrid.DataSetFeatures.JvMemoryData` - JVCL TJvMemoryData: sorting in memory, with one direction for all sort columns

The FMX units have the same names with an `FMX.` prefix (`FMX.DatabaseGrid.DataSetFeatures.IBDAC`).

A DAC dataset that has not fetched all of its rows is sorted and filtered on the server: the grid adds an ORDER BY and a WHERE
to the SQL and reopens the query, which fetches only the first rows. A dataset that has fetched all of its rows is sorted
and filtered in memory. Some queries are always sorted or filtered in memory:

- Sorting: queries with a row limit (FIRST, SKIP, ROWS, OFFSET, FETCH), datasets with pending cached updates, and sorting by
  calculated, lookup or BLOB fields
- Filtering: the above, plus lookup and calculated fields. Expression columns of a plain query are filtered in memory too.

Queries with a common table expression or a derived table are filtered with a WHERE in the outer select, where a column is
referred to by its expression in the select list. A union is wrapped: `SELECT * FROM (<the query>) WHERE ...`, with the
ORDER BY of the query after it. When the server does not accept the filtered SQL, the grid filters in memory.

While a dataset is sorted or filtered on the server, its SQL contains the ORDER BY and the WHERE of the grid. When the
application assigns new SQL, the grid applies its sorting and filters to it again after the dataset opens.

The application can do the filtering instead of the grid: handle `OnApplyFilter`, which fires before the grid applies the
search text and the column filters, and set `AHandled` to True.

Other datasets: descend from `TDatabaseGridDataSetFeatures` and call `RegisterDatabaseGridDataSetFeatures`. For another SQL
server with Devart DAC, descend from `TDatabaseGridDACDataSetFeatures` and override `TryGetSearchCondition` and
`TryGetColumnFilterCondition`.

## Layout

```pascal
LIniFile := TRegistryIniFile.Create('Software\MyApplication');
try
  ProductGrid.SaveLayout(LIniFile, 'Grids');
  ProductGrid.LoadLayout(LIniFile, 'Grids');
finally
  LIniFile.Free;
end;
```

The layout is saved under the name of the grid, or under the name given as the third parameter. `RestoreDefaultLayout` goes
back to the layout the grid had before the first `LoadLayout`; call `StoreDefaultLayout` to choose that moment yourself.
`IsDatabaseGridColumnVisible` in `DatabaseGrid.SavedLayout` reads the visibility of a column without the form. Widths are
saved at 100 % scaling.

## Job offers

https://www.linkedin.com/in/lassemarkusrautiainen/

## Donations

https://ko-fi.com/texteditorpro
