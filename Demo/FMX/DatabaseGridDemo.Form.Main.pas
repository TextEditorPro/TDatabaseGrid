unit DatabaseGridDemo.Form.Main;

interface

uses
  System.Classes, System.ImageList, System.SysUtils, System.Types, System.UITypes, FMX.Controls, FMX.Controls.Presentation, FMX.Forms,
  FMX.Graphics, FMX.ImgList, FMX.Layouts, FMX.StdCtrls, FMX.Types, DatabaseGridDemo.Frame.Customers,
  DatabaseGridDemo.Frame.DataGrouping, MyControl.ObjectInspector;

type
  TMainForm = class(TForm)
    GlyphCustomers: TGlyph;
    GlyphDarkTheme: TGlyph;
    GlyphDataGrouping: TGlyph;
    PanelMain: TLayout;
    PanelSidebar: TLayout;
    SidebarImageList: TImageList;
    SpeedButtonCustomers: TSpeedButton;
    SpeedButtonDarkTheme: TSpeedButton;
    SpeedButtonDataGrouping: TSpeedButton;
    procedure FormCreate(ASender: TObject);
    procedure SpeedButtonApplyStyleLookup(ASender: TObject);
    procedure SpeedButtonDarkThemeClick(ASender: TObject);
    procedure SpeedButtonViewClick(ASender: TObject);
  strict private
    FFrameCustomers: TFrameCustomers;
    FFrameDataGrouping: TFrameDataGrouping;
    FObjectInspector: TMyObjectInspector;
    FSplitterRight: TSplitter;
    procedure AddSidebarImages;
    procedure CreateFrames;
    procedure CreateInspector;
    procedure CreateRightSplitter;
    procedure InspectObject(const AObject: TComponent);
    procedure UpdateInspectorColors;
  end;

var
  MainForm: TMainForm;

procedure ToggleDarkStyle(const AValue: Boolean);

implementation

{$R *.fmx}

uses
  FMX.Styles, DatabaseGridDemo.Images;

const
  DARK_STYLE_RESOURCE = 'DARKSTYLE';
  DEMO_VIEW_CUSTOMERS = 0;
  DEMO_VIEW_DATA_GROUPING = 1;
  INSPECTOR_DARK_NAME_COLOR = TAlphaColor($FFE0E0E0);
  INSPECTOR_DARK_READ_ONLY_COLOR = TAlphaColor($FF909090);
  INSPECTOR_DARK_VALUE_COLOR = TAlphaColor($FF80B8FF);
  SIDEBAR_CAPTION_OFFSET = 4;

var
  GDarkStyleEnabled: Boolean;

procedure ToggleDarkStyle(const AValue: Boolean);
begin
  if AValue then
  begin
    if not TStyleManager.TrySetStyleFromResource(DARK_STYLE_RESOURCE) then
      Exit;
  end
  else
    TStyleManager.SetStyle(nil);

  GDarkStyleEnabled := AValue;
end;

procedure TMainForm.FormCreate(ASender: TObject);
begin
  AddSidebarImages;
  CreateFrames;
  CreateInspector;
  CreateRightSplitter;

  InspectObject(FFrameCustomers.DatabaseGrid);
end;

procedure TMainForm.AddSidebarImages;
begin
  AddDemoImage(SidebarImageList, 'Customers',
    procedure(ACanvas: TCanvas)
    begin
      DrawDemoRectangle(ACanvas, TRectF.Create(1, 2, 15, 14), TAlphaColor($FF205090), TAlphaColor($FF70B0E0));
      DrawDemoRectangle(ACanvas, TRectF.Create(1, 2, 15, 5), TAlphaColor($FF205090), TAlphaColor($FF205090));
      DrawDemoLine(ACanvas, TPointF.Create(1, 8), TPointF.Create(15, 8), TAlphaColor($FF205090));
      DrawDemoLine(ACanvas, TPointF.Create(1, 11), TPointF.Create(15, 11), TAlphaColor($FF205090));
      DrawDemoLine(ACanvas, TPointF.Create(6, 5), TPointF.Create(6, 14), TAlphaColor($FF205090));
    end);

  AddDemoImage(SidebarImageList, 'DataGrouping',
    procedure(ACanvas: TCanvas)
    begin
      DrawDemoRectangle(ACanvas, TRectF.Create(1, 1, 15, 5), TAlphaColor($FF306020), TAlphaColor($FF80C070));
      DrawDemoRectangle(ACanvas, TRectF.Create(6, 7, 15, 10), TAlphaColor($FF306020), TAlphaColor($FF80C070));
      DrawDemoRectangle(ACanvas, TRectF.Create(6, 12, 15, 15), TAlphaColor($FF306020), TAlphaColor($FF80C070));

      FillDemoRectangle(ACanvas, TRectF.Create(3, 5, 4, 14), TAlphaColor($FF60A850));
      FillDemoRectangle(ACanvas, TRectF.Create(4, 8, 6, 9), TAlphaColor($FF60A850));
      FillDemoRectangle(ACanvas, TRectF.Create(4, 13, 6, 14), TAlphaColor($FF60A850));
    end);

  AddDemoImage(SidebarImageList, 'DarkTheme',
    procedure(ACanvas: TCanvas)
    var
      LState: TCanvasSaveState;
    begin
      DrawDemoEllipse(ACanvas, TRectF.Create(2, 2, 14, 14), TAlphaColor($FF808080), TAlphaColor($FFF0F0F0));

      LState := ACanvas.SaveState;
      try
        ACanvas.IntersectClipRect(TRectF.Create(8, 1, 15, 15));

        DrawDemoEllipse(ACanvas, TRectF.Create(2, 2, 14, 14), TAlphaColor($FF808080), TAlphaColor($FF303030));
      finally
        ACanvas.RestoreState(LState);
      end;

      DrawDemoLine(ACanvas, TPointF.Create(8, 2), TPointF.Create(8, 14), TAlphaColor($FF808080));
    end);
end;

procedure TMainForm.CreateFrames;
begin
  FFrameCustomers := TFrameCustomers.Create(Self);
  FFrameCustomers.Parent := PanelMain;
  FFrameCustomers.LoadDemoData;

  FFrameDataGrouping := TFrameDataGrouping.Create(Self);
  FFrameDataGrouping.Visible := False;
  FFrameDataGrouping.Parent := PanelMain;
  FFrameDataGrouping.LoadDemoData;
end;

procedure TMainForm.CreateInspector;
begin
  FObjectInspector := TMyObjectInspector.Create(Self);
  FObjectInspector.Parent := PanelMain;
  FObjectInspector.Align := TAlignLayout.Right;
  FObjectInspector.Width := 350;

  UpdateInspectorColors;
end;

procedure TMainForm.CreateRightSplitter;
begin
  FSplitterRight := TSplitter.Create(Self);
  FSplitterRight.Parent := PanelMain;
  FSplitterRight.Position.X := FObjectInspector.Position.X - FSplitterRight.Width;
  FSplitterRight.Align := TAlignLayout.Right;
  FSplitterRight.ShowGrip := False;
end;

procedure TMainForm.InspectObject(const AObject: TComponent);
begin
  FObjectInspector.InspectedObject := AObject;
end;

procedure TMainForm.SpeedButtonApplyStyleLookup(ASender: TObject);
var
  LTextObject: TFmxObject;
begin
  LTextObject := (ASender as TSpeedButton).FindStyleResource('text');

  { The caption belongs to the style and sits at the bottom of the button; the margin lifts it to where the VCL demo has it. }
  if LTextObject is TControl then
    TControl(LTextObject).Margins.Bottom := TControl(LTextObject).Margins.Bottom + SIDEBAR_CAPTION_OFFSET;
end;

procedure TMainForm.SpeedButtonDarkThemeClick(ASender: TObject);
var
  LInspectedObject: TObject;
begin
  ToggleDarkStyle(not GDarkStyleEnabled);

  UpdateInspectorColors;

  { The inspector reads its text colors only when it builds the items. }
  LInspectedObject := FObjectInspector.InspectedObject;
  FObjectInspector.InspectedObject := nil;
  FObjectInspector.InspectedObject := LInspectedObject;
end;

procedure TMainForm.SpeedButtonViewClick(ASender: TObject);
var
  LView: Integer;
begin
  LView := (ASender as TSpeedButton).Tag;

  FFrameCustomers.Visible := LView = DEMO_VIEW_CUSTOMERS;
  FFrameDataGrouping.Visible := LView = DEMO_VIEW_DATA_GROUPING;

  if LView = DEMO_VIEW_CUSTOMERS then
    InspectObject(FFrameCustomers.DatabaseGrid)
  else
    InspectObject(FFrameDataGrouping.DatabaseGrid);
end;

procedure TMainForm.UpdateInspectorColors;
begin
  if GDarkStyleEnabled then
  begin
    FObjectInspector.NameTextColor := INSPECTOR_DARK_NAME_COLOR;
    FObjectInspector.ReadOnlyTextColor := INSPECTOR_DARK_READ_ONLY_COLOR;
    FObjectInspector.ValueTextColor := INSPECTOR_DARK_VALUE_COLOR;
  end
  else
  begin
    FObjectInspector.NameTextColor := TAlphaColors.Black;
    FObjectInspector.ReadOnlyTextColor := TAlphaColors.Gray;
    FObjectInspector.ValueTextColor := TAlphaColors.Navy;
  end;
end;

end.
