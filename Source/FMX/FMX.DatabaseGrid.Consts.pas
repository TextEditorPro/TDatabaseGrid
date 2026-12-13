unit FMX.DatabaseGrid.Consts;

interface

uses
  System.UITypes, FMX.DatabaseGrid.Types;

const
  DATABASE_GRID_BUFFER_GROW_ROW_COUNT = 256;
  DATABASE_GRID_COLUMN_MOVE_ALPHA = 224;
  DATABASE_GRID_DRAG_SCROLL_INTERVAL = 50;
  DATABASE_GRID_FILTER_POPUP_MAX_ROW_COUNT = 20;
  DATABASE_GRID_IMAGE_SIZE = 16;
  DATABASE_GRID_MAX_BUFFERED_ROW_COUNT = 512;
  DATABASE_GRID_MAX_BUFFER_GROW_ROW_COUNT = 1 shl 20;
  DATABASE_GRID_MAX_BUFFER_MOVE_COUNT = 1 shl 26;
  DATABASE_GRID_MAX_SCROLL_RANGE = High(Smallint);
  DATABASE_GRID_MOUSE_SCROLL_INTERVAL = 100;
  DATABASE_GRID_SORT_NUMBER_FONT_SIZE = 7;
  DATABASE_GRID_ZOOM_PERCENTAGES: array [0..13] of Integer = (50, 67, 75, 80, 90, 100, 110, 125, 150, 175, 200, 250, 300, 400);

type
  TCharacters = record
  const
    Space = #32;
    CtrlBackspace = #127;
  end;

  TControlCharacters = record
  const
    Backspace = #8;
    Bell = #7;
    CarriageReturn = #13;
    EndOfText = #3;
    Escape = #27;
    FormFeed = #12;
    Linefeed = #10;
    Null = #0;
    ShiftOut = #14;
    StartOfHeading = #1;
    Tab = #9;
    UnitSeparator = #31;
    VerticalTab = #11;
  end;

  TDatabaseGridButton = record
  const
    GlyphPercent = 75;
    HotAlpha = 24;
    PressedAlpha = 48;
  end;

  TDatabaseGridCaption = record
  const
    PartSeparator = '|';
    PartTextSeparator = ' - ';
  end;

  TDatabaseGridColor = record
  const
    Border = TAlphaColor($FFB4B4B4);
    ButtonFace = TAlphaColor($FFF0F0F0);
    ButtonShadow = TAlphaColor($FFA0A0A0);
    CurrentRowBackground = TAlphaColor($FFE6F0FA);
    DesignHandle = TAlphaColor($FF78AEE8);
    DesignHandleBorder = TAlphaColor($FF2D6BB5);
    GrayText = TAlphaColor($FF6D6D6D);
    GroupRowBackground = TAlphaColor($FFF5F5F5);
    GroupRowLine = TAlphaColor($FFDADADA);
    Highlight = TAlphaColor($FF0078D7);
    MediumGray = TAlphaColor($FFA0A0A4);
    ReadOnlyBackground = TAlphaColor($FFF4F4F4);
    SearchMatchBackground = TAlphaColor($FFFFF080);
    SearchPanelBackgroundFocused = TAlphaColor($FFCAE8FF);
    SearchPanelBorder = TAlphaColor($FFD5D5D5);
    SearchPanelClearGlyph = TAlphaColor($FFDE4920);
    SearchPanelFilterBackground = TAlphaColor($FFFFF8C8);
    SelectionBackground = TAlphaColor($FFCCE8FF);
    SelectionBackgroundUnfocused = TAlphaColor($FFE5E5E5);
    TitleBackgroundPressed = TAlphaColor($FFDADADA);
    TitleBackgroundSorted = TAlphaColor($FFE3ECF4);
  end;

  TDatabaseGridDefault = record
  const
    AutoSizeRowCount = 100;
    ColumnFilterOptions = [cfoShowFilterIcon, cfoDropDownShadow, cfoDropDownSizeable, cfoShowValueList];
    ColumnOptions = [coAutoFit, coFilterValueList, coSearch];
    ColumnWidth = 100;
    DoubleClickTime = 500;
    DropDownRowCount = 12;
    Height = 120;
    IndicatorOptions = [ioShowRowIndicator];
    Options = [dgoAlwaysShowSelection, dgoSortMarking, dgoShowHints, dgoColumnMove, dgoColumnResize];
    RowPanelHeight = 120;
    RowPanelOptions = [rpoParentPopupMenu];
    RowPanelSign = rpsPlusMinus;
    SearchPanelFilterDelay = 300;
    SearchPanelItemWidth = 100;
    SearchPanelOptions = [spoShowRefreshButton];
    TitleMaxLineCount = 3;
    TitleMenuHiddenCommands = [tmcExport, tmcRestoreDefaultLayout, tmcSearchColumns, tmcShowColumns];
    TitleMenuOptions = [tmoShowDropDownSign, tmoTitleButton];
    TitleOptions = [toButton];
    ValueListLimit = 500;
    Width = 320;
    ZoomPercentage = 100;
  end;

  TDatabaseGridSize = record
  const
    Arrow = 4;
    CellPadding = 3;
    CheckBox = 13;
    ColumnDropLineWidth = 2;
    ColumnMoveThreshold = 4;
    ColumnResizeMargin = 3;
    DesignHandle = 7;
    DesignLink = 28;
    DesignLinkImage = 24;
    DesignLinkMargin = 4;
    EditButtonWidth = 17;
    FilterButtonPadding = 2;
    FilterButtonWidth = 18;
    FilterIconPadding = 0;
    FilterPopupHeight = 360;
    FilterPopupSizingMargin = 5;
    FilterPopupWidth = 240;
    GroupLevelWidth = 16;
    GroupRowExtraHeight = 2;
    HorizontalScrollStep = 20;
    ImageTextSpacing = 6;
    MaxAutoColumnWidth = 300;
    MenuSeparatorHeight = 5;
    MinColumnWidth = 8;
    MouseScrollIndicator = 28;
    RowIndicatorWidth = 12;
    RowPadding = 2;
    RowPanelGripWidth = 24;
    RowPanelSignWidth = 18;
    RowPanelSizingBarHeight = 8;
    SearchPanelControlPadding = 4;
    SearchPanelPadding = 3;
    SearchPanelSpacing = 4;
    SortMarkerWidth = 14;
    TitlePadding = 3;
  end;

implementation

end.
