object MainForm: TMainForm
  Left = 414
  Top = 83
  Caption = 'VisualSubSync'
  ClientHeight = 578
  ClientWidth = 1520
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Microsoft Sans Serif'
  Font.Style = []
  Menu = TntMainMenu1
  Position = poDefault
  OnActivate = TntFormActivate
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnKeyDown = TntFormKeyDown
  OnKeyUp = TntFormKeyUp
  OnMouseWheel = FormMouseWheel
  OnResize = FormResize
  TextHeight = 13
  object Splitter2: TSplitter
    Left = 0
    Top = 225
    Width = 1520
    Height = 4
    Cursor = crVSplit
    Align = alTop
    AutoSnap = False
    Color = clSilver
    MinSize = 40
    ParentColor = False
    ResizeStyle = rsUpdate
    ExplicitWidth = 1067
  end
  object PanelTop: TPanel
    Left = 0
    Top = 0
    Width = 1520
    Height = 225
    Align = alTop
    BevelOuter = bvLowered
    Caption = 'PanelWAV_Video'
    DockSite = True
    FullRepaint = False
    TabOrder = 0
    object SplitterWAVDisplay_Video: TSplitter
      Left = 1314
      Top = 1
      Width = 4
      Height = 223
      Align = alRight
      AutoSnap = False
      Color = clGray
      MinSize = 50
      ParentColor = False
      ResizeStyle = rsUpdate
      Visible = False
      ExplicitLeft = 861
    end
    object SplitterMemoTextPipe: TSplitter
      Left = 251
      Top = 1
      Width = 4
      Height = 223
      AutoSnap = False
      Color = clSilver
      MinSize = 50
      ParentColor = False
      ResizeStyle = rsUpdate
      Visible = False
    end
    object PanelVideo: TPanel
      Left = 1318
      Top = 1
      Width = 201
      Height = 223
      Align = alRight
      BevelOuter = bvNone
      Caption = 'PanelVideo'
      Color = clBlack
      Enabled = False
      FullRepaint = False
      ParentBackground = False
      TabOrder = 0
      Visible = False
      StyleElements = []
      OnDblClick = PanelVideoDblClick
      OnResize = PanelVideoResize
    end
    object PanelWAVDisplay: TPanel
      Left = 255
      Top = 1
      Width = 1059
      Height = 223
      Align = alClient
      BevelOuter = bvNone
      FullRepaint = False
      TabOrder = 1
    end
    object MemoTextPipe: TTntRichEdit
      Left = 1
      Top = 1
      Width = 250
      Height = 223
      Align = alLeft
      Font.Charset = GREEK_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = '@Arial Unicode MS'
      Font.Style = []
      HideSelection = False
      ParentFont = False
      ParentShowHint = False
      PopupMenu = MemoTextPipePopupMenu
      ScrollBars = ssVertical
      ShowHint = False
      TabOrder = 2
      Visible = False
      OnEnter = MemoTextPipeEnter
      OnMouseDown = MemoTextPipeMouseDown
      OnMouseUp = MemoTextPipeMouseUp
      OnSelectionChange = MemoTextPipeSelectionChange
    end
  end
  object StatusBarMainPanel: TPanel
    Left = 0
    Top = 559
    Width = 1520
    Height = 19
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    object StatusBarPanel1: TTntPanel
      Left = 0
      Top = 0
      Width = 250
      Height = 19
      Align = alLeft
      Alignment = taLeftJustify
      BevelOuter = bvLowered
      TabOrder = 0
    end
    object StatusBarPanel2: TTntPanel
      Left = 250
      Top = 0
      Width = 650
      Height = 19
      Align = alClient
      Alignment = taLeftJustify
      BevelOuter = bvLowered
      TabOrder = 1
    end
    object StatusBarPanelTM: TTntPanel
      Left = 900
      Top = 0
      Width = 620
      Height = 19
      Align = alRight
      Alignment = taLeftJustify
      BevelOuter = bvLowered
      ParentShowHint = False
      ShowHint = True
      TabOrder = 2
    end
  end
  object PageControlMain: TPageControl
    Left = 0
    Top = 229
    Width = 1520
    Height = 330
    ActivePage = TabSheetSub
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Microsoft Sans Serif'
    Font.Style = []
    ParentFont = False
    TabOrder = 2
    OnChange = PageControlMainChange
    object TabSheetSub: TTabSheet
      Caption = 'Subtitle'
      object Splitter1: TSplitter
        Left = 0
        Top = 194
        Width = 1512
        Height = 4
        Cursor = crVSplit
        Align = alBottom
        AutoSnap = False
        Color = clSilver
        MinSize = 40
        ParentColor = False
        ResizeStyle = rsUpdate
        OnCanResize = Splitter1CanResize
        ExplicitTop = 312
        ExplicitWidth = 1059
      end
      object PanelMiddle: TPanel
        Left = 0
        Top = 0
        Width = 1512
        Height = 194
        Align = alClient
        BevelOuter = bvNone
        FullRepaint = False
        TabOrder = 0
        object vtvSubsList: TVirtualStringTree
          Left = 0
          Top = 88
          Width = 1512
          Height = 106
          Align = alClient
          Colors.UnfocusedSelectionColor = clGradientInactiveCaption
          DefaultNodeHeight = 20
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Arial'
          Font.Style = []
          Header.AutoSizeIndex = -1
          Header.Height = 16
          Header.MainColumn = -1
          Header.Options = [hoColumnResize, hoDrag]
          Header.PopupMenu = SubListHeaderPopupMenu
          ParentFont = False
          PopupMenu = SubListPopupMenu
          TabOrder = 0
          OnBeforeCellPaint = vtvSubsListBeforeCellPaint
          OnColumnWidthTracking = vtvSubsListHeaderColumnWidthTracking
          OnCompareNodes = vtvSubsListCompareNodes
          OnDblClick = vtvSubsListDblClick
          OnFocusChanged = vtvSubsListFocusChanged
          OnPaintText = vtvSubsListPaintText
          OnHeaderDragged = vtvSubsListHeaderDragged
          Touch.InteractiveGestures = [igPan, igPressAndTap]
          Touch.InteractiveGestureOptions = [igoPanSingleFingerHorizontal, igoPanSingleFingerVertical, igoPanInertia, igoPanGutter, igoParentPassthrough]
          Columns = <>
        end
        object PanelPlaybackControl: TPanel
          Left = 0
          Top = 0
          Width = 1512
          Height = 88
          Align = alTop
          BevelOuter = bvNone
          FullRepaint = False
          TabOrder = 1
          object bttPlay: TSpeedButton
            Left = 4
            Top = 0
            Width = 25
            Height = 25
            Hint = 'Play'
            Caption = 'Play'
            ImageIndex = 4
            ImageName = 'Play'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
            OnClick = ActionPlayExecute
          end
          object bttStop: TSpeedButton
            Left = 28
            Top = 0
            Width = 25
            Height = 25
            Hint = 'Stop'
            Caption = 'Stop'
            ImageIndex = 6
            ImageName = 'stop'
            Images = VirtualImageListSmall
            ParentShowHint = False
            ShowHint = True
            OnClick = ActionStopExecute
          end
          object bttPause: TSpeedButton
            Left = 52
            Top = 0
            Width = 25
            Height = 25
            Hint = 'Pause/Resume'
            Caption = 'Pause'
            ImageIndex = 2
            ImageName = 'pause'
            Images = VirtualImageListSmall
            ParentShowHint = False
            ShowHint = True
            OnClick = ActionPauseExecute
          end
          object bttLoop: TSpeedButton
            Left = 76
            Top = 0
            Width = 25
            Height = 25
            Hint = 'Loop'
            Caption = 'Loop'
            ImageIndex = 0
            ImageName = 'loop'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
            OnClick = ActionLoopExecute
          end
          object bttZoomIn: TSpeedButton
            Left = 201
            Top = 8
            Width = 23
            Height = 25
            Action = ActionZoomIn
            ImageIndex = 7
            ImageName = 'zoom in'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
          end
          object bttZoomOut: TSpeedButton
            Left = 223
            Top = 8
            Width = 23
            Height = 25
            Action = ActionZoomOut
            ImageIndex = 8
            ImageName = 'zoom out'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
          end
          object bttShowHideVideo: TSpeedButton
            Left = 324
            Top = 8
            Width = 23
            Height = 25
            Action = ActionShowHideVideo
            ImageIndex = 14
            ImageName = 'show video'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
          end
          object bttVideoAlwaysOnTop: TSpeedButton
            Left = 350
            Top = 8
            Width = 25
            Height = 25
            Hint = 'Video window always stays on top'
            AllowAllUp = True
            GroupIndex = 99
            ImageIndex = 13
            ImageName = 'not always on top'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
            OnClick = bttVideoAlwaysOnTopClick
          end
          object bttCheckErrors: TSpeedButton
            Left = 651
            Top = 2
            Width = 25
            Height = 25
            Action = ActionCheckErrors
            ImageIndex = 16
            ImageName = 'check errors'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
          end
          object bttPreviousSub: TSpeedButton
            Left = 4
            Top = 24
            Width = 33
            Height = 25
            Hint = 'Play previous subtitle'
            Caption = 'Play previous sub'
            ImageIndex = 5
            ImageName = 'previous'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
            OnClick = ActionPreviousSubExecute
          end
          object bttNextSub: TSpeedButton
            Left = 36
            Top = 24
            Width = 33
            Height = 25
            Hint = 'Play next subtitle'
            Caption = 'Play next sub'
            ImageIndex = 1
            ImageName = 'next'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
            OnClick = ActionNextSubExecute
          end
          object bttZoomSel: TSpeedButton
            Left = 245
            Top = 8
            Width = 23
            Height = 25
            Action = ActionZoomSelection
            ImageIndex = 9
            ImageName = 'zoom selection'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
          end
          object bttZoomAll: TSpeedButton
            Left = 267
            Top = 8
            Width = 23
            Height = 25
            Action = ActionZoomAll
            ImageIndex = 10
            ImageName = 'zoom all'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
          end
          object bttShowSuggestions: TSpeedButton
            Left = 675
            Top = 2
            Width = 25
            Height = 25
            Action = ActionShowSuggestions
            ImageIndex = 17
            ImageName = 'translation memory'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
          end
          object bttWorkingMode: TTntSpeedButton
            Left = 120
            Top = 54
            Width = 49
            Height = 25
            Hint = 'Choose between "Normal" or "Timing" mode'
            AllowAllUp = True
            GroupIndex = 1
            Caption = 'Normal'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -11
            Font.Name = 'Microsoft Sans Serif'
            Font.Style = [fsBold]
            ParentFont = False
            ParentShowHint = False
            ShowHint = True
            OnClick = bttWorkingModeClick
          end
          object bttZoomVertical: TSpeedButton
            Left = 289
            Top = 8
            Width = 23
            Height = 25
            Action = ActionZoomVertical
            ImageIndex = 11
            ImageName = 'zoom vertical'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
          end
          object bttPlayToEnd: TSpeedButton
            Left = 68
            Top = 24
            Width = 33
            Height = 25
            Hint = 'Play to end'
            Caption = 'Play to end'
            ImageIndex = 3
            ImageName = 'play to end'
            Images = VirtualImageListSmall
            ParentShowHint = False
            ShowHint = True
            OnClick = ActionPlayToEndExecute
          end
          object bttShowPreferences: TSpeedButton
            Left = 699
            Top = 2
            Width = 25
            Height = 25
            Action = ActionPreferences
            ImageIndex = 18
            ImageName = 'preferences'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
          end
          object lblVolume: TTntLabel
            Left = 4
            Top = 50
            Width = 39
            Height = 13
            AutoSize = False
            Caption = 'Volume'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -11
            Font.Name = 'Microsoft Sans Serif'
            Font.Style = []
            ParentFont = False
          end
          object bttShowProjectProperties: TSpeedButton
            Left = 723
            Top = 2
            Width = 25
            Height = 25
            Hint = 'Project Properties'
            Action = ActionProjectProperties
            ImageIndex = 19
            ImageName = 'project properties'
            Images = VirtualImageList1
            ParentShowHint = False
            ShowHint = True
          end
          object lblTheme: TTntLabel
            Left = 642
            Top = 36
            Width = 36
            Height = 13
            Caption = 'Theme:'
          end
          object tbVolume: TTntTrackBar
            Left = -4
            Top = 61
            Width = 109
            Height = 25
            Hint = 'Volume'
            Max = 100
            ParentShowHint = False
            PageSize = 10
            Frequency = 10
            Position = 100
            ShowHint = True
            TabOrder = 5
            ThumbLength = 25
            TickStyle = tsNone
            OnChange = tbVolumeChange
          end
          object Panel1: TPanel
            Left = 104
            Top = 0
            Width = 90
            Height = 53
            BevelOuter = bvLowered
            TabOrder = 0
            object lbAutoScroll: TTntLabel
              Left = 7
              Top = 3
              Width = 81
              Height = 13
              AutoSize = False
              Caption = 'Auto-scroll :'
              Color = clBtnFace
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -11
              Font.Name = 'Microsoft Sans Serif'
              Font.Style = []
              ParentColor = False
              ParentFont = False
            end
            object chkAutoScrollSub: TCheckBox
              Left = 6
              Top = 34
              Width = 84
              Height = 17
              Caption = 'Subtitles'
              TabOrder = 0
              OnClick = chkAutoScrollSubClick
            end
            object chkAutoScrollWAVDisp: TTntCheckBox
              Left = 6
              Top = 17
              Width = 84
              Height = 17
              Caption = 'WAV display'
              TabOrder = 1
              OnClick = chkAutoScrollWAVDispClick
            end
          end
          object plCursorPos: TPanel
            Left = 197
            Top = 43
            Width = 150
            Height = 42
            Hint = 'Cursor position'
            BevelOuter = bvLowered
            Caption = '00:00:00.000'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -24
            Font.Name = 'Arial'
            Font.Style = [fsBold]
            ParentFont = False
            ParentShowHint = False
            ShowHint = True
            TabOrder = 1
          end
          object PanelTimeSelView: TPanel
            Left = 378
            Top = -3
            Width = 260
            Height = 85
            BevelOuter = bvLowered
            TabOrder = 2
            object Label1: TLabel
              Left = 6
              Top = 28
              Width = 20
              Height = 13
              Alignment = taRightJustify
              AutoSize = False
              Caption = 'Sel'
            end
            object LabelSelLenght: TLabel
              Left = 184
              Top = 4
              Width = 39
              Height = 13
              Caption = 'Length'
              Enabled = False
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clNavy
              Font.Height = -11
              Font.Name = 'Microsoft Sans Serif'
              Font.Style = [fsBold, fsUnderline]
              ParentFont = False
              OnClick = LabelSelLenghtClick
            end
            object LabelSelEnd: TLabel
              Left = 108
              Top = 4
              Width = 22
              Height = 13
              Caption = 'End'
              Enabled = False
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clNavy
              Font.Height = -11
              Font.Name = 'Microsoft Sans Serif'
              Font.Style = [fsBold, fsUnderline]
              ParentFont = False
              OnClick = LabelSelEndClick
            end
            object LabelSelBegin: TLabel
              Left = 32
              Top = 4
              Width = 32
              Height = 13
              Hint = 'Double click to update begin timing'
              Caption = 'Begin'
              Enabled = False
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clNavy
              Font.Height = -11
              Font.Name = 'Microsoft Sans Serif'
              Font.Style = [fsBold, fsUnderline]
              ParentFont = False
              OnClick = LabelSelBeginClick
            end
            object Label5: TLabel
              Left = 3
              Top = 56
              Width = 23
              Height = 13
              Alignment = taRightJustify
              AutoSize = False
              Caption = 'View'
            end
            object edSelLength: TEdit
              Left = 184
              Top = 24
              Width = 73
              Height = 21
              Hint = 'Selection length'
              TabStop = False
              ParentShowHint = False
              ReadOnly = True
              ShowHint = True
              TabOrder = 0
            end
            object edSelEnd: TEdit
              Left = 108
              Top = 24
              Width = 73
              Height = 21
              Hint = 'Selection end position'
              TabStop = False
              ParentShowHint = False
              ReadOnly = True
              ShowHint = True
              TabOrder = 1
            end
            object edViewBegin: TEdit
              Left = 32
              Top = 53
              Width = 73
              Height = 21
              Hint = 'View start position'
              TabStop = False
              ParentShowHint = False
              ReadOnly = True
              ShowHint = True
              TabOrder = 2
            end
            object edViewEnd: TEdit
              Left = 108
              Top = 53
              Width = 73
              Height = 21
              Hint = 'View end position'
              TabStop = False
              ParentShowHint = False
              ReadOnly = True
              ShowHint = True
              TabOrder = 3
            end
            object edViewLength: TEdit
              Left = 184
              Top = 53
              Width = 73
              Height = 21
              Hint = 'View length'
              TabStop = False
              ParentShowHint = False
              ReadOnly = True
              ShowHint = True
              TabOrder = 4
            end
            object edSelBegin: TEdit
              Left = 32
              Top = 24
              Width = 73
              Height = 21
              Hint = 'Selection start position'
              TabOrder = 5
            end
          end
          object cbTheme: TTntComboBox
            Left = 686
            Top = 32
            Width = 89
            Height = 21
            Style = csDropDownList
            TabOrder = 7
            OnSelect = cbThemeSelect
          end
          object bttStyles: TTntButton
            Left = 644
            Top = 58
            Width = 39
            Height = 25
            Action = ActionStyles
            TabOrder = 3
          end
          object cbStyles: TTntComboBox
            Left = 686
            Top = 60
            Width = 89
            Height = 21
            Style = csDropDownList
            TabOrder = 4
            OnSelect = cbStylesSelect
          end
          object PanelTMTools: TPanel
            Left = 1065
            Top = 0
            Width = 255
            Height = 88
            BevelOuter = bvLowered
            TabOrder = 8
            object cbTMSeries: TTntComboBox
              Left = 5
              Top = 3
              Width = 210
              Height = 21
              Style = csDropDownList
              TabOrder = 0
            end
            object ButtonTMSeriesAdd: TButton
              Left = 220
              Top = 3
              Width = 25
              Height = 22
              Caption = '...'
              TabOrder = 1
            end
          end
          object PageQuickSmartSilentZonePanels: TPageControl
            Left = 777
            Top = 0
            Width = 273
            Height = 87
            ActivePage = TabSheetQuickDelay
            TabOrder = 6
            Visible = False
            OnChange = PageQuickSmartSilentZonePanelsChange
            object TabSheetQuickDelay: TTabSheet
              Caption = 'Quick && Smart Delay'
              object LabelFastShiftDelayNegative: TLabel
                Left = 0
                Top = -1
                Width = 93
                Height = 13
                Caption = 'Negative shift delay'
                Transparent = True
              end
              object bttFastLess200ms: TSpeedButton
                Left = 0
                Top = 13
                Width = 48
                Height = 19
                Action = ActionDelayMoveNegative200
                Caption = '200'
                Glyph.Data = {
                  36010000424D3601000000000000760000002800000013000000100000000100
                  040000000000C0000000C40E0000C40E00001000000000000000000000000000
                  8000008000000080800080000000800080008080000080808000C0C0C0000000
                  FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFFFF
                  FFFFFFF00000FFFFFFFFFFFFFFFFFFF00000FFFFFFFFFFFFFFFFFFF00000FFFF
                  FFF4FFFFFF4FFFF00000FFFFFF44FFFFF44FFFF00000FFFFF424FFFF424FFFF0
                  0000FFFF4224FFF4224FFFF00000FFF42224FF42224FFFF00000FF422224F422
                  224FFFF00000FFF42224FF42224FFFF00000FFFF4224FFF4224FFFF00000FFFF
                  F424FFFF424FFFF00000FFFFFF44FFFFF44FFFF00000FFFFFFF4FFFFFF4FFFF0
                  0000FFFFFFFFFFFFFFFFFFF00000FFFFFFFFFFFFFFFFFFF00000}
                ParentShowHint = False
                ShowHint = True
              end
              object bttFastLess100ms: TSpeedButton
                Left = 50
                Top = 13
                Width = 48
                Height = 19
                Action = ActionDelayMoveNegative100
                Caption = '100'
                Glyph.Data = {
                  36010000424D3601000000000000760000002800000013000000100000000100
                  040000000000C0000000C40E0000C40E00001000000000000000000000000000
                  8000008000000080800080000000800080008080000080808000C0C0C0000000
                  FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFFFF
                  FFFFFFF00000FFFFFFFFFFFFFFFFFFF00000FFFFFFFFFFFFFFFFFFF00000FFFF
                  FFF4FFFFFF4FFFF00000FFFFFF44FFFFF44FFFF00000FFFFF424FFFF424FFFF0
                  0000FFFF4224FFF4224FFFF00000FFF42224FF42224FFFF00000FF422224F422
                  224FFFF00000FFF42224FF42224FFFF00000FFFF4224FFF4224FFFF00000FFFF
                  F424FFFF424FFFF00000FFFFFF44FFFFF44FFFF00000FFFFFFF4FFFFFF4FFFF0
                  0000FFFFFFFFFFFFFFFFFFF00000FFFFFFFFFFFFFFFFFFF00000}
                ParentShowHint = False
                ShowHint = True
              end
              object bttFastLess50ms: TSpeedButton
                Left = 0
                Top = 35
                Width = 48
                Height = 19
                Action = ActionDelayMoveNegative50
                Caption = '50'
                Glyph.Data = {
                  F6000000424DF60000000000000076000000280000000B000000100000000100
                  04000000000080000000C40E0000C40E00001000000000000000000000000000
                  8000008000000080800080000000800080008080000080808000C0C0C0000000
                  FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFFF0
                  0000FFFFFFFFFFF00000FFFFFFF4FFF00000FFFFFF44FFF00000FFFFF424FFF0
                  0000FFFF4224FFF00000FFF42224FFF00000FF422224FFF00000FFF42224FFF0
                  0000FFFF4224FFF00000FFFFF424FFF00000FFFFFF44FFF00000FFFFFFF4FFF0
                  0000FFFFFFFFFFF00000FFFFFFFFFFF00000FFFFFFFFFFF00000}
                ParentShowHint = False
                ShowHint = True
              end
              object bttFastLess10ms: TSpeedButton
                Left = 50
                Top = 35
                Width = 48
                Height = 19
                Action = ActionDelayMoveNegative10
                Caption = '10'
                Glyph.Data = {
                  F6000000424DF60000000000000076000000280000000B000000100000000100
                  04000000000080000000C40E0000C40E00001000000000000000000000000000
                  8000008000000080800080000000800080008080000080808000C0C0C0000000
                  FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFFF0
                  0000FFFFFFFFFFF00000FFFFFFF4FFF00000FFFFFF44FFF00000FFFFF424FFF0
                  0000FFFF4224FFF00000FFF42224FFF00000FF422224FFF00000FFF42224FFF0
                  0000FFFF4224FFF00000FFFFF424FFF00000FFFFFF44FFF00000FFFFFFF4FFF0
                  0000FFFFFFFFFFF00000FFFFFFFFFFF00000FFFFFFFFFFF00000}
                ParentShowHint = False
                ShowHint = True
              end
              object bttFastSmartWavCursor: TSpeedButton
                Left = 108
                Top = 2
                Width = 48
                Height = 29
                Action = ActionDelaySynchToCursor
                Caption = '.'
                Glyph.Data = {
                  36040000424D3604000000000000360000002800000010000000100000000100
                  2000000000000004000000000000000000000000000000000000FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FFFFFF00FF00FF00FF00FF00FF00FF00FFFFFF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FFFFFF00FFFFFF00FF00FF00FF00FF00FFFFFF00FF00FF00FF00FF00FFFF
                  FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
                  FF00FFFFFF00FFFFFF00FFFFFF00DCDCDC00FFFFFF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FFFFFF00FFFFFF00FF00FF00FF00FF00FFFFFF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FFFFFF00FF00FF00FF00FF00FF00FF00FFFFFF00FF00FF00FF00FF00FFFF
                  FF00FF00FF00FF00FF00FF00FF00FFFFFF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FFFF
                  FF00FF00FF00FF00FF00FFFFFF00FFFFFF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FFFF
                  FF00DCDCDC00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
                  FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FF00FF00FF00FF00FFFF
                  FF00FF00FF00FF00FF00FFFFFF00FFFFFF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FFFF
                  FF00FF00FF00FF00FF00FF00FF00FFFFFF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00}
                ParentShowHint = False
                ShowHint = True
              end
              object bttFastMore50ms: TSpeedButton
                Left = 163
                Top = 35
                Width = 48
                Height = 19
                Action = ActionDelayMovePositive50
                Caption = '50'
                Glyph.Data = {
                  F6000000424DF60000000000000076000000280000000B000000100000000100
                  04000000000080000000C40E0000C40E00001000000000000000000000000000
                  8000008000000080800080000000800080008080000080808000C0C0C0000000
                  FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFFF0
                  0000FFFFFFFFFFF00000FFF4FFFFFFF00000FFF44FFFFFF00000FFF424FFFFF0
                  0000FFF4224FFFF00000FFF42224FFF00000FFF422224FF00000FFF42224FFF0
                  0000FFF4224FFFF00000FFF424FFFFF00000FFF44FFFFFF00000FFF4FFFFFFF0
                  0000FFFFFFFFFFF00000FFFFFFFFFFF00000FFFFFFFFFFF00000}
                ParentShowHint = False
                ShowHint = True
              end
              object bttFastMore100ms: TSpeedButton
                Left = 163
                Top = 13
                Width = 48
                Height = 19
                Action = ActionDelayMovePositive100
                Caption = '100'
                Glyph.Data = {
                  36010000424D3601000000000000760000002800000013000000100000000100
                  040000000000C0000000C40E0000C40E00001000000000000000000000000000
                  8000008000000080800080000000800080008080000080808000C0C0C0000000
                  FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFFFF
                  FFFFFFF00000FFFFFFFFFFFFFFFFFFF00000FFFFFFFFFFFFFFFFFFF00000FFFF
                  4FFFFFF4FFFFFFF00000FFFF44FFFFF44FFFFFF00000FFFF424FFFF424FFFFF0
                  0000FFFF4224FFF4224FFFF00000FFFF42224FF42224FFF00000FFFF422224F4
                  22224FF00000FFFF42224FF42224FFF00000FFFF4224FFF4224FFFF00000FFFF
                  424FFFF424FFFFF00000FFFF44FFFFF44FFFFFF00000FFFF4FFFFFF4FFFFFFF0
                  0000FFFFFFFFFFFFFFFFFFF00000FFFFFFFFFFFFFFFFFFF00000}
                ParentShowHint = False
                ShowHint = True
              end
              object bttFastMore200ms: TSpeedButton
                Left = 217
                Top = 13
                Width = 48
                Height = 19
                Action = ActionDelayMovePositive200
                Caption = '200'
                Glyph.Data = {
                  36010000424D3601000000000000760000002800000013000000100000000100
                  040000000000C0000000C40E0000C40E00001000000000000000000000000000
                  8000008000000080800080000000800080008080000080808000C0C0C0000000
                  FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFFFF
                  FFFFFFF00000FFFFFFFFFFFFFFFFFFF00000FFFFFFFFFFFFFFFFFFF00000FFFF
                  4FFFFFF4FFFFFFF00000FFFF44FFFFF44FFFFFF00000FFFF424FFFF424FFFFF0
                  0000FFFF4224FFF4224FFFF00000FFFF42224FF42224FFF00000FFFF422224F4
                  22224FF00000FFFF42224FF42224FFF00000FFFF4224FFF4224FFFF00000FFFF
                  424FFFF424FFFFF00000FFFF44FFFFF44FFFFFF00000FFFF4FFFFFF4FFFFFFF0
                  0000FFFFFFFFFFFFFFFFFFF00000FFFFFFFFFFFFFFFFFFF00000}
                ParentShowHint = False
                ShowHint = True
              end
              object bttFastMore10ms: TSpeedButton
                Left = 217
                Top = 35
                Width = 48
                Height = 19
                Action = ActionDelayMovePositive10
                Caption = '10'
                Glyph.Data = {
                  F6000000424DF60000000000000076000000280000000B000000100000000100
                  04000000000080000000C40E0000C40E00001000000000000000000000000000
                  8000008000000080800080000000800080008080000080808000C0C0C0000000
                  FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00FFFFFFFFFFF0
                  0000FFFFFFFFFFF00000FFF4FFFFFFF00000FFF44FFFFFF00000FFF424FFFFF0
                  0000FFF4224FFFF00000FFF42224FFF00000FFF422224FF00000FFF42224FFF0
                  0000FFF4224FFFF00000FFF424FFFFF00000FFF44FFFFFF00000FFF4FFFFFFF0
                  0000FFFFFFFFFFF00000FFFFFFFFFFF00000FFFFFFFFFFF00000}
                ParentShowHint = False
                ShowHint = True
              end
              object LabelFastShiftDelayPositive: TLabel
                Left = 163
                Top = -1
                Width = 87
                Height = 13
                Caption = 'Positive shift delay'
                Transparent = True
              end
              object chkFastSmartWavCursor: TTntCheckBox
                Left = 104
                Top = 35
                Width = 56
                Height = 19
                Caption = 'All subs'
                Font.Charset = DEFAULT_CHARSET
                Font.Color = clWindowText
                Font.Height = -11
                Font.Name = 'Microsoft Sans Serif'
                Font.Style = []
                ParentFont = False
                ParentShowHint = False
                ShowHint = True
                TabOrder = 0
              end
            end
            object TabSheetSilentZone: TTabSheet
              Caption = 'Silent Zone'
              ImageIndex = 1
              object TntLabel1: TTntLabel
                Left = 0
                Top = 5
                Width = 19
                Height = 13
                Caption = 'Thr:'
              end
              object TntLabel2: TTntLabel
                Left = 81
                Top = 5
                Width = 20
                Height = 13
                Caption = 'Dur:'
              end
              object SpeedButtonUpQuickSilentZone: TSpeedButton
                Left = 232
                Top = 2
                Width = 24
                Height = 19
                Hint = 'Update silent zones'
                Glyph.Data = {
                  06030000424D060300000000000036000000280000000F0000000F0000000100
                  180000000000D0020000120B0000120B00000000000000000000FF00FF000000
                  0000000000000000000000000000000000000000000000000000000000000000
                  00000000FF00FF000000FF00FF848484C6C6C6C6C6C6C6C6C6C6C6C6C6C6C6C6
                  C6C6C6C6C6C6C6C6C6C6C6C6C6C6C6C6C6000000FF00FF000000FF00FF848484
                  FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6C6C6
                  C6000000FF00FF000000FF00FF848484FFFFFFFFFFFFC6C6C6FFFFFF84000084
                  0000840000840000840000FFFFFFC6C6C6000000FF00FF000000FF00FF848484
                  FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6C6C6
                  C6000000FF00FF000000FF00FF848484FFFFFFFFFFFF84000084000084000084
                  0000840000840000840000FFFFFFC6C6C6000000FF00FF000000FF00FF848484
                  FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6C6C6
                  C6000000FF00FF000000FF00FF848484FFFFFFFFFFFFC6C6C6FFFFFF84000084
                  0000840000840000840000FFFFFFC6C6C6000000FF00FF000000FF00FF848484
                  FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6C6C6
                  C6000000FF00FF000000FF00FF848484FFFFFFFFFFFFC6C6C6FFFFFF84000084
                  0000840000840000840000FFFFFFC6C6C6000000FF00FF000000FF00FF848484
                  FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6C6C6
                  C6000000FF00FF000000FF00FF848484FFFFFFFFFFFF84000084000084000084
                  0000840000FFFFFF000000000000000000000000FF00FF000000FF00FF848484
                  FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6FFFFFFC6C6C6C6C6C6FFFFFF8484
                  84FF00FFFF00FF000000FF00FF848484FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
                  FFFFFFFFFFFFFFFFC6C6C6848484FF00FFFF00FFFF00FF000000FF00FF848484
                  848484848484848484848484848484848484848484848484848484FF00FFFF00
                  FFFF00FFFF00FF000000}
                ParentShowHint = False
                ShowHint = True
                OnClick = SpeedButtonUpQuickSilentZoneClick
              end
              object SpeedButtonGoCurrentSilentZone: TSpeedButton
                Left = 232
                Top = 26
                Width = 24
                Height = 19
                Hint = 'Move cursor to selected silent zone'
                Glyph.Data = {
                  06030000424D060300000000000036000000280000000F0000000F0000000100
                  180000000000D0020000120B0000120B00000000000000000000FF00FFFF00FF
                  FF00FFFF00FFFF00FFFF00FFFF00FFFF00FFFF00FFFF00FFFF00FFFF00FFFF00
                  FFFF00FFFF00FF000000000000000000000000000000000000FF00FFFF00FFFF
                  00FFFF00FFFF00FF000000000000000000000000000000000000000000FFFFFF
                  000000000000000000FF00FFFF00FFFF00FFFF00FFFF00FF000000FFFFFF0000
                  00000000000000000000000000FFFFFF000000000000000000FF00FFFF00FFFF
                  00FFFF00FFFF00FF000000FFFFFF000000000000000000000000000000000000
                  000000000000000000000000000000FF00FF0000000000000000000000000000
                  00000000000000000000000000000000FFFFFF00000000000000000000000000
                  0000000000FFFFFF000000000000000000000000000000000000000000000000
                  FFFFFF000000000000000000C6C6C6000000000000FFFFFF0000000000000000
                  00000000000000000000000000000000FFFFFF000000000000000000C6C6C600
                  0000000000FFFFFF000000000000000000000000000000000000FF00FF000000
                  0000000000000000000000000000000000000000000000000000000000000000
                  00000000FF00FF000000FF00FFFF00FF000000FFFFFF000000000000000000FF
                  00FF000000FFFFFF000000000000000000FF00FFFF00FF000000FF00FFFF00FF
                  000000000000000000000000000000FF00FF0000000000000000000000000000
                  00FF00FFFF00FF000000FF00FFFF00FFFF00FF000000000000000000FF00FFFF
                  00FFFF00FF000000000000000000FF00FFFF00FFFF00FF000000FF00FFFF00FF
                  FF00FF000000FFFFFF000000FF00FFFF00FFFF00FF000000FFFFFF000000FF00
                  FFFF00FFFF00FF000000FF00FFFF00FFFF00FF000000000000000000FF00FFFF
                  00FFFF00FF000000000000000000FF00FFFF00FFFF00FF000000FF00FFFF00FF
                  FF00FFFF00FFFF00FFFF00FFFF00FFFF00FFFF00FFFF00FFFF00FFFF00FFFF00
                  FFFF00FFFF00FF000000}
                ParentShowHint = False
                ShowHint = True
                OnClick = SpeedButtonGoCurrentSilentZoneClick
              end
              object TntLabel3: TTntLabel
                Left = 159
                Top = 5
                Width = 20
                Height = 13
                Caption = 'Min:'
              end
              object edThreshold: TTntEdit
                Left = 25
                Top = 1
                Width = 33
                Height = 21
                Hint = 'Threshold between 0 and 32767'
                ParentShowHint = False
                ShowHint = True
                TabOrder = 0
                Text = '100'
                OnChange = edThresholdChange
              end
              object udThreshold: TTntUpDown
                Left = 58
                Top = 1
                Width = 16
                Height = 21
                Associate = edThreshold
                Max = 32767
                Increment = 10
                Position = 100
                TabOrder = 1
              end
              object edDuration: TTntEdit
                Left = 106
                Top = 1
                Width = 33
                Height = 21
                Hint = 'Minimum duration of the silent zone in ms (100..9999)'
                ParentShowHint = False
                ShowHint = True
                TabOrder = 2
                Text = '500'
                OnChange = edDurationChange
              end
              object udDuration: TTntUpDown
                Left = 139
                Top = 1
                Width = 16
                Height = 21
                Associate = edDuration
                Min = 100
                Max = 9999
                Increment = 100
                Position = 500
                TabOrder = 3
                Thousands = False
              end
              object ComboBoxSilentZone: TComboBox
                Left = 1
                Top = 26
                Width = 230
                Height = 21
                Style = csDropDownList
                TabOrder = 6
                OnSelect = ComboBoxSilentZoneSelect
              end
              object edMinimunBetweenZones: TTntEdit
                Left = 184
                Top = 1
                Width = 30
                Height = 21
                Hint = 'Minimum delay between zones in sec. (0..600)'
                ParentShowHint = False
                ShowHint = True
                TabOrder = 4
                Text = '30'
                OnChange = edMinimunBetweenZonesChange
              end
              object udMinimunBetweenZones: TTntUpDown
                Left = 214
                Top = 1
                Width = 16
                Height = 21
                Associate = edMinimunBetweenZones
                Max = 600
                Increment = 10
                Position = 30
                TabOrder = 5
              end
            end
            object TabSheetSmartDesynch: TTabSheet
              Caption = 'Smart Desynch'
              ImageIndex = 2
              object TntSpeedButtonResynchToolsSetPos: TTntSpeedButton
                Left = 0
                Top = -1
                Width = 226
                Height = 20
                Action = ActionResynchToolsSetPos
                Glyph.Data = {
                  36040000424D3604000000000000360000002800000010000000100000000100
                  2000000000000004000000000000000000000000000000000000FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00B6835C00A4653400A4653400B683
                  5C00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00A4653400E6CEB700E6CEB700A465
                  3400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00A4653400E6CEB700D9AD8600A465
                  3400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00A4653400E6CEB700D9AD8600A465
                  3400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00B6835C00A4653400A4653400A4653400A4653400D9AD8600D9AD8600A465
                  3400A4653400A4653400A4653400B6835C00FF00FF00FF00FF00FF00FF00FF00
                  FF00A4653400E5CCB400DBB79500DBB69400DAB49200DAB39000D9AD8600D8AA
                  8300D7A87F00D7A67D00E0BE9F00A4653400FF00FF00FF00FF00FF00FF00FF00
                  FF00A4653400E8D3C000E7D1BB00E7D1BC00E6CEB700E6CEB700E6CEB700E6CE
                  B700E6CDB600E6CCB500E6CCB600A4653400FF00FF00FF00FF00FF00FF00FF00
                  FF00B6835C00A4653400A4653400A4653400A4653400E6CEB700E6CEB700A465
                  3400A4653400A4653400A4653400B6835C00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00A4653400E6CEB700E6CEB700A465
                  3400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00A4653400E6CEB700E6CEB700A465
                  3400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00A4653400E6CEB700E6CEB700A465
                  3400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00B6835C00A4653400A4653400B683
                  5C00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00}
              end
              object TntSpeedButtonResynchToolsDelPos: TTntSpeedButton
                Left = 0
                Top = 19
                Width = 226
                Height = 20
                Action = ActionResynchToolsDelPos
                Glyph.Data = {
                  36040000424D3604000000000000360000002800000010000000100000000100
                  2000000000000004000000000000000000000000000000000000FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00B6835C00A4653400A4653400A4653400A4653400A4653400A4653400A465
                  3400A4653400A4653400A4653400B6835C00FF00FF00FF00FF00FF00FF00FF00
                  FF00A4653400E5CCB400DBB79500DBB69400DAB49200DAB39000D9AD8600D8AA
                  8300D7A87F00D7A67D00E0BE9F00A4653400FF00FF00FF00FF00FF00FF00FF00
                  FF00A4653400E8D3C000E7D1BB00E7D1BC00E6CEB700E6CEB700E6CEB700E6CE
                  B700E6CDB600E6CCB500E6CCB600A4653400FF00FF00FF00FF00FF00FF00FF00
                  FF00B6835C00A4653400A4653400A4653400A4653400A4653400A4653400A465
                  3400A4653400A4653400A4653400B6835C00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00}
              end
              object TntSpeedButtonResynchToolsReset: TTntSpeedButton
                Left = 0
                Top = 39
                Width = 226
                Height = 20
                Action = ActionResynchToolsReset
                Glyph.Data = {
                  36040000424D3604000000000000360000002800000010000000100000000100
                  2000000000000004000000000000000000000000000000000000FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00E0F0F2001294A3001395A50061B8
                  C200DEEFF200FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00ECF6F7001D99A90050C3D2005BD3E10034B6
                  C7001093A40056B3BF00EBF5F700FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF003AA7B40039B6C6005FD8E70026CADF004ED4
                  E5006DD9E70035B5C5001998A700D9EDF000FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00BCE0E400229EAD006CDAE80010C5DC0003C2DA0003C2
                  DA0015C6DC005BD7E70056C8D6001295A500C0E2E600FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF002BA1B0005ECFDD0046DAED0018D0E70011CBE30007C4
                  DC0003C2DA0003C2DA004CD3E40058CDDC000E92A300E3F2F400FF00FF00FF00
                  FF00FF00FF00E5F3F4001897A7008BEDFB003CE5FC0037E4FB002FDEF60023D7
                  EE0014CDE50004C3DB0003C2DA0056D6E60036B7C60057B4BF00FF00FF00FF00
                  FF00FF00FF00A0CFDA0037B3C2008AEFFD005FEAFD0061EBFD0052E9FD003CE6
                  FD002ADBF30018D0E70010C6DC0049D2E40067D4E2001696A700FF00FF00FF00
                  FF00F8FBFC002846AF001544AD0084EAFB006BECFD0084EFFD006DECFD0052E9
                  FD0044E5FB0065E3F30077DDEB0049C1CF0025A2B1001595A500FF00FF00A0D3
                  DA001495A50030A8BD00284ABB001D38B80061D8F60063EAFD006CEBFD007DEE
                  FD0088EAF80048BFCD000C92A2005CB6C100BFE1E600FDFEFE00FF00FF00A5D6
                  DC000991A1004FC8D80068DCEC00336DC8000D1BAB0062B1D70072DCEA0048BF
                  CD001193A50060B8C300E4F2F400FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF007EB0C20001889C0041BDCD0077DEEB001E6DB2001B4BAA002DA2B00088C9
                  D100EAF5F600FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FDFDFD006A95
                  B1000B5585000B76B2000188A10032AEBE0028A4B400C2E3E700FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0090AFC4000D59
                  8B000F7ABC00107DC1000D5A8A00319CAD00008B9C00D6ECEF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00125684000C72
                  B200107DC1000A6BA90025648E00FDFDFE007DC3CC00ECF6F700FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF001A5C88000A69
                  A6000B6DAB000A518000BBCEDB00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00C4D4DF002565
                  8F001C5D8900B8CCD900FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00}
              end
              object TntSpeedButtonResynchShowHide: TTntSpeedButton
                Left = 232
                Top = 1
                Width = 32
                Height = 58
                Hint = 'Show/Hide deysnch tool window'
                Action = ActionResynchShowHide
                Glyph.Data = {
                  36040000424D3604000000000000360000002800000010000000100000000100
                  2000000000000004000000000000000000000000000000000000FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
                  0000000000000000000000000000000000000000000000000000000000000000
                  00000000000000000000000000000000000000000000FF00FF0084848400FFFF
                  FF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFF
                  FF00C6C6C600FFFFFF00C6C6C600FFFFFF0000000000FF00FF0084848400C6C6
                  C600FFFFFF00C6C6C60000000000C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
                  C600FFFFFF00C6C6C600FFFFFF00C6C6C60000000000FF00FF0084848400FFFF
                  FF00C6C6C600000000000000000000000000C6C6C600FFFFFF00C6C6C600FFFF
                  FF00C6C6C600FFFFFF00C6C6C600FFFFFF0000000000FF00FF0084848400C6C6
                  C600FFFFFF0000000000FFFFFF000000000000000000C6C6C600FFFFFF00C6C6
                  C600FFFFFF00C6C6C600FFFFFF00C6C6C60000000000FF00FF0084848400FFFF
                  FF00C6C6C600FFFFFF00C6C6C600FFFFFF000000000000000000C6C6C600FFFF
                  FF00C6C6C600FFFFFF00C6C6C600FFFFFF0000000000FF00FF0084848400C6C6
                  C600FFFFFF00C6C6C60000000000C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
                  C600FFFFFF00C6C6C600FFFFFF00C6C6C60000000000FF00FF0084848400FFFF
                  FF00C6C6C600000000000000000000000000C6C6C600FFFFFF00C6C6C600FFFF
                  FF00C6C6C600FFFFFF00C6C6C600FFFFFF0000000000FF00FF0084848400C6C6
                  C600FFFFFF0000000000FFFFFF000000000000000000C6C6C600FFFFFF00C6C6
                  C600FFFFFF00C6C6C600FFFFFF00C6C6C60000000000FF00FF0084848400FFFF
                  FF00C6C6C600FFFFFF00C6C6C600FFFFFF000000000000000000C6C6C600FFFF
                  FF00C6C6C600FFFFFF00C6C6C600FFFFFF0000000000FF00FF0084848400C6C6
                  C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
                  C600FFFFFF00C6C6C600FFFFFF00C6C6C60000000000FF00FF00848484000000
                  0000000000000000000000000000000000000000000000000000000000000000
                  00000000000000000000000000000000000000000000FF00FF0084848400FFFF
                  FF00FF000000FF000000FF000000FF000000FF000000FF000000FF000000FF00
                  0000FF000000FFFFFF00FF000000FFFFFF0000000000FF00FF00848484008484
                  8400848484008484840084848400848484008484840084848400848484008484
                  84008484840084848400848484008484840084848400FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
                  FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00}
                ParentShowHint = False
                ShowHint = True
              end
            end
          end
        end
      end
      object PanelBottom: TPanel
        Left = 0
        Top = 198
        Width = 1512
        Height = 104
        Align = alBottom
        BevelOuter = bvNone
        Caption = 'PanelBottom'
        FullRepaint = False
        TabOrder = 1
        object SplitterSubtitleVO: TTntSplitter
          Left = 1108
          Top = 0
          Width = 4
          Height = 104
          Align = alRight
          AutoSnap = False
          Color = clSilver
          ParentColor = False
          ResizeStyle = rsUpdate
          Visible = False
          ExplicitLeft = 655
        end
        object MemoSubtitleText: TTntRichEdit
          Left = 35
          Top = 0
          Width = 1073
          Height = 104
          Align = alClient
          Font.Charset = GREEK_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Microsoft Sans Serif'
          Font.Style = []
          HideSelection = False
          ParentFont = False
          ParentShowHint = False
          PopupMenu = MemoSubPopupMenu
          ScrollBars = ssVertical
          ShowHint = False
          TabOrder = 1
          OnChange = MemoSubtitleTextChange
          OnMouseDown = MemoSubtitleTextMouseDown
          OnSelectionChange = MemoSubtitleTextSelectionChange
        end
        object MemoLinesCounter: TTntRichEdit
          Left = 0
          Top = 0
          Width = 35
          Height = 104
          TabStop = False
          Align = alLeft
          Alignment = taRightJustify
          Font.Charset = GREEK_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Microsoft Sans Serif'
          Font.Style = []
          ParentFont = False
          ReadOnly = True
          TabOrder = 0
        end
        object MemoSubtitleVO: TTntRichEdit
          Left = 1112
          Top = 0
          Width = 400
          Height = 104
          Align = alRight
          Font.Charset = GREEK_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Microsoft Sans Serif'
          Font.Style = []
          HideSelection = False
          ParentFont = False
          ParentShowHint = False
          PopupMenu = MemoSubtitleVOPopupMenu
          ScrollBars = ssVertical
          ShowHint = False
          TabOrder = 2
          Visible = False
          OnEnter = MemoSubtitleVOEnter
          OnMouseDown = MemoSubtitleVOMouseDown
          OnMouseUp = MemoSubtitleVOMouseUp
          OnSelectionChange = MemoSubtitleVOSelectionChange
        end
      end
    end
    object TabSheetWordReference: TTabSheet
      Caption = 'Word Reference'
      ImageIndex = 6
      TabVisible = False
      object SplitterWordReferenceHalf: TSplitter
        Left = 594
        Top = 0
        Width = 4
        Height = 302
        AutoSnap = False
        Color = clSilver
        MinSize = 300
        ParentColor = False
        ResizeStyle = rsUpdate
        OnMoved = SplitterWordReferenceHalfMoved
        ExplicitHeight = 420
      end
      object PanelWordReferenceHalf: TPanel
        Left = 0
        Top = 0
        Width = 594
        Height = 302
        Align = alLeft
        BevelOuter = bvNone
        TabOrder = 0
        object EdgeBrowserWordReference: TEdgeBrowser
          Left = 0
          Top = 0
          Width = 594
          Height = 302
          Align = alClient
          TabOrder = 0
          AllowSingleSignOnUsingOSPrimaryAccount = False
          TargetCompatibleBrowserVersion = '117.0.2045.28'
          UserDataFolder = '%LOCALAPPDATA%\VisualSubSync2\WebView2'
          OnCreateWebViewCompleted = EdgeBrowserWordReferenceCreateWebViewCompleted
          OnNavigationCompleted = EdgeBrowserWordReferenceNavigationCompleted
          OnNewWindowRequested = EdgeBrowserWordReferenceNewWindowRequested
        end
      end
    end
    object TabSheetGlosbe: TTabSheet
      Caption = 'Glosbe'
      TabVisible = False
      object SplitterGlosbeHalf: TSplitter
        Left = 594
        Top = 0
        Width = 4
        Height = 302
        AutoSnap = False
        Color = clSilver
        MinSize = 300
        ParentColor = False
        ResizeStyle = rsUpdate
        OnMoved = SplitterGlosbeHalfMoved
        ExplicitHeight = 420
      end
      object PanelGlosbeHalf: TPanel
        Left = 0
        Top = 0
        Width = 594
        Height = 302
        Align = alLeft
        BevelOuter = bvNone
        TabOrder = 0
        object EdgeBrowserGlosbe: TEdgeBrowser
          Left = 0
          Top = 0
          Width = 594
          Height = 302
          Align = alClient
          TabOrder = 0
          AllowSingleSignOnUsingOSPrimaryAccount = False
          TargetCompatibleBrowserVersion = '117.0.2045.28'
          UserDataFolder = '%LOCALAPPDATA%\VisualSubSync2\WebView2'
          OnCreateWebViewCompleted = EdgeBrowserGlosbeCreateWebViewCompleted
          OnNavigationCompleted = EdgeBrowserGlosbeNavigationCompleted
          OnNewWindowRequested = EdgeBrowserGlosbeNewWindowRequested
        end
      end
    end
    object TabSheetTheFreeDictionary: TTabSheet
      Caption = 'TheFreeDictionary'
      ImageIndex = 5
      TabVisible = False
      object WebBrowserTheFreeDictionary: TWebBrowser
        Left = 0
        Top = 0
        Width = 1492
        Height = 302
        Align = alClient
        TabOrder = 0
        ExplicitWidth = 1295
        ExplicitHeight = 420
        ControlData = {
          4C000000349A0000361F00000000000000000000000000000000000000000000
          000000004C000000000000000000000001000000E0D057007335CF11AE690800
          2B2E12620A000000000000004C0000000114020000000000C000000000000046
          8000000000000000000000000000000000000000000000000000000000000000
          00000000000000000100000000000000000000000000000000000000}
      end
    end
    object TabSheetUrbanDictionary: TTabSheet
      Caption = 'Urban dictionary'
      ImageIndex = 1
      TabVisible = False
      object PanelUrbanDictionaryHalf: TPanel
        Left = 0
        Top = 0
        Width = 594
        Height = 302
        Align = alLeft
        BevelOuter = bvNone
        TabOrder = 0
        object RichEditUrbanDictionary: TTntRichEdit
          Left = 0
          Top = 0
          Width = 594
          Height = 302
          Align = alClient
          Font.Charset = GREEK_CHARSET
          Font.Color = clWindowText
          Font.Height = -11
          Font.Name = 'Microsoft Sans Serif'
          Font.Style = []
          ParentFont = False
          ReadOnly = True
          ScrollBars = ssVertical
          TabOrder = 0
        end
      end
    end
    object TabSheetChatAPI: TTabSheet
      Caption = 'Chat API'
      object SplitterChatAPIHalf: TSplitter
        Left = 594
        Top = 0
        Width = 4
        Height = 302
        AutoSnap = False
        Color = clSilver
        MinSize = 300
        ParentColor = False
        ResizeStyle = rsUpdate
        OnMoved = SplitterChatAPIHalfMoved
        ExplicitHeight = 420
      end
      object PanelChatAPIHalf: TPanel
        Left = 0
        Top = 0
        Width = 594
        Height = 302
        Align = alLeft
        BevelOuter = bvNone
        TabOrder = 0
        object PanelChatAPIToolbar: TPanel
          Left = 0
          Top = 0
          Width = 594
          Height = 41
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 0
          object ComboBoxChatAPIProvider: TComboBox
            Left = 8
            Top = 8
            Width = 150
            Height = 21
            Style = csDropDownList
            ItemIndex = 0
            TabOrder = 0
            Text = 'Claude'
            Items.Strings = (
              'Claude'
              'ChatGPT'
              'Gemini')
          end
          object ButtonAskAI: TTntButton
            Left = 166
            Top = 7
            Width = 180
            Height = 25
            Caption = 'Ask'
            TabOrder = 1
            OnClick = ButtonAskAIClick
          end
        end
        object MemoAIResult: TTntRichEdit
          Left = 0
          Top = 41
          Width = 594
          Height = 261
          Align = alClient
          Font.Charset = GREEK_CHARSET
          Font.Color = clWindowText
          Font.Height = -16
          Font.Name = 'Microsoft Sans Serif'
          Font.Style = []
          HideSelection = False
          ParentFont = False
          ReadOnly = True
          ScrollBars = ssVertical
          TabOrder = 1
        end
      end
    end
    object TabSheetChatAI: TTabSheet
      Caption = 'Chat AI'
      object SplitterChatAIHalf: TSplitter
        Left = 594
        Top = 0
        Width = 4
        Height = 302
        AutoSnap = False
        Color = clSilver
        MinSize = 300
        ParentColor = False
        ResizeStyle = rsUpdate
        OnMoved = SplitterChatAIHalfMoved
        ExplicitHeight = 420
      end
      object PanelChatAIHalf: TPanel
        Left = 0
        Top = 0
        Width = 594
        Height = 302
        Align = alLeft
        BevelOuter = bvNone
        TabOrder = 0
        object PanelChatAIToolbar: TPanel
          Left = 0
          Top = 0
          Width = 594
          Height = 33
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 0
          object ComboBoxChatAIProvider: TComboBox
            Left = 8
            Top = 5
            Width = 150
            Height = 21
            Style = csDropDownList
            ItemIndex = 0
            TabOrder = 0
            Text = 'Claude'
            OnChange = ComboBoxChatAIProviderChange
            Items.Strings = (
              'Claude'
              'ChatGPT'
              'Gemini')
          end
        end
        object EdgeBrowserAI: TEdgeBrowser
          Left = 0
          Top = 33
          Width = 594
          Height = 269
          Align = alClient
          TabOrder = 1
          AllowSingleSignOnUsingOSPrimaryAccount = False
          TargetCompatibleBrowserVersion = '117.0.2045.28'
          UserDataFolder = '%LOCALAPPDATA%\VisualSubSync2\WebView2'
          OnCreateWebViewCompleted = EdgeBrowserAICreateWebViewCompleted
          OnNavigationCompleted = EdgeBrowserAINavigationCompleted
        end
      end
    end
  end
  object TntMainMenu1: TTntMainMenu
    Left = 8
    Top = 8
    object MenuItemFile: TTntMenuItem
      Caption = 'File'
      SubMenuImages = ImageList1
      object MenuItemNewProject: TTntMenuItem
        Action = ActionNewProject
        Caption = 'New Project...'
      end
      object MenuItemOpenProject: TTntMenuItem
        Action = ActionOpenProject
        Caption = 'Open Project...'
      end
      object MenuItemOpenRecentRoot: TTntMenuItem
        AutoHotkeys = maManual
        Caption = 'Open Recent'
      end
      object Reload1: TTntMenuItem
        Action = ActionReload
      end
      object MenuItemClose: TTntMenuItem
        Action = ActionClose
      end
      object N1: TTntMenuItem
        Caption = '-'
      end
      object MenuItemProjectProperties: TTntMenuItem
        Action = ActionProjectProperties
        Caption = 'Project Properties...'
      end
      object MenuItemOpenProjectFolder: TTntMenuItem
        Action = ActionOpenProjectFolder
      end
      object N4: TTntMenuItem
        Caption = '-'
      end
      object MenuItemSave: TTntMenuItem
        Action = ActionSave
      end
      object MenuItemSaveAs: TTntMenuItem
        Action = ActionSaveAs
        Caption = 'Save As...'
      end
      object tntmntmZipSubtitle1: TTntMenuItem
        Action = ActionZipSubtitle
      end
      object MenuItemTranslationTemplate: TTntMenuItem
        Action = ActionTranslationTemplate
        Caption = 'Translate...'
      end
      object MenuItemExportToWAV: TTntMenuItem
        Action = ActionExportToWAV
        Caption = 'Export to WAV...'
      end
      object N20: TTntMenuItem
        Caption = '-'
      end
      object MenuItemLoadPresets: TTntMenuItem
        Caption = 'Load presets...'
      end
      object MenuSepBeforeTranslationMemory: TTntMenuItem
        Caption = '-'
      end
      object MenuItemTranslationMemory: TTntMenuItem
        Caption = 'Translation Memory'
        object MenuItemTMImport: TTntMenuItem
          Caption = 'Import...'
        end
        object MenuItemTMExport: TTntMenuItem
          Caption = 'Export'
          object MenuItemTMExportAllBase: TTntMenuItem
            Caption = 'TM'
          end
          object MenuItemTMExportNomenclature: TTntMenuItem
            Caption = 'Nomenclature'
          end
          object MenuItemTMExportToponyms: TTntMenuItem
            Caption = 'Toponyms'
          end
          object MenuItemTMExportTerminology: TTntMenuItem
            Caption = 'Terminology/Acronyms'
          end
          object MenuItemTMExportSeries: TTntMenuItem
            Caption = 'Series'
          end
        end
        object MenuItemTMSepHistory: TTntMenuItem
          Caption = '-'
        end
        object MenuItemTMCompletionHistory: TTntMenuItem
          Caption = 'Save to TM History...'
        end
      end
      object N2: TTntMenuItem
        Caption = '-'
      end
      object MenuItemExit: TTntMenuItem
        Action = ActionExit
      end
    end
    object MenuItemEdit: TTntMenuItem
      Caption = 'Edit'
      SubMenuImages = ImageList1
      object Undo2: TTntMenuItem
        Action = ActionUndo
      end
      object Redo1: TTntMenuItem
        Action = ActionRedo
      end
      object N17: TTntMenuItem
        Caption = '-'
      end
      object MenuItemFind: TTntMenuItem
        Action = ActionFind
        Caption = 'Find...'
      end
      object MenuItemFindNext: TTntMenuItem
        Action = ActionFindNext
      end
      object Goto1: TTntMenuItem
        Action = ActionGoto
      end
      object N11: TTntMenuItem
        Caption = '-'
      end
      object Inserttextfile1: TTntMenuItem
        Action = ActionInsertTextFile
      end
      object MenuItemTextPipe: TTntMenuItem
        Caption = 'Text pipe'
        object MenuItemShowHideTextPipe: TTntMenuItem
          Action = ActionShowHideTextPipe
        end
        object MenuItemLoadTextFileInPipe: TTntMenuItem
          Action = ActionLoadTextPipe
        end
        object MenuItemSaveTextPipe: TTntMenuItem
          Action = ActionSaveTextPipeAs
        end
        object MenuItemClearTextPipe: TTntMenuItem
          Action = ActionClearTextPipe
        end
      end
      object DiffFile: TTntMenuItem
        Action = ActionDiffSubFiles
      end
      object N6: TTntMenuItem
        Caption = '-'
      end
      object SubMenuItemErrorChecking: TTntMenuItem
        Caption = 'Error checking'
        ImageIndex = 27
        object Checkerrors1: TTntMenuItem
          Action = ActionCheckErrors
        end
        object MenuItemShowErrorReport: TTntMenuItem
          Action = ActionShowErrorReport
        end
        object MenuItemErrorCheckingPreferences: TTntMenuItem
          Action = ActionErrorPreferences
          Caption = 'Preferences...'
        end
        object N33: TTntMenuItem
          Caption = '-'
        end
        object MenuItemRemoveTextForHi: TTntMenuItem
          Action = ActionRemoveTextForHi
        end
        object MenuItemFixCommonErrors: TTntMenuItem
          Action = ActionFixCommonErrors
        end
        object MenuItemSEFix: TTntMenuItem
          Caption = 'All fix options above'
          ImageIndex = 22
          OnClick = MenuItemSEFixClick
        end
      end
      object SubMenuItemSpellcheck: TTntMenuItem
        Caption = 'Spell check'
        object MenuItemSpellcheck: TTntMenuItem
          Action = ActionSpellCheck
          Caption = 'Spell check...'
        end
        object MenuItemLiveSpellcheck: TTntMenuItem
          Action = ActionLiveSpellCheck
          Checked = True
        end
        object N22: TTntMenuItem
          Caption = '-'
        end
        object N32: TTntMenuItem
          Caption = '-'
        end
        object SubMenuCustomDictionary: TTntMenuItem
          Caption = 'Custom dictionary'
          OnClick = SubMenuCustomDictionaryClick
          object MenuCustomDictionaryCopyToClipboard: TTntMenuItem
            Caption = 'Copy to clipboard'
            OnClick = MenuCustomDictionaryCopyToClipboardClick
          end
          object MenuCustomDictionaryPasteFromClipboard: TTntMenuItem
            Caption = 'Paste from clipboard'
            OnClick = MenuCustomDictionaryPasteFromClipboardClick
          end
          object MenuCustomDictionaryAppendFromClipboard: TTntMenuItem
            Caption = 'Append from clipboard'
            OnClick = MenuCustomDictionaryAppendFromClipboardClick
          end
        end
        object N23: TTntMenuItem
          Caption = '-'
        end
        object MenuItemGetMoreDictionaries: TTntMenuItem
          Caption = 'Get more dictionaries'
          OnClick = MenuItemGetMoreDictionariesClick
        end
      end
      object MenuItemDelay: TTntMenuItem
        Action = ActionDelay
      end
      object MenuItemQuickSmartDelay: TTntMenuItem
        Caption = 'Quick && Smart Delay'
        object MenuItemSynchToCursor: TTntMenuItem
          Action = ActionDelaySynchToCursor
        end
        object N26: TTntMenuItem
          Caption = '-'
        end
        object Movecurrentsubtitleby200Ms1: TTntMenuItem
          Action = ActionDelayMoveNegative200
        end
        object Movecurrentsubtitleby100Ms1: TTntMenuItem
          Action = ActionDelayMoveNegative100
        end
        object Movecurrentsubtitleby50Ms1: TTntMenuItem
          Action = ActionDelayMoveNegative50
        end
        object Movecurrentsubtitleby10Ms1: TTntMenuItem
          Action = ActionDelayMoveNegative10
        end
        object N27: TTntMenuItem
          Caption = '-'
        end
        object Movecurrentsubtitleby10Ms2: TTntMenuItem
          Action = ActionDelayMovePositive10
        end
        object Movecurrentsubtitleby50Ms2: TTntMenuItem
          Action = ActionDelayMovePositive50
        end
        object Movecurrentsubtitleby100Ms2: TTntMenuItem
          Action = ActionDelayMovePositive100
        end
        object Movecurrentsubtitleby200Ms2: TTntMenuItem
          Action = ActionDelayMovePositive200
        end
      end
      object MenuItemSmartDesynch: TTntMenuItem
        Caption = 'Smart desynch tool'
        object MenuItemRTNew: TTntMenuItem
          Action = ActionResynchToolsSetPos
        end
        object MenuItemRTDelete: TTntMenuItem
          Action = ActionResynchToolsDelPos
        end
        object MenuItemRTReset: TTntMenuItem
          Action = ActionResynchToolsReset
        end
        object tntmntmResynchShowHide: TTntMenuItem
          Action = ActionResynchShowHide
          Caption = 'Show/Hide deysnch tool window'
        end
      end
      object MenuItemFpsAdaptation: TTntMenuItem
        Caption = 'Fps adaptation tool'
        object ChangeFpsTrueCinemaToCinema: TTntMenuItem
          Caption = 'Fps Adaptation - 24 fps (True cinema) to 23,976 fps (Cinema)'
          OnClick = ChangeFpsTrueCinemaToCinemaClick
        end
        object ChangeFpsPalToCinema: TTntMenuItem
          Caption = 'Fps Adaptation - 25 fps (Pal) to 23,976 fps (Cinema)'
          OnClick = ChangeFpsPalToCinemaClick
        end
        object ChangeFpsNtscToCinema: TTntMenuItem
          Caption = 'Fps Adaptation - 29,97 fps (Ntsc) to 23,976 fps (Cinema)'
          OnClick = ChangeFpsNtscToCinemaClick
        end
        object ChangeFpsCinemaToTrueCinema: TTntMenuItem
          Caption = 'Fps Adaptation - 23,976 fps (Cinema) to 24 fps (True cinema)'
          OnClick = ChangeFpsCinemaToTrueCinemaClick
        end
        object ChangeFpsPalToTrueCinema: TTntMenuItem
          Caption = 'Fps Adaptation - 25 fps (Pal) to 24 fps (True cinema)'
          OnClick = ChangeFpsPalToTrueCinemaClick
        end
        object ChangeFpsNtscToTrueCinema: TTntMenuItem
          Caption = 'Fps Adaptation - 29,97 fps (Ntsc) to 24 fps (True cinema)'
          OnClick = ChangeFpsNtscToTrueCinemaClick
        end
        object ChangeFpsCinemaToPal: TTntMenuItem
          Caption = 'Fps Adaptation - 23,976 fps (Cinema) to 25 fps (Pal)'
          OnClick = ChangeFpsCinemaToPalClick
        end
        object ChangeFpsTrueCinemaToPal: TTntMenuItem
          Caption = 'Fps Adaptation - 24 fps (True cinema) to 25 fps (Pal)'
          OnClick = ChangeFpsTrueCinemaToPalClick
        end
        object ChangeFpsNtscToPal: TTntMenuItem
          Caption = 'Fps Adaptation - 29,97 fps (Ntsc) to 25 fps (Pal)'
          OnClick = ChangeFpsNtscToPalClick
        end
        object ChangeFpsCinemaToNtsc: TTntMenuItem
          Caption = 'Fps Adaptation - 23,976 fps (Cinema) to 29,97 fps (Ntsc)'
          OnClick = ChangeFpsCinemaToNtscClick
        end
        object ChangeFpsTrueCinemaToNtsc: TTntMenuItem
          Caption = 'Fps Adaptation - 24 fps (True cinema) to 29,97 fps (Ntsc)'
          OnClick = ChangeFpsTrueCinemaToNtscClick
        end
        object ChangeFpsPalToNtsc: TTntMenuItem
          Caption = 'Fps Adaptation - 25 fps (Pal) to 29,97 fps (Ntsc)'
          OnClick = ChangeFpsPalToNtscClick
        end
        object MenuItemKeepDurationIntact: TTntMenuItem
          Caption = 'Keep subtitles length'
          Checked = True
          OnClick = MenuItemKeepDurationIntactClick
        end
      end
      object N5: TTntMenuItem
        Caption = '-'
      end
      object Styles1: TTntMenuItem
        Action = ActionStyles
      end
      object SubMenuItemWebServer: TTntMenuItem
        Caption = 'Web server'
        Enabled = False
        ImageIndex = 25
        object MenuItemStartWebServer: TTntMenuItem
          Caption = 'Start'
          RadioItem = True
          OnClick = MenuItemStartWebServerClick
        end
        object MenuItemStopWebServer: TTntMenuItem
          Caption = 'Stop'
          Checked = True
          RadioItem = True
          OnClick = MenuItemStopWebServerClick
        end
        object N7: TTntMenuItem
          Caption = '-'
        end
        object MenuItemShowSuggestions: TTntMenuItem
          Action = ActionShowSuggestions
        end
      end
      object MenuItemPreferences: TTntMenuItem
        Action = ActionPreferences
        Caption = 'Preferences...'
      end
    end
    object MenuItemView: TTntMenuItem
      Caption = 'View'
      SubMenuImages = ImageList1
      object MenuItemZoomIn: TTntMenuItem
        Action = ActionZoomIn
      end
      object MenuItemZoomOut: TTntMenuItem
        Action = ActionZoomOut
      end
      object MenuItemZoomSelection: TTntMenuItem
        Action = ActionZoomSelection
      end
      object MenuItemZoomAll: TTntMenuItem
        Action = ActionZoomAll
      end
      object MenuItemVerticalScaling: TTntMenuItem
        Action = ActionZoomVertical
      end
      object N25: TTntMenuItem
        Caption = '-'
      end
      object MenuItemShowHideReferenceVO: TTntMenuItem
        Action = ActionToggleVO
      end
      object N3: TTntMenuItem
        Caption = '-'
      end
      object MenuItemShowHideVideo: TTntMenuItem
        Action = ActionShowHideVideo
      end
      object MenuItemSetVideoResolution: TTntMenuItem
        Caption = 'Set Video Resolution'
        Enabled = False
        object MenuItemSetVideoResolutionAdd50Perc: TTntMenuItem
          Caption = 'Full resolution + 50%'
          OnClick = MenuItemSetVideoResolutionAdd50PercClick
        end
        object MenuItemSetVideoResolutionAdd25Perc: TTntMenuItem
          Caption = 'Full resolution + 25%'
          OnClick = MenuItemSetVideoResolutionAdd25PercClick
        end
        object MenuItemSetVideoResolutionNormal: TTntMenuItem
          Caption = 'Full resolution'
          OnClick = MenuItemSetVideoResolutionNormalClick
        end
        object MenuItemSetVideoResolutionTo75Perc: TTntMenuItem
          Caption = 'Resolution to 75% than original'
          OnClick = MenuItemSetVideoResolutionTo75PercClick
        end
        object MenuItemSetVideoResolutionTo50Perc: TTntMenuItem
          Caption = 'Resolution to 50% than original'
          OnClick = MenuItemSetVideoResolutionTo50PercClick
        end
        object MenuItemSetVideoResolutionTo33Perc: TTntMenuItem
          Caption = 'Resolution to 33% than original'
          OnClick = MenuItemSetVideoResolutionTo33PercClick
        end
        object MenuItemSetVideoResolutionTo25Perc: TTntMenuItem
          Caption = 'Resolution to 25% than original'
          OnClick = MenuItemSetVideoResolutionTo25PercClick
        end
      end
      object MenuItemShowHideSceneChange: TTntMenuItem
        Action = ActionShowHideSceneChange
      end
      object MenuShowHideSubtitles: TTntMenuItem
        Action = ActionShowHideSubs
      end
      object MenuItemDetachVideoWindow: TTntMenuItem
        Action = ActionDetachVideo
      end
      object MenuItemShowFrameAtCursor: TTntMenuItem
        Action = ActionShowFrameAtCursor
      end
      object MenuItemShowStartFrame: TTntMenuItem
        Action = ActionShowStartFrame
      end
      object MenuItemShowStopFrame: TTntMenuItem
        Action = ActionShowStopFrame
      end
      object N21: TTntMenuItem
        Caption = '-'
      end
      object Showsilentzones1: TTntMenuItem
        Action = ActionShowSilentZones
      end
      object N14: TTntMenuItem
        Caption = '-'
      end
      object ShowHidelogs1: TTntMenuItem
        Action = ActionShowHideLogs
      end
      object N41: TTntMenuItem
        Caption = '-'
      end
      object MenuItemTheme: TTntMenuItem
        Caption = 'Theme'
      end
    end
    object MenuItemPlayback: TTntMenuItem
      Caption = 'Playback'
      SubMenuImages = ImageList1
      object MenuItemPlay: TTntMenuItem
        Action = ActionPlay
      end
      object MenuItemStop: TTntMenuItem
        Action = ActionStop
      end
      object MenuItemPause: TTntMenuItem
        Action = ActionPause
      end
      object MenuItemLoop: TTntMenuItem
        Action = ActionLoop
      end
      object NextSub1: TTntMenuItem
        Action = ActionNextSub
        Caption = 'Next subtitle'
      end
      object PreviousSub1: TTntMenuItem
        Action = ActionPreviousSub
        Caption = 'Previous subtitle'
      end
      object Loopselectionstart1: TTntMenuItem
        Action = ActionLoopSelStart
      end
      object Loopselectionend1: TTntMenuItem
        Action = ActionLoopSelEnd
      end
      object Playselectionstart1: TTntMenuItem
        Action = ActionPlaySelStart
      end
      object Playselectionend1: TTntMenuItem
        Action = ActionPlaySelEnd
      end
      object MenuItemPlayToEnd: TTntMenuItem
        Action = ActionPlayToEnd
      end
      object N12: TTntMenuItem
        Caption = '-'
      end
      object Rate1: TTntMenuItem
        Caption = 'Playback Rate'
        object Setplaybackrateat1001: TTntMenuItem
          Action = ActionSetPlaybackRate100
        end
        object Setplaybackrateat901: TTntMenuItem
          Action = ActionSetPlaybackRate90
        end
        object Setplaybackrateat801: TTntMenuItem
          Action = ActionSetPlaybackRate80
        end
        object Setplaybackrateat701: TTntMenuItem
          Action = ActionSetPlaybackRate70
        end
        object Setplaybackrateat601: TTntMenuItem
          Action = ActionSetPlaybackRate60
        end
      end
      object MenuItemsWaveCorrection: TTntMenuItem
        Caption = 'Wave form correction'
        object MenuItemActionShiftForwardWaveForm: TTntMenuItem
          Action = ActionShiftForwardWaveForm
        end
        object MenuItemActionShiftBackwardWaveForm: TTntMenuItem
          Action = ActionShiftBackwardWaveForm
        end
      end
    end
    object MenuItemTools: TTntMenuItem
      Caption = 'Tools'
      object MenuItemSplitSubtitle: TTntMenuItem
        Caption = 'Split subtitle...'
        OnClick = MenuItemSplitSubtitleClick
      end
    end
    object MenuItemJSTools: TTntMenuItem
      Caption = 'JS Tools'
      SubMenuImages = ImageList1
    end
    object MenuItemHelpRoot: TTntMenuItem
      Caption = '?'
      SubMenuImages = ImageList1
      object MenuItemHelp: TTntMenuItem
        Caption = 'Help'
        ImageIndex = 26
        object MenuItemHelpIndex: TTntMenuItem
          Caption = 'Index'
          OnClick = MenuItemHelpIndexClick
        end
        object MenuItemHelpIndexWAVDisplayControl: TTntMenuItem
          Caption = 'WAV Display Control'
          OnClick = MenuItemHelpIndexWAVDisplayControlClick
        end
      end
      object N8: TTntMenuItem
        Caption = '-'
      end
      object MenuItemCheckUpdates: TTntMenuItem
        Caption = 'Check for updates'
        ImageIndex = 64
        OnClick = MenuItemCheckUpdatesClick
      end
      object N29: TTntMenuItem
        Caption = '-'
      end
      object MenuItemGooglePage: TTntMenuItem
        Caption = 'Google+ page'
        ImageIndex = 53
        OnClick = MenuItemGooglePageClick
      end
      object N31: TTntMenuItem
        Caption = '-'
      end
      object MenuItemAbout: TTntMenuItem
        Caption = 'About'
        OnClick = MenuItemAboutClick
      end
    end
  end
  object TntActionList1: TTntActionList
    Images = ImageList1
    Left = 40
    Top = 8
    object ActionZoomIn: TTntAction
      Tag = 1
      Category = 'Zoom'
      Caption = 'Zoom In'
      Hint = 'Zoom In'
      ImageIndex = 0
      OnExecute = ActionZoomInExecute
    end
    object ActionZoomOut: TTntAction
      Tag = 1
      Category = 'Zoom'
      Caption = 'Zoom Out'
      Hint = 'Zoom Out'
      ImageIndex = 1
      OnExecute = ActionZoomOutExecute
    end
    object ActionZoomSelection: TTntAction
      Tag = 1
      Category = 'Zoom'
      Caption = 'Zoom Selection'
      Hint = 'Zoom Selection'
      ImageIndex = 2
      OnExecute = ActionZoomSelectionExecute
    end
    object ActionZoomAll: TTntAction
      Tag = 1
      Category = 'Zoom'
      Caption = 'Zoom All'
      Hint = 'Zoom All'
      ImageIndex = 3
      OnExecute = ActionZoomAllExecute
    end
    object ActionPlay: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Play'
      Hint = 'Play'
      ImageIndex = 4
      ShortCut = 112
      OnExecute = ActionPlayExecute
    end
    object ActionStop: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Stop'
      Hint = 'Stop'
      ImageIndex = 5
      ShortCut = 27
      OnExecute = ActionStopExecute
    end
    object ActionLoop: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Loop'
      Hint = 'Loop'
      ImageIndex = 6
      ShortCut = 113
      OnExecute = ActionLoopExecute
    end
    object ActionExit: TTntAction
      Caption = 'Exit'
      ImageIndex = 17
      OnExecute = ActionExitExecute
    end
    object ActionNewProject: TTntAction
      Caption = 'New project'
      ImageIndex = 16
      ShortCut = 16462
      OnExecute = ActionNewProjectExecute
    end
    object ActionShowHideVideo: TTntAction
      Tag = 1
      Caption = 'Show/Hide Video'
      Hint = 'Show/Hide Video'
      ImageIndex = 21
      ShortCut = 115
      OnExecute = ActionShowHideVideoExecute
    end
    object ActionOpenProject: TTntAction
      Caption = 'Open Project'
      ImageIndex = 18
      ShortCut = 16463
      OnExecute = ActionOpenProjectExecute
    end
    object ActionFind: TTntAction
      Tag = 1
      Caption = 'Find'
      ImageIndex = 11
      ShortCut = 16454
      OnExecute = ActionFindExecute
    end
    object ActionSave: TTntAction
      Tag = 1
      Caption = 'Save'
      ImageIndex = 15
      ShortCut = 16467
      OnExecute = ActionSaveExecute
    end
    object ActionSaveSelectedAs: TTntAction
      Caption = 'Save selected As'
      ImageIndex = 15
      OnExecute = ActionSaveSelectedAsExecute
    end
    object ActionSaveAs: TTntAction
      Tag = 1
      Caption = 'Save As'
      ImageIndex = 14
      OnExecute = ActionSaveAsExecute
    end
    object ActionProjectProperties: TTntAction
      Tag = 1
      Caption = 'Project Properties'
      ImageIndex = 23
      OnExecute = ActionProjectPropertiesExecute
    end
    object ActionFindNext: TTntAction
      Tag = 1
      Caption = 'Find next'
      ImageIndex = 10
      ShortCut = 114
      OnExecute = ActionFindNextExecute
    end
    object ActionCheckErrors: TTntAction
      Tag = 1
      Caption = 'Check errors'
      Hint = 'Check errors'
      ImageIndex = 19
      OnExecute = ActionCheckErrorsExecute
    end
    object ActionFixCommonErrors: TTntAction
      Tag = 1
      Caption = 'Fix common errors'
      Hint = 'Fix common errors'
      ImageIndex = 22
      OnExecute = ActionFixCommonErrorsExecute
    end
    object ActionRemoveTextForHi: TTntAction
      Tag = 1
      Caption = 'Remove text for hearing impareid'
      Hint = 'Remove text for hearing impareid'
      ImageIndex = 22
      OnExecute = ActionRemoveTextForHiExecute
    end
    object ActionDelay: TTntAction
      Tag = 1
      Caption = 'Delay'
      ImageIndex = 20
      ShortCut = 16452
      OnExecute = ActionDelayExecute
    end
    object ActionShowErrorReport: TTntAction
      Tag = 1
      Caption = 'Show error report'
      ImageIndex = 24
      OnExecute = ActionShowErrorReportExecute
    end
    object ActionNextSub: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Play next sub'
      Hint = 'Play next subtitle'
      ImageIndex = 7
      ShortCut = 117
      OnExecute = ActionNextSubExecute
    end
    object ActionPreviousSub: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Play previous sub'
      Hint = 'Play previous subtitle'
      ImageIndex = 8
      ShortCut = 116
      OnExecute = ActionPreviousSubExecute
    end
    object ActionGoto: TTntAction
      Tag = 1
      Caption = 'Goto'
      ImageIndex = 9
      ShortCut = 16455
      OnExecute = ActionGotoExecute
    end
    object ActionPreferences: TTntAction
      Tag = 1
      Caption = 'Preferences'
      Hint = 'Preferences'
      ImageIndex = 22
      OnExecute = ActionPreferencesExecute
    end
    object ActionClose: TTntAction
      Tag = 1
      Caption = 'Close'
      ImageIndex = 13
      OnExecute = ActionCloseExecute
    end
    object ActionErrorPreferences: TTntAction
      Caption = 'Error preferences'
      ImageIndex = 22
      OnExecute = ActionErrorPreferencesExecute
    end
    object ActionShowSuggestions: TTntAction
      Tag = 1
      Caption = 'Translation Memory'
      Hint = 'Translation Memory (not implemented yet)'
      ImageIndex = 24
      OnExecute = ActionShowSuggestionsExecute
    end
    object EditCut1: TTntEditCut
      Category = 'Edit'
      Caption = 'Cu&t'
      Hint = 'Cut|Cuts the selection and puts it on the Clipboard'
      ImageIndex = 28
      ShortCut = 16472
    end
    object EditSelectAll1: TTntEditSelectAll
      Category = 'Edit'
      Caption = 'Select &All'
      Hint = 'Select All|Selects the entire document'
      ShortCut = 16449
    end
    object EditDelete1: TTntEditDelete
      Category = 'Edit'
      Caption = '&Delete'
      Hint = 'Delete|Erases the selection'
      ImageIndex = 32
      ShortCut = 46
    end
    object ActionInsertTextFile: TTntAction
      Caption = 'Insert file'
      ImageIndex = 33
      OnExecute = ActionInsertTextFileExecute
    end
    object ActionClearSelection: TTntAction
      Tag = 1
      Caption = 'Clear selection'
      ShortCut = 118
      OnExecute = ActionClearSelectionExecute
    end
    object ActionLoopSelStart: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Loop selection start'
      ImageIndex = 35
      OnExecute = ActionLoopSelStartExecute
    end
    object ActionLoopSelEnd: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Loop selection end'
      ImageIndex = 34
      OnExecute = ActionLoopSelEndExecute
    end
    object ActionAddSubtitle: TTntAction
      Tag = 1
      Caption = 'Add subtitle'
      ShortCut = 16471
      OnExecute = ActionAddSubtitleExecute
    end
    object ActionSetSubtitleTime: TTntAction
      Tag = 1
      Caption = 'Set subtitle time'
      ShortCut = 16468
      OnExecute = ActionSetSubtitleTimeExecute
    end
    object ActionSetPlaybackRate60: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Set playback rate at 60%'
      OnExecute = ActionSetPlaybackRate60Execute
    end
    object ActionSetPlaybackRate70: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Set playback rate at 70%'
      OnExecute = ActionSetPlaybackRate70Execute
    end
    object ActionSetPlaybackRate80: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Set playback rate at 80%'
      OnExecute = ActionSetPlaybackRate80Execute
    end
    object ActionSetPlaybackRate90: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Set playback rate at 90%'
      OnExecute = ActionSetPlaybackRate90Execute
    end
    object ActionSetPlaybackRate100: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Set playback rate at 100%'
      OnExecute = ActionSetPlaybackRate100Execute
    end
    object ActionShiftStartPlus100: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift start time by +100ms'
      OnExecute = ActionShiftStartPlus100Execute
    end
    object ActionShiftStartMinus100: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift start time by -100ms'
      OnExecute = ActionShiftStartMinus100Execute
    end
    object ActionShiftStopPlus100: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift stop time by +100ms'
      OnExecute = ActionShiftStopPlus100Execute
    end
    object ActionShiftStopMinus100: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift stop time by -100ms'
      OnExecute = ActionShiftStopMinus100Execute
    end
    object ActionShiftStartPlus10: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift start time by +10ms'
      OnExecute = ActionShiftStartPlus10Execute
    end
    object ActionShiftStartMinus10: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift start time by -10ms'
      OnExecute = ActionShiftStartMinus10Execute
    end
    object ActionShiftStopPlus10: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift stop time by +10ms'
      OnExecute = ActionShiftStopPlus10Execute
    end
    object ActionShiftStopMinus10: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift stop time by -10ms'
      OnExecute = ActionShiftStopMinus10Execute
    end
    object ActionZoomVertical: TTntAction
      Tag = 1
      Category = 'Zoom'
      Caption = 'Zoom Vertical'
      Hint = 'Zoom Vertical'
      ImageIndex = 36
      OnExecute = ActionZoomVerticalExecute
    end
    object ActionShowHideTextPipe: TTntAction
      Tag = 1
      Caption = 'Show/Hide Text Pipe'
      Hint = 'Show/Hide Text Pipe'
      OnExecute = ActionShowHideTextPipeExecute
    end
    object ActionLoadTextPipe: TTntAction
      Tag = 1
      Caption = 'Load text pipe...'
      OnExecute = ActionLoadTextPipeExecute
    end
    object ActionClearTextPipe: TTntAction
      Tag = 1
      Caption = 'Clear text pipe'
      OnExecute = ActionClearTextPipeExecute
    end
    object ActionSaveTextPipeAs: TTntAction
      Caption = 'Save text pipe as...'
      OnExecute = ActionSaveTextPipeAsExecute
    end
    object ActionAddSubFromPipe: TTntAction
      Tag = 1
      Caption = 'Add subtitle from pipe'
      OnExecute = ActionAddSubFromPipeExecute
    end
    object ActionReplaceFromPipe: TTntAction
      Tag = 1
      Caption = 'Replace subtitle from pipe'
      OnExecute = ActionReplaceFromPipeExecute
    end
    object ActionDetachVideo: TTntAction
      Tag = 1
      Caption = 'Detach video window'
      OnExecute = ActionDetachVideoExecute
    end
    object ActionShowHideLogs: TTntAction
      Tag = 1
      Caption = 'Show/Hide Logs'
      OnExecute = ActionShowHideLogsExecute
    end
    object ActionFixErrorMain: TTntAction
      Tag = 1
      Caption = 'Fix errors'
      OnExecute = ActionFixErrorMainExecute
    end
    object ActionStartSub: TTntAction
      Tag = 1
      Caption = 'Start new subtitle'
      OnExecute = ActionStartSubExecute
    end
    object ActionStopSub: TTntAction
      Tag = 1
      Caption = 'Stop current subtitle'
      OnExecute = ActionStopSubExecute
    end
    object ActionStopAndStartSub: TTntAction
      Tag = 1
      Caption = 'Stop current sub and start new sub'
      OnExecute = ActionStopAndStartSubExecute
    end
    object ActionInsertKaraokeMarker: TTntAction
      Caption = 'Insert karaoke marker'
      OnExecute = ActionInsertKaraokeMarkerExecute
    end
    object ActionShowStartFrame: TTntAction
      Tag = 1
      Caption = 'Show start frame'
      ImageIndex = 41
      OnExecute = ActionShowStartFrameExecute
    end
    object ActionShowStopFrame: TTntAction
      Tag = 1
      Caption = 'Show stop frame'
      ImageIndex = 42
      OnExecute = ActionShowStopFrameExecute
    end
    object ActionShowFrameAtCursor: TTntAction
      Tag = 1
      Caption = 'Show frame at cursor'
      ImageIndex = 43
      OnExecute = ActionShowFrameAtCursorExecute
    end
    object ActionExportToSSA: TTntAction
      Caption = 'Export to SSA'
    end
    object ActionExportToWAV: TTntAction
      Caption = 'Export to WAV'
      OnExecute = ActionExportToWAVExecute
    end
    object ActionPlaySelStart: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Play selection start'
      ImageIndex = 37
      OnExecute = ActionPlaySelStartExecute
    end
    object ActionPlaySelEnd: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Play selection end'
      ImageIndex = 38
      OnExecute = ActionPlaySelEndExecute
    end
    object ActionPlaceKaraokeCursorsAtEnd: TTntAction
      Tag = 1
      Caption = 'Place karaoke cursors at end'
      OnExecute = ActionPlaceKaraokeCursorsAtEndExecute
    end
    object ActionPlayToEnd: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Play to end'
      Hint = 'Play to end'
      ImageIndex = 39
      OnExecute = ActionPlayToEndExecute
    end
    object ActionPlay1sBefore: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Play 1s before start'
      OnExecute = ActionPlay1sBeforeExecute
    end
    object ActionSelectNextSub: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Select next sub'
      OnExecute = ActionSelectNextSubExecute
    end
    object ActionSelectPreviousSub: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Select previous sub'
      OnExecute = ActionSelectPreviousSubExecute
    end
    object ActionSetSubtitleStartTime: TTntAction
      Tag = 1
      Caption = 'Set subtitle start time'
      OnExecute = ActionSetSubtitleStartTimeExecute
    end
    object ActionSetSubtitleStopTime: TTntAction
      Tag = 1
      Caption = 'Set subtitle stop time'
      OnExecute = ActionSetSubtitleStopTimeExecute
    end
    object ActionSetSubtitleStopTimeAndGoToNext: TTntAction
      Tag = 1
      Caption = 'Set subtitle stop time / go to next'
      OnExecute = ActionSetSubtitleStopTimeAndGoToNextExecute
    end
    object ActionStyles: TTntAction
      Tag = 1
      Caption = 'Styles'
      OnExecute = ActionStylesExecute
    end
    object ActionPause: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Pause'
      Hint = 'Pause/Resume'
      ImageIndex = 40
      OnExecute = ActionPauseExecute
    end
    object ActionToggleTimingMode: TTntAction
      Tag = 1
      Caption = 'Toggle between normal and timing mode'
      Hint = 'Choose between "Normal" or "Timing" mode'
      OnExecute = ActionToggleTimingModeExecute
    end
    object ActionToggleVO: TTntAction
      Tag = 1
      Caption = 'Show/Hide Reference VO'
      GroupIndex = 2
      Hint = 'Show/Hide reference VO subtitles'
      OnExecute = ActionToggleVOExecute
    end
    object ActionShowHideSubs: TTntAction
      Tag = 1
      Caption = 'Show/Hide subtitles'
      GroupIndex = 3
      Hint = 'Show/Hide subtitles on video'
      OnExecute = ActionShowHideSubsExecute
    end
    object ActionSetEditorFocus: TTntAction
      Tag = 1
      Caption = 'Set editor focus'
      OnExecute = ActionSetEditorFocusExecute
    end
    object ActionSetEditorFocusAndSelect: TTntAction
      Tag = 1
      Caption = 'Set editor focus and select'
      OnExecute = ActionSetEditorFocusAndSelectExecute
    end
    object ActionNextError: TTntAction
      Tag = 1
      Caption = 'Next error'
      OnExecute = ActionNextErrorExecute
    end
    object ActionUndo: TTntAction
      Tag = 1
      Caption = 'Undo'
      ImageIndex = 31
      ShortCut = 16474
      OnExecute = ActionUndoExecute
    end
    object ActionRedo: TTntAction
      Tag = 1
      Caption = 'Redo'
      ImageIndex = 44
      ShortCut = 16473
      OnExecute = ActionRedoExecute
    end
    object ActionWAVDisplayScrollRight: TTntAction
      Tag = 1
      Caption = 'WAVDisplay scroll right'
      OnExecute = ActionWAVDisplayScrollRightExecute
    end
    object ActionWAVDisplayScrollLeft: TTntAction
      Tag = 1
      Caption = 'WAVDisplay scroll left'
      OnExecute = ActionWAVDisplayScrollLeftExecute
    end
    object ActionShowHideSceneChange: TTntAction
      Tag = 1
      Caption = 'Show/Hide scene change'
      OnExecute = ActionShowHideSceneChangeExecute
    end
    object ActionTextItalic: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text in italic'
      ShortCut = 16457
      OnExecute = ActionTextItalicExecute
    end
    object ActionTextBold: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text in bold'
      OnExecute = ActionTextBoldExecute
    end
    object ActionTextUnderline: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text in underline'
      OnExecute = ActionTextUnderlineExecute
    end
    object ActionTextColor: TTntAction
      Category = 'QuickStyle'
      Caption = 'Text color'
      OnExecute = ActionTextColorExecute
    end
    object ActionTextSize: TTntAction
      Category = 'QuickStyle'
      Caption = 'Text size'
      OnExecute = ActionTextSizeExecute
    end
    object ActionStripTags: TTntAction
      Tag = 1
      Caption = 'Strip tags'
      OnExecute = ActionStripTagsExecute
    end
    object ActionMerge: TTntAction
      Tag = 1
      Caption = 'Merge'
      OnExecute = ActionMergeExecute
    end
    object ActionSplitAtCursor: TTntAction
      Tag = 1
      Caption = 'Split at cursor'
      OnExecute = ActionSplitAtCursorExecute
    end
    object ActionOpenProjectFolder: TTntAction
      Caption = 'Open Project Folder'
      OnExecute = ActionOpenProjectFolderExecute
    end
    object ActionPlay1sBeforeToEnd: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Play 1s before start to end'
      OnExecute = ActionPlay1sBeforeToEndExecute
    end
    object ActionDeleteSceneChange: TTntAction
      Tag = 1
      Caption = 'Delete scene change'
      OnExecute = ActionDeleteSceneChangeExecute
    end
    object ActionReload: TTntAction
      Tag = 1
      Caption = 'Reload'
      OnExecute = ActionReloadExecute
    end
    object ActionMergeWithPrevious: TTntAction
      Tag = 1
      Caption = 'Merge with previous'
      OnExecute = ActionMergeWithPreviousExecute
    end
    object ActionMergeWithNext: TTntAction
      Tag = 1
      Caption = 'Merge with next'
      OnExecute = ActionMergeWithNextExecute
    end
    object ActionMergeDialog: TTntAction
      Tag = 1
      Caption = 'Merge dialog'
      OnExecute = ActionMergeDialogExecute
    end
    object ActionFixSelectedErrors: TTntAction
      Tag = 1
      Caption = 'Fix selected errors'
      OnExecute = ActionFixSelectedErrorsExecute
    end
    object ActionMergeOnOneLine: TTntAction
      Tag = 1
      Caption = 'Merge on 1 line'
      OnExecute = ActionMergeOnOneLineExecute
    end
    object ActionLoadPresets: TTntAction
      Caption = 'Load presets'
      OnExecute = ActionLoadPresetsExecute
    end
    object ActionCopy: TTntAction
      Caption = '&Copy'
      Hint = 'Copy|Copies the selection and puts it on the Clipboard'
      ImageIndex = 29
      ShortCut = 16451
      OnExecute = ActionCopyExecute
      OnUpdate = ActionCopyUpdate
    end
    object ActionShowSilentZones: TTntAction
      Tag = 1
      Caption = 'Show silent zones'
      OnExecute = ActionShowSilentZonesExecute
    end
    object ActionLiveSpellCheck: TTntAction
      Caption = 'Live spell check'
      OnExecute = ActionLiveSpellCheckExecute
    end
    object ActionSpellCheck: TTntAction
      Tag = 1
      Caption = 'Spell check'
      OnExecute = ActionSpellCheckExecute
      OnUpdate = ActionSpellCheckUpdate
    end
    object ActionInsertSceneChange: TTntAction
      Tag = 1
      Caption = 'Insert scene change'
      OnExecute = ActionInsertSceneChangeExecute
    end
    object ActionPaste: TTntAction
      Caption = '&Paste'
      Hint = 'Paste|Inserts Clipboard contents'
      ImageIndex = 30
      ShortCut = 16470
      OnExecute = ActionPasteExecute
      OnUpdate = ActionPasteUpdate
    end
    object ActionPasteAtCursor: TTntAction
      Caption = 'Paste at cursor'
      OnExecute = ActionPasteAtCursorExecute
    end
    object ActionTranslationTemplate: TTntAction
      Caption = 'Translate'
      OnExecute = ActionTranslationTemplateExecute
    end
    object ActionDelaySynchToCursor: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift all subtitles from current to cursor'
      Hint = 
        'Align entries to the cursor from the selected subtitles'#13#10'to the ' +
        'last one (if '#180'All subs'#180' is unchecked)'#13#10'for all subtitles (if '#180'Al' +
        'l subs'#180' is checked)'
      ImageIndex = 20
      OnExecute = ActionDelaySynchToCursorExecute
    end
    object ActionDelayMoveNegative200: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift all subtitles from current by -200 Ms'
      Hint = 'Shift all subtitles from current by -200 Ms'
      ImageIndex = 46
      OnExecute = ActionDelayMoveNegative200Execute
    end
    object ActionDelayMoveNegative100: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift all subtitles from current by -100 Ms'
      Hint = 'Shift all subtitles from current by -100 Ms'
      ImageIndex = 46
      OnExecute = ActionDelayMoveNegative100Execute
    end
    object ActionDelayMoveNegative50: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift all subtitles from current by -50 Ms'
      Hint = 'Shift all subtitles from current by -50 Ms'
      ImageIndex = 45
      OnExecute = ActionDelayMoveNegative50Execute
    end
    object ActionDelayMoveNegative10: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift all subtitles from current by -10 Ms'
      Hint = 'Shift all subtitles from current by -10 Ms'
      ImageIndex = 45
      OnExecute = ActionDelayMoveNegative10Execute
    end
    object ActionDelayMovePositive10: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift all subtitles from current by +10 Ms'
      Hint = 'Shift all subtitles from current by +10 Ms'
      ImageIndex = 47
      OnExecute = ActionDelayMovePositive10Execute
    end
    object ActionDelayMovePositive50: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift all subtitles from current by +50 Ms'
      Hint = 'Shift all subtitles from current by +50 Ms'
      ImageIndex = 47
      OnExecute = ActionDelayMovePositive50Execute
    end
    object ActionDelayMovePositive100: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift all subtitles from current by +100 Ms'
      Hint = 'Shift all subtitles from current by +100 Ms'
      ImageIndex = 48
      OnExecute = ActionDelayMovePositive100Execute
    end
    object ActionDelayMovePositive200: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Shift all subtitles from current by +200 Ms'
      Hint = 'Shift all subtitles from current by +200 Ms'
      ImageIndex = 48
      OnExecute = ActionDelayMovePositive200Execute
    end
    object ActionScrollTextPipeUp: TTntAction
      Tag = 1
      Category = 'Edit'
      Caption = 'Scroll Text Pipe Up'
      OnExecute = ActionScrollTextPipeUpExecute
    end
    object ActionScrollTextPipeDown: TTntAction
      Tag = 1
      Category = 'Edit'
      Caption = 'Scroll Text Pipe Down'
      OnExecute = ActionScrollTextPipeDownExecute
    end
    object ActionMoveForwardToClosestSilentZone: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Move forward to closest silent zone'
      OnExecute = ActionMoveForwardToClosestSilentZoneExecute
    end
    object ActionMoveBackwardToClosestSilentZone: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Move backward to closest silent zone'
      OnExecute = ActionMoveBackwardToClosestSilentZoneExecute
    end
    object ActionShiftForwardWaveForm: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Shift wave form forward from cursor'
      ShortCut = 24646
      OnExecute = ActionShiftForwardWaveFormExecute
    end
    object ActionShiftBackwardWaveForm: TTntAction
      Tag = 1
      Category = 'Playback'
      Caption = 'Shift wave form backward to the cursor'
      ShortCut = 24642
      OnExecute = ActionShiftBackwardWaveFormExecute
    end
    object ActionResynchToolsReset: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Reset all desynch tool checkpoints'
      Enabled = False
      ImageIndex = 51
      OnExecute = ActionResynchToolsResetExecute
    end
    object ActionResynchToolsSetPos: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Insert a new desynch tool checkpoint'
      Enabled = False
      ImageIndex = 49
      OnExecute = ActionResynchToolsSetPosExecute
    end
    object ActionResynchShowHide: TTntAction
      Category = 'Subtitles'
      ImageIndex = 22
      OnExecute = ActionResynchShowHideExecute
    end
    object ActionResynchToolsDelPos: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Delete a desynch tool checkpoint'
      Enabled = False
      ImageIndex = 50
      OnExecute = ActionResynchToolsDelPosExecute
    end
    object ActionTextBottomLeft: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text to bottom left'
      OnExecute = ActionTextBottomLeftExecute
    end
    object ActionTextBottomMiddle: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text to bottom middle (default)'
      OnExecute = ActionTextBottomMiddleExecute
    end
    object ActionTextBottomRight: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text to bottom right'
      OnExecute = ActionTextBottomRightExecute
    end
    object ActionTextTopLeft: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text to top left'
      OnExecute = ActionTextTopLeftExecute
    end
    object ActionTextTopMiddle: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text to top middle'
      OnExecute = ActionTextTopMiddleExecute
    end
    object ActionTextTopRight: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text to top right'
      OnExecute = ActionTextTopRightExecute
    end
    object ActionTextMiddleRight: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text to middle right'
      OnExecute = ActionTextMiddleRightExecute
    end
    object ActionTextMiddleLeft: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text to middle left'
      OnExecute = ActionTextMiddleLeftExecute
    end
    object ActionTextMiddleMiddle: TTntAction
      Tag = 1
      Category = 'QuickStyle'
      Caption = 'Text to middle middle'
      OnExecute = ActionTextMiddleMiddleExecute
    end
    object ActionMouseAntiOverlapping: TTntAction
      Tag = 1
      Caption = 'Enable / Disable mouse anti-overlapping'
      OnExecute = ActionMouseAntiOverlappingExecute
    end
    object ActionRangeStopDblClick: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Double click event on subtitle stop marker'
      OnExecute = ActionRangeStopDblClickExecute
    end
    object ActionRangeStartDblClick: TTntAction
      Tag = 1
      Category = 'Subtitles'
      Caption = 'Double click event on subtitle start marker'
      OnExecute = ActionRangeStartDblClickExecute
    end
    object ActionDiffSubFiles: TTntAction
      Caption = 'Show Text<->VO/Other diffs'
      ImageIndex = 27
      OnExecute = ActionDiffSubFilesExecute
    end
    object ActionZipSubtitle: TTntAction
      Caption = 'Zip Subtitle...'
      OnExecute = ActionZipSubtitleExecute
    end
    object ActionWrapAroundSC: TTntAction
      Tag = 1
      Caption = 'Wrap around Scenechange'
      OnExecute = ActionWrapAroundSCExecute
    end
  end
  object ImageList1: TImageList
    BkColor = clFuchsia
    DrawingStyle = dsTransparent
    Left = 72
    Top = 8
    Bitmap = {
      494C010141004500040010001000FF00FF00FF10FFFFFFFFFFFFFFFF424D3600
      0000000000003600000028000000400000001001000001002000000000000010
      010000000000000000000000000000000000FFFFFFFFFFFFFFFFFFFFFFFFFFFF
      FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
      FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000FFFFFFFFFFFFFFFFFFFFFFFFA1A1
      A2FF151517FF151517FFFFFFFFFFFFFFFFFFFFFFFFFFEFEFEFFF151517FF2525
      26FFFEFEFEFFFFFFFFFFFFFFFFFFFFFFFFFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000FFFFFFFFFFFFFFFF343435FF1515
      17FF919192FF8F8F8FFFFFFFFFFFFFFFFFFFFFFFFFFFEFEFEFFF151517FF1515
      17FF151517FFE1E1E1FFFFFFFFFFFFFFFFFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000FFFFFFFF494949FF151517FFFFFF
      FFFFA1A1A1FFBCBCBCFFFFFFFFFFFFFFFFFFFFFFFFFFEAEAEAFF151517FF1515
      17FF151517FF151517FFFBFBFBFFFFFFFFFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000E3E3E3FF151517FF939394FF4444
      45FF151517FF151517FFFEFEFEFFFFFFFFFFFFFFFFFF5A5A5CFF151517FF1515
      17FF151517FF151517FF1A1A1BFFFFFFFFFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000001C1C1DFF151517FF151517FF1515
      17FFE7E7E7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF6060
      61FF151517FF151517FF151517FFF2F2F2FF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000151517FF151517FF151517FFFBFB
      FBFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
      FFFF3B3B3EFF151517FF151517FF6D6D6DFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000151517FF151517FF151517FFFFFF
      FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
      FFFFE9E9E9FF151517FF151517FF1E1E1FFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000151517FF151517FF343435FFFFFF
      FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
      FFFFFFFFFFFF151517FF151517FF151517FF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000151517FF151517FF151516FFFFFF
      FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
      FFFFF1F1F1FF151517FF151517FF383839FF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000151517FF151517FF151517FFEDED
      EDFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
      FFFF2D2D2DFF151517FF151517FF9D9D9FFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000005D5D5EFF151517FF151517FFCCCC
      CCFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
      FFFF151517FF151517FF151517FFFFFFFFFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000FFFFFFFF151517FF151517FFA9A9
      A9FFF8F8F8FF282829FF1E1E1FFF4A4A4CFF3D3D3DFF151517FFA1A1A1FFFFFF
      FFFF151517FF151517FF6C6C6DFFFFFFFFFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000FFFFFFFFCFCFCFFF151517FF1515
      17FF151517FF151517FF151517FF151517FF151517FF151517FF151517FF1515
      17FF151517FF1F1F20FFFFFFFFFFFFFFFFFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000FFFFFFFFFFFFFFFFD0D0D0FF1515
      17FF151517FF151517FF151517FF151517FF151517FF151517FF151517FF1515
      17FF313132FFFFFFFFFFFFFFFFFFFFFFFFFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000FFFFFFFFFFFFFFFFFFFFFFFFFFFF
      FFFF626262FF151517FF151517FF151517FF151517FF151517FF161617FFD0D0
      D0FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF0000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF000202020002020200E0E0E000FF00FF00FF00
      FF00FF00FF00D0D0D0000202020002020200FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF009F8E9D004922
      4600583756007A617800A18FA200CDBDE500E9E3F300FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF005E5349003F3328003E3327003E33
      27003E3327003E3327003E3327003E3327003E3327003E3327003E3327003E33
      27003E3327003F3328005E534900FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00525252000505050091919100FF00FF00FF00
      FF00FF00FF00727272000505050052525200FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FCFCFC00492646003E0F
      3B003C0F39003B0F3300441152006515E200631AD8007537D700915FDB009F8A
      DE00B3B5E400DCDCEF00FBFBFB00FF00FF0072685F00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0072685F00FF00FF00646464000808080008080800A2A2
      A200FF00FF00FF00FF00FF00FF00A2A2A2000808080016161600464646004646
      4600464646001616160008080800A2A2A200FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00E3E0E3003A1237003A0E
      3700390E3600360D2A0047116A006615EB006514E5006815EA007216F1003913
      E400050CD1000E0FC4002C2DCE008A8AD80071675D00FF00FF00B4494900B853
      5300B4494900FF00FF00EE58C800EF62CC00EE58C800FF00FF008E8274009589
      7C008E827400FF00FF0071675D00FF00FF00B2B2B2000B0B0B000B0B0B005757
      5700FF00FF00FF00FF00FF00FF00F1F1F1000B0B0B000B0B0B000B0B0B000B0B
      0B000B0B0B000B0B0B0019191900F1F1F100FF00FF00FF00FF00FF00FF00FF00
      FF00F4F4F400E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E8E8E800F8F8
      F800FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00BEB5C100320037003303
      350035083500340B27004E128A006614ED006314DE006314DE006715DF002310
      D100070CCC000C0DD0000D0EDE001011C000746B6100FF00FF00913E3E00994C
      4C00913E3E00FF00FF00C831A300CC40A900C831A300FF00FF0082766C008B80
      760082766C00FF00FF00746B6100FF00FF00FF00FF001C1C1C000E0E0E000E0E
      0E00F1F1F100FF00FF00FF00FF00FF00FF00686868000E0E0E0095959500FF00
      FF00868686000E0E0E0068686800FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00C2C2C2001E1E1E001E1E1E001E1E1E001E1E1E00B8B8B800E8E8E800F8F8
      F800FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00B6B99E006F694000533D
      390044223700360D2B004D04A9005901E8005904DD005F0BDE005F11DD00150E
      CD00090DCB000C0DCB000D0ED7003434C700776E6300FF00FF00621F1F006A2B
      2B00621F1F00FF00FF009C007200A10079009C007200FF00FF00685D53007065
      5D00685D5300FF00FF00776E6300FF00FF00FF00FF0079797900121212001212
      12003E3E3E004C4C4C005B5B5B00FF00FF00B4B4B400121212003E3E3E00FF00
      FF003E3E3E0012121200B4B4B400FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF005C5C5C0034343400CBCBCB00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00B2C97C00ADD948009EC5
      420095B73F008BA34100BAA8D500AC83F1008E56E5007932E2005817DC000A04
      C9000901C9000B01C9000C07DA005F5FCE007C716600FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF007C716600FF00FF00FF00FF00D3D3D300151515001515
      1500151515001515150015151500C4C4C400FF00FF002323230015151500D3D3
      D3001515150023232300FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00CBCBCB003B3B3B00D1D1D100FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FEFEFE00A0BA5C00A1C5450099BC
      420097BC3B00A8CA5800FBFEF400FEFEFA00FBFEF700FCF7F600A1C2EE000C77
      E000165EDB001240D5001027DF008F94DA007F746900FF00FF003FEE72004BEF
      7A003FEE7200FF00FF00F7830000F88A0000F7830000FF00FF00BD490000C153
      0000BD490000FF00FF007F746900FF00FF00FF00FF00FF00FF00343434001818
      1800181818008A8A8A008A8A8A00C5C5C500FF00FF006E6E6E00181818004242
      4200181818007C7C7C00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF004C4C4C0096969600FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00EEF1E90094B545009DC1440099BB
      420093B83600B2CC7500F8F8FE00F2F4F600F2F5F500FEFEF7008AD5EF000FAE
      EA0022B7EC0021B6ED0021ADEF00C0DCEB0082776D00FF00FF0023C83F0033CC
      4D0023C83F00FF00FF00E3750000E57F0000E3750000FF00FF00AC3E0000B24C
      0000AC3E0000FF00FF0082776D00FF00FF00FF00FF00FF00FF007E7E7E001B1B
      1B001B1B1B00B7B7B700FF00FF00FF00FF00FF00FF00B7B7B7001B1B1B001B1B
      1B001B1B1B00D4D4D400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF009696960051515100FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00DBE2C9009CBF43009BBF450099BE
      450092B83500C4D89B00FAFAFE00F2F4F500F3F4F500FEF9F6005DBFEC0012A4
      E80020A9E90021AEF00024A6DF00E6F0F300857A6F00FF00FF00009C000000A1
      0300009C0000FF00FF00CD590000D0620000CD590000FF00FF00931F0000992B
      0000931F0000FF00FF00857A6F00FF00FF00FF00FF00FF00FF00D5D5D5001E1E
      1E001E1E1E0072727200FF00FF00D5D5D500C7C7C700FF00FF00393939001E1E
      1E0039393900FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00D1D1D1004C4C4C00D1D1D100FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00C3CA99009AAF260092A92A0094AE
      30008FAF2B00D3DDAE00F8F8FC00F3F7FD00F7F9FE00F1F6FE003BB4F00018A7
      EB0020AAEA0022B2F6003FABDD00FEFEFE00897E7200FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00897E7200FF00FF00FF00FF00FF00FF00FF00FF004A4A
      4A00212121002E2E2E00FF00FF008F8F8F0058585800FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00D4D4D4005151510074747400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00ADB66D0099AB20008E9D1C008D9D
      1B008D9D1C00D4C86F00E6D68F00E6DA9F00F1E4B700D1DFCB0022A6D6001DA8
      E60020ABF00022B8FE0066BAE400FF00FF008D817500FF00FF000015F7000021
      F8000015F700FF00FF0000B7FF0000BBFF0000B7FF00FF00FF0000F7FF0000F8
      FF0000F7FF00FF00FF008D817500FF00FF00FF00FF00FF00FF00FF00FF009F9F
      9F002525250025252500D6D6D6004D4D4D002525250084848400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00D4D4D40054545400545454005454540054545400D4D4
      D400FF00FF00FF00FF00FF00FF00FF00FF0099A6430096A821008FA01F008C9E
      1C0097A52900DECE7800E1CF7900DFCD7300ECD07200A6BA6F00128D6D001E93
      7C001E978F0021A8B50091C7D300FF00FF0090847800FF00FF00001EE300002E
      E500001EE300FF00FF00149CFF0025A3FF00149CFF00FF00FF0000E4FF0000E6
      FF0000E4FF00FF00FF0090847800FF00FF00FF00FF00FF00FF00FF00FF00E4E4
      E40028282800282828006A6A6A00282828002828280085858500FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF008B9A27009CAF210091A31E008A9D
      1800A4AC3700E5D28100E1CF7C00E0CF7C00F1D57D0082B175000D8B6C001E90
      6A001E9068001F936800BBD5C900FF00FF0093887A00FF00FF00000DCD00001B
      D000000DCD00FF00FF002675FF00327CFF002675FF00FF00FF0000CDFF0000CF
      FF0000CDFF00FF00FF0093887A00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00525252002B2B2B002B2B2B002B2B2B002B2B2B00D7D7D700FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00C3CA9A00A0AE48008F9F2A008FA3
      1E00C4C55300F9E48E00ECDB8200E7D57E00F0D57D005CA57300108C6D001E91
      6F001F947100208C6C00E0EAE700FF00FF00988C7F00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00988C7F00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00A3A3A3002E2E2E002E2E2E002E2E2E0047474700FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FCFCFC00ECEDE300D6DB
      BE00D8D6B000DFD5A700D9CD8F00DBCA7F00E5D5820042A67B001A9A78001F99
      7500209E790032927500FBFBFB00FF00FF00A09588009B9083009A8E81009A8E
      81009A8E81009A8E81009A8E81009A8E81009A8E81009A8E81009A8E81009A8E
      81009A8E81009B908300A0958800FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00E5E5E50031313100313131003131310097979700FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00F4F2ED00E8E7D800A2C9BC0074B3A1004EA1
      89003A9E810097C3B600FF00FF00FF00FF00FF00FF00E2E2E200A8A8A8009D9D
      9D009C9C9C009C9C9C009C9C9C009C9C9C009C9C9C009C9C9C009C9C9C009C9C
      9C009D9D9D00A6A6A600DFDFDF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00E6E6E600B2B2BD009898B0009797B000B0B0BB00E3E3E300FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0064646400626262005353
      530051515100515151004F4F4F004E4E4E004D4D4D004D4D4D00505050005959
      590068686800F0F0F000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00E2E2E200594933008D641500936A
      1800986E1A009D731C00A2781E00A77D2100A97F2100A47A1F009F751D009970
      1A00946B18008F6616005C4A3200DFDFDF00FF00FF00FF00FF00FF00FF00F7F7
      FB009797D4005252CF004B4BE8004B4BEE004B4BEE004B4BE9005151D0009090
      D200F3F3FB00FF00FF00FF00FF00FF00FF00FF00FF0064646400A9A9A9004D4D
      4D0047474700494949006161610066666600606060004E4E4E00393939004F4F
      4F009696960059595900DCDCDC00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00A7A7A7005E3F1100433F38005653
      4E006A6762007D7B75008E8B860097948F00999691009C9A94009C9A94009997
      910093908B0087827700775D2600A6A6A600FF00FF00FF00FF00EBEBF8006161
      D6004646E3003F3FDF004343DE004E4EDF005151E0004747DF003C3CDE004545
      E3005B5BD600E4E4F400FF00FF00FF00FF00FF00FF0064646400939393002A2A
      2A00232323005E5E5E00626262004E4E4E00575757008E8E8E005F5F5F001111
      1100171717008484840049494900FF00FF00FF00FF00FF00FF00FF00FF00F0F0
      F000E9E9E900E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E8E8
      E800EFEFEF00FF00FF00FF00FF00FF00FF00999999006D491000473E3000554F
      4400696357007C7569008C86790096908200989283009993850097908400928B
      7F008A8478007E7970005C533F009D9D9D00FF00FF00FBFBFD006060D2003B3B
      D6003737D2005050D4008F8FDA00B8B8E400BBBBE5009B9BDC006B6BDA003A3A
      D4003A3AD5005858D200F5F5FB00FF00FF00FF00FF0064646400969696003030
      30002B2B2B008F8F8F008F8F8F00FF00FF00FEFEFE00A5A5A500696969005050
      5000080808002E2E2E0080808000D1D1D100FF00FF00FF00FF00FF00FF00F0F0
      F0001B1B1B001B1B1B001B1B1B001B1B1B001B1B1B001B1B1B001B1B1B001B1B
      1B00EFEFEF00FF00FF00FF00FF00FF00FF0098989800583F1000875F1100A677
      1700BB871B00BF8B1D00C4901F00C8942100C9962200C5912000C08D1E00BC88
      1C00B7831A00AF7C1700795514009C9C9C00FF00FF009D9DDC003636CE002F2F
      C9003333CB00AFAFE100FF00FF00FF00FF00FF00FF00FF00FF00E5E5F5007F7F
      D7003030CA003434CE008B8BD800FF00FF00FF00FF0064646400999999003434
      350030303000929292008E8E8E00FF00FF00FF00FF00FF00FF00777777008181
      81000D0D0D001818180085858500ADADAD00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00989898004D370E0064491000A077
      1A00CC972100CC972100CC972100CC972100CC972100CC972100CC972100CC97
      2100CC962000C4901F00956A18009C9C9C00DADAF0005252CC002727C0002828
      C0002828C0002B2BC3007B7BD300ECECF700FF00FF00FF00FF00FF00FF00E3E3
      F3005858CE002424BF003B3BC700D3D3EF00FF00FF00646464009B9B9B003B3B
      3B0034343500949494008F8F8F00FF00FF00FF00FF00FF00FF00767676008383
      83000F0F0F001E1E1E0088888800B1B1B100FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF009A9A9A00373737003737370037373700373737009A9A9A00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00989898004A340C0062460E009B71
      1700C48E1B00C48E1B00C48E1B00C48E1B00C48E1B00C48E1B00C58F1C00C58E
      1C00C68F1C00C48D1B00936816009C9C9C00A5A5DE003434C3001F1FB8002323
      BC002222BC002121B8002323BD003030C1009C9CDB00FAFAFD00FF00FF00FF00
      FF009292D8002222BB002323BE009898DB00FF00FF00646464009E9E9E003F3F
      3F003A3A3A00939393007B7B7B00EAEAEA00E4E4E4009D9D9D006E6E6E005757
      570017171700525252007A7A7A00E4E4E400FF00FF00FF00FF00FF00FF00FF00
      FF00DCDCDC003C3C3C00ABABAB00FF00FF00FF00FF00CECECE003C3C3C00DCDC
      DC00FF00FF00FF00FF00FF00FF00FF00FF009898980046300A005B400B009268
      1200BEA06400CEB78A00B7821B00B7893000F0E7D500C9B08000DCC8A000CCB4
      8600EDE4D200BA9346008C6012009C9C9C008C8CDA002C2CBC001A1AB6008989
      D6007F7FD3001E1EBB001C1CB7001B1BB4001D1DB9004040C300C0C0E700FF00
      FF00BABAE5002222BA001B1BB7007979D600FF00FF0064646400A1A1A1004444
      45003E3E3E00686868007C7C7D006B6B6B006C6C6C00939393006B6B6B003535
      35006F6F6F009F9F9F007F7F7F00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00CFCFCF0041414100CFCFCF00FF00FF00FF00FF00FF00FF0041414100CFCF
      CF00FF00FF00FF00FF00FF00FF00FF00FF0098989800412C0800553A08008A60
      0F00AB751000BD9F6700AC751000B98D3A00F6F4F200AC7A1D00B5914D00C0A4
      6E00F6F5F200AB75100083580E009C9C9C008E8EDF003737DC001F1FDA009A9A
      DD00FF00FF00D1D1ED005353D0002323D9002222D9002121D8002222DC006C6C
      D8009A9ADF002424DA002121D9007C7CDD00FF00FF0064646400A7A7A7004A4A
      4A00424242004B4B4B0079797900838384007474740048484800282828005F5F
      5F0051515100A0A0A000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00D0D0D00045454500D0D0D000FF00FF00FF00FF00FF00FF0045454500D0D0
      D000FF00FF00FF00FF00FF00FF00FF00FF00989898003E280700503506008359
      0B00A26B0B00B28F5200AF8E5000D3C2A100D8C7AA00A26B0B00CCB78F00AB7D
      2A00F3F1EE00A16B0B007B500B009C9C9C00ACACE3005353E7002D2DE5006D6D
      D800FF00FF00FF00FF00FF00FF00B4B4E5004646D9003535E7003131E4003030
      E4002D2DE0003030E2003232E3009D9DE000FF00FF0064646400AFAFAF005757
      5800484848007E7E7F00696969004E4E4E0069696900919191003E3E3E006161
      610063636300E9E9E900FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00D1D1D1004A4A4A00D1D1D100FF00FF00FF00FF00FF00FF004A4A4A00D1D1
      D100FF00FF00FF00FF00FF00FF00FF00FF00989898003A2505004C3104007D53
      09009963080099661100AC864400E5D9C400B49157009963080096640F00A381
      4900A582470099630800754A08009C9C9C00DEDEF1007F7FE1004343E6004545
      E100CFCFEC00FF00FF00FF00FF00FF00FF00F6F6FC009696DC004C4CDD004343
      E4004242E4004242E5005454DD00D8D8EF00FF00FF0064646400B7B7B7006868
      6800575757009F9F9F0095959500FF00FF00F5F5F5004C4C4C007D7D7D003838
      3800959595004A4A4A00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00D2D2D2004D4D4D00D2D2D200FF00FF00FF00FF00FF00FF004D4D4D00D2D2
      D200FF00FF00FF00FF00FF00FF00FF00FF009898980038220400492E0200784E
      0600925C0400925C0400B1925E00F1EEEA0094600E00925C0400925C0400925C
      0400925C0400925C0400704506009C9C9C00FF00FF00ADADE1007D7DF0005151
      E8006868DF00D3D3EE00FF00FF00FF00FF00FF00FF00FF00FF00BBBBE5005A5A
      E4005454E7006060EC009C9CDD00FF00FF00FF00FF0064646400BCBCBC007676
      760067676700A5A5A70097979700FF00FF00FF00FF0088888800979797002F2F
      2F004F4F4F0083838300D9D9D900FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00BDBDBD0051515100BDBDBD00FF00FF00FF00FF00D3D3D30051515100BDBD
      BD00FF00FF00FF00FF00FF00FF00FF00FF009A9A9A0035200300462B0100744A
      04008D5702008D570200976B2700AD9064008D5702008D5702008D5702008D57
      02008D5702008D5702006B4004009D9D9D00FF00FF00FF00FF009B9BE0008787
      F2006767EB007272E8008C8CDC00AAAAE100ABABE1008F8FDC007373E5006969
      EA007676EF008686DE00FAFAFD00FF00FF00FF00FF0064646400C2C2C2008484
      840075757500ADADAD009A9A9A00FF00FF00FDFDFD004E4E4E00868686003232
      34004444440081818100CCCCCC00FF00FF00FF00FF00FF00FF00FF00FF00A9A9
      A900535353005353530053535300D4D4D400D4D4D40053535300535353005353
      5300D4D4D400FF00FF00FF00FF00FF00FF00A9A9A900311C0400422800007147
      0300895300008953000089530000895300008953000089530000895300008953
      0000895300008651000061390400A8A8A800FF00FF00FF00FF00F1F1F900A2A2
      E100A5A5F5008383F0007F7FF0008282F0008383F0008080F0008080F0009595
      F3009494E000EBEBF600FF00FF00FF00FF00FF00FF0064646400C5C5C5008D8D
      8F00828282009F9F9E006E6E6E004F4F50005F5F5F00989899004F4F4F003737
      37005F5F5F0080808000E2E2E200FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00E4E4E40040393400301C03005635
      0500663C0200663C0200663C0200663C0200663C0200663C0200663C0200663C
      0200653B02005F3703004B3D3000E2E2E200FF00FF00FF00FF00FF00FF00FCFC
      FE00B6B6E200AAAAE700AEAEF200A6A6F300A4A4F200A9A9F200A1A1E600B1B1
      E100F9F9FD00FF00FF00FF00FF00FF00FF00FF00FF0064646400D5D5D500A9A9
      AB00A2A2A3009E9E9F00ACACAC00AAAAAA0098989A0075757500646464007373
      7300B0B0B0004A4A4A00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00E4E4E400A9A9A9009A9A
      9A00989898009898980098989800989898009898980098989800989898009898
      980099999900A7A7A700E2E2E200FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00DDDDF200B8B8E300BBBBE600BBBBE700B6B6E300DBDBF000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0064646400686868006565
      64006464640063636300616161005F5F5F005B5B5B005A5A5A00585858005E5E
      5E005F5F5F00F8F8F800FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00E3D0A300C7A24800BD922B00C59E4000DEC89300FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00F0FBFF0066CCFF0066CC
      FF003399FF0066CCFF0099CCFF00F8F8F800DDDDDD0033663300336600003366
      0000336600003366000033660000EAEAEA00FF00FF00997A3D00453517004838
      1900483819004838190048381900483819004838190048381900483819004838
      19004838190045351700997A3D00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FDFDFD00F9F9F900F4F4F400F1F1F100F1F1F100F4F4F400F9F9F900FDFD
      FD00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00E1CC
      9900BA8A1400B6830500B8881000C0952B00C2983300BC8E1C00B8860C00DAC0
      8100FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0066CCCC000099FF000099
      FF000099FF0033CCFF003399FF0066CCFF00FF00FF00B2B2B200336600003399
      000033990000336600003366000033660000997A3D006C542500795E2A007A5F
      2A007A5F2A007A5F2A007A5F2A007A5F2A007A5F2A007A5F2A007A5F2A007A5F
      2A007A5F2A00795E2A006C542500997A3D00FF00FF00FF00FF00FF00FF00FEFE
      FE00FCFCFC00F7F7F700EEEEEE00E7E7E800E7E7E800EEEEEE00F7F7F700FCFC
      FC00FEFEFE00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00DABF7900BA86
      0700C59B3100EBDDBB00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00D5B6
      6A00D1B05B00FF00FF00FF00FF00FF00FF00D6E7E7003399CC0000CCFF0000CC
      FF0000CCFF000099FF0033CCFF003399FF00F0FBFF00F8F8F800339933003399
      000033990000339900003399000033660000493919007C602B007D612B007D61
      2B007D612B007D612B007D612B007D612B007D612B007D612B007D612B007D61
      2B007D612B007D612B007C602B0049391900FF00FF00FF00FF00FF00FF00FF00
      FF00DFDFDF00BCBCBC00B4B4B500AEAEAE00AEAEAE00D1D1D100F7F7F700FDFD
      FD00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00EBDBB200BE8B0600DABF
      7500FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00E3CE9600FF00FF00FF00FF00F8F8F8003399CC0000CCFF0000CC
      FF0000CCFF0000CCFF000099FF003399CC00FF00FF00FF00FF00669933003399
      0000339900003399000033990000336600004D3C1B0080642D0080642D008064
      2D0080642D0080642D0080642D0080642D0080642D0080642D0080642D008064
      2D0080642D0080642D0080642D004D3C1B00FF00FF00FF00FF00FF00FF00FF00
      FF00C1C1C100565656000C0C0C000C0C0C0050505000B5B5B600F9F9F900FEFE
      FE00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00C7981600DEC27600FF00
      FF00FF00FF00FF00FF00CCA12C00CEA53500E5D09600ECDDB400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00D6E7E7003399CC000099
      CC0000CCCC000099CC003399CC00D6E7E700FF00FF00DDDDDD00339900003399
      0000339900003399000033990000339900004F3E1C0083672F0083672F008367
      2F0083672F0083672F0083672F0083672F0083672F0083672F0083672F008367
      2F0083672F0083672F0083672F004F3E1C00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00EAEAEA000C0C0C000C0C0C00D8D8D800F0F0F000FAFAFA00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00D0A72C00FF00FF00FF00
      FF00E3CA8100CC9F1B00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00CCCC9900F1F1F100FF00FF00CCFF
      FF00C6D6EF0099CCCC00F1F1F100FF00FF00F8F8F80066993300339900003399
      00003399000033990000339900003399000051401D00876A3100876A31008B6F
      3800F9F8F500FFFFFF00FFFFFF00D6CCB900876A3100876A3100876A3100876A
      3100876A3100876A3100876A310051401D00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FAFAFA000C0C0C000C0C0C00E6E6E600F0F0F000FAFAFA00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00E3C87500EFE1B400FF00FF00EFDF
      B000CFA11500FF00FF00FF00FF00FF00FF00F1E4BB00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00993333009966330099666600CC99
      6600FFCCCC00FF00FF00FF00FF00EAEAEA006699330033990000339900003399
      00003399000033990000339900003399000053411F008B6D33008B6D3300886B
      320048391B00453619005B4E3400F5F4F2008B6D330090743D00DED6C5008B6D
      33008B6D33008B6D33008B6D330053411F00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FAFAFA000C0C0C000C0C0C00E6E6E600F0F0F000FAFAFA00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00DEBB4B00FF00FF00FF00FF00D7AC
      2100EDDBA000FF00FF00FF00FF00E6CB7500FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF009966330099663300993300009933
      0000EAEAEA00FF00FF00E3E3E300669933003399000033990000339900003399
      000033990000339900003399000033990000564420008F7135008F7135008F71
      3500DFD7C600FFFFFF00FFFFFF00C6C1B7008F71350093774000F5F4F2008F71
      35008F7135008F7135008F71350056442000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FAFAFA000C0C0C000C0C0C00E6E6E600F0F0F000FAFAFA00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00E7CA6A00FF00FF00FF00FF00DAAC
      1500FF00FF00FF00FF00F1E0A600FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00996600009966000099663300CC99
      9900FF00FF00FF00FF00C0DCC000336600003399000033990000339900003399
      0000339900003399000033990000339900005946210094743700947437009A7C
      4300F9F9F700534326004A3A1B00624C24009474370096784100F5F4F2009474
      370094743700947437009474370059462100FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FAFAFA000C0C0C000C0C0C00E6E6E600F0F0F000FAFAFA00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00F4E3AB00FF00FF00F5E8BA00E6C1
      4300FF00FF00FF00FF00E4BD3A00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF0099663300CCCC9900FF00FF00F1F1
      F100F0CAA600E3E3E300FF00FF0099CC99003399000033990000339900003399
      0000339900003399000033990000339900005B48220098783900987839009374
      3700D1CDC500FFFFFF00FFFFFF00F3EFE8009C7D4000FAF8F600FFFFFF00FFFF
      FF00F3EFE80098783900987839005B482200FEFEFE00FDFDFD00FCFCFC00FDFD
      FD00FEFEFE00FAFAFA000C0C0C000C0C0C00E6E6E600F0F0F000FAFAFA00FEFE
      FE00FDFDFD00FCFCFC00FDFDFD00FEFEFE00FF00FF00FF00FF00F7EABC00EDD0
      6800FF00FF00FF00FF00E3B51200FF00FF00FF00FF00F3DF9800FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00E3E3E300FF00FF00F1F1F100CC66
      3300CC660000CC660000F0CAA600FF00FF00A4A0A00033663300339900003399
      0000339900003399000033663300003399005E4A23009C7B3B009C7B3B009C7B
      3B00624D25004E3D1D004E3D1D005744210099793A005B4B2C00F5F4F2004E3D
      1D00574421009C7B3B009C7B3B005E4A2300FDFDFD00FBFBFB00F9F9F900F9F9
      F900FBFBFB00F9F9F9000C0C0C000C0C0C00E6E6E600F0F0F000F9F9F900FBFB
      FB00F9F9F900F9F9F900FBFBFB00FDFDFD00FF00FF00FF00FF00FF00FF00EECD
      5100FF00FF00FF00FF00E9BE1D00FF00FF00FF00FF00F0D56E00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00CC999900CC66
      0000CC660000CC660000CC996600FF00FF00FF00FF003333CC000000CC000033
      99000033CC000000CC000000CC000000CC00604C2500A07E3D00A07E3D00A07E
      3D00A07E3D00A07E3D00A07E3D00A07E3D00A07E3D009B7A3B00D3CEC500FFFF
      FF00F4F0E800A07E3D00A07E3D00604C2500FCFCFC00F8F8F800F2F2F200F1F1
      F200F5F5F500F4F4F4000C0C0C000C0C0C00E4E4E400EDEDED00F4F4F400F5F5
      F500F1F1F200F2F2F200F8F8F800FCFCFC00FF00FF00FF00FF00FF00FF00F1CF
      5100FF00FF00FF00FF00F3D86F00FF00FF00FF00FF00FF00FF00F0CE4A00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00CC663300CC66
      0000CC660000CC660000CC996600FF00FF00FF00FF006666CC000000FF000000
      FF000000FF000000FF000000CC000000CC00624D2600A3813F00A3814000A381
      3F00A3813F00A3813F00A3813F00A3813F00A3813F00A3813F00665128005140
      1F005B482300A3814000A3813F00624D2600FCFCFC00CBCBCB00E2E2E200EEEE
      EE00F1F1F100F1F1F1000C0C0C000C0C0C00E5E5E500ECECEC00F1F1F100E2E2
      E200C4C4C400F1F1F100F7F7F700FCFCFC00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00F3CE4000FF00FF00FF00FF00FF00FF00F7E2
      9000F6DB7200F8E69F00FF00FF00FF00FF00FF00FF00F8F8F800CC663300CC66
      0000CC660000CC660000CC999900FF00FF00FF00FF003333CC000000FF000000
      FF000000FF000000FF000000FF000000CC00604D2600A5834000AA8A4A00A684
      4200A6844100A6844100A6844100A6844100A6844100A6844100A6844100A684
      4100A6844200AA8A4A00A5834000604D2600FDFDFD00474747009B9B9B00EEEE
      EE00EFEFEF00EFEFEF000C0C0C000C0C0C00E9E9EA00EDEDED00EFEFEF009999
      9A0044444400F1F1F200F9F9F900FDFDFD00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00F7D96200FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00CC996600CC66
      0000CC660000CC660000EAEAEA00FF00FF00CCCCFF000000FF000000FF000000
      FF000000FF000000FF000000FF000000CC00997A3D00997A3D00C2A97900C3AB
      7B00C3AB7B00C3AB7B00C3AB7B00C3AB7B00C3AB7B00C3AB7B00C3AB7B00C3AB
      7B00C3AB7B00C2A97900997A3D00997A3D00FEFEFE006666660038383800E7E7
      E700F5F5F500F5F5F5000C0C0C000C0C0C00F3F3F300F4F4F400E7E7E7003838
      380064646400F8F8F800FBFBFB00FEFEFE00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00D7D7D7009966
      330099330000CC999900FF00FF00F1F1F1003333CC000000CC000000FF000000
      FF000000FF000000FF000000FF00F1F1F100FF00FF00997A3D006E5A3400715E
      3600715E3600715E3600715E3600715E3600715E3600715E3600715E3600715E
      3600715E36006E5A3400997A3D00FF00FF00FF00FF00858585000C0C0C001B1B
      1B0048484800484848000C0C0C000C0C0C0048484800484848001B1B1B000C0C
      0C0084848400FCFCFC00FEFEFE00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00E0F0F2001294A3001395A50061B8C200DEEFF200FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00ECF6F7001D99A90050C3D2005BD3E10034B6C7001093A40056B3
      BF00EBF5F700FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00B6835C00A4653400A4653400B6835C00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF003AA7B40039B6C6005FD8E70026CADF004ED4E5006DD9E70035B5
      C5001998A700D9EDF000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0080000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00A4653400E6CEB700E6CEB700A4653400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00BCE0E400229EAD006CDAE80010C5DC0003C2DA0003C2DA0015C6DC005BD7
      E70056C8D6001295A500C0E2E600FF00FF00FF00FF00FF00FF00FF00FF008000
      000080000000FF00FF00FF00FF00FF00FF00FF00FF008000000080000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00A4653400E6CEB700D9AD8600A4653400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF002BA1B0005ECFDD0046DAED0018D0E70011CBE30007C4DC0003C2DA0003C2
      DA004CD3E40058CDDC000E92A300E3F2F400FF00FF00FF00FF00FF00FF008000
      00000080000080000000FF00FF00FF00FF00FF00FF0080000000008000008000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00A4653400E6CEB700D9AD8600A4653400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00E5F3
      F4001897A7008BEDFB003CE5FC0037E4FB002FDEF60023D7EE0014CDE50004C3
      DB0003C2DA0056D6E60036B7C60057B4BF00FF00FF00FF00FF00FF00FF008000
      0000008000000080000080000000FF00FF00FF00FF0080000000008000000080
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00B6835C00A465
      3400A4653400A4653400A4653400D9AD8600D9AD8600A4653400A4653400A465
      3400A4653400B6835C00FF00FF00FF00FF00FF00FF00FF00FF00B6835C00A465
      3400A4653400A4653400A4653400A4653400A4653400A4653400A4653400A465
      3400A4653400B6835C00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00A0CF
      DA0037B3C2008AEFFD005FEAFD0061EBFD0052E9FD003CE6FD002ADBF30018D0
      E70010C6DC0049D2E40067D4E2001696A700FF00FF00FF00FF00FF00FF008000
      000000800000008000000080000080000000FF00FF0080000000008000000080
      000000800000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00A4653400E5CC
      B400DBB79500DBB69400DAB49200DAB39000D9AD8600D8AA8300D7A87F00D7A6
      7D00E0BE9F00A4653400FF00FF00FF00FF00FF00FF00FF00FF00A4653400E5CC
      B400DBB79500DBB69400DAB49200DAB39000D9AD8600D8AA8300D7A87F00D7A6
      7D00E0BE9F00A4653400FF00FF00FF00FF00FF00FF00FF00FF00F8FBFC002846
      AF001544AD0084EAFB006BECFD0084EFFD006DECFD0052E9FD0044E5FB0065E3
      F30077DDEB0049C1CF0025A2B1001595A500FF00FF00FF00FF00FF00FF008000
      000000800000008000000080000000800000FF00FF0080000000008000000080
      00000080000080000000FF00FF00FF00FF00FF00FF00FF00FF00A4653400E8D3
      C000E7D1BB00E7D1BC00E6CEB700E6CEB700E6CEB700E6CEB700E6CDB600E6CC
      B500E6CCB600A4653400FF00FF00FF00FF00FF00FF00FF00FF00A4653400E8D3
      C000E7D1BB00E7D1BC00E6CEB700E6CEB700E6CEB700E6CEB700E6CDB600E6CC
      B500E6CCB600A4653400FF00FF00FF00FF00FF00FF00A0D3DA001495A50030A8
      BD00284ABB001D38B80061D8F60063EAFD006CEBFD007DEEFD0088EAF80048BF
      CD000C92A2005CB6C100BFE1E600FDFEFE00FF00FF00FF00FF00FF00FF008000
      000000800000008000000080000080000000FF00FF0080000000008000000080
      000000800000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00B6835C00A465
      3400A4653400A4653400A4653400E6CEB700E6CEB700A4653400A4653400A465
      3400A4653400B6835C00FF00FF00FF00FF00FF00FF00FF00FF00B6835C00A465
      3400A4653400A4653400A4653400A4653400A4653400A4653400A4653400A465
      3400A4653400B6835C00FF00FF00FF00FF00FF00FF00A5D6DC000991A1004FC8
      D80068DCEC00336DC8000D1BAB0062B1D70072DCEA0048BFCD001193A50060B8
      C300E4F2F400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      0000008000000080000080000000FF00FF00FF00FF0080000000008000000080
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00A4653400E6CEB700E6CEB700A4653400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF007EB0C2000188
      9C0041BDCD0077DEEB001E6DB2001B4BAA002DA2B00088C9D100EAF5F600FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      00000080000080000000FF00FF00FF00FF00FF00FF0080000000008000008000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00A4653400E6CEB700E6CEB700A4653400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FDFDFD006A95B1000B5585000B76
      B2000188A10032AEBE0028A4B400C2E3E700FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      000080000000FF00FF00FF00FF00FF00FF00FF00FF008000000080000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00A4653400E6CEB700E6CEB700A4653400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF0090AFC4000D598B000F7ABC00107D
      C1000D5A8A00319CAD00008B9C00D6ECEF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0080000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00B6835C00A4653400A4653400B6835C00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00125684000C72B200107DC1000A6B
      A90025648E00FDFDFE007DC3CC00ECF6F700FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF001A5C88000A69A6000B6DAB000A51
      8000BBCEDB00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00C4D4DF0025658F001C5D8900B8CC
      D900FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF008000000080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00800000000080000080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF008000000080000000FF00FF00FF00FF00FF00FF00FF00FF008000
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      00000080000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008400
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0080000000008000000080000080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00800000000080000080000000FF00FF00FF00FF00FF00FF00800000000080
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      0000008000000080000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008400
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084000000840000008400
      00008400000084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      000000800000008000000080000080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      0000008000000080000080000000FF00FF00FF00FF0080000000008000000080
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      000000800000008000000080000080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00840000008400
      00008400000084000000FF00FF00FF00FF00FF00FF00FF00FF00800000000080
      000000800000008000000080000080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000080
      0000008000000080000080000000FF00FF008000000000800000008000000080
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      00000080000000800000008000000080000080000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008400
      00008400000084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      000000800000008000000080000080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00800000000080
      0000008000000080000080000000FF00FF000080000000800000008000000080
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      000000800000008000000080000080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084000000FF00
      FF008400000084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0080000000008000000080000080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000080
      0000008000000080000080000000FF00FF008000000000800000008000000080
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      0000008000000080000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008400
      0000FF00FF00FF00FF00FF00FF00FF00FF008400000084000000FF00FF00FF00
      FF00FF00FF0084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00800000000080000080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      0000008000000080000080000000FF00FF00FF00FF0080000000008000000080
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      00000080000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0084000000840000008400000084000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF008000000080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00800000000080000080000000FF00FF00FF00FF00FF00FF00800000000080
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0080000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF008000000080000000FF00FF00FF00FF00FF00FF00FF00FF008000
      000080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0080000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF000000FF000000FF000000FF000000FF000000FF000000FF000000
      FF000000FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF000000FF000000FF000000FF000000FF000000FF000000FF000000
      FF000000FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF000000FF000000FF000000FF000000FF000000FF000000FF000000
      FF000000FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      FF000000FF000000FF000000FF000000FF000000FF000000FF000000FF000000
      FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      FF000000FF000000FF000000FF000000FF000000FF000000FF000000FF000000
      FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      FF000000FF000000FF000000FF000000FF000000FF000000FF000000FF000000
      FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF000000FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0000FFFF0000FFFF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF000000FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0000FFFF0000FFFF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000FF000000FF0000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000000000000000000000000000000000000000000000000000FF000000
      FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      000000000000000000000000000000FFFF0000FFFF0000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000FF000000FF0000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000000000000000000000000000000000000000000000000000FF000000
      FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      000000000000000000000000000000FFFF0000FFFF0000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000FF000000FF0000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000000000000000000000000000000000000000000000000000FF000000
      FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      000000000000000000000000000000FFFF0000FFFF0000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF000000000000000000000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF000000000000000000000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF000000000000000000000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00000000000000000000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00000000000000000000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00000000000000000000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF005A840000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF005A8C0000BDE7000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF000000000000000000FF00FF000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF006394
      0000BDEF000000000000FF00FF00FF00FF00FF00FF00FF00FF000000FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF000000000000000000FF00FF000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00080808000808080008080800FF00FF00FF00FF0063940800C6F7
      080008080800FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000808
      080008080800ADADAD00ADADAD00ADADAD000808080008080800C6F708000808
      0800FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0008080800847B
      7B00B5B5B500B5B5B50000000000B5B5B500B5B5B500847B7B0008080800FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF0000000000000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000000000000000FF000000FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0010101000BDBD
      BD00BDBDBD00000000001010100000000000BDBDBD00BDBDBD0010101000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF00000000000000000000000000000000000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000000000000000FF000000FF000000FF000000FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000000000000000000000000000000000000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0010101000BDBDBD00BDBD
      BD00BDBDBD00BDBDBD0010101000BDBDBD00BDBDBD00BDBDBD00BDBDBD001010
      1000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000000000000000FF000000FF000000FF000000FF000000
      FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF0018181800C6C6C600C6C6
      C600C6C6C600C6C6C60018181800B5B5B500BDBDBD00C6C6C600C6C6C6001818
      1800FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF00000000000000000000000000000000000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000000000000000FF000000FF000000FF000000FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000000000000000000000000000000000000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0018181800C6C6C600F7F7
      F700C6C6C600C6C6C60018181800C6C6C600C6C6C600C6C6C600C6C6C6001818
      1800FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF0000000000000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000000000000000FF000000FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0018181800FFFF
      FF00FFFFFF00000000001818180000000000CECECE00CECECE0018181800FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00212121008484
      8400FFFFFF00FFFFFF0000000000CECECE00CECECE008484840021212100FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF002121
      210021212100D6D6D600D6D6D600D6D6D6002121210021212100FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00292929002929290029292900FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000000000000000000000000000000000000000
      000000000000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF0000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FFFFFF000000FF000000FF000000FF000000
      FF000000FF000000FF00FFFFFF0000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FFFFFF000000FF000000FF000000FF000000
      FF000000FF000000FF00FFFFFF0000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FFFFFF000000FF000000FF000000FF000000
      FF000000FF000000FF00FFFFFF0000000000FF00FF00FF00FF009C9C9C009C9C
      9C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF009C9C9C009C9C
      9C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF0000000000FF00FF009C9C9C009C9C9C009C9C
      9C009C9C9C009C9C9C00FF00FF00FF00FF00FF00FF000000FF000000FF000000
      FF000000FF000000FF00FF00FF00FF00FF00FF00FF000000FF000000FF000000
      FF000000FF000000FF00FF00FF00FF00FF00FF00FF009C9C9C009C9C9C009C9C
      9C009C9C9C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FFFFFF000000000000000000000000000000
      00000000000000000000FFFFFF00000000009C9C9C009C9C9C009C9C9C00FF00
      FF00FF00FF009C9C9C009C9C9C000000FF000000FF000000FF00FF00FF00FF00
      FF000000FF000000FF000000FF00FF00FF000000FF000000FF000000FF00FF00
      FF00FF00FF000000FF000000FF000000FF009C9C9C009C9C9C00FF00FF00FF00
      FF009C9C9C009C9C9C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00000000000000000000000000FF00FF00FF00FF00000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00000000009C9C9C009C9C9C00FF00FF00FF00
      FF00FF00FF00FF00FF009C9C9C009C9C9C000000FF00FF00FF00FF00FF00FF00
      FF00FF00FF000000FF000000FF00FF00FF000000FF000000FF00FF00FF00FF00
      FF00FF00FF00FF00FF000000FF009C9C9C009C9C9C00FF00FF00FF00FF00FF00
      FF00FF00FF009C9C9C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF000000000000000000000000000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000000000000000000000000000000000000000
      0000000000000000000000000000000000009C9C9C009C9C9C00FF00FF00FF00
      FF00FF00FF00FF00FF009C9C9C000000FF000000FF00FF00FF00FF00FF00FF00
      FF00FF00FF000000FF000000FF00FF00FF000000FF000000FF00FF00FF00FF00
      FF00FF00FF00FF00FF000000FF000000FF009C9C9C00FF00FF00FF00FF00FF00
      FF00FF00FF009C9C9C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00000000000000000000000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF000000000000000000FF00FF00FF00FF009C9C9C009C9C9C00FF00FF00FF00
      FF00FF00FF00FF00FF009C9C9C009C9C9C000000FF00FF00FF00FF00FF00FF00
      FF00FF00FF000000FF000000FF00FF00FF000000FF000000FF00FF00FF00FF00
      FF00FF00FF00FF00FF000000FF009C9C9C009C9C9C00FF00FF00FF00FF00FF00
      FF00FF00FF009C9C9C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF000000000000000000000000000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000000000000000000000000000FF00FF009C9C9C009C9C9C009C9C9C00FF00
      FF00FF00FF009C9C9C009C9C9C000000FF000000FF000000FF00FF00FF00FF00
      FF000000FF000000FF000000FF00FF00FF000000FF000000FF000000FF00FF00
      FF00FF00FF000000FF000000FF000000FF009C9C9C009C9C9C00FF00FF00FF00
      FF009C9C9C009C9C9C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00000000000000000000000000FF00FF00FF00FF00000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF000000000000000000000000000000
      00000000000000000000000000000000000000000000FF00FF00FF00FF00FF00
      FF000000000000000000FF00FF00FF00FF00FF00FF009C9C9C009C9C9C009C9C
      9C009C9C9C009C9C9C00FF00FF00FF00FF00FF00FF000000FF000000FF000000
      FF000000FF000000FF00FF00FF00FF00FF00FF00FF000000FF000000FF000000
      FF000000FF000000FF00FF00FF00FF00FF00FF00FF009C9C9C009C9C9C009C9C
      9C009C9C9C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF000000
      000000000000FF00FF00FF00FF00FF00FF0000000000FFFFFF00CED6D600CED6
      D600CED6D600CED6D600CED6D600CED6D60000000000FF00FF00FF00FF00FF00
      FF000000000000000000FF00FF00FF00FF00FF00FF00FF00FF009C9C9C009C9C
      9C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000FF000000
      FF000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF009C9C9C009C9C
      9C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF000000000000000000FF00FF00FF00FF0000000000FFFFFF00CED6D600CED6
      D600CED6D6000000FF000000FF00CED6D60000000000FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF0000000000FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF0000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF008484840000000000000000000000
      00000000000000000000000000000000000084848400FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF008400000084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0084000000840000008400000084000000840000008400
      000084000000840000008400000084000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0084000000FF00FF00FF00FF0084000000FF00FF00FF00FF00840000008400
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00840000008400000084000000840000008400
      000084000000840000008400000084000000FF00FF0000000000000000000000
      0000000000000000000084000000FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF0084000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0084000000FF00FF00FF00FF0084000000FF00FF0084000000FF00FF00FF00
      FF0084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0084000000FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00840000000000000084848400008484008484
      8400008484008484840084000000FFFFFF000000000000000000000000000000
      00000000000000000000FFFFFF0084000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0084000000FF00FF00FF00FF0084000000FF00FF0084000000FF00FF00FF00
      FF0084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0084000000FFFFFF0000000000000000000000
      00000000000000000000FFFFFF00840000000000000000848400848484000084
      8400848484000084840084000000FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF0084000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00840000008400000084000000FF00FF0084000000FF00FF00FF00
      FF0084000000FF00FF00FF00FF00FF00FF00FF00FF0000000000000000000000
      000000000000000000000000000084000000FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00840000000000000084848400008484008484
      8400008484008484840084000000FFFFFF00000000000000000000000000FFFF
      FF0084000000840000008400000084000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0084000000FF00FF0084000000840000008400
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF0084000000FFFFFF0000000000000000000000
      00000000000000000000FFFFFF00840000000000000000848400848484000084
      8400848484000084840084000000FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF0084000000FFFFFF0084000000FF00FF00FF00FF00FF00FF00840000008400
      0000840000008400000084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00840000000000000084000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFFFF000000
      000000000000000000000000000084000000FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00840000000000000084848400008484008484
      8400008484008484840084000000FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF008400000084000000FF00FF00FF00FF00FF00FF00FF00FF00840000008400
      00008400000084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF0084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF0084000000FFFFFF000000000000000000FFFF
      FF00840000008400000084000000840000000000000000848400848484000084
      8400848484000084840084000000840000008400000084000000840000008400
      00008400000000000000FF00FF00FF00FF00FF00FF00FF00FF00840000008400
      000084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF0084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00000000000000000000000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFFFF000000
      000000000000000000000000000084000000FFFFFF00FFFFFF00FFFFFF00FFFF
      FF0084000000FFFFFF0084000000FF00FF000000000084848400008484008484
      8400008484008484840000848400848484000084840084848400008484008484
      84000084840000000000FF00FF00FF00FF00FF00FF00FF00FF00840000008400
      0000FF00FF0084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF0084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0000000000FF00FF0000000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF0084000000FFFFFF00FFFFFF00FFFFFF00FFFF
      FF008400000084000000FF00FF00FF00FF000000000000848400848484000000
      0000000000000000000000000000000000000000000000000000000000008484
      84008484840000000000FF00FF00FF00FF00FF00FF00FF00FF0084000000FF00
      FF00FF00FF00FF00FF008400000084000000FF00FF00FF00FF00FF00FF00FF00
      FF0084000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF000000000000000000FF00FF000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFFFF000000
      000000000000FFFFFF0000000000840000008400000084000000840000008400
      000084000000FF00FF00FF00FF00FF00FF000000000084848400848484000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000008484
      84000084840000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF008400000084000000840000008400
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFFFF00FFFF
      FF00FFFFFF00FFFFFF0000000000FFFFFF0000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF000000000000848400848484000084
      84000000000000FFFF00000000000000000000FFFF0000000000848484000084
      84008484840000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFFFF00FFFF
      FF00FFFFFF00FFFFFF000000000000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000000000000000
      0000000000000000000000FFFF0000FFFF000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000000000000000
      0000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF0000000000000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00000000000000000000000000000000000000
      0000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00840000008400000000000000FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00313131003131310031313100FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084848400C6C6C600C6C6
      C600C6C6C600C6C6C600C6C6C600C6C6C600C6C6C600C6C6C600C6C6C600C6C6
      C600C6C6C60000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF008400000084000000FFFFFF00000000000000000000000000848484008484
      8400848484008484840000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00313131003131310000A5AD0000A5AD0000A5AD0031313100FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084848400FFFFFF00C6C6
      C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
      C600C6C6C60000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008400
      000084000000FFFFFF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000084848400FF00FF00FF00FF00FF00FF00FF00FF003131
      31003131310000A5AD0000A5AD0000F7FF0000F7FF0000F7FF0000A5AD003131
      3100FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF008484840000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF000000000084848400FF00FF00FF00FF0084848400FFFFFF00FFFF
      FF00C6C6C600FFFFFF008400000084000000840000008400000084000000FFFF
      FF00C6C6C60000000000FF00FF00FF00FF00FF00FF00FF00FF00840000008400
      0000FFFFFF00FF00FF00FF00FF0000000000000000000000000084848400FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00313131003131310000A5
      AD0000A5AD0000F7FF0000F7FF00633100006331000000A5AD0000F7FF0000A5
      AD0031313100FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00C6C6
      C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
      C600C6C6C60000000000FF00FF00FF00FF00FF00FF00FF00FF0084000000FFFF
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF006331000000A5AD0000A5AD0000F7
      FF0000F7FF00633100007B5A0000DEA57B00DEA57B006331000000A5AD0000F7
      FF0000A5AD0031313100FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00FFFF
      FF0084000000840000008400000084000000840000008400000084000000FFFF
      FF00C6C6C60000000000FF00FF00FF00FF00FF00FF00FF00FF0084000000FFFF
      FF000000000000000000000000000000000084848400FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF006331000000F7FF0000F7FF006331
      00007B5A0000BD730000BD730000BD730000BD730000DEA57B006331000000A5
      AD0000F7FF0000A5AD0031313100FF00FF00FF00FF000000FF0000000000FF00
      FF00FF00FF00FF00FF0000000000FF00FF0000000000FF00FF0000000000FF00
      FF0000000000FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00C6C6
      C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
      C600C6C6C60000000000FF00FF00FF00FF00FF00FF00FF00FF00840000008400
      0000FF000000FF000000FF000000840000000000000084848400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00633100006331000063310000BD73
      0000BD730000BD73000000F7FF00BD730000BD730000BD730000DEA57B006331
      000000A5AD0000F7FF0000A5AD0031313100FF00FF000000FF000000FF000000
      0000FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00FFFF
      FF00C6C6C600FFFFFF008400000084000000840000008400000084000000FFFF
      FF00C6C6C60000000000FF00FF00FF00FF00FF00FF008484840000000000FF00
      0000FF000000FF000000FF0000008400000000FFFF000000000084848400FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00633100007B5A0000A5730000BD73
      0000BD730000BD7300006BF7FF00BD730000BD730000BD730000BD730000DEA5
      7B006331000000A5AD0031313100FF00FF00FF00FF000000FF000000FF000000
      FF0000000000FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00C6C6
      C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
      C600C6C6C60000000000FF00FF00FF00FF00FF00FF0000000000FF000000FF00
      0000FF000000FF000000FF0000008400000000FFFF0000FFFF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0063310000FF9C2900DEA5
      7B00BD730000BD730000BD730000BD73000000F7FF0000F7FF00BD730000BD73
      0000DEA57B006331000031313100FF00FF00FF00FF000000FF000000FF000000
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00FFFF
      FF00C6C6C600FFFFFF008400000084000000840000008400000084000000FFFF
      FF00C6C6C60000000000FF00FF00FF00FF00FF00FF000000000084000000FF00
      0000FF000000FF000000FF000000FF0000008400000000FFFF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0063310000FF9C
      2900DEA57B00BD730000BD730000BD730000BD7300006BF7FF0000F7FF0000F7
      FF00BD730000DEA57B0031313100FF00FF00FF00FF000000FF000000FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00C6C6
      C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
      C600C6C6C60000000000FF00FF00FF00FF00FF00FF000000000000FFFF008400
      0000FF000000FF000000FF000000FF0000008400000000FFFF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF006331
      0000FFFF7B00DEA57B00BD7300006BF7FF00BD730000BD73000000F7FF0000F7
      FF00BD730000BD730000DEA57B0031313100FF00FF000000FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00FFFF
      FF008400000084000000840000008400000084000000FFFFFF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF000000000000FFFF0000FF
      FF0084000000FF000000FF0000008400000000FFFF0000FFFF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0063310000FFFF7B00DEA57B00BD7300006BF7FF0000F7FF0000F7FF00BD73
      0000DEA57B00FF9C29007B5A000063310000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00C6C6
      C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600C6C6C600FFFF
      FF0084848400FF00FF00FF00FF00FF00FF00FF00FF00848484000000000000FF
      FF0000FFFF00FF000000FF00000000FFFF0000FFFF000000000084848400FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF0063310000FFFF7B00DEA57B00BD730000BD730000DEA57B00FF9C
      29007B5A000063310000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF008484840000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF000000000084848400FF00FF00FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00C6C6C6008484
      8400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00848484000000
      0000FF000000FF000000FF000000FF0000000000000084848400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0063310000FFFF7B00FFFF7B00FFFF7B007B5A00006331
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084848400848484008484
      840084848400848484008484840084848400848484008484840084848400FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484
      84000000000000000000000000000000000084848400FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00633100006331000063310000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084848400848484008484
      8400848484008484840084848400848484008484840084848400848484008484
      8400848484008484840000000000FF00FF000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000FF00FF0000000000FFFFFF00000084000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF008484840000000000FF00FF0084848400FFFFFF00C6C6C600FFFF
      FF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFF
      FF00C6C6C600FFFFFF0000000000FF00FF00000000000000FF00FFFFFF000000
      840000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF000000
      FF00FFFFFF000000FF00FFFFFF00FF000000FF000000FF000000FFFFFF000084
      0000FFFFFF008484840000000000FF00FF0084848400C6C6C600FFFFFF00C6C6
      C60000000000C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
      C600FFFFFF00C6C6C60000000000FF00FF00FF00FF00000000000000FF00FFFF
      FF000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00FFFF
      FF000000FF00FFFFFF00FFFFFF00FFFFFF00FF000000FFFFFF00FFFFFF000084
      0000FFFFFF008484840000000000FF00FF0084848400FFFFFF00C6C6C6000000
      00000000000000000000C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFF
      FF00C6C6C600FFFFFF0000000000FF00FF00FF00FF00FF00FF00000000000000
      FF00FFFFFF000000000000000000000000000000000084848400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000008484840000000000FF00FF00FF00FF0084848400FFFFFF000000
      FF00FFFFFF000000FF00FFFFFF00FF000000FFFFFF00FF000000FFFFFF000084
      0000FFFFFF008484840000000000FF00FF0084848400C6C6C600FFFFFF000000
      0000FFFFFF000000000000000000C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
      C600FFFFFF00C6C6C60000000000FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000FF0000000000FFFFFF00FFFFFF00FFFFFF000000000084848400FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00FFFF
      FF000000FF00FFFFFF00FFFFFF00FFFFFF00FF000000FFFFFF00FFFFFF000084
      0000FFFFFF008484840000000000FF00FF0084848400FFFFFF00C6C6C600FFFF
      FF00C6C6C600FFFFFF000000000000000000C6C6C600FFFFFF00C6C6C600FFFF
      FF00C6C6C600FFFFFF0000000000FF00FF008484840000000000000000000000
      000000000000C6C6C600C6C6C600C6C6C600C6C6C600C6C6C600000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00
      FF00FF00FF00FF00FF0000000000FF00FF00FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF008484840000000000FF00FF0084848400C6C6C600FFFFFF00C6C6
      C60000000000C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
      C600FFFFFF00C6C6C60000000000FF00FF0000000000000000008484840000FF
      FF0000000000FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF000000000000FF
      FF0000000000FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484840000000000FFFF
      FF0000000000FFFFFF0000000000FFFFFF0000000000FFFFFF0000000000FFFF
      FF00000000008484840000000000FF00FF0084848400FFFFFF00C6C6C6000000
      00000000000000000000C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFF
      FF00C6C6C600FFFFFF0000000000FF00FF0000000000FFFFFF00000000008484
      840000000000C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600000000008484
      840000000000FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00
      FF000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084848400FFFFFF000000
      0000FFFFFF0000000000FFFFFF0000000000FFFFFF0000000000FFFFFF000000
      0000FFFFFF000000000000000000FF00FF0084848400C6C6C600FFFFFF000000
      0000FFFFFF000000000000000000C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
      C600FFFFFF00C6C6C60000000000FF00FF000000000000FFFF000000000000FF
      FF008484840000000000C6C6C600FFFFFF00C6C6C600000000008484840000FF
      FF008484840000000000FF00FF00FF00FF00FF00FF0000000000848484000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000FF00FF00FF00FF000000000000FFFF0000FF
      FF00000000008484840000000000848484000000000084848400000000008484
      84000000000084848400FF00FF00FF00FF0084848400FFFFFF00C6C6C600FFFF
      FF00C6C6C600FFFFFF000000000000000000C6C6C600FFFFFF00C6C6C600FFFF
      FF00C6C6C600FFFFFF0000000000FF00FF0000000000FFFFFF00848484000000
      000000FFFF00848484000000000000000000000000008484840000FFFF008484
      840000FFFF0000000000FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00
      FF000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484840000FFFF0000FF
      FF000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF0084848400C6C6C600FFFFFF00C6C6
      C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6C600FFFFFF00C6C6
      C600FFFFFF00C6C6C60000000000FF00FF000000000000FFFF00FFFFFF000000
      00008484840000FFFF008484840000FFFF008484840000FFFF008484840000FF
      FF008484840000FFFF0000000000FF00FF00FF00FF0000000000FF00FF00FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00848484008484
      8400FFFFFF00FFFFFF00000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF008484840000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000FF00FF0000000000FFFFFF0000FFFF00FFFF
      FF000000000000000000000000008484840000FFFF008484840000FFFF008484
      840000FFFF008484840000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00848484008484840084848400FFFFFF00FFFFFF0000000000000000000000
      000084848400FF00FF00FF00FF00FF00FF0084848400FFFFFF00FF000000FF00
      0000FF000000FF000000FF000000FF000000FF000000FF000000FF000000FFFF
      FF00FF000000FFFFFF0000000000FF00FF000000000000FFFF00FFFFFF0000FF
      FF00FFFFFF0000FFFF00FFFFFF00000000000000000000000000000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00848484008484840084848400FFFFFF00FFFF
      FF0000000000FF00FF00FF00FF00FF00FF008484840084848400848484008484
      8400848484008484840084848400848484008484840084848400848484008484
      8400848484008484840084848400FF00FF0000000000FFFFFF0000FFFF00FFFF
      FF0000FFFF00FFFFFF0000FFFF00FFFFFF0000FFFF00FFFFFF0000FFFF000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00848484008484
      840084848400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF008484840000000000000000000000
      0000000000000000000000000000000000000000000000000000000000008484
      8400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00ADADAD007373730052392900523929005239290052392900523929005239
      2900523929005239290052392900A5A5A500FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008C6B1800FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0094949400ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF009CFFFF00ADFF
      FF009CFFFF00ADFFFF009CFFFF00523929008484840084848400848484008484
      8400848484008484840084848400848484008484840084848400CED6D600C6C6
      C60084848400C6C6C600CED6D600C6C6C600FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF0084630000FF9C29008C6B1800FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084848400000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0094949400ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF009CFF
      FF00ADFFFF009CFFFF00ADFFFF00523929008484840084848400848484008484
      840084848400848484008484840084848400848484008484840084848400FFFF
      FF0084848400FFFFFF0084848400FFFFFF00ADADAD0073737300523929005239
      29003939390039393900B5B5B50084630000FF9C2900DEA57B00FF9C29008C6B
      1800737373007373730039393900A5A5A500FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0094949400ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFF
      FF009CFFFF00ADFFFF009CFFFF0052392900A57300007B5A00007B5A00007B5A
      00004A4A4A004A4A4A00848484008484840084848400FFFFFF00FFFFFF00FFFF
      FF007B5A00007B5A00007B5A0000A573000094949400ADFFFF009CFFFF009CFF
      FF0052DEFF0052BDD60084630000DEA57B00DEA57B00DEA57B00DEA57B00FF9C
      29008C6B180052DEFF0052C6D60039393900FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0094949400ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFF
      FF00ADFFFF009CFFFF00ADFFFF0073737300FF00FF00FF00FF00FF00FF007B5A
      0000A5730000A57300004A4A4A004A4A4A0084848400FFFFFF00FFFFFF00FFFF
      FF007B5A0000FF00FF00FF00FF00FF00FF0094949400ADFFFF00ADFFFF00ADFF
      FF00ADFFFF0084630000DEA57B00FFFFC600FFFFC600DEA57B00DEA57B00DEA5
      7B00FF9C29008C6B180052DEFF0039393900FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00C6C6C6000000000000000000FFFFFF00FFFF
      FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0094949400ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFF
      FF009CFFFF00ADFFFF009CFFFF0084848400FF00FF00FF00FF00FF00FF007B5A
      0000A5730000A5730000A57300004A4A4A00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF007B5A0000FF00FF00FF00FF00FF00FF0094949400ADFFFF00ADFFFF00ADFF
      FF00E7BD7B008C6B18008C6B18008C6B1800FFFFC600FFFFC600DEA57B008C6B
      18008C6B18008C6B1800E7BD7B0073737300FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF0084848400000000000000000000000000FFFFFF00FFFF
      FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00949494009CF7FF00ADFFFF009CFFFF00ADFFFF009CFFFF00ADFFFF009CFF
      FF00ADFFFF009CFFFF00ADFFFF008C8C8C00FF00FF00FF00FF00FF00FF007B5A
      0000A5730000A5730000A57300004A4A4A00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF007B5A0000FF00FF00FF00FF00FF00FF0094949400ADFFFF00ADFFFF00ADFF
      FF00ADFFFF00ADFFFF00ADFFFF009C7B3100FFFFC600FFFFC600FFF7AD009C7B
      3100B5B5B5009CFFFF0052DEFF0039393900FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00848484000000000000000000000000000000000000000000FFFF
      FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00C6C6C600C6C6C6009CF7FF00ADFFFF009CFFFF00ADFFFF009CFFFF00ADFF
      FF009CFFFF00ADFFFF009CFFFF009C9C9C00FF00FF00FF00FF00FF00FF007B5A
      0000A5730000A5730000A57300004A4A4A00FFFFDE00FFFF8400F7EF7300FFFF
      00007B5A0000FF00FF00FF00FF00FF00FF0094949400CED6D600ADFFFF00ADFF
      FF00ADFFFF00ADFFFF00ADFFFF00AD8C4200FFFFC600FFFFC600DEA57B00FFD6
      94009CF7FF0052DEFF00ADDED60039393900FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00000000000000000000000000FFFFFF000000000000000000FFFF
      FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00EFAD0000A573
      00007B5A0000EFAD0000C6C6C6009CF7FF009CF7FF009CF7FF009CF7FF009CF7
      FF009CF7FF009CF7FF009CF7FF00A5A5A500FF00FF00FF00FF00FF00FF007B5A
      0000A5730000A5730000A57300004A4A4A00FFFF8400FFFF8400FFFF8400FFFF
      84007B5A0000FF00FF00FF00FF00FF00FF0094949400ADFFFF00ADFFFF00ADFF
      FF00ADFFFF00ADFFFF00BD944A00DEA57B00FFF7AD00FFFFC600AD8C42009CF7
      FF009CF7FF009CFFFF0052DEFF005A5A5A00FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF000000000000000000FFFFFF00FFFFFF00FFFFFF00000000000000
      000084848400FF00FF00FF00FF00FF00FF00FF00FF00FF00FF007B5A0000DEA5
      7B00DEA57B007B5A0000C6C6C600C6C6C6009CF7FF009CF7FF009CF7FF009CF7
      FF0052DEFF0052DEFF0052BDD60073737300FF00FF00FF00FF00FF00FF007B5A
      0000A5730000A5730000A57300004A4A4A00FFFF8400FFFF8400FFFF8400FFFF
      84007B5A0000FF00FF00FF00FF00FF00FF00ADADAD00CED6D600ADFFFF00CED6
      D600ADFFFF00ADFFFF00BD944A00FFE79C00FFF7AD00E7BD7300FFD69400ADFF
      FF00ADFFFF00ADFFFF00ADFFFF0063636300FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00000000000000
      000084848400FF00FF00FF00FF00FF00FF00EFAD0000A5730000A5730000DEA5
      7B00DEA57B00A57300007B5A0000EFAD0000C6C6C6009CF7FF009CF7FF00B5B5
      B500A5A5A5007373730073737300B5B5B500FF00FF00FF00FF00FF00FF007B5A
      0000A5730000A5730000A57300004A4A4A00FFFF0000FFFF8400FFFF8400FFFF
      DE007B5A0000FF00FF00FF00FF00FF00FF00B5B5B500ADFFFF00CED6D600ADFF
      FF00ADFFFF00AD8C3900DEA57B00FFD69400E7BD7B00ADFFFF00ADFFFF00ADFF
      FF00ADFFFF00ADFFFF00ADFFFF0073737300FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF000000
      000000000000FF00FF00FF00FF00FF00FF00AD7B0000F7CE6B00DEA57B00DEA5
      7B00DEA57B00DEA57B00FF9C29007B5A0000C6C6C6009CF7FF009CF7FF00A5A5
      A500E7E7E700DEDEDE00DEDEDE00B5B5B500FF00FF00FF00FF00FF00FF00A573
      00007B5A00007B5A00007B5A00007B5A00007B5A00007B5A00007B5A00007B5A
      0000A5730000FF00FF00FF00FF00FF00FF00C6C6C600CED6D600ADFFFF00CED6
      D600D6B56B00D6B56B00D6B56B00D6B56B00EFCE8400C6C6C600C6C6C600ADDE
      D60052BDD60052BDD60052BDD60084848400FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF0084848400848484008484
      84000000000000000000FF00FF00FF00FF00AD7B0000FFFFCE00FFFFCE00F7CE
      6B00DEA57B00F7CE6B00F7CE6B00A5730000C6C6C6009CF7FF009CF7FF00A5A5
      A500ADFFFF00E7E7E700B5B5B500FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00CECECE00B5B5B500B5B5B500B5B5
      B500CECECE00ADDED600ADDED60052DEFF0052DEFF0052DEFF0052DEFF0052DE
      FF0052DEFF0052DEFF0052BDD600C6C6C600FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF0084848400FFFFFF008484
      8400FF00FF000000000000000000FF00FF00F7D66B00E7B52100E7B52900FFFF
      6300F7CE6B00AD7B0000AD7B0000F7CE6B00CED6D600ADFFFF00E7E7E7008C8C
      8C00CED6D600B5B5B500FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF006B6B6B004A4A4A004A4A4A004A4A4A004A4A4A006B6B6B00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00DEDEDE0000F7FF0000F7
      FF0000F7FF0000F7FF0052BDD600E7E7E7008C8C8C008C8C8C008C8C8C008C8C
      8C008C8C8C008C8C8C008C8C8C00FF00FF00FF00FF0084848400FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF008484840084848400FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00F7BD2900FFFF
      9C00FFFF9C00AD7B0000B5B5B500CECECE00C6C6C600B5B5B5008C8C8C008C8C
      8C00C6C6C600FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF004A4A4A0000DE000000DE000000DE000000DE00004A4A4A00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF009C9C9C0052FFFF0063F7
      FF0063F7FF0063F7FF0000F7FF00B5B5B500FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0084848400848484008484
      8400848484008484840084848400848484008484840084848400FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FFD66B00FFCE
      2900FFCE3100F7CE6B00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF006B6B6B004A4A4A004A4A4A004A4A4A004A4A4A006B6B6B00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF009C9C9C008C8C
      8C008C8C8C008C8C8C009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00A5A5A500737373007373
      73005A5A5A004A4A4A004A4A4A0039393900313131003131310031313100A5A5
      A500FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0063636300FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00DEA57B00FF00
      FF00DEA57B00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00A5A5A5005A5A5A00CECECE00E7E7
      E700C6C6C600CECECE00F7F7F700EFEFEF00E7E7E700A5A5A500313131003131
      3100A5A5A500FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF006363630063636300FF00FF00FF00FF00FFFF9C00DEA57B00DEA57B00FF00
      FF00DEA57B00DEA57B00FFFF9C00FF00FF0039393900FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0039393900FF00FF00FF00FF00FF00FF00A5A5A5007373
      7300737373005A5A5A005A5A5A004A4A4A004A4A4A0039393900313131003131
      310031313100A5A5A500FF00FF00FF00FF004A4A4A005A5A5A00DEDEDE00E7E7
      E700E7E7E700E7E7E700E7E7E700E7E7E700E7E7E700DEDEDE00737373002929
      290031313100FF00FF00FF00FF00FF00FF00FF00FF0063636300636363006363
      6300636363006363630063636300FF00FF00DEA57B00FFFF9C00DEA57B00FF00
      FF00DEA57B00FFFF9C00DEA57B00FF00FF00FF00FF00B5B5B500FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00B5B5B500FF00FF00FF00FF00FF00FF00A5A5A50063310000CECE
      CE00E7E7E700C6C6C600C6C6C600CECECE00F7F7F700EFEFEF00E7E7E700A5A5
      A5003131310031313100A5A5A500FF00FF004A4A4A005A5A5A00DEA57B00DEA5
      7B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00737373003131
      3100313131009C9C9C00A5A5A500FF00FF00FF00FF0063636300FF00FF00FF00
      FF006363630063636300FF00FF00DEA57B00DEA57B00DEA57B00FFFF9C00FF00
      FF00FFFF9C00DEA57B00DEA57B00DEA57B00FF00FF00FF00FF00FF00FF004A4A
      4A004A4A4A004A4A4A004A4A4A004A4A4A004A4A4A004A4A4A004A4A4A004A4A
      4A00FF00FF00FF00FF00FF00FF00FF00FF00633100006331000063310000DEDE
      DE00E7E7E700E7E7E700E7E7E700E7E7E700E7E7E700E7E7E700E7E7E700DEDE
      DE00CE8C42006331000031313100313131004A4A4A005A5A5A00DEA57B00DEA5
      7B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00737373004A4A
      4A00313131007373730031313100A5A5A500FF00FF0063636300FF00FF00FF00
      FF0063636300FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF004A4A4A00DECE
      BD00DECEBD00DECEBD00DECEBD00DECEBD00DECEBD00DECEBD00DECEBD00DECE
      BD004A4A4A00FF00FF00FF00FF00FF00FF0063310000CE8C420063310000DEA5
      7B00DEA57B00DEA57B00DEA57B00DEA57B00CE8C4200CE8C4200CE8C4200CE8C
      4200CE8C4200633100007B5A0000313131005A5A5A005A5A5A00DEA57B007373
      7300737373007373730073737300737373007373730073737300737373005252
      52004A4A4A00737373002929290031313100FF00FF0063636300FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00DEA57B00DEA57B00DEA57B00FFFF9C00FF00
      FF00FFFF9C00DEA57B00DEA57B00DEA57B00FF00FF00FF00FF004A4A4A00DEA5
      7B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00DEA5
      7B004A4A4A00FF00FF00FF00FF00FF00FF0063310000DEA57B0063310000DEA5
      7B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00CE8C4200CE8C4200CE8C
      4200CE8C420063310000CE8C4200313131005A5A5A005A5A5A00DEA57B00ADFF
      FF00ADFFFF00ADFFFF00ADFFFF009CFFFF009CFFFF009CFFFF009C9C9C005252
      52004A4A4A00737373005A5A5A0031313100FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00DEA57B00FFFF9C00DEA57B00FF00
      FF00DEA57B00FFFF9C00DEA57B00FF00FF00FF00FF00FF00FF004A4A4A00DEA5
      7B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00DEA5
      7B004A4A4A00FF00FF00FF00FF00FF00FF0063310000DEA57B0063310000DEA5
      7B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00DEA57B00CE8C4200CE8C
      4200CE8C420063310000CE8C420039393900636363005A5A5A00ADFFFF00ADFF
      FF00A5A5A500A5A5A500A5A5A500A5A5A500A5A5A500ADFFFF009CFFFF007373
      73005A5A5A00737373005A5A5A00393939006363630063636300636363006363
      630063636300636363006363630063636300FFFF9C00DEA57B00DEA57B00FF00
      FF00DEA57B00DEA57B00FFFF9C00FF00FF00FF00FF00FF00FF004A4A4A00DEA5
      7B00737373007373730073737300737373007373730073737300737373007373
      73004A4A4A00FF00FF00FF00FF00FF00FF0063310000DEA57B0063310000AD39
      2900633100006331000063310000633100006331000063310000633100006331
      0000CE8C420063310000CE8C42004A4A4A00737373009C9C9C00ADFFFF00ADFF
      FF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF009CFFFF009C9C
      9C005A5A5A00737373005A5A5A004A4A4A0063636300FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF0063636300FF00FF00FF00FF00DEA57B00FF00
      FF00DEA57B00FF00FF00FF00FF00FF00FF0039393900FF00FF00B5B5B500DEA5
      7B00ADFFFF00ADFFFF00ADFFFF00ADFFFF009CFFFF009CFFFF009CFFFF009C9C
      9C00B5B5B500FF00FF00B5B5B5003939390063310000DEA57B00633100009C9C
      9C00ADFFFF009CFFFF009CFFFF009CFFFF009CFFFF009CFFFF009CFFFF009CFF
      FF006331000063310000CE8C42004A4A4A0073737300A5A5A500CED6D600ADFF
      FF00CE8C4200CE8C4200A5A5A500A5A5A500A5A5A5009CFFFF00ADFFFF00A5A5
      A500636363008C8C8C005A5A5A004A4A4A0063636300FFFFFF00636363006363
      63006363630063636300FFFFFF0063636300FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF004A4A4A00ADFF
      FF00ADFFFF00A5A5A500A5A5A500A5A5A500A5A5A500A5A5A500ADFFFF009CFF
      FF004A4A4A00FF00FF00FF00FF00FF00FF0063310000DEA57B0063310000ADFF
      FF00CECECE00A5A5A500A5A5A500A5A5A500A5A5A500A5A5A500A5A5A500C6C6
      C6009CFFFF0063310000CE8C42004A4A4A0073737300B5B5B500CED6D600CED6
      D600ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00B5B5
      B500737373008C8C8C00636363004A4A4A0063636300FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF0063636300FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF004A4A4A00ADFF
      FF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF009CFF
      FF004A4A4A00FF00FF00FF00FF00FF00FF0063310000DEA57B007B5A0000ADFF
      FF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFF
      FF009CFFFF007B5A0000CE8C42004A4A4A00A5A5A500848484005A5A5A005A5A
      5A005A5A5A005A5A5A005A5A5A005A5A5A005A5A5A005A5A5A00636363008484
      8400A5A5A5008C8C8C00737373005A5A5A0063636300FFFFFF00636363006363
      63006363630063636300FFFFFF0063636300FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF004A4A4A00FFFF
      FF00ADFFFF00CE8C4200CE8C4200A5A5A500A5A5A500A5A5A5009CFFFF00ADFF
      FF004A4A4A00FF00FF00FF00FF00FF00FF0063310000DEA57B007B5A0000ADFF
      FF00CECECE00A5A5A500A5A5A500A5A5A500A5A5A500A5A5A500A5A5A500C6C6
      C6009CFFFF007B5A0000CE8C42004A4A4A00FF00FF00A5A5A5008C8C8C008C8C
      8C008C8C8C008C8C8C008C8C8C008C8C8C008C8C8C008C8C8C008C8C8C009C9C
      9C00DEDEDE008C8C8C00848484006363630063636300FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF0063636300FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF004A4A4A00FFFF
      FF00FFFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFF
      FF004A4A4A00FF00FF00FF00FF00FF00FF0063310000DEA57B009C9C9C00ADFF
      FF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFF
      FF009CFFFF009C9C9C00CE8C42005A5A5A00FF00FF00FF00FF00FF00FF00C6C6
      C600B5B5B500DEDEDE00DEDEDE00DEDEDE00DEDEDE00DEDEDE00DEDEDE00DEDE
      DE00DEDEDE00DEDEDE00B5B5B5007373730063636300FFFFFF0063636300FFFF
      FF0063636300636363006363630063636300FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF004A4A
      4A004A4A4A004A4A4A004A4A4A004A4A4A004A4A4A004A4A4A004A4A4A004A4A
      4A00FF00FF00FF00FF00FF00FF00FF00FF0063310000DEA57B00A5A5A500CED6
      D600CECECE00CE8C4200CE8C4200A5A5A500A5A5A500A5A5A500A5A5A500C6C6
      C6009CFFFF00A5A5A500DEA57B0063636300FF00FF00FF00FF00FF00FF00A5A5
      A50084848400C6C6C600C6C6C600C6C6C600C6C6C600C6C6C600C6C6C600C6C6
      C600C6C6C600C6C6C60084848400A5A5A50063636300FFFFFF00FFFFFF00FFFF
      FF0063636300FFFFFF0063636300FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00B5B5B500FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00B5B5B500FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00B5B5B500FF00FF00FF00FF00A5A5A500633100007B5A0000CED6
      D600CED6D600ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFFFF00ADFF
      FF00ADFFFF007B5A000063310000A5A5A500FF00FF00FF00FF00FF00FF00FF00
      FF00A5A5A5008C8C8C008C8C8C008C8C8C008C8C8C008C8C8C008C8C8C008C8C
      8C008C8C8C008C8C8C009C9C9C00FF00FF006363630063636300636363006363
      63006363630063636300FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF0039393900FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0039393900FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF0039393900FF00FF00FF00FF00FF00FF00A5A5A5006331
      0000633100006331000063310000633100006331000063310000633100006331
      0000633100009C9C9C00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484
      8400000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF000000000000000000FF00FF000000000000000000FF00
      FF000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484
      8400FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF000000000000000000FF00FF000000000000000000FF00
      FF000000000000000000FF00FF00FF00FF000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000FF00FF00FF00FF0000000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484
      8400FFFFFF008484840084848400848484008484840084848400848484008484
      840084848400FFFFFF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFFFF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFF
      FF00000000000000000000000000FF00FF00FF00FF0000000000FF00FF00FF00
      FF00FF00FF00FF00FF000000000000000000FF00FF00FF00FF00FF00FF00FF00
      FF000000000000000000FF00FF00FF00FF0084000000FF00FF00FF00FF008484
      8400FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFFFF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFF
      FF00000000000000000000000000FF00FF00FF00FF0000000000FF00FF00FF00
      FF00FF00FF00000000000000000000000000FF00FF00FF00FF00FF00FF000000
      00000000000000000000FF00FF00FF00FF008400000084000000FF00FF008484
      8400FFFFFF008484840084848400848484008484840084848400848484008484
      840084848400FFFFFF0000000000FF00FF00FF00FF0000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF000000000000000000000000000000
      0000000000000000000000000000FF00FF000000000000000000000000000000
      0000000000000000000000000000FF00FF00FF00FF0000000000FF00FF00FF00
      FF0000000000000000000000000000000000FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF008400000084000000840000008484
      840000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FF
      FF0000FFFF0000FFFF0000000000FF00FF00FF00FF0000000000C6C6C6000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000C6C6C6000000
      0000FF00FF00FF00FF00FF00FF00FF00FF000000000000000000FFFFFF000000
      00000000000000000000000000000000000000000000FFFFFF00000000000000
      0000000000000000000000000000FF00FF00FF00FF0000000000FF00FF000000
      000000000000000000000000000000000000FF00FF0000000000000000000000
      00000000000000000000FF00FF00FF00FF008400000084000000840000008484
      840000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FF
      FF0000FFFF0000FFFF0000000000FF00FF00FF00FF0000000000000000000000
      000084848400FF00FF00FF00FF00FF00FF008484840000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF000000000000000000FFFFFF000000
      00000000000000000000C6C6C6000000000000000000FFFFFF00000000000000
      0000000000000000000000000000FF00FF00FF00FF0000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000FF00FF00FF00FF008400000084000000FF00FF008484
      840000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FF
      FF0000FFFF0000FFFF0000000000FF00FF00FF00FF0000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF000000000000000000FFFFFF000000
      00000000000000000000C6C6C6000000000000000000FFFFFF00000000000000
      0000000000000000000000000000FF00FF00FF00FF0000000000FF00FF000000
      000000000000000000000000000000000000FF00FF0000000000000000000000
      00000000000000000000FF00FF00FF00FF0084000000FF00FF00FF00FF008484
      8400FFFFFF008484840084848400848484008484840084848400848484008484
      840084848400FFFFFF0000000000FF00FF00FF00FF0000000000C6C6C6000000
      0000000000000000000000000000C6C6C6000000000000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00
      FF0000000000000000000000000000000000FF00FF00FF00FF00000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484
      8400FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF0000000000FF00FF00FF00FF0000000000C6C6C6000000
      0000000000000000000000000000C6C6C6000000000000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FFFF
      FF00000000000000000000000000FF00FF0000000000FFFFFF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00
      FF00FF00FF00000000000000000000000000FF00FF00FF00FF00FF00FF000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484
      8400FFFFFF0084848400848484008484840084848400FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF0000000000FF00FF00FF00FF0000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000FF00FF000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00
      FF00FF00FF00FF00FF000000000000000000FF00FF00FF00FF00FF00FF00FF00
      FF000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484
      8400FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF000000
      0000000000000000000000000000FF00FF00FF00FF0000000000000000000000
      0000000000000000000084848400000000000000000000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000000000000000FF00FF00FF00FF00FF00FF0000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484
      8400FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF000000
      0000FFFFFF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      000000000000FF00FF00FF00FF00FF00FF000000000000000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      0000FFFFFF0000000000FF00FF00FF00FF00FF00FF0000000000FFFFFF000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484
      8400FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      000000000000FF00FF00FF00FF00FF00FF000000000000000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      00000000000000000000FF00FF00FF00FF00FF00FF0000000000000000000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF008484
      8400848484008484840084848400848484008484840084848400848484000000
      0000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000000
      000000000000FF00FF00FF00FF00FF00FF000000000000000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF0000000000000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF0000000000000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF0000000000000000000000
      0000FF00FF00FF00FF00FF00FF00000000000000000000000000FF00FF00FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00000000000000000000000000FF00
      FF00FF00FF000000000000000000000000000000000000000000FF00FF00FF00
      FF00000000000000000000000000FF00FF00FF00FF0000000000000000000000
      000000000000FF00FF00FF00FF0000000000000000000000000000000000FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000000000000000000000000000000000000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF000000000000000000FF00FF00FF00
      FF00FF00FF00FF00FF00000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF000000000000000000FF00FF00FF00FF0000000000000000000000
      00000000000000000000FF00FF00000000000000000000000000000000000000
      0000FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF000000000000000000FF00FF00FF00
      FF00FF00FF00FF00FF00000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF000000000000000000FF00FF00FF00FF0000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000000000000000000000000000000000000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF000000000000000000FF00FF00FF00
      FF00FF00FF00FF00FF00000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF000000000000000000FF00FF00FF00FF0000000000000000000000
      00000000000000000000FF00FF00000000000000000000000000000000000000
      0000FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      00000000000000000000000000000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00000000000000000000000000FF00
      FF00FF00FF000000000000000000000000000000000000000000FF00FF00FF00
      FF00000000000000000000000000FF00FF00FF00FF0000000000000000000000
      000000000000FF00FF00FF00FF0000000000000000000000000000000000FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF0000000000000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF0000000000000000000000
      00000000000000000000FF00FF00FF00FF00FF00FF0000000000000000000000
      0000FF00FF00FF00FF00FF00FF00000000000000000000000000FF00FF00FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF000000000000000000FF00
      FF00FF00FF00FF00FF00FF00FF000000000000000000FF00FF00FF00FF00FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF0000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF005A840000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF005A840000FF00FF00FF00FF00FF00FF00006B6B00006B6B00006B
      6B00006B6B00006B6B00006B6B00006B6B00006B6B00006B6B00006B6B00006B
      6B00006B6B00006B6B0000737300FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF004A4A4A004A4A4A004A4A4A004A4A4A004A4A4A004A4A4A004A4A
      4A004A4A4A004A4A4A004A4A4A00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF005A8C0000BDE7000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF005A8C0000BDE7000000000000FF00FF00F7F7F7008CE7E7008CE7E7008CE7
      E7008CE7E7008CE7E7008CE7E7008CE7E7008CE7E7008CE7E7008CE7E7008CE7
      E7005A8C00008CE7E70000737300FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF008484840084848400848484008484840084848400848484005A8C00008484
      8400848484008484840052525200FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF006394
      0000BDEF000000000000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF006394
      0000BDEF000000000000FF00FF00FF00FF00F7F7F70094EFEF0094EFEF0094EF
      EF0094EFEF0094EFEF0094EFEF0094EFEF0094EFEF0094EFEF0094EFEF006394
      0000BDEF000000000000007B7B00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF008C8C8C00F7F7F700F7F7F700F7F7F700F7F7F70063940000BDEF00000000
      0000F7F7F7008C8C8C005A5A5A00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00080808000808080008080800FF00FF00FF00FF0063940800C6F7
      080008080800FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00080808000808080008080800FF00FF00FF00FF0063940800C6F7
      080008080800FF00FF00FF00FF00FF00FF00F7F7F70094F7F70094F7F70094F7
      F70094F7F70094F7F70094F7F70094F7F70094F7F70094F7F70063940800C6F7
      08000808080094F7F700087B7B00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF0094949400F7F7F700F7F7F700F7F7F70063940800C6F7080008080800F7F7
      F700F7F7F700949494005A5A5A00FF00FF00FF00FF00FF00FF00FF00FF000808
      080008080800ADADAD00ADADAD00ADADAD000808080008080800C6F708000808
      0800FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF000808
      080008080800ADADAD00ADADAD00ADADAD000808080008080800C6F708000808
      0800FF00FF00FF00FF00FF00FF00FF00FF00F7F7F7009CF7F7009CF7F7009CF7
      F7006BC6C6000808080008080800080808006BC6C6006B9C0800C6F708000808
      08009CF7F7009CF7F70008848400FF00FF00FF00FF00FF00FF00949494000808
      08000808080008080800949494006B9C0800C6F7080008080800F7F7F700F7F7
      F700F7F7F7009494940063636300FF00FF00FF00FF00FF00FF0008080800847B
      7B00B5B5B500B5B5B500B5B5B500B5B5B500B5B5B500847B7B0008080800FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0008080800847B
      7B00B5B5B500B5B5B500B5B5B500B5B5B500B5B5B500847B7B0008080800FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00F7F7F7009CFFFF009CFFFF000884
      8400080808006BCECE006BCECE006BCECE0008080800CEFF0800080808009CFF
      FF009CFFFF009CFFFF0008848400FF00FF00FF00FF006363630008080800D6CE
      CE0063636300B5B5B50008080800CEFF080008080800F7F7F700F7F7F700F7F7
      F700F7F7F7009C9C9C0063636300FF00FF00FF00FF00FF00FF0010101000BDBD
      BD00BDBDBD00BDBDBD0010101000BDBDBD00BDBDBD00BDBDBD0010101000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0010101000BDBD
      BD00BDBDBD00BDBDBD00BDBDBD00BDBDBD00BDBDBD00BDBDBD0010101000FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00F7F7F700A5FFFF0073D6D6001010
      100073D6D60073D6D60073D6D60073D6D60073D6D6001010100073D6D600A5FF
      FF00A5FFFF00A5FFFF00108C8C00FF00FF009C9C9C0010101000D6D6D600D6D6
      D6006B6B6B00BDBDBD00BDBDBD00101010009C9C9C00F7F7F700F7F7F700F7F7
      F700F7F7F7009C9C9C006B6B6B00FF00FF00FF00FF0010101000BDBDBD00BDBD
      BD00BDBDBD00BDBDBD0010101000BDBDBD00BDBDBD00BDBDBD00BDBDBD001010
      1000FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0010101000BDBDBD00BDBD
      BD00BDBDBD00BDBDBD00BDBDBD00BDBDBD00BDBDBD00BDBDBD00BDBDBD001010
      1000FF00FF00FF00FF00FF00FF00FF00FF00F7F7F700A5FFFF001010100073D6
      D60073D6D60073D6D60073D6D60073D6D60073D6D60073D6D60010101000A5FF
      FF00A5FFFF00A5FFFF00108C8C00FF00FF0010101000D6D6CE00D6D6D600D6D6
      D6006B6B6B00BDBDBD00BDBDBD00BDBDBD0010101000F7F7F700F7F7F700F7F7
      F700F7F7F700A5A5A5006B6B6B00FF00FF00FF00FF0018181800C6C6C600C6C6
      C6001818180018181800181818001818180018181800C6C6C600C6C6C6001818
      1800FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0018181800C6C6C600C6C6
      C6001818180018181800181818001818180018181800C6C6C600C6C6C6001818
      1800FF00FF00FF00FF00FF00FF00FF00FF00F7F7F700ADFFFF00181818007BDE
      DE007BDEDE007BDEDE007BDEDE007BDEDE007BDEDE007BDEDE0018181800ADFF
      FF00ADFFFF00ADFFFF0018949400FF00FF0018181800D6D6D600D6D6D600D6D6
      D60073737300C6C6C600C6C6C600C6C6C60018181800F7F7F700F7F7F700F7F7
      F700F7F7F700A5A5A5006B6B6B00FF00FF00FF00FF0018181800C6C6C600F7F7
      F700C6C6C600C6C6C60018181800C6C6C600C6C6C600C6C6C600C6C6C6001818
      1800FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0018181800C6C6C600F7F7
      F700C6C6C600C6C6C600C6C6C600C6C6C600C6C6C600C6C6C600C6C6C6001818
      1800FF00FF00FF00FF00FF00FF00FF00FF00F7F7F700ADFFFF00181818007BDE
      DE00F7F7F7007BDEDE007BDEDE007BDEDE007BDEDE007BDEDE0018181800ADFF
      FF00ADFFFF00ADFFFF0018949400FF00FF0018181800D6D6D600F7F7F700D6D6
      D60073737300C6C6C600C6C6C600C6C6C60018181800FFFFFF00F7F7F7007373
      730073737300ADADAD006B6B6B00FF00FF00FF00FF00FF00FF0018181800FFFF
      FF00FFFFFF00CECECE0018181800CECECE00CECECE00CECECE0018181800FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF0018181800FFFF
      FF00FFFFFF00CECECE00CECECE00CECECE00CECECE00CECECE0018181800FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FFFFFF00B5FFFF0084E7E7001818
      1800FFFFFF00FFFFFF0084E7E70084E7E70084E7E7001818180084E7E700B5FF
      FF00B5FFFF00B5FFFF00189C9C00FF00FF00ADADAD0018181800FFFFFF00FFFF
      FF007B7B7B00CECECE00CECECE0018181800ADADAD00FFFFFF00ADADAD00ADAD
      AD00ADADAD00ADADAD006B6B6B00FF00FF00FF00FF00FF00FF00212121008484
      8400FFFFFF00FFFFFF00CECECE00CECECE00CECECE008484840021212100FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00212121008484
      8400FFFFFF00FFFFFF00CECECE00CECECE00CECECE008484840021212100FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FFFFFF00B5FFFF00B5FFFF002121
      21002121210084E7E70084E7E70084E7E70021212100219C9C00B5FFFF00B5FF
      FF00B5FFFF00B5FFFF00219C9C00FF00FF00FF00FF002121210021212100D6D6
      D6007B7B7B00CECECE00212121007B7B7B00FFFFFF00FFFFFF00BDBDBD00FFFF
      FF00FFFFFF00BDBDBD00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF002121
      210021212100D6D6D600D6D6D600D6D6D6002121210021212100FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF002121
      210021212100D6D6D600D6D6D600D6D6D6002121210021212100FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FFFFFF00BDFFFF00BDFFFF00BDFF
      FF008CEFEF002121210021212100212121008CEFEF00BDFFFF00BDFFFF00BDFF
      FF00BDFFFF00BDFFFF0021A5A500FF00FF00FF00FF00FF00FF00BDBDBD002121
      21002121210021212100BDBDBD00FFFFFF00FFFFFF00FFFFFF00BDBDBD00FFFF
      FF00BDBDBD00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00292929002929290029292900FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00292929002929290029292900FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FFFFFF00BDFFFF00BDFFFF00BDFF
      FF00BDFFFF00BDFFFF00BDFFFF00BDFFFF00BDFFFF00BDFFFF00BDFFFF00BDFF
      FF00BDFFFF00BDFFFF0029A5A500FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00C6C6C600FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00C6C6C600C6C6
      C600FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00
      FF00C6C6C600C6C6C600C6C6C600C6C6C600C6C6C600C6C6C600C6C6C600FF00
      FF00FF00FF00FF00FF00FF00FF00FF00FF00424D3E000000000000003E000000
      2800000040000000100100000100010000000000800800000000000000000000
      000000000000000000000000FFFFFF0000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000FFFFFE38FFFFC07F0001FE38FFFF8001
      7FFD0E00FFFF800044450E00F00F800044458711F00F800044458111FC7F8000
      7FFD8083FC7F00004445C083FE7F00004445C383FE7F00004445C247FE3F0000
      7FFDE27FFE3F00014445E03FFC0F00014445E03FFFFF00014445F03FFFFF0001
      7FFDF07FFFFF80010001F07FFFFFFE038001F81F8003FFFF0000E0078001FFFF
      0000C0038001E007000080018100E007000083C181C0FFFF000000E081C0F81F
      000000308000F18F000000108001F1CF000008008003F1CF00000E008003F1CF
      000007008103F1CF000083C18181F18F0000C0018101E0070000C0038001FFFF
      0000E0078003FFFF8001F81F8003FFFFF83F80008001F00FE00F80800000E007
      C3E700000000F00F8FFB00C00000F00F9C3F80800000F81FB3FF21000000F81F
      277F06000000F81F66FF04000000F81F6DFF0C000000F81F4DFF220000000000
      CDBF410000000000EDBFC18000000000EDDFC18000000000FEE3818000000000
      FF7FC10000000000FFFFC20080018001FFFFFFFFFFFFFC1FFFFFFFFFFFFFF807
      FFFFFC3FFFFFF803EFBFFC3FFFFFF001E79FFC3FFFFFF000E38FFC3FFFFFE000
      E187C003C003E000E087C003C003C000E083C003C0038000E087C003C0038007
      E187FC3FFFFFC01FE38FFC3FFFFF00FFE79FFC3FFFFF00FFEFBFFC3FFFFF00FF
      FFFFFFFFFFFF07FFFFFFFFFFFFFF0FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
      FFFFFEFFFFFFEFFFFFFFFCFFFDF7E7FFFFFFF8FFF9E7E3FFEFFFF0FFF1C7E1FF
      EF83E0FFE187E0FFDFC3C0FFE107E07FDFE3E0FFC107E0FFDFD3F0FFE107E1FF
      EF3BF8FFE187E3FFF0FFFCFFF1C7E7FFFFFFFEFFF9E7EFFFFFFFFFFFFDF7FFFF
      FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFC003C003C003
      C3C3E007E007E007C3C3F3FFFFCFFE7FC3C3F3FFFFCFFE7FC3C3E007E007E007
      C3C3E007E007E007C3C3E007E007E007C3C3E007E007E007C3C3E007E007E007
      C3C3E007E007E007C3C3E3FFE3FFE3FFC3C3F07FF07FF07FC3C3FE0FFE0FFE0F
      FFFFFFC7FFC7FFC7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFBFFFFFFFFFFFF
      FFF1FFFFFFFFFF27FFE3DFFFDFFFDF27F8C7C7FFC7FFC7FFE00FC1FFC1FFC1FF
      C01FC07FC07FC07FC01FC01FC01FC01F800FC007C007C007800FC01FC01FC01F
      800FC07FC07FC07FC01FC1FFC1FFC1FFC01FC7FFC7FFC7FFE03FDFFFDFFFDFFF
      F8FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFC00FFFFFFFFFFFFFC00FFFFFFFF
      EFFDFC00FFFFFFFFC7FFFC00FFFFFFFFC3FBFC00C7C7C7C7E3F7FC0083838383
      F1E7FC0018311831F8CFFC003C793C79FC1FFC003C793C79FE3FFFF33C793C79
      FC1FFFE118311831F8CF007383838383E1E70073C7C7C7C7C3F30047FFFFFFFF
      C7FD007FFFFFFFFFFFFF007FFFFFFFFFFFFFFFFFFFFFFFFFF9FFFFFFFC00FFFF
      F6CFFE008000FFFFF6B7FE000000FFFFF6B7FE000000FFFFF8B780000000FFF7
      FE8F80000001C1F7FE3F80000003C3FBFF7F80000003C7FBFE3F80010003CBFB
      FEBF80030003DCF7FC9F80070FC3FF0FFDDF807F0003FFFFFDDF80FF8007FFFF
      FDDF81FFF87FFFFFFFFFFFFFFFFFFFFFFFFFFE01FFFFFFFF8003F801FE3FFFFF
      8003F001F81FFFFF8003E3C1E00FFCF98003C61F8007FDFD8003CFFF0003BDFD
      8003C07F00019D558003C03F00008DFD8003801F000185FD8003801F80018DFD
      8003801FC0019DFD8003801FE000BDFD8003801FF000FDFD8007801FF803FCF9
      800FC03FFC0FFFFF801FE07FFE3FFFFFFFFFC001FFFF9FFFFFFF800100010FFF
      FFFF8001000107FFFFDD8001000183FFFFCD80010001C03F800180010001E01F
      FFCD80010001000FFFDD800100010007BBFF800100010007B3FF800100010003
      8001800300010003B3FF83FF00010001BBFFC07F00010001FFFFF00700010003
      FFFFFE070001000FFFFFFFC7FFFF000FF000FFFFFFBFFFFFF0000000FF1F8007
      F000000000008007F000000000008007F000E00700008007F000E00700008007
      F000E00700008007F000E00700008007C000E00700008007C000E00700008007
      0000E007000080070000E007000080030001FFFF000080090003F81F8001801F
      C007F81F80FF803FC3FFF81FC1FFFFFF800FF7D7FFFFFFFF0007F3117FFDC003
      00078111BFFB80010001B210E00F00000000B7FFC00700000000BE10C0070000
      0000FF11C007000000000011C0070000000000D740040000000000FFC0070000
      000000FFC0070000000000FFC0070000800000FFC0070000E00000FFE00F0000
      E00001FFBEFB0000F00103FF7EFDC003FFFFFFFFFFFFFFFFFFFFE001FC93FFFF
      FFFFE001FC9307C1BEFBE001FFFF07C1BCF36001FFFF07C1B8E320018F8F0101
      B0C300018F8F0001A0830001870F000180032001800F0001A0836001800F8003
      B0C3E001800FC107B8E3E001800FC107BCF3E001800FE38FBEFBE003E73FE38F
      FFFFE007E73FE38FFFFFE00FE73FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
      FFFFFFFFFFFFFFFFDFFFC007FFFFBEFBC7FFC007C7C79E7BC1FFC00783838E3B
      C07FC0071831861BC01FC0073C79820BC007C0073C798003C01FC0073C79820B
      C07FC0071831861BC1FFC00783838E3BC7FFC007C7C79E7BDFFFC007FFFFBEFB
      FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFBFFFB8001F801
      FFF1FFF10001F001FFE3FFE30001F001F8C7F8C70001F001E00FE00F0001C001
      C01FC01F00018001C01FC01F00010001800F800F00010001800F800F00010001
      800F800F00010001C01FC01F00010001C01FC01F00018003E03FE03F0001C007
      F8FFF8FF0001F00FFFFFFFFF0003F01F00000000000000000000000000000000
      000000000000}
  end
  object TntOpenDialog1: TTntOpenDialog
    Options = [ofHideReadOnly, ofFileMustExist, ofEnableSizing]
    Left = 8
    Top = 40
  end
  object TntSaveDialog1: TTntSaveDialog
    Options = [ofOverwritePrompt, ofHideReadOnly, ofEnableSizing]
    Left = 40
    Top = 40
  end
  object SubListPopupMenu: TTntPopupMenu
    OnPopup = SubListPopupMenuPopup
    Left = 160
    Top = 341
    object pmiSubListDelete: TTntMenuItem
      Caption = 'Delete'
      ShortCut = 46
      OnClick = pmiSubListDeleteClick
    end
    object pmiSubListMerge: TTntMenuItem
      Action = ActionMerge
    end
    object pmiSubListMergeDialog: TTntMenuItem
      Action = ActionMergeDialog
    end
    object pmiSubListDelay: TTntMenuItem
      Action = ActionDelay
    end
    object pmiFixError: TTntMenuItem
      Action = ActionFixErrorMain
    end
    object N19: TTntMenuItem
      Caption = '-'
    end
    object extinitalic1: TTntMenuItem
      Action = ActionTextItalic
    end
    object Otherstyles1: TTntMenuItem
      Caption = 'Other styles'
      object extinbold2: TTntMenuItem
        Action = ActionTextBold
      end
      object extinunderline2: TTntMenuItem
        Action = ActionTextUnderline
      end
      object extcolor2: TTntMenuItem
        Action = ActionTextColor
      end
      object extsize2: TTntMenuItem
        Action = ActionTextSize
      end
      object N28: TTntMenuItem
        Caption = '-'
      end
      object opLeft1: TTntMenuItem
        Action = ActionTextTopLeft
      end
      object opMiddle1: TTntMenuItem
        Action = ActionTextTopMiddle
      end
      object opRight1: TTntMenuItem
        Action = ActionTextTopRight
      end
      object BottomLeft1: TTntMenuItem
        Action = ActionTextBottomLeft
      end
      object BottomMiddle1: TTntMenuItem
        Action = ActionTextBottomMiddle
      end
      object BottomRight1: TTntMenuItem
        Action = ActionTextBottomRight
      end
      object MiddleLeft1: TTntMenuItem
        Action = ActionTextMiddleLeft
      end
      object MiddleMiddle1: TTntMenuItem
        Action = ActionTextMiddleMiddle
      end
      object MiddleRight1: TTntMenuItem
        Action = ActionTextMiddleRight
      end
      object N30: TTntMenuItem
        Caption = '-'
      end
      object extinlowercase: TTntMenuItem
        Caption = 'lowercase'
        OnClick = extinlowercaseClick
      end
      object extinuppercase: TTntMenuItem
        Caption = 'UPPERCASE'
        OnClick = extinuppercaseClick
      end
      object extinuppercaseFirstLetter: TTntMenuItem
        Caption = 'Capitalize every word'
        OnClick = extinuppercaseFirstLetterClick
      end
    end
    object pmiStriptags: TTntMenuItem
      Action = ActionStripTags
    end
    object N16: TTntMenuItem
      Caption = '-'
    end
    object pmiCreateKaraoke: TTntMenuItem
      Caption = 'Create Karaoke'
      OnClick = pmiCreateKaraokeClick
    end
    object pmiClearKaraoke: TTntMenuItem
      Caption = 'Clear Karaoke'
      OnClick = pmiClearKaraokeClick
    end
    object tntmntmN32: TTntMenuItem
      Caption = '-'
    end
    object pmiSaveSelectedAs: TTntMenuItem
      Action = ActionSaveSelectedAs
    end
  end
  object TimerStatusBarMsg: TTimer
    Enabled = False
    Interval = 2000
    OnTimer = TimerStatusBarMsgTimer
    Left = 648
    Top = 480
  end
  object TimerAutoScrollSub: TTimer
    Enabled = False
    Interval = 80
    OnTimer = TimerAutoScrollSubTimer
    Left = 616
    Top = 480
  end
  object MemoSubPopupMenu: TTntPopupMenu
    AutoHotkeys = maManual
    Images = ImageList1
    MenuAnimation = [maTopToBottom]
    OnPopup = MemoSubPopupMenuPopup
    Left = 64
    Top = 515
    object pmiMemoSubUndo: TTntMenuItem
      Action = ActionUndo
      AutoHotkeys = maAutomatic
    end
    object N9: TTntMenuItem
      Caption = '-'
    end
    object pmiMemoSubCut: TTntMenuItem
      Action = EditCut1
      AutoHotkeys = maAutomatic
    end
    object pmiMemoSubCopy: TTntMenuItem
      Action = ActionCopy
      AutoHotkeys = maAutomatic
    end
    object pmiMemoSubPaste: TTntMenuItem
      Action = ActionPaste
      AutoHotkeys = maAutomatic
    end
    object pmiMemoSubDelete: TTntMenuItem
      Action = EditDelete1
      AutoHotkeys = maAutomatic
    end
    object N10: TTntMenuItem
      Caption = '-'
    end
    object pmiMemoSubSelectAll: TTntMenuItem
      Action = EditSelectAll1
      AutoHotkeys = maAutomatic
    end
    object N18: TTntMenuItem
      Caption = '-'
    end
    object pmiMemoSubItalic: TTntMenuItem
      Action = ActionTextItalic
      AutoHotkeys = maAutomatic
      ImageIndex = 62
    end
    object pmiMemoSubOtherStyle: TTntMenuItem
      AutoHotkeys = maAutomatic
      Caption = 'Other styles'
      object pmiMemoSubExtInBold: TTntMenuItem
        Action = ActionTextBold
        ImageIndex = 58
      end
      object pmiMemoSubExtinUnderline: TTntMenuItem
        Action = ActionTextUnderline
        ImageIndex = 59
      end
      object pmiMemoSubExtColor: TTntMenuItem
        Action = ActionTextColor
        ImageIndex = 60
      end
      object pmiMemoSubExtSize: TTntMenuItem
        Action = ActionTextSize
        ImageIndex = 61
      end
    end
  end
  object MemoTextPipePopupMenu: TTntPopupMenu
    OnPopup = MemoTextPipePopupMenuPopup
    Left = 8
    Top = 184
    object pmiAddAsSubtitle: TTntMenuItem
      Action = ActionAddSubFromPipe
    end
    object pmiReplaceSubtitleFromPipe: TTntMenuItem
      Action = ActionReplaceFromPipe
    end
    object pmiLoadTextPipe: TTntMenuItem
      Action = ActionLoadTextPipe
    end
    object N13: TTntMenuItem
      Caption = '-'
    end
    object pmiAutoColorizeText: TTntMenuItem
      AutoCheck = True
      Caption = 'Auto-colorize text'
      Checked = True
      GroupIndex = 1
      RadioItem = True
    end
    object pmiAutoDeleteText: TTntMenuItem
      AutoCheck = True
      Caption = 'Auto-delete text'
      GroupIndex = 1
      RadioItem = True
    end
    object pmiAutoDeleteAllTextBefore: TTntMenuItem
      AutoCheck = True
      Caption = 'Auto-delete all text before'
      GroupIndex = 1
      RadioItem = True
    end
    object pmiN32: TTntMenuItem
      Caption = '-'
      GroupIndex = 1
    end
    object pmiMemoSubCutTP: TTntMenuItem
      Action = EditCut1
      GroupIndex = 1
    end
    object pmiMemoSubCopyTP: TTntMenuItem
      Action = ActionCopy
      GroupIndex = 1
    end
    object pmiMemoSubPasteTP: TTntMenuItem
      Action = ActionPaste
      GroupIndex = 1
    end
    object pmiDeleteTP: TTntMenuItem
      Action = EditDelete1
      GroupIndex = 1
    end
    object pmUndoTP: TTntMenuItem
      Caption = 'Undo'
      GroupIndex = 1
      ShortCut = 16474
      OnClick = pmUndoTPClick
    end
    object pmiN31: TTntMenuItem
      Caption = '-'
      GroupIndex = 1
    end
    object pmiSelectAllTP: TTntMenuItem
      Action = EditSelectAll1
      GroupIndex = 1
    end
    object N15: TTntMenuItem
      Caption = '-'
      GroupIndex = 1
    end
    object ShowHideTextPipe1: TTntMenuItem
      Action = ActionShowHideTextPipe
      Caption = 'Hide Text Pipe'
      GroupIndex = 1
    end
  end
  object TimerAutoBackup: TTimer
    Enabled = False
    Interval = 60000
    OnTimer = TimerAutoBackupTimer
    Left = 344
    Top = 475
  end
  object SubListHeaderPopupMenu: TTntPopupMenu
    Left = 192
    Top = 341
  end
  object OpenDialogPresets: TTntOpenDialog
    Options = [ofHideReadOnly, ofFileMustExist, ofEnableSizing]
    Left = 8
    Top = 72
  end
  object WAVDisplayPopupMenu: TTntPopupMenu
    OnPopup = WAVDisplayPopupMenuPopup
    Left = 192
    Top = 24
    object pmiWAVDispAddSubtitle: TTntMenuItem
      Action = ActionAddSubtitle
    end
    object pmiWAVDispDeleteRange: TTntMenuItem
      Caption = 'Delete subtitle'
      OnClick = WAVDisplayPopup_DeleteRange
    end
    object pmiWAVDispSplitAtCursor: TTntMenuItem
      Action = ActionSplitAtCursor
    end
    object pmiWAVDispSetSubtitleTime: TTntMenuItem
      Action = ActionSetSubtitleTime
    end
    object pmiWAVDispPasteAtCursor: TTntMenuItem
      Action = ActionPasteAtCursor
    end
    object pmiWAVDispCreateFromVO: TTntMenuItem
      Caption = 'Create from VO'
      OnClick = pmiWAVDispCreateFromVOClick
    end
    object pmiWrapAroundSC: TMenuItem
      Action = ActionWrapAroundSC
    end
    object N24: TTntMenuItem
      Caption = '-'
    end
    object pmiInsertSC: TTntMenuItem
      Action = ActionInsertSceneChange
    end
    object pmiDeleteSC: TTntMenuItem
      Action = ActionDeleteSceneChange
    end
    object pmiInsertKaraokeMarker: TTntMenuItem
      Action = ActionInsertKaraokeMarker
    end
  end
  object ImageListWavDisplayer: TImageList
    Height = 32
    Width = 32
    Left = 120
    Top = 8
    Bitmap = {
      494C010107000900040020002000FFFFFFFFFF10FFFFFFFFFFFFFFFF424D3600
      0000000000003600000028000000800000004000000001002000000000000080
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00009F7B630091603D008D5630008A4F27008A4F27008C562F00905F3C009A76
      5D00000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000000000000000A4846D008B522A00A273
      5300C9AB9500E4D4C800EEE5DD00F6F0EC00F6F1EC00EFE5DE00E5D6CA00CBAE
      9800A37554008A522A009A7B6200000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000004733A00000000000000000000000000000000000000
      000000000000000000000000000000000000000000000000000004733A000473
      3A0004733A0004733A0004733A00000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000B79D8A008B552D00B8917800ECE2D900FCFA
      F800FCFAF900FCFAF900FCFAF900FCFAF900FCFAF900FCFAF900FCFAF900FCFA
      F900FCFAF900EEE4DC00BB967C008C532D00AA90800000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000004733A0018824A007BAD930000000000000000000000
      00000000000000000000000000000000000000000000000000000A7740007ECA
      A3007ECAA3007ECAA30004733A00000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000AA826500A4765600EADED500FCFAF800FCFAF800EEE4
      DC00D9C1AE00C8A68900C39B7C00BD936F00BE947100C6A08000CDAA8F00DDC5
      B300F0E6DF00FCFAF900FCFAF900ECE1D800A7795900A57D5F00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000004733A0084DFB100208A5300589C7900000000000000
      00000000000000000000000000000000000000000000000000000A7740007ECA
      A30005994E007ECAA30004733A00000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000009F6F4E00B9957B00F8F4F100FCFAF800EDE2DA00C7A58A00B586
      6100B88B6600BB8E6A00BE926E00C0947000C1967200C1977300C1967300C095
      7100BE936F00CFAF9500F0E6DE00FCFAF900F9F5F200BD9B8100A1714F000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000004733A0085E5B5007BE0AD002A965F003D8E65000000
      00000000000000000000000000000000000000000000000000000A7740007ECA
      A30005994E007ECAA30004733A00000000000000000093989600858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800989B9A00000000000000000000000000000000000000
      0000AD826600B9957B00FBF9F700FCFAF800DBC6B500B2835E00B4856000B88A
      6600BB8F6B00BF936F00C1977300C49A7600C59C7900C69D7A00C69C7900C49B
      7700C2987500C0957100BF936F00E1CDBD00FCFAF900FCFAF800BD9A8100AD84
      6600000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000004733A0084E3B40032D181007ADEAB0036A26A002885
      54000000000000000000000000000000000000000000000000000A7740007ECA
      A30005994E007ECAA30004733A000000000000000000898E8C00F2F2F200F2F2
      F200F2F2F200F2F2F200F2F2F200F2F2F200F2F2F200F2F2F200F1F1F100F1F1
      F100F1F1F100F1F1F100F1F1F100F1F1F100F1F1F100F1F1F100F0F0F000F0F0
      F000F0F0F000F0F0F000F0F0F000F0F0F000F0F0F000EFEFEF00EFEFEF00EFEF
      EF00EFEFEF00EFEFEF00858A8800000000000000000000000000000000000000
      0000AE836500F9F6F300FBF9F800CEB19A00AE7D5700B2835E00B7886400BB8E
      6900BE936F00C2977400E5E2E000E6E4E100E6E4E100E6E4E200CAA27F00C9A0
      7D00C69D7A00C3997600C0957100BC906B00D6BBA600FCFAF900FAF7F500B187
      6A00000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000004733A0084E1B20011C56B0026C8760075DAA70042AE
      7800187F4B0000000000000000000000000000000000000000000A7740007ECA
      A30005994E007ECAA30004733A000000000000000000898E8C00F3F3F300E5E5
      E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5
      E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5
      E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5
      E500E6E6E600F0F0F000858A880000000000000000000000000000000000945D
      3800EEE4DD00FBF9F800D5BCA900AB7A5300B07F5A00B4856000B98B6600BD91
      6D00C1967200C59B7800E8E8E800E9E9E900EAEAEA00EAEAEA00CEA88600CDA5
      8300CAA27F00C69D7A00C2987500BE936F00BA8D6900DCC5B300FCFAF900F0E7
      E100965F3A000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A000A7640000A7740000A7740000A7740000A7740000977
      3E0009773E0009783F0004733A0083DEB10010C168000FBF67001ABE6D006BD3
      9F004FB78300117C4600000000000000000000000000000000000A7740007ECA
      A30005994E007ECAA30004733A0000000000000000008A8F8D00F4F4F400E5E5
      E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5
      E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5
      E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5
      E500E6E6E600F1F1F100858A8800000000000000000000000000B6907700C1A3
      8B00FBF9F800E8DAD000A9775000AC7B5500B1815B00B6876200BA8D6900BF93
      6F00C3997500C79E7C00EAEAEA00EBEBEB00ECECEC00ECECEC00D3AD8C00D0AA
      8800CDA68300C9A07E00C59B7800C0957100BC8F6B00B88A6600ECDFD600FCFA
      F800C6A99300B692790000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A007ECAA3007ECBA4007FCEA5007FD0A80080D3A90081D6
      AB0081D8AC0082DAAE0082DBAF0083DCAF000FBC65000EBA64000DB8620012B6
      64005FCB95005DBE8D00127C46000000000000000000000000000A7740007ECA
      A30005994E007ECAA30004733A0000000000000000008A8F8D00F7F7F700F7F7
      F700F7F7F700F6F6F600E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5
      E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5
      E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500E5E5E500F4F4F400F3F3
      F300F3F3F300F3F3F300858A880000000000000000000000000090573000F3EC
      E700FBF9F700B78E6E00A8764F00AD7C5600B2825D00B6886300BB8E6A00C094
      7100C49B7700C9A17E00EAE7E500EBE8E600ECEAE800ECEAE800D7B29200D3AE
      8D00CFA98700CBA38000C69D7A00C1977300BD916C00B88B6600C39E8000FCF9
      F800F5EEEA009058310000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A007ECAA30005994E00069E510007A3540009A757000AAC
      5A000BB05D000CB35F000DB561000DB762000DB762000DB661000CB45F000BB0
      5D000CAE5C0050C1880068C294001A814B0000000000000000000A7740007ECA
      A30005994E007ECAA30004733A000000000000000000989D9B00858A8800858A
      8800858A8800F6F6F600E4E4E400E4E4E400E4E4E400E4E4E400E4E4E400E4E4
      E400E4E4E400E4E4E400E4E4E400E4E4E400E4E4E400E4E4E400E4E4E400E4E4
      E400E4E4E400E4E4E400E4E4E400E4E4E400E4E4E400E4E4E400F5F5F500858A
      8800858A8800858A88009FA3A200000000000000000000000000B0856900FBF9
      F700E5D7CD00A4704900A9765000AD7C5600B2835D00B7896400BC8F6B00C095
      7100C59B7800CAA27F00CEA88600D3AE8D00D8B49300DCBA9900D9B69600D5B0
      8F00D0AA8800CBA48200C79E7B00C2977400BD916D00B98B6600B4856000EADD
      D300FCFAF800B38A6D0000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A007ECAA30005994E00059B4F0007A0520008A4550009A8
      58000AAC5A000BAF5C000BB15E000CB25E000CB25F000CB15E000BAF5D000AAD
      5B0009A9580008A556003FB67A006FC399002288530056A17C0009783E007ECA
      A30005994E007ECAA30004733A00000000000000000000000000000000000000
      00008A8F8D00F7F7F700E1E1E100E1E1E100E1E1E100E1E1E100E1E1E100E1E1
      E100E1E1E100E1E1E100E1E1E100E1E1E100E1E1E100E1E1E100E1E1E100E1E1
      E100E1E1E100E1E1E100E1E1E100E1E1E100E1E1E100E1E1E100F5F5F500858A
      88000000000000000000000000000000000000000000AB7F6200D1B8A600FBF9
      F700C8A99200A4704900A9764F00AD7C5600B2825D00B7896400BB8F6A00C095
      7100C59B7800C9A17F00EFEFEF00F1F1F100F2F2F200F2F2F200D9B79800D4AF
      8E00D0AA8800CBA38100C79D7A00C2977400BD916D00B88B6600B4855F00D1B5
      9F00FCFAF800D5BEAD00AB806200000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A007ECAA30005994E0005994E00069D500007A1530008A5
      550009A858000AAA59000AAC5B000AAD5B000BAE5B000AAD5B000AAB5A0009A8
      580008A5560007A25400069E51002FAA6C0073C59B002A8E5A0004733A007ECA
      A30005994E007ECAA30004733A00000000000000000000000000000000000000
      00008A8F8D00F9F9F900DEDEDE00DEDEDE00DEDEDE00DEDEDE00DEDEDE00DEDE
      DE00DEDEDE00DEDEDE00DEDEDE00DEDEDE00DEDEDE00DEDEDE00DEDEDE00DEDE
      DE00DEDEDE00DEDEDE00DEDEDE00DEDEDE00DEDEDE00DEDEDE00F6F6F600858A
      88000000000000000000000000000000000000000000925B3600E7DAD100FBF9
      F700B48B6B00A36F4800A8754F00AD7C5500B1825C00B6886300BB8E6900BF94
      7000C49A7700C8A07D00ECE6E100F2F2F200F3F3F300F4F4F400E3CEBC00D2AC
      8B00CEA78500CAA27F00C59C7900C1967200BC906C00B88A6500B3845F00C09B
      7D00FCFAF800EADED600935C3700000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A0081CBA500159F59001CA25E0021A5620023A9650025AC
      680024AE68001DAE650016AC61000CAA5A0009A9580009A8580008A6570008A4
      550007A15300069E5100059A4F0005994E0021A5620078C89F0035A56C007ECA
      A30005994E007ECAA30004733A00000000000000000000000000000000000000
      00008A8F8D00FBFBFB00DCDCDC00DCDCDC00DCDCDC00DCDCDC00DBDBDB00DBDB
      DB00DBDBDB00DBDBDB00DBDBDB00DBDBDB00DBDBDB00DBDBDB00DBDBDB00DBDB
      DB00DBDBDB00DBDBDB00DBDBDB00DBDBDB00DBDBDB00DBDBDB00F7F7F700858A
      88000000000000000000000000000000000000000000894F2500F2EBE600FBF9
      F700AA7A5700A36E4700A7744E00AC7A5400B0805B00B5866100B98C6800BE92
      6E00C2987400C69D7A00D9BFAA00F4F4F400F5F5F500F6F6F600F4F4F400DBC1
      AA00CBA48200C89F7C00C49A7600BF947000BB8E6A00B7896400B2835D00B88D
      6B00FCFAF800F4EEE9008A4F2600000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A0094D4B30034AC6F0036AD710037AD710039AE73003AB1
      74003BB377003CB677003CB678003BB7780031B3710023AD680016A75E000AA1
      5400069D5100059A4F0005994E0005994E00119E560078C89F005DBB8B007ECA
      A300079A4F0080CBA50004733A00000000000000000000000000000000000000
      00008A8F8D00FDFDFD00D9D9D900D9D9D900D9D9D900D9D9D900D9D9D900D9D9
      D900D9D9D900D8D8D800D8D8D800D8D8D800D8D8D800D8D8D800D8D8D800D8D8
      D800D8D8D800D8D8D800D8D8D800D8D8D800D8D8D800D8D8D800F9F9F900858A
      88000000000000000000000000000000000000000000894E2500FBF9F700FBF9
      F700A26E4800A26D4500A6734C00AB795200AF7F5900B3845F00B88A6500BC8F
      6B00C0957100C49A7600C79E7B00E0CCBA00F7F7F700F8F8F800F7F7F700F4F4
      F400D8BFA900C59B7800C1967300BD916D00B98C6700B5866100B1815B00B081
      5D00FCFAF800FBF9F800894F2600000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A0098D5B6003AAF73003CAF75003EB0760040B1780041B1
      780041B3790042B47A0042B57B0041B67B0040B57A003EB479003CB2770039B0
      74002FAA6C0026A766001EA360002DA96A007AC8A10047A273000C77400089CF
      AB001AA15D0086CDA90004733A00000000000000000000000000000000000000
      00008A8F8D00FFFFFF00D6D6D600D6D6D600D6D6D600D6D6D600D6D6D600D6D6
      D600D6D6D600D6D6D600D6D6D600D6D6D600D6D6D600D6D6D600D6D6D600D6D6
      D600D6D6D600D5D5D500D5D5D500D5D5D500D4D5D500D4D5D500FBFBFB00858A
      88000000000000000000000000000000000000000000894F2500F2EBE600FBF9
      F700A8785500A06B4300A5714A00A9775000AD7C5600B1825C00B5876200B98C
      6800BD916D00C0957200C3997600C69D7A00DEC8B500F9F9F900F9F9F900F7F7
      F700F3F3F200CEAD9200BE936F00BB8E6A00B7896400B3845E00AF7E5800B489
      6700FCFAF800F4EDE900894F2500000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A009BD6B80041B1780043B27A0045B37B0047B47D0048B4
      7D0048B47D0049B57E0048B57D0047B57D0046B47D0044B37A0042B279003FB1
      77003DB0760039AE73004EB782008BCFAD00439C6E00328D5F0004733A008DD0
      AE001EA35F0088CEAB0004733A00000000000000000000000000000000000000
      00008A8F8D00FFFFFF00D3D3D300D3D3D300D3D3D300D3D3D300D3D3D300D3D3
      D300D3D3D300D3D3D300D3D3D300D3D3D300D3D3D300D3D3D300D3D3D300D3D3
      D300D3D3D300D3D3D300C8D4D500A8D9DC0092DCE0008CDEE200B5FBFE007499
      98000000000000000000000000000000000000000000925B3500E6D9D000FBF9
      F700B18667009E694100A36E4700A7744D00AB795300AF7F5900B3845E00B788
      6400BA8D6800BD916D00C0947100C2977400C3997600E2CFC000FAFAFA00F8F8
      F800F5F5F500E5DAD100BB8F6A00B88A6500B4866000B1815B00AD7B5500BB95
      7600FBF9F800E9DDD400935C3600000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A009ED8BA004DB6810050B7830052B8840054B9850052B8
      840050B7830050B783004FB782004EB781004DB681004BB57F0048B47D0046B3
      7C0042B2790060BE8E008ECFAE00369262005FA78300000000000A7740008FD1
      B00021A562008ACFAC0004733A00000000000000000000000000000000000000
      00008A8F8D00FFFFFF00D0D0D000D0D0D000D0D0D000D0D0D000D0D0D000D0D0
      D000D0D0D000D0D0D000D0D0D000D0D0D000D0D0D000D0D0D000D0D0D000D0D0
      D000D0D0D000BAD4D5008FDCE00071E2E8005EE6ED0056E8EF006FF8FF004BBF
      C4000000000000000000000000000000000000000000A97F6000CFB5A400FBF9
      F700C4A48C009C663E00A16C4400A5714A00A9764F00AC7B5500B0805A00B384
      5F00BD947400B98C6800BC8F6B00BE926E00BF936F00C7A28300FBFBFB00F9F9
      F900F6F6F600F0EFED00B88A6500B5866100B1825C00AE7D5700AA785200CCAE
      9800FBF9F800D3BBAA00AB7F6200000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A009DD7B90098D5B60099D5B7009BD6B8009CD6B9009FD8
      BB00A2D9BD00A2D9BD00A2D9BD00A6DBC00053B9860050B883004FB782004CB6
      800072C59B008DCDAC00278957000000000000000000000000000A77400091D2
      B10025A665008BCFAD0004733A00000000000000000000000000000000000000
      00008A8F8D00FFFFFF00CDCDCD00CDCDCD00CDCDCD00CDCDCD00CDCDCD00CDCD
      CD00CDCDCD00CDCDCD00CDCDCD00CDCDCD00CDCDCD00CDCDCD00CDCDCD00CDCD
      CD00C4CECF0090D8DC0066E2E80046EBF30037F1FA0042F1FA003DF6FF0034DB
      E3007CF8FF000000000000000000000000000000000000000000AD846600FBF8
      F700E3D4C9009A633B009E694100A26E4600A6734C00AA775100AD7C5600B080
      5A00EEEDEC00DBC8B900C39D7F00B98C6700BA8D6A00D9C1AD00FCFCFC00F9F9
      F900F6F6F600F0EDEB00B4856000B1825C00AE7E5800AB795300A7744E00E7D9
      CE00FBF9F800B0876B0000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000004733A0004733A0004733A0004733A0004733A0004733A000473
      3A0004733A0004733A000B773F00A6DAC00059BB8A0057BB880055BA870083CD
      A70085C8A6001F844F00000000000000000000000000000000000A77400092D2
      B20028A767008CD0AE0004733A00000000000000000000000000000000000000
      00008A8F8D00FEFEFE00CBCBCB00CACACA00CACACA00CACACA00CACACA00CACA
      CA00CACACA00CACACA00CACACA00CACACA00CACACA00CACACA00CACACA00CACA
      CA00A8D1D30074DDE2004AE9F10046F2FA0070F5FB0084F6FC0075F9FF0040EB
      F30057F6FF0000000000000000000000000000000000000000008E572F00F2EA
      E500FAF8F600AD8161009C653D009F6A4200A36F4700A6734C00AA785100AD7B
      5500F0F0F000F3F3F300F5F5F500F5F3F100F7F5F300FCFCFC00FBFBFB00F8F8
      F800F5F5F500DDCEC100B0805A00AE7D5700AB795300A8754E00B78F6F00FBF9
      F700F3ECE8009058300000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000B773F00A9DCC20060BE8F0061BF8F0093D3B3007BC1
      9D001C814D0000000000000000000000000000000000000000000A77400094D4
      B3002BA969008ED1AF0004733A00000000000000000000000000000000000000
      00008F929100F8F8F800D3D3D300C8C8C800C8C8C800C8C8C800C8C8C800C8C8
      C800C8C8C800C8C8C800C8C8C800C8C8C800C8C8C800C8C8C800C8C8C800C8C8
      C80099D2D50065E0E60039EDF60064F3FA00A2F7FC00CAFBFE00A6F9FE0063F0
      F70040F5FF007CF8FF0000000000000000000000000000000000B5907500BD9D
      8500FBF8F700E4D6CB009A643B009C663E00A06B4300A36F4800A6734C00A977
      5000EFEFEF00F2F2F200F5F5F500F7F7F700F9F9F900FAFAFA00F9F9F900F7F7
      F700EDE8E300B68D6C00AC7B5500AA785100A7744E00A5734B00E7DAD000FBF9
      F800C1A38C00B590760000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000B773F00ADDEC5006EC499009FD7BB006CB68F002487
      53000000000000000000000000000000000000000000000000000A77400095D4
      B4002DA96A008FD1B00004733A00000000000000000000000000000000000000
      0000B9BCBA00BDBFBE00F8F8F800FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00C1FCFF007CF9FF003FF6FF006FF9FF00B1FBFF00E7FDFF00AFF7FB006EF6
      FC003CF4FF0079F8FF000000000000000000000000000000000000000000935C
      3600EBE1D900FBF8F700CCB19E0099623A009D673E00A06B4300A36E4700A572
      4B00BA967900D0B8A600E4D8CF00EEE9E500F7F6F500F3F0EE00E8DED700D1B8
      A500B0815E00AA785200A8764F00A6734C00A4704800D2B8A500FBF9F800EDE3
      DC00945D38000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000C784000B4E0CA00A8DBC1005CAA82003E9468000000
      00000000000000000000000000000000000000000000000000000A77400096D4
      B4002FAA6C0090D1B00004733A00000000000000000000000000000000000000
      000000000000B4B8B6008D939100858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      88006AA0A1004BBFC30033DCE5004EECF40081F2F8009BF5FA0085F5FB0059F6
      FF004CF6FF0087F8FF0000000000000000000000000000000000000000000000
      0000AA7F6000F8F4F200FBF9F700C2A28A00996239009C663E009F694100A16D
      4500A36F4800A5724B00A7744D00A8754E00A9764F00A9775000A9765000A876
      4F00A7744E00A6734C00A4704900A26E4600C8A99200FBF9F700F9F5F300AC82
      6400000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000127C4500B1DDC700479C70005DA68100000000000000
      00000000000000000000000000000000000000000000000000000A77400097D5
      B50030AB6D0090D2B10004733A00000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000006CF8FF0040F5FF0051F6FF005EF7FF0051F6FF003EF5
      FF006BF8FF000000000000000000000000000000000000000000000000000000
      0000AB826400B58F7300FAF8F600FBF9F700D1B8A7009A653D009B643C009D67
      3F009F6A4200A16C4500A26E4700A36F4800A4704900A4714900A4714900A470
      4900A36F4700A26D4500A26E4700D5BDAC00FBF9F700FBF8F700B8937800AB82
      6400000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000009763E00318C5D000000000000000000000000000000
      00000000000000000000000000000000000000000000000000000A77400097D5
      B50094D4B30091D2B10004733A00000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000072F7FF0057F6FF004EF7FF0057F6FF0070F7
      FF00000000000000000000000000000000000000000000000000000000000000
      0000000000009D6B4900B48D7300F6F2EE00FBF8F700E8DBD200B48C6E009962
      3A009B653C009D673F009E6840009F6A4200A06A4300A06B4300A06B43009F6A
      42009E694100B9927500E9DDD400FBF9F700F7F3EF00B69077009D6C49000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000004733A00000000000000000000000000000000000000
      000000000000000000000000000000000000000000000000000004733A000473
      3A0004733A0005743B0004733A00000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000AE846700A3735100E5D7CD00FBF8F700FBF9F700E8DC
      D300CAAD9800B1866700A77854009F6942009F6A4300A87A5700B3896A00CCAF
      9B00E9DDD500FBF9F700FBF9F700E6D9D000A5755400AE846700000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000008D542E00B0886C00E7DAD100FBF8
      F700FBF9F700FBF9F700FBF9F700FBF9F700FBF9F700FBF9F700FBF9F700FBF9
      F700FBF9F700E8DCD300B28B6F008D542E000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000000000000000000000BD9B85008D532D00A170
      4F00BF9D8700DCC9BC00E9DDD400F2EBE700F2EBE700E9DDD500DCCABD00C09F
      8900A27250008D532D00BD9B8500000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000B7957B009B6A4700925B34008B5127008B512700925B34009B6A4700B795
      7D00000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000009398
      9500858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      88008E918F000000000000000000000000000000000000000000000000009398
      9500858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      88008E918F000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000005C5C5C0058585800585858005858580058585800585858005858
      5800585858005858580058585800585858005858580058585800585858005858
      58005858580058585800585858005858580058585800585858005D5D5D009797
      970000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF008A8F8D000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00005C5C5C00F8F8F800F6F6F600F7F7F700F4F4F400F8F8F800F7F7F700F7F7
      F700F7F7F700F7F7F700F7F7F700F7F7F700F7F7F700F7F7F700F7F7F700F7F7
      F700F7F7F700F7F7F700F7F7F700F7F7F700F7F7F700F7F7F700F8F8F8005A5A
      5A0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00EBEBEB00EAEAEA00EAEAEA00E9E9E900E8E8E800E8E8E800E7E7
      E700E6E7E700E4E4E40093969500E4E6E600E4E5E500E3E5E500E3E5E500E2E4
      E400E1E4E400E1E3E300E0E3E300DFE3E300DFE2E200DEE2E200DEE2E200FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00EBEBEB00EAEAEA00EAEAEA00E9E9E900E8E8E800E8E8E800E7E7
      E700E6E7E700E6E6E600E5E6E60093969500E1E2E200E3E5E500E3E5E500E2E4
      E400E1E4E400E1E3E300E0E3E300DFE3E300DFE2E200DEE2E200DEE2E200FFFF
      FF008A8F8D000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000051515100F9F9F900E8E8E800E9E9E900E5E5E500EFEFEF00ECECEC00EDED
      ED00EEEEEE00EFEFEF00F0F0F000F2F2F200F3F3F300F4F4F400F5F5F500F6F6
      F600F7F7F700F7F7F700F7F7F700F7F7F700F6F6F600F5F5F500F8F8F8004C4C
      4C0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00ECECEC00EBEBEB00EBEBEB00EAEAEA00E9E9E900E9E9E900E8E8
      E800E0E0E0008083810053575500E5E6E600E5E6E600E4E5E500E3E5E500E3E5
      E500E2E4E400E2E4E400E1E4E400E0E3E300E0E3E300DFE2E200DEE2E200FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00ECECEC00EBEBEB00EBEBEB00EAEAEA00E9E9E900E9E9E900E8E8
      E800E7E7E700E7E7E700E6E7E7005B605E0075797700D8D9D900E3E5E500E3E5
      E500E2E4E400E2E4E400E1E4E400E0E3E300E0E3E300DFE2E200DEE2E200FFFF
      FF008A8F8D000000000000000000000000000000000004733A0004733A000473
      3A0004733A0004733A0000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000004733A00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000054545400F9F9F900E8E8E800E9E9E900E5E5E500EFEFEF00ECECEC00EDED
      ED00EEEEEE00F0F0F000F1F1F100F2F2F200F3F3F300F4F4F400F5F5F500F6F6
      F600F7F7F700F8F8F800F8F8F800F8F8F800F7F7F700F6F6F600F8F8F8004C4C
      4C0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00EDEDED00ECEDED00ECECEC00EBEBEB00EAEAEA00EAEAEA00D8D8
      D8006D716F005357550053575500E6E7E700E6E6E600E5E6E600E4E6E600E4E5
      E500E3E5E500E3E5E500E2E4E400E1E4E400E1E3E300E0E3E300DFE3E300FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00EDEDED00ECEDED00ECECEC00EBEBEB00EAEAEA00EAEAEA00E9E9
      E900E8E8E800E8E8E800E7E7E7005C605E0053575500666A6800CBCCCC00E4E5
      E500E3E5E500E3E5E500E2E4E400E1E4E400E1E3E300E0E3E300DFE3E300FFFF
      FF008A8F8D000000000000000000000000000000000004733A007ECAA3007ECA
      A3007ECAA3000A77400000000000000000000000000000000000000000000000
      000000000000000000000000000088B49E0019814B0004733A00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000057575700F9F9F900E8E8E800E9E9E900E5E5E500EFEFEF00ECECEC00C3C3
      C300C0C0C000C1C1C100C2C2C200C2C2C200C3C3C300C3C3C300C3C3C300C8C8
      C800F8F8F800F9F9F900F9F9F900F8F8F800F7F7F700F6F6F600F8F8F8004C4C
      4C0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00EEEEEE00EDEEEE00EDEDED00ECECEC00EBECEC00CACBCA006165
      63005357550053575500565A5800DEDEDE00DEDEDE00DCDEDE00DDDEDE00DFE0
      E000DFE1E100E1E2E200E1E3E300E2E4E400E2E4E400E1E4E400E0E3E300FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00EEEEEE00EDEEEE00EDEDED00ECECEC00EBECEC00EBEBEB00EAEA
      EA00E9E9E900E9E9E900E8E8E8005C605E0053575500535755005B5F5D00B9BB
      BB00E4E6E600E4E5E500E3E5E500E2E4E400E2E4E400E1E4E400E0E3E300FFFF
      FF008A8F8D000000000000000000000000000000000004733A007ECAA3000599
      4E007ECAA3000A77400000000000000000000000000000000000000000000000
      0000000000000000000064A382001F87510083D9AE000A783F00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00005A5A5A00F9F9F900E8E8E800E9E9E900E5E5E500EFEFEF00ECECEC00EDED
      ED00EEEEEE00F0F0F000F1F1F100F2F2F200F3F3F300F4F4F400F5F5F500F7F7
      F700F8F8F800F9F9F900F9F9F900F8F8F800F7F7F700F6F6F600F8F8F8004C4C
      4C0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00EFEFEF00EEEFEF00EEEEEE00EDEDED00B8B9B800575B59005357
      55005357550053575500535755005357550053575500575B59006E7270008587
      86009B9E9D00B2B4B400C8CAC900E1E3E300E3E5E500E2E4E400E1E4E400FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00EFEFEF00EEEFEF00E9E9E900D1D2D100B8BABA00A0A2A100898B
      8A0071747200595D5B0053575500535755005357550053575500535755005458
      5600A1A4A300E5E6E600E4E5E500E3E5E500E3E5E500E2E4E400E1E4E400FFFF
      FF008A8F8D000000000000000000000000000000000004733A007ECAA3000599
      4E007ECAA3000A77400000000000000000000000000000000000000000000000
      00000000000044926C0028915D0078D8A80084E0B2000A783F00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00005E5E5E00FAFAFA00E8E8E800E9E9E900E5E5E500EFEFEF00ECECEC00C3C3
      C300C0C0C000C1C1C100C2C2C200C2C2C200C3C3C300C3C3C300C3C3C300C4C4
      C400C4C4C400C5C5C500C5C5C500C8C8C800F7F7F700F5F5F500F8F8F8004C4C
      4C0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F0F0F000EFF0F000EEEEEE00A1A3A20054585600535755005357
      55005357550053575500535755005357550053575500575B59006F7270008688
      87009C9E9D00B3B4B400C9CBCA00E2E3E300E4E5E500E3E5E500E2E4E400FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F0F0F000EFF0F000EAEAEA00D2D3D200B9BBBB00A1A3A200898B
      8A0071747200595D5B0053575500535755005357550053575500535755005357
      5500535755008A8D8B00E1E2E200E4E6E600E4E5E500E3E5E500E2E4E400FFFF
      FF008A8F8D000000000000000000000000000000000004733A007ECAA3000599
      4E007ECAA3000A77400000000000000000000000000000000000000000000000
      00002D895900359C680078D8A8002FC77B0084E0B20009763E00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000061616100FAFAFA00E8E8E800E9E9E900E5E5E500EFEFEF00ECECEC00EDED
      ED00EEEEEE00EFEFEF00F0F0F000F1F1F100F3F3F300F4F4F400F5F5F500F6F6
      F600F6F6F600F7F7F700F7F7F700F7F7F700F6F6F600F5F5F500F8F8F8004C4C
      4C0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F1F1F100EBECEC00898C8B005357550053575500535755005357
      55005357550053575500535755005357550053575500575B59006F7270008688
      87009C9E9D00B3B4B400CACCCB00E3E3E300E5E6E600E4E5E500E3E5E500FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F1F1F100F0F1F100EBEBEB00D3D4D300BABBBB00A1A3A2008A8C
      8B0071747200595D5B0053575500535755005357550053575500535755005357
      5500535755005357550075787600D8DAD900E5E6E600E4E5E500E3E5E500FFFF
      FF008A8F8D000000000000000000000000000000000004733A007ECAA3000599
      4E007ECAA3000A77400000000000000000000000000000000000000000001A80
      4D0042A9740074D5A50023C071000FBE670083DFB10009763E00B1B8B4000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000064646400FAFAFA00E7E7E700E8E8E800E5E5E500EEEEEE00ECECEC00C3C3
      C300C0C0C000C1C1C100C1C1C100C2C2C200C2C2C200C3C3C300C3C3C300C3C3
      C300C3C3C300C4C4C400C4C4C400C8C8C800F5F5F500F4F4F400F8F8F8004C4C
      4C0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F2F3F3008F919000535755005357550053575500535755005357
      55005357550053575500535755005357550053575500575B59006F7270008688
      87009D9F9E00B4B5B500CBCCCB00E3E4E400E6E6E600E5E6E600E4E6E600FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F2F3F300F1F2F200ECECEC00D4D5D400BABCBC00A2A4A3008A8C
      8B0071757300595D5B0053575500535755005357550053575500535755005357
      55005357550053575500535755007F828100E6E6E600E5E6E600E4E6E600FFFF
      FF008A8F8D000000000000000000000000000000000004733A007ECAA3000599
      4E007ECAA3000A77400000000000000000000000000000000000117C44004EB2
      80006BD09D0019B968000EB963000FBD660083DFB10004733A0004733A000473
      3A0004733A0004733A0004733A0004733A0004733A0004733A0004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      000068686800FBFBFB00E7E7E700E8E8E800BCACA600ECECEC00EBEBEB00ECEC
      EC00EDEDED00EEEEEE00F0F0F000F1F1F100C9B9B300E9E9E900F3F3F300F4F4
      F400F4F4F400F5F5F500F5F5F500F5F5F500F4F4F400F3F3F300F8F8F8004C4C
      4C0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F3F4F400E8E9E9007E8180005357550053575500535755005357
      55005357550053575500535755005357550053575500575B59006F7270008789
      88009D9F9E00B5B6B600CBCCCB00E4E4E400E7E7E700E6E7E700E5E6E600FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F3F4F400F2F3F300EDEDED00D5D6D500BBBDBD00A2A4A3008A8C
      8B0072757300595D5B0053575500535755005357550053575500535755005357
      550053575500535755007F828100DFDFDF00E7E7E700E6E7E700E5E6E600FFFF
      FF008A8F8D000000000000000000000000000000000004733A007ECAA3000599
      4E007ECAA3000A77400000000000000000009FC4B100127C46005CBB8B005FC9
      930011B261000CB45F000DB762000EBB640083DDB00083DFB10084E0B20084E0
      B20084E0B20083DFB10083DEB00083DCAF0082DAAE0081D8AD0004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      00006B6B6B00FBFBFB00E7E7E700E8E8E80078483600A9918900DEDEDE00C1C1
      C100C0C0C000C0C0C000C0C0C0009A827A0078483600B1B1B100C2C2C200C3C3
      C300C3C3C300C3C3C300C3C3C300C6C6C600F3F3F300F3F3F300F8F8F8004C4C
      4C0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F4F5F500F3F4F400F1F1F100979A990053575500535755005357
      55005357550053575500535755005357550053575500575B59006F7270008789
      88009EA09F00B5B6B600CCCDCC00E5E5E500E8E8E800E7E7E700E6E7E700FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F4F5F500F3F4F400EEEEEE00D5D7D600BCBDBD00A3A5A4008B8D
      8C0072757300595D5B0053575500535755005357550053575500535755005357
      55005357550096989700E7E7E700E8E8E800E8E8E800E7E7E700E6E7E700FFFF
      FF008A8F8D000000000000000000000000000000000004733A007ECAA3000599
      4E007ECAA3000A7740000000000085B99F0019804B0066C0930050C088000CAB
      5A000BAE5C000CB25E000DB560000EB863000EBB64000FBE660010BF670010C0
      670010BF67000FBE66000FBC65000EB963000DB6610081D7AC0004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      00006E6E6E00FBFBFB00E6E6E600E7E7E700784836008A624F0098796D00CDCC
      CC00DEDEDE00E0DFDE0098786D008D64530078483600D5D5D500F1F1F100F2F2
      F200F2F2F200F3F3F300F3F3F300F2F2F200F2F2F200F2F2F200F8F8F8004E4E
      4E0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F5F6F600F4F5F500F4F4F400F3F4F400B2B5B400565A58005357
      55005357550053575500535755005357550053575500585C5A006F737100888A
      89009EA09F00B6B7B700CDCECD00E6E6E600E9E9E900E8E8E800E7E7E700FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F5F6F600F4F5F500EFEFEF00D6D8D700BCBEBE00A3A5A4008B8D
      8C0072757300595D5B005357550053575500535755005357550053575500565A
      5800AEB0AF00EBEBEB00EAEAEA00E9E9E900E9E9E900E8E8E800E7E7E700FFFF
      FF008A8F8D000000000000000000000000000000000004733A007ECAA3000599
      4E007ECAA30009783E0059A27D00228853006FC4990040B77B0008A5550009A8
      58000AAC5A000BAF5D000CB35F000DB561000DB862000EBA64000EBB64000FBC
      65000EBB65000EBA64000EB863000DB661000CB35F0081D6AB0004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      000072727200FBFBFB00E6E6E600E7E7E70078483600C6AD9900946E5B008C68
      5A00BDB6B4008A64560096705E00C6AD9A0078483600CECECE00F0F0F000F1F1
      F100F1F1F100F2F2F200F2F2F200F1F1F100F1F1F100F1F1F100F8F8F8005050
      500000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F6F7F700F5F6F600F5F5F500F4F5F500F3F4F400CBCCCB005F63
      6100535755005357550053575500E6E7E700EFEFEF00EEEFEF00EDEEEE00EDED
      ED00ECEDED00ECECEC00EBEBEB00EAEAEA00EAEAEA00E9E9E900E8E8E800FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F6F7F700F5F6F600F5F5F500F2F3F300EFF0F000EEEEEE00ECED
      ED00E8EAEA00E7E8E700E6E7E7006467660053575500535755005D615F00C5C6
      C500ECEDED00ECECEC00EBEBEB00EAEAEA00EAEAEA00E9E9E900E8E8E800FFFF
      FF008A8F8D000000000000000000000000000000000004733A007ECAA3000599
      4E007ECAA30004733A002A8E5B0072C49A002FAC6D00069F520007A3540008A6
      560009A959000AAD5B000BB05D000CB25F000DB560000DB661000DB762000DB8
      62000DB862000DB761000DB560000CB35F000BB05D0080D5AA0004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      000075757500FCFCFC00E6E6E600E7E7E70078483600C9B09C00C8AE9B009C78
      650078483600A17E6C00C6AD9900C9B09C0078483600A2A2A200C1C1C100C1C1
      C100C1C1C100C1C1C100C1C1C100C5C5C500F0F0F000F0F0F000F8F8F8005151
      510000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F6F7F700F6F6F600F5F6F600F4F5F500F4F4F400DDDF
      DF006D716F005357550053575500E7E8E800F0F0F000EFF0F000EEEFEF00EEEE
      EE00EDEEEE00EDEDED00ECECEC00EBECEC00EBEBEB00EAEAEA00E9E9E900FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F6F7F700F6F6F600F5F6F600F4F5F500F4F4F400F3F4
      F400F2F3F300F2F2F200F1F2F2005E626000535755006A6D6C00D6D8D700EEEE
      EE00EDEEEE00EDEDED00ECECEC00EBECEC00EBEBEB00EAEAEA00E9E9E900FFFF
      FF008A8F8D000000000000000000000000000000000004733A007ECAA3000D9C
      540087CEA9004AAF7B008BD0AC0044B37B002BA9690028AA680024AB67001EAC
      640015AB5F000BAB5A000AAD5B000BAF5C000BB15E000CB25F000CB35F000CB4
      60000CB45F000CB35F000CB15E000BAF5D000AAD5B0081D3AA0004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      000078787800FCFCFC00E5E5E500E6E6E60078483600C6AC9900BD9E8700C6AC
      9700BDA18E00C5AB9600BC9D8500C7AE9A0078483600C2C2C200EFEFEF00EFEF
      EF00EFEFEF00EFEFEF00EFEFEF00EFEFEF00EFEFEF00EFEFEF00F9F9F9005353
      530000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F6F7F700F5F6F600F5F5F500F4F5
      F500EAEBEB008183820053575500E8E9E900F1F1F100F0F1F100EFF0F000EFEF
      EF00EEEFEF00EEEEEE00EDEDED00ECEDED00ECECEC00EBEBEB00EAEBEB00FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F6F7F700F5F6F600F5F5F500F4F5
      F500F3F4F400F3F3F300F2F3F3005C605E007A7E7C00E5E6E600EFF0F000EFEF
      EF00EEEFEF00EEEEEE00EDEDED00ECEDED00ECECEC00EBEBEB00EAEBEB00FFFF
      FF008A8F8D000000000000000000000000000000000004733A008ED1AF002AA8
      680093D3B20067BF920091D3B2003EB0760033AC6F0034AE700036B1720037B3
      740036B5750036B776002CB5700021B36A0017B2640013B261000DB15E000BB0
      5D000CB05E0010B15F0014B1610016B0620019B0640088D4AE0004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      00007B7B7B00FCFCFC00E4E4E400E5E5E50078483600C4AA9500B8988000B999
      8100C0A48E00B8988000B7977E00C5AB97007848360098989800C0C0C000C0C0
      C000C0C0C000BEC1C100B0C5C600A2CECF00B8EFF200BEF0F200D7F9FA00515C
      5D0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F6F7F700F6F7F700F5F6
      F600F4F5F500F2F2F2009A9C9B00E9EAEA00F2F2F200F1F2F200F0F1F100F0F0
      F000EFF0F000EFEFEF00EEEEEE00EDEEEE00EDEDED00ECECEC00EBECEC00FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F6F7F700F6F7F700F5F6
      F600F4F5F500F4F4F400F3F4F4009A9D9C00EEEEEE00F1F2F200F0F1F100F0F0
      F000EFF0F000EFEFEF00EEEEEE00EDEEEE00EDEDED00ECECEC00EBECEC00FFFF
      FF008A8F8D000000000000000000000000000000000004733A0093D3B20031AB
      6D0096D4B40004733A0052A77B008DD0AF004EB681003BAF74003CB176003DB3
      77003CB578003DB87A003CB97A003BBA7A0039BB7A0038BB790036BB780033BA
      760030B974002EB7720029B56E0026B26C0021AF68008AD4AE0004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      00007E7E7E00FCFCFC00E4E4E400E5E5E50078483600C2A79300B5957D00B494
      7B00B4947B00B4947B00B4947B00C2A9940078483600B4B4B400EDEDED00EDED
      ED00DAEDEE00B7EEF1009EEFF3008EF0F50085F0F50085F0F50095F7FC003C8D
      910000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F6F7
      F700F5F6F600F5F6F600F4F5F500F3F4F400F3F3F300F2F3F300F1F2F200F1F1
      F100F0F1F100F0F0F000EFEFEF00EEEFEF00EEEEEE00EDEDED00ECEDED00FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F6F7
      F700F5F6F600F5F6F600F4F5F500F3F4F400F3F3F300F2F3F300F1F2F200F1F1
      F100F0F1F100F0F0F000EFEFEF00EEEFEF00EEEEEE00EDEDED00ECEDED00FFFF
      FF008A8F8D000000000000000000000000000000000004733A0096D4B40037AD
      710099D5B60004733A00348E5F00419D6D0093D2B2005FBE8D0043B27A0043B4
      7A0043B67B0043B77D0041B87C0041B97C003FBA7C003DBA7B003BBA790038B9
      780035B8760032B573002DB36F002AB16D0025AE69008CD3AF0004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      000081818100FDFDFD00E3E3E300E4E4E40078483600BDA28E00B08F7700AF8E
      7500AF8E7500AF8E7500AF8E7500BEA49000784836008C8C8C00BFBFBF00AFC4
      C5008DCED10073D5DA005FDDE30052E4EB0057F1F90057F1F90065F6FD0032B0
      B60000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F6F7F700F6F7F700F5F6F600F4F5F500F4F5F500F3F4F400F2F3F300F2F3
      F300F1F2F200F1F1F100F0F0F000EFF0F000EFEFEF00EEEEEE00EDEEEE00FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F6F7F700F6F7F700F5F6F600F4F5F500F4F5F500F3F4F400F2F3F300F2F3
      F300F1F2F200F1F1F100F0F0F000EFF0F000EFEFEF00EEEEEE00EDEEEE00FFFF
      FF008A8F8D000000000000000000000000000000000004733A0099D5B6003DB0
      76009CD6B9000A7740000000000062A884002F8F5D0091D1B10072C59B004AB5
      7F004AB67F0049B87F0047B87F0046B97F0044B97E0042B97D0040B97C003DB8
      7A0039B6770036B4740032B272002EB06E0028AC6A008DD2AF0004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      000084848400FDFDFD00E3E3E300E3E3E30078483600B59B8700A6866F00A585
      6D00A5856D00A5856D00A5856D00B69C890078483600A9A9A900E4EBEB00B6ED
      F0008DEFF40068F0F7004CF2FA0038F3FD0041F4FD0041F4FD0039F4FE002ACF
      D70070F7FF00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800999999009999990099999900999999009999
      99009999990099999900999999009999990099999900F4F5F500F3F4F400F3F4
      F400F2F3F300F2F2F200F1F2F200F0F1F100F0F0F000EFEFEF00EEEFEF00FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F6F7F700F5F6F600F5F6F60099999900999999009999
      99009999990099999900999999009999990099999900EFEFEF00EEEFEF00FFFF
      FF008A8F8D000000000000000000000000000000000004733A009CD6B80042B2
      79009FD8BB000A77400000000000000000008BBFA500218552008ACCAB0085CD
      A80053B8850050B783004EB882004CB98100A1DBBE00A0DABD009FD9BB009DD8
      BA009BD7B90098D6B70096D5B50094D4B4008ED1AF008FD1AF0004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      000087878700FDFDFD00E2E2E200E3E3E30078483600AE9581009D8067009C7E
      65009C7E65009C7E65009C7E6500AF9783007848360089898900A7C5C70080D1
      D5005FDDE30042E8F0003CEFF8005CF3FA0071F7FD0071F7FD0060F7FE0032E5
      EE0052F6FF007CF8FF000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F6F7F700F6F7F700F5F6F600F4F5F500F4F5
      F500F3F4F400F3F3F300F2F3F300F1F2F200F1F1F100F0F1F100EFF0F000FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F6F7F700F6F7F700F5F6F600F4F5F500F4F5
      F500F3F4F400F3F3F300F2F3F300F1F2F200F1F1F100F0F1F100EFF0F000FFFF
      FF008A8F8D000000000000000000000000000000000004733A009ED7BA0048B4
      7D00A2D9BD000A77400000000000000000000000000000000000187E4A007DC5
      A00094D3B4005CBD8C0054B9860051B88400A0D8BC000D78410008763D000C78
      40000C7840000C7840000C7840000C784000117B4400147C460004733A000000
      0000000000000000000000000000000000000000000000000000000000000000
      00008A8A8A00FDFDFD00E1E1E100E0DFDE0078493800A68E7A0094775F009375
      5D0093755D0093755D0093755D00A8907C0077473600A7A7A700BBEBED008BED
      F2005EF0F70037F2FC005FF6FD0088F8FE00A4F9FE00A4F9FE0089F9FF0052EA
      F1003AF5FF0067F7FF000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F6F7F700F5F6F600F5F6
      F600F4F5F500F4F4F400F3F4F400F2F3F300F2F2F200F1F2F200F0F1F100FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F6F7F700F5F6F600F5F6
      F600F4F5F500F4F4F400F3F4F400F2F3F300F2F2F200F1F2F200F0F1F100FFFF
      FF008A8F8D000000000000000000000000000000000004733A00A1D8BC004DB6
      8100A5DABF000A7740000000000000000000000000000000000000000000177F
      4A006CB891009FD8BB0066C0920058BB8900A2D9BD00137D4500000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00008D8D8D00FDFDFD00E0E0E000DBD8D7007A4C3B00A38B760090735A008F71
      58008F7158008F7158008F715800A58C7800774736008888880092C8CB006DD8
      DD004AE4EC003CEFF8006EF4FA00A2F7FC00D6FCFE00D5FCFE00A4FAFF0066EC
      F20043F6FF005DF7FF000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800999999009999990099999900999999009999
      9900999999009999990099999900999999009999990099999900F6F7F700F6F7
      F700F5F6F600F5F5F500F4F5F500F3F4F400F3F3F300F2F3F300F1F2F200FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F80099999900999999009999
      9900999999009999990099999900999999009999990099999900F1F2F200FFFF
      FF008A8F8D000000000000000000000000000000000004733A00A3D9BD0050B8
      8300A7DBC1000A77400000000000000000000000000000000000000000000000
      00002889560056A97F00A6DBC00070C59A00A5DAC000107A4300000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00008F8F8F00FEFEFE00E0E0E000DAD7D6007A4C3B00A68B770094745B009372
      5900937259009372590093725900A88D790077473600A6A6A600B0E6E90082ED
      F20056F0F80040F3FC0071F7FD00A4F9FE00D5FCFE00D5FCFE00A4FAFF0066EC
      F20043F6FF005DF7FF000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F6F7F700F6F6F600F5F6F600F4F5F500F4F4F400F3F4F400F2F3F300FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F6F7F700F6F6F600F5F6F600F4F5F500F4F4F400F3F4F400F2F3F300FFFF
      FF008A8F8D000000000000000000000000000000000004733A00A4DABE0054B9
      8600AADCC2000A77400000000000000000000000000000000000000000000000
      00000000000044976C00419B6E00A4D9BE00ADDDC400107A4300000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000091919100FEFEFE00DFDFDF00DAD7D6007B4D3B00A98D770097765C009674
      5A0096745A0096745A0096745A00AA8F7A00784836008888880096C5C70072D4
      D90050E1E80032EDF7005BF2F90085F5FB00A3F9FE00A3F9FE0088F9FF0052EA
      F1003BF5FF0067F7FF000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F6F7F700F5F6F600F5F5F500F4F5F500F3F4F400FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F6F7F700F5F6F600F5F5F500F4F5F500F3F4F400FFFF
      FF008A8F8D000000000000000000000000000000000004733A00A6DAC00057BB
      8800ABDCC3000A77400000000000000000000000000000000000000000000000
      0000000000000000000066AB88002E8E5C00A8DAC000107A4300000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000093939300FEFEFE00DEDEDE00D9D6D5007B4C3B00AA8B73009B785B009A76
      59009A7659009A7659009A765900AB8D750078483600A5A5A500C4E1E30099EA
      EE0070EEF4004CF1F90040F3FC005EF6FD0071F7FD0071F7FD005FF7FE0032E5
      EE0052F6FF007CF8FF000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800999999009999990099999900999999009999
      990099999900999999009999990099999900999999009999990099999900F7F8
      F800F7F8F800F7F8F800F7F8F800F6F7F700F6F7F700F5F6F600F4F5F500FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F80099999900999999009999
      9900999999009999990099999900999999009999990099999900F4F5F500FFFF
      FF008A8F8D000000000000000000000000000000000004733A00A7DBC000AADC
      C200ACDDC4000A77400000000000000000000000000000000000000000000000
      000000000000000000000000000092C2AA001F84500009763E00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000094949400FEFEFE00DDDDDD00D8D5D4007B4C3A00A58268009D7659009C75
      58009C7558009C7558009C755800A683690078483600A4A4A400DAE0E000B0E7
      EA0089EBF00066EDF4004CF1F90037F2FC0040F3FC0040F3FC003AF4FE002BD0
      D80072F7FF00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F6F7F700F5F6F600FFFF
      FF008A8F8D00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F6F7F700F5F6F600FFFF
      FF008A8F8D000000000000000000000000000000000004733A0004733A000473
      3A0004733A0004733A0000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000004733A00000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00009E9E9E00FDFDFD00FEFEFE00F6F3F2007B4D3B00AC8C7300A9886F00A988
      6E00A9886E00A9886E00A9886E00AB8A720078483600B6B6B600F5F5F500E3FA
      FB00B9F9FC0096F8FD007AF7FD0065F6FD005CF6FE005BF5FD0066F6FD003AB8
      BD0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F6F7F700FFFF
      FF008A908E00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8
      F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F7F8F800F6F7F700FFFF
      FF008A908E000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000009F9F9F008972690083594A0071443300BDA49000BDA49000BDA4
      9000BDA49000BDA49000BDA49000BBA18D00784836007F7F7F007E7E7E007B7B
      7B006C8384005B9295004D9DA10044A6AB003FAAAF003DA8AD0045A7AC0088D9
      DD0000000000000000000000000000000000000000000000000000000000858A
      8800FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF008B908E00000000000000000000000000000000000000000000000000858A
      8800FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFFFF00FFFF
      FF008B908E000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      00000000000000000000000000009E7E7100AFA19600C6B0A000C6B0A000C6B0
      A000C6B0A000C6B0A000C6B0A000C2AB99007A4B390000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000009C9F
      9D00858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800959896000000000000000000000000000000000000000000000000009C9F
      9D00858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800858A8800858A8800858A8800858A8800858A8800858A8800858A8800858A
      8800959896000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000B5988F008355440080534200805342008053
      42008053420080534200805342007D503D00AC90820000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000000000000000000000000000424D3E000000000000003E000000
      2800000080000000400000000100010000000000000400000000000000000000
      000000000000000000000000FFFFFF0000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      0000000000000000000000000000000000000000000000000000000000000000
      000000000000}
  end
  object MemoSubtitleVOPopupMenu: TTntPopupMenu
    Left = 832
    Top = 568
    object pmiMemoSubtitleVOCopy: TTntMenuItem
      Action = ActionCopy
      AutoHotkeys = maAutomatic
    end
    object N40: TTntMenuItem
      Caption = '-'
    end
    object pmiMemoSubtitleCopyVOToSubtitleText: TTntMenuItem
      Caption = 'Copy VO to subtitlle text'
      OnClick = pmiMemoSubtitleCopyVOToSubtitleTextClick
    end
    object pmiMemoSubtitleVOSeparatorNomenclature: TTntMenuItem
      Caption = '-'
    end
    object pmiMemoSubtitleVOAddToNomenclature: TTntMenuItem
      Caption = 'Add to Nomenclature'
    end
    object pmiMemoSubtitleVOAddToTerminology: TTntMenuItem
      Caption = 'Add to Terminology'
    end
    object pmiMemoSubtitleVOAddToToponyms: TTntMenuItem
      Caption = 'Add to Toponyms'
    end
  end
  object XPManifest1: TXPManifest
    Left = 72
    Top = 40
  end
  object TimerChkUpdates: TTimer
    Enabled = False
    Interval = 500
    OnTimer = TimerChkUpdatesTimer
    Left = 384
    Top = 491
  end
  object TimerSubtitlePreview: TTimer
    Enabled = False
    Interval = 750
    OnTimer = TimerSubtitlePreviewTimer
    Left = 436
    Top = 397
  end
  object ImageCollection1: TImageCollection
    Images = <
      item
        Name = 'loop'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB000017F449444154789CED9D797C5355BEC07FE7DC9BDCA4E992744BD336DD
              17684B598A52A0EC8B820B022E380CE0E0C8AA6F1475F0A9A3CEA8A33E5C9E1B
              E0C6880CB2A30222B2C95616015BE84E49D32D6D93264D9B36FB5DDE1F880F64
              CBBD490AF3F9DCEF7F49EE6FC9BDBF7BEF39BFF33BE700888888888888888888
              8888888888888888888888888888888888888888888888888888888888888888
              88888888888888888888888888888888888888888888DCEAA0602AA7A4522A44
              214F9447C48E94C943C64B093418737422708C0C21041C60178BA5351E86D539
              9D8EED764BDB5E8FC7D3E576BBED1CC705D3B55E032104144529140A453A151E
              33502EA7EE2309A20FE6E868C471328411CD206CA139A28EA6E95A4777CF372E
              5B7BB5CBE532793C1E4FD0FD0BB4428AA264714969AF296492473DB1F97AC81C
              93CAA973955CA81A382A0C80A42E17F03A00795D80BA9A01B5943AA0F56C0D69
              3815E7767BB6995BEA5FEDB6751B02ED636F10191595AB8A4DF887444A15D089
              B77541FAE80C2E222184556A0124210084042E9C7E0E80A501BC4E401E3B60CB
              79006B830D351C6B961ACBE35D34B7A7B3BDE575ABC57C9665D980DF15010900
              8C318A898B9F141515B9CE9B34DCCA8C782A990BD7F8E758B71150E53683E497
              35129BDDF55763C3B9350CC3B081F03758505229A54E4C79263C847AC559B4A4
              95CD1CAF05B9D22F9DC86E01D478DC2639B6BC9B737638DA5A5AEEEEB2769C0B
              8CC77E0600420869B429334263129FA7C7BD90C8A50C5706C8AFCB205ACF02DE
              FBAA9EED6A29D75595DD7B2BBE1E5233FBAC2012F2F3B8F12F14B2916964508C
              B034E0D20D0DD4F18FA3DA4CE6911DA6D6127F550A0E80A8A8E841D189A96BBD
              93DE88E6928644FBEB884FB8BA40F6F5C31D1D56EB9F8CBAF26DBD62F306C46A
              12C7C4A8C2F73A667FE781F038596FD9C515DF9AE407DF8AAC6F6C4AECB17519
              85EAE11D001863A44ECFFD936CC4C2793078D610A186FD01EB0FB2B29D7FC5F5
              06539CBDD32CF8CFFB4B766EBF73DE712FCAB83E93B537CB077CF0ED6AEEECB7
              A7EAAACECC1222CF2B00140A45647C46DE2EEEAE37FB338983A5420C0612F2D0
              BBADDEB3DB36D4579E7EAA37ED2AA362336333076CF6CE5C9F7FA1317773C10E
              0B48D73C603236D78DEDB0582AF8C8FA1C00042527B4231FDE88A6BE3F8DBF8B
              C10375D4B3F28DB36CC656C324737BFBF160DB0BD5646863C7CDDB06FD1F1CC0
              29A2826DCE77581AE0C4AAA39EC32BBF30D4D7AEF255CCA700902AC2A9B4FC61
              B5EE599B6EDAA3EE86EC7AE5274BF1D78FD82CAD8DC13291DC77E09BD2FEF72C
              A4473E1B1E2C1B7EA32FD671DF3DBDBDFE5C854F4FC51B06804C11AE481C36F5
              383B6A491E1799E6BF834184FC61A9C15EBEEFE5167DCD1781D6DD27B75FA3E7
              A1AFA2B8E88C9040EB0E38EDE74DDE7573DF6EAE2E5976A343AF1F009880DCBE
              D99C63F18980F9166C90BEB8C1BA69E9146BFD993381D2999B9BEB762C3A8A01
              E1E074EF028DD70960379BF0570F9CD45557DC7DBD43F1F57ECCC9C97106ECE2
              B33480D30AC8A203DC7A16B0B10250871E80096CB6934B1D9E1C3D6AF6A184EC
              010B02A1AF4FFEE01AC7A263E47FCCC5070090C80194DA585CB47848A4367BE0
              F50EBDE61320373787712C3E71DD00F105B2768F079DFCB295E86E967A1954E2
              F17A7FA669DA8000489292A7CA30331513584D271559D9417F4866D5B9FE9A04
              F0D881757619A45F4DAFA8AD2ABF43880A8220706ABFDB77338FEE180744603A
              3CB8BD0650D5F73AB2EE80145C5D728271450300CB11540F275174D351190E2E
              7D94864D1A1ACA452404C42657BEED84EBDBA5AFB5B534EFB8DAEF570D005542
              7A4EF49D4B8ED105B3853576BC0E202ABE3552C51FA88CD6EE319D26C3719ABE
              7E1A572693854425A4CD52CA60B9BB606E3B53305B0D12B920F317E12C3A3DFE
              6AC681BADAEAB97C65530714ADC1333EFF231BEEFF852077BF6C20CFEF95DBEC
              CE173B4D2D9B9C4EA7E5F7797D841092482412852234295CAD7D424E910F7807
              CD61D9817F48B862FC8427D417930C35BF146BB9ABA450AF08008410641714B5
              BBE7EE1494DD431D7A56B26581CED454779FD5DC56294447B85215AFD1A6FDC8
              E64D89A3872E8AF6E704E0C3EFEBCDFB568CED3219EA7D9589CF1FB1587EE7F3
              1FB02945829F80C8D101A86CAB8E3AF5B95A5FA78F733A1D765EF20841584444
              92469BF23D933D59CE8C5C92EECF79907D3CD4545551AEBEC2CEEFBF48EE57F8
              0131E3B32738550A7F2BCDBF34B1DF3CB9AEA1AA64A9202F7F8742191D93949A
              55E29EBE22C19F1E087B74C59EEE5DCB9EED30B7DFB0619896D37F2D377BD3BD
              10AE09156A8FD01FF6A07D6FFCD2AEAFF843A7B5432F54CF4514A16191DAF4AC
              53F4B027D44CBFE9827A21C489CF8CA69DCB86DADA5B2FF3E7B20897294215D2
              D4DBA6F1BDF8C8DE0E6CD3E993F486F9EF05EAE20300D83BCDED55254713990D
              F33FC075076C42F5E0610B2768D431A5373A4E99D4278B18F4F0DDFE5C7C7CF8
              BDDA9E6F96FEB1F697C3430371F10100EC3DDD1DD5674EA75977BE319638FCBE
              A0A72A33E431755C72F62682202EBBE6977DD0A6F7D9458F7E8EF74B8FB5E8AB
              43BF5B785B93AEFA3D21CEDD8886B2E37FB17FF3FC9F71C9BA56A13A1CF30F41
              76FEA06B0EA3CA226215B17D0B0FD3C3160B4EF2E02D0B0FB5EFFA606CDBF9B2
              4D42755C0F4B43CD09D39E0F263347566C465D02CA2486CCEDA78C4B1970E957
              BF05803C441E06E9A31340C6EFFF2353B583D9FAE45715955541AD2E6AD3956D
              EAFCF19DE9F8E8C74D82149014D00F7F9D9A9A37F8CA3429C290969268F64EF9
              3056906EC60378F5FDDB5B8A374FB259CDCD8274F888CD6C6AB0FDB8EC7962E7
              D25ABEB2DEDCA9D298E8C81F2EFDEEB700D02467AD64862D4EE5A31075B701DA
              B6644FD3B9B237F83A23044B63CD31FBE1CF17A3F26DE542E4D9880412DDF5FA
              544D7ABF3912894402706174336B60618973FE416143B92CE3A13E1BA76B2AD9
              7FBFD3E57208D2C1934E4B7BADB1E2F8787CE85DDEE7C133F11F32757CD2A48B
              9F310000499224A1D2F6E514FC1AFEE4CEA50D0D65C7A7F375C21FDA1ACE6FEF
              DEFED213E8E46ADE77000000973C4C299BFEEE0BD1DA8CFB01003459FD173393
              DFCA17A28BACFEC1833E99B0A5FA6C6986C7E30D7AFDDEA5D83A8C8DEE9FD77E
              8E5BCB3AF8C8717179E1E1B1F1CF5DFC8C0100E48AB068C81C93CE47116EAF01
              47EBF98F68AF97E1231708DA9B74076C7BDF9B295F3559D8494F29CC0C99FECE
              477DF3F25BC8BB5E9BCDC60FE0DDDD23EB8B69FB810F9E6CAE39F327413E0480
              E6BA73EF535BE7F17B72C99500516909BF3D010100621253DE65F2A6F17AF993
              BB5FA96EABAB0C4AA3CF17CC4DBA931DED6D33A17A57B51079367544A477E2DF
              3564B8FA36BEB2C858C9BA7F7CFDDD96B34756783C1EB710FB81A2B1A13E051F
              58C6EB55C015CE4F8FD268EF06F8350028CCDDC1E7F18FBA0CE0B634EDA669BA
              D7EFFE4B696BA8DDECDEFEE2DB485FDC20449EC9180F6C4C362F19646F07F4DD
              53BB1ACF1C0E5877D71F7A7A7ADA71E5B60E70F7F82CC3C40F0055B862250000
              964AA5141D97DFC6C7283EB94A676A38F7124F5F83428BBEE60B62C7330DE0E8
              149C27F01996016ACDF40E5DE9D1BB826E8B0706FDB92964F147BEDF04080347
              CA314208B05C26534372611C1F8354CD8E5487D3D9C5DBD32071BEBA6214F5E5
              3DBC825808D497F71A6BCACFF44E012C0F1C76472759F3BD0258DF1FC84C4A91
              9BA228050E55C54CE4944991BE0A22732DD8BCC40B823C0D121CC741757969B6
              6CC5485E2D625E364A371E3737D53E148CC91981C06A773F4634F118BA4F2D4A
              080957656142A6486579A47EC9FAC39D9DADF5ABF9BB187C9A1B7439B0EBE57D
              81D68BCFEDED70EE59F6BAD9D87A30D0BA03458FA9E918B49CF1393DC8A85240
              1111351153125CC485F0286ED41DB2389D4E931027834DB7CD66EC3ABEFEBFF0
              89CF05258AAE06D1520AEEFDEF2C33EAABAF3A9E7EABE070384C64ED6E9F674E
              718A18904AA5233106D000E97BC10361AD8BB9D9ADFFEBD1616AA9B41F5CF92A
              AE3B6C0E843EE9F6BFD89ACF1E793310BA8209CBB21C7698237C16A04281424C
              7F8C815103F6B1B69DF102C7C12DD3F8BB166DF5351BB95D2FFD84ECED7EE941
              27BFAC6E6D360C0D905B418703B0034BFB76302601384685114B8702F2711C87
              F1000BB845B88BBD475DF9A907E5EB1EF6F16C5C0951FD3D74177FB5C46A310A
              1A7EBD19D01CD1005E97EF021C23C33DAA9CF77D16603CC0706011E05BAF8348
              0ABAEF597E1A9D5E2B68262D9B3818C22874D3D2BCC10675350302C038B4B37A
              310F314008FE23AA6355F7BC389950670D61334687A1C69F79CF1FE442D580F3
              A70E0B53C52406C3BF604000ABF6B53DC7455CF85B98036C03CEC7C623490101
              C02B69743390F51D171D31EE896F00005044820638162177376F3DCCF0C71362
              FA8DFE92A2A85E9BF5EB0F24476B7DAE60A6DD4013F26ACC22A209681FC73324
              729070EE1CE12E061F323643AA9EFBAFE380FFFF4C70C985B1E49975C2460E27
              FD635C7CF6A0E501733048608C11AD88F6B9620AB9BBC1CBA172ECA5D9523E77
              873724A601631CD4EA1FA1E010158A5BB8790756A8AE18DAA607CF05E9DE5778
              670AB9884440333E9B929A95B332305E06078AA2C2186DA1EFAF674F0FD06E57
              39B6DB6D5B90B5DE67392E265B2A9148FC2B540F069880D83FAF592651A74FB8
              DACF1C26A59EC2C5346A28E65D57C8299323B9B14B87476BB4A3FC77343828E3
              92EF61B3EFF4795D1EC25C0B3D5D1DDBB0A7C75A8DAC0D3E8FA4B18366692363
              E3EF15E666F050DEF9CC08799F514F5FF7A0D098580ECB00F79878770F51FEB4
              BCF0C287DF0C8B50DD926D2055A874391B7FDD596097C1B655D47A9DB616EC70
              B80C9CEE609DAF828C3A0794CAF0FF15E264B088CE2D9AA89CB474974F076B0B
              3444F50E41133EB8097F2B8C1D74E7064A26F36FCA5280090991877932265A7C
              CEE70000D61F713B1CAE76EC76BB5D92B633F1BE4B92C085C56382B835DA0169
              7DF2D6870F7FE42DDC52EA7386922E98C392FB5F17B4B40CFBC0A723B503C7EC
              964824B74C77382E2D67393B7481EF05BD8C07088751CE300C8B01003C0CEC43
              76DF53E7DE092FABE3D27216F1773570208440D3F7B6D9EC235BEFE0063C3400
              54A96A49E9BF7DEACF728820DD39D39B89F2AD82969D6366AC2E4ACF2B10548A
              1668A414459189034670A157CCFABA26444B2958ADB627017E2D09EB6C6B7E0D
              D71DF4390258752E846873175C2C2CBC1924640F785236F5ED0F51B8460900C0
              854663EF803F62C9F1959DBEC83BEB4FAF901C7AB7D5E7DCF9A548E4E07E6C4F
              7AC6ED13764B24E44D7D1224F52DF89E1EFFB7643E32E8E4BF6AAD6D4D3F02FC
              1A00365B670D2A59CF2BC74F4F5B99979EDDB78A8F4CA08849ED3B4636F6A917
              2071D01585ACDEC2054AC9A16536C45D7BE101AFA5E19065D373ABAACACF24CA
              578EE4913CBF1CF6814F2764E40E6A443CDEBD814499D4270BE54F1BCA6B38DF
              EB0064AAB67BBC5E2FC0AF0140D33403DDAD46E0932DC324D083668745C46979
              9593FB034992843221233B62F8236B99BCA9D72CCDF28E7C365CB2E76529E298
              2B6E6FCEE3301957CEB893757672000035559521D25593051595728A68703DFA
              83A66F5EBE93945084101D420955C5C646DF3665175D389FD76451A26C8BCDD4
              62B8FFE2E7DF5AC3A6E6FA79A87403AFF71A53383F5635F1E95551B1EA41A817
              6E839884B4A9AA29AF6C65862DBA617FD733F135208F7C7859F79663BC0ED3E7
              73F2BD8672E7C5EF1886E1EACA4E65921B1E1136EA4748C1B9F0882CFDF689B5
              0A6574AFD40B8647AA93A2273DBD8619F722AF995C0000D4B18FC23BCDADBA8B
              9F7F0B009BCD562F3DBD9A77F706153E3A525970DFE7448832A87740469FDC1D
              2153DFFA1FC89BE2732ADA3BE2C94854BAFEC26820CB78CCABE7E73ACA775DD1
              FAF7BA9DDEE65FF60D23763E27B892C833F3EB54CDD8B9C76353B2825A311CAD
              D116AA0BA7FE806E9F3391AF2C51F5BDC3D8E9BCACBEE1B2BB362C223221EEDE
              A5C7E8A18B782F07275B3BA3B3BDB9EE2E7343D551BEB2D703638C92F2872D87
              996B662045B492B7BCC3025C5B6553DBDE4F863A4ABFBB6ECD5C784C427ACC84
              C53BD9A227B284FA4BD4EEED803DAF9DAEAB2CB9239005A41863949A95FB6F6E
              F45343B8FC0704BD76433E1EC25654545E76A35E9610E9EEEA301025EB9C3E0F
              0E5D826BE67A65C4E4E77EEC935F704E1E1AE67B69D275888A4F1A9479DB583D
              BEFFE305422E3E00001B1205E4EE97F5EEB2ED376CE4DADA0DBAAEC3ABE6E1B2
              AD82DA0400004CE6F84866EE7713320B46D6AAE2120608D5732991B19A819903
              8657728F7EF7A0D08B0FB53F9DB3586DF7FFFEEB2BDEDBF29090F0F8B1730FB0
              93DFF03DAF7829B41BC883CB0C70FE27BDB5ADE9499BD55CC677E2A4323A2E5B
              A3D11CA287FF85A4F3A7FB5CB27E35246B67E8EA4EFC9845D3B4CF7D7E6D66DE
              D39207973FC7250CF4EB9D8ECF6E324A8BDF670D0DF5836DB62E5EBD2C8410A8
              6235FD34D1AA53AE51CF5AD8BCE9C2D7DFF73A41F2E98493E72ACEDC7E859DAB
              1D9F9CD9F72D3C67E322884C11BC5206B8BA00EB8F7442E9FA72B03699BBCCC6
              7FF6749A2BBD5EAF936559F6E27A45048111C6041911A1CA0D8BD12C09419E59
              EE11CFD898FE0FFABD1A27B1EF9F3AE3FE2F86775B4DBCB37EB9B97956FB8243
              524448FC5B1892A5011FFB44272BFD2AB5A3DB39C7DCDABC816559E6D2738031
              4604411052A9344216119515A552AD242454A277F8E3214CEE54BF6B11649F8C
              E9A83A73EAAA7DC5AB0600C61865F41B7CCC3B7F5F40560347760B10AD250075
              875BB1A9CA835C9D5244BB141C200F2B575A212C9E6473A7A8D9C482104E11E3
              BF4157171025EB5A2DFB3F1B6F359C135CD3D727B75FBD67D6162D17AEF17BB9
              3C0000C25809F8F80A23F4B4F7100E731862DC520E30CB491576262CCE0971F9
              724ED34FCBA4145DB9B38A508E7D7AB273E79B8F582DED573D0FD7ECBA110481
              D3078FADF2CED92AB84174B3C025EB0CDD7BDF9D6BD257EFF6470F4208A5F41F
              B61A3DF0E94C4E95149020E84DA4BB5FEA682ADE92ED686FBC6696F79A7F8A61
              1856575ADC975A7D5F40EAEB7B0BB6E1E4E9AE3DEF3DE8EFC50700E0388ED397
              16CFE636CE5B8D4DD5BDBA0084BF10659BCDCECADD2BAF77F1016EB0542CE376
              B01D8D350FE283EFF8BD35496F40EC78B69ADBF8D876737D60BBA2FA33C573BD
              9B1F7F1B9A4F077F067200408D3F9B2CBB3F1A6FD055FFED86C7FAA25019A349
              8DBA7DDA26F6AE370BFC772F3870DF2ED96C3CBA71AEB3A78B7FF5A78F2464E5
              2F94DCFDCFA750C6A8CC60D9F017B6A9A49CDEB4E063C3F94A9F4AD87C4EDF2A
              C295AAF87E230ED033BF16B49E4ED0B0B538A8AF673637E9AA86D9EDF6A0CF59
              D024A7CF54AA9396BB1ED976EBED19B0FFADA3CCE9F5BB1BF5E7FFEEAB08AFFC
              BD44222133B2FB585CB3BE914298FAA6974AA3231F9EE54EAF3D517FAE725E6F
              EE24862514CACEC933B9E6ED8F0674F3DB86C8A263A92DF35A0DF5B585B64E2B
              AF65EA040DE0A465E7AE626FFF73262A78B808A40A212AFC02192B5DD4B78B2D
              AD8DFAA24EABA5BED71DF895BE39B9466FEE342F33FA99849B12081E3B48F6BD
              DEE43A7F644D5375E90B426E02C12378915151B931DAB435DED1CFC571196335
              D01BCBE9732C905B179D733694AC34E8AADEBB15F60F0C5546C5242569CF7B8A
              96904CDED4DED94DC4EB04F2E4AA0E54B6B5B9E97CE530A7BD87D742D497E2F7
              106EAC26714C646CEC5A36FF21CA3B74915F69DB6BC27881F8E9CD5AB2666768
              DDB99AE48BC50CB71291F1C983342AC56977D1533D4CCE94507F97BABF1AC8D6
              0AE42FABCDB8664F87A1513FBADBDA2E78E9DCDF7406C2310080D0884875B236
              A1DA1B9DDDC58C7B31995526815F5BAA712C2053354BEE7D558FAD0D4C63836E
              88C3EEE80C94BFC14219139FA58E8FFF8655E7C9D9C1B353594D7FF06BC309A7
              15C8FA629A38B9AAD5E3B01D6CD5553CEEB4F7046C8A7EC08B38489224E2B4A9
              8B4215A14F01A590D1E96358482D4A6095C9C0494300A870007CC98824C70230
              DE0BCBAF751900359F6E4575072D645753BCADC7FE8CD1D0B0FA469B4DDC8A48
              A552696442EA146568C85B5C989A65524786708983355C44027072D5856D5D2E
              BE3659E6C2963AB40B90DD0CB8434F83EE609DA4E9B8C2EBF59EB1985AFEBBCB
              6C2CBB65378FBEA67284905C2E8F08554517848429EF26494916097401E69808
              04AC94E310CD21DCC362A2C5E585BDAE1EEB6E7BA7F9B4CBE5B6DCCAAB90F085
              20082C93C92215CAA801F2D088F112922C94203603718C0A0147B288E864019B
              690EEA3D2EF701A7AD63BFBDA7ABC6E572F7DC0AED1C11111111111111111111
              1111111111111111111111111111111111111111111111111111111111111111
              1111111111111111111111111111111111111111919BCBFF01163B9EBCA20719
              290000000049454E44AE426082}
          end>
      end
      item
        Name = 'next'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB00000F3E49444154789CEDDD79541457BE07F0DFADAE5ED89B55760404B169
              44040595E0828A067149A2C4256E711DB38ECE24274E26D13C272FCB4C7C1937
              DCC768348949348B0C635CE3AE0842778B8D80A0C822208240D35D5D77FE3099
              3179C605ABEA56D7A9CF397DE4788E75BF4DFDBC7DEB56DDDB0032994C2693C9
              6432994C2693C96432994C2693C96432C9423E3E3E890D0D0DF9A483F041A3D1
              B8D86CB60EBBDDCE92CEC2351F1F9F7E1EFEA1CB118012012811426A40984618
              9400A042801518034D01AB02002500A6100215B02C0D806984591500B074373F
              DF73AE7EA1EBAE98CE2F24FC9E38D73D3CF2BC15D1E7AACCC6E90CC3D849E7E1
              14A5448AF8A746D912670220EAA717020074E767805FFDDDDD7FDEE1BCAA3F45
              0100A0A9DBA647C7F53D29F89BE0194BAB6FA1E7764E09EF937AD0D5D5D59774
              1EAEB1FE71001A0F00B51B80CA0540E90CA07402A0D5775E0A25004503508ABB
              8AE197EE948A67983333675F8A2EAEF72DA1DF04DF58272F60667F9BE63378F6
              360F5FFF48D279C486FAF907AC74818E05C7DC7BC525342A680575BF7FE48850
              E68A513E235EDAE3E61F1E403A8B98FCF2442304968547BD7A240D2D513B39AB
              0965E20D9BFAA23E3035DB10DE336E3DE92C6271CFFFE9D6E95F47850E1877CE
              45EBED237420BE59872DF582E99F6507F54E5D4C3A8B18FC6657CF3CB35EEF3F
              78C6218F6E4131420612846788BB66CC3BEF4726A47E433A0A69F7FDAC673396
              E9BD335EDDEB17163D42A8404261839328FCECD6AC9EF1FDAE68341A0DE93CA4
              5018E0BE932438657EB4EB98B7370545C5BD205428A160B76E607D3E372C3865
              DC3F11AD221D8788871AEDE3D8AC10CDC4BF2FEBAEEBBB96EF4082A3D5609FB4
              71B04ED7CB463BB92948C711DA435FEEB1C1895E68EA2733A32438610400D0BE
              E0181D9930A0D6272034857416213DDAF5BE67A8C63E675F4A68CA98F778CA43
              9475DA973EEE994B735CFDC3FD4867110A85EE313D783F58E902CA618BFFA8EB
              9D70D3C3C3238CA75CC4E0BE537A07A48C377A87C7F5279D45085D9AF1638393
              A063DE21ADE790B91F7AF9768BE53A1469CCC8E53E9EE9BFCB0B88499A453A0B
              DFBA3EE54B290065BCF58C47C6E275BE41A18338CC240AF6BED3B4CE59CB5775
              EF9DF231E92C7C7AFC39FF810B535D33DF5CDFAD7B7416077944850D7FC2999A
              98B3282A21E530E92C7CE1E6A64F9F67752E6357AC0D888E975C9789BD232866
              DA178363E2FB5E279D850F144214274FCBE09851414EE33F58191C9BFC1A17C7
              1315272D74CE3D1010ABD7DB1025AD1BA59CBE1BDC7D80BB7AC25F97EB74BA4E
              2E8F2B0A140DEDBF3B49C7C427DF50A8D492A902CEDF081B18AFEA58748A0EEF
              377207D7C71603CBDC7FF944250DA952BAB84B62EE989F4A46884263DF9F129D
              9466BCD763488EAE73DAEEA088FE19979DB4DDDC4867795CBC7565D83B126C53
              76EA62F57A1B52AA255705D6899B4342068CBD181016914D3ACBE3A0588CF97B
              645AE30EED0B4FD031F1C90DDE7E817D786B87105BD6DF82D4E33FFCB347704C
              04E92C5D25C860C632FB7B2F8FD17F5CEBEA13D44D88F684847A8ED0751BF4EC
              59DFC878877C6642B0D12C4E7E3E2560F073F9BE613D1DF217753FB6C18BBD3C
              462DD9DD4BAF77B8B902412F6798F4A5416E597FDE121815374FC87685608F1D
              EF6E997FD823322EC9A11E3313FC7A16EBC606393DF5D1BB61BA840F856E9B77
              0AB5333B7D776658E2B08F150AC778B49E22313C67C392BD1493372F8CD4277E
              47A0797EB9785374D67B2F46C40FFCD1118A805840ECDDC319CFD89D11139760
              2695812FAC5F0C3073F60DECD137ED9C82A6455D0444C361171FBA73EEFEA8D8
              589DB4166EFEC43AEB9B84C8A4F4625AA516EDB386E4AB935643FBA2D3544C7C
              BF3A292E49B34DDFAD8BE83FE292D2D94D9453C7A2F98577CE3FE8D72371A859
              25C12569B6293B23C3FB6798D5EE3ECEA4B3FC1A85018966F304EB8CAF23C352
              B2CE3BBB7B6A4967E19A6DD296B0B0E44CB393779027E92C77134D0FF03366E2
              465D50DAD4E31EBE81DD4967E19A6DC2AAA09081E34ADC82A2834967F999E80A
              00008079F25D9D4FFA825CEFE08864D259B8661BFD9E5FE080A78B3D7BF4ED43
              3A0B80480B0000804D7B35463BFAF59DFE11BA674867E19A75D81B5A9F41538F
              FBC50E1A433A8B680B0000804D981CEE346EC5C7213DE3FFD0B52388677CF36B
              4CF23C678FC1F3BF0C4C18F60AC91C143C6071287151C303E889ABDF088F4DDC
              443A0AD718FD0495F3C8D73EEA9E347C33A90CA2EE01FE23305E0B53B74F898A
              4BFC917414AED9C3060235EEC35951894F149068DF310A0000401BACB13FFF5D
              6A2F7D7C1DE9285CC3DE91C04CDDD927365687DDB59EA142B6ED3805000058E5
              0A960547FC74B1FA0E8A22721F8B3F1A0F685F741ABC86CC5FE3AAF5F117AA59
              872A000000A014D0B1E8A426BA4F4A25AD5489768EBDABD0C8A5997EE97373DD
              7D8304992BA000100B180BD116A73AE7E48544F61F69D0B8B8896E7AF571E1F4
              37FAF8A7CF39A10D8DE17DE1ADE3F50077B14EDD191332F0A9D32E5A5FC9ADE7
              B7A52D09F11D36EFA86F7452269FED3874010000301356E90387CD3AE4E51FDA
              8B7416AE31FDE77A69472DF94AA7EF7D8DAF361CBE00000098E16FEAB4235EDA
              E31BDA6328E92C5C63623255968547837AF64931F2717C0A243296C603E647BB
              8D79EB1F813DF4D25BA18C14609DB947D72B21B9D1D94DCBE9DDC4076E13E748
              B07E7C8866C207FF1BDA2B6105E92C9C53B9806576AE57E0D099C7DCFDBB73B6
              358F243E02EE86C353FDE8EC0D2F45C6F6FD927416CE2994601FF58ECE3F7D6E
              A12A449FC8C5212557000000D8AFA72BFBDCAE914A7BBBE46E270300D806BDA4
              758B485A43D51A1EFB58922C00A833B650DB27E7DA14CEA74947E1037DF8BD86
              96D233F3597FFD631FEB91B789133B5476B8CEFED982BF9519F22791CEC207E5
              F6ECCADA039BF4B6EBA6422E8E47737110B1A00A7655B41F5CB9B4A6CCB89374
              16CE610CCE3969CD252663849DB1B16ABF004E0682922900EAC78F4A6E1DDB3A
              ABE16AF929D259B8A6A83C69557DBFD862341473FE40A924C6008A7DAF196EEC
              5F3B5A8A271FB735D5B57DF3A7452643B1071FC777F81E80FE6C96E9DAF91F52
              3B5A9B25F78557507FA94CB56B7AD39512D346BE9AA011000B80011C704A50B5
              25ABA2BCE8741F5B67878D7416AEE18A1326D8F3F2617369C9223EDB71CC1E00
              B3A05937B8C56C2A8EB4DBED8E772FFB410C7B8B6CB9CBD6575794AEE6BB2987
              2B00646D03F5C6914D170D45DEA4B3F0E2D48682B683FFB7B4FE5A65AE10CD39
              5601345FB5283E9D76FEA2A148729B53030068B666B5D45595CE6AAAADBE2054
              9B0E5300E87A4133FEEA952F4A4DE725B7BD0C008062CF8B85E6A2FC44BBA555
              D09B73148BC57F37105DCCADB67EFEC2B20A899E7C366FF99E6BC7BF4A15FAE4
              0338400F409DDD5276FBF09A57EA2A4AA4B79D0C00D09F4C2AACBB78EA654B5B
              4B1B91F64934FAB01407FE626A3CB163F2CD9AAA22D259F8406D9BB8FF4AFE81
              D1369B8DD80E29A22D00C5DE970DB567BE1B71FB667D2DE92C9CC39855E5A49B
              CB2F1666923CF900222D00D58EC9259585475348758B7C421D4D56E5D60966B3
              A1A037C6E49FC7A741648F8469366454971ACEE9199B55721B47A1CA93B7A9EF
              5F3B6136166688E0DC0380987A00BB0D5C72D21893C914CCB2A2AA494E28CF6D
              69BE7D7CEB92EB970A44B5CA591C05D07E93556F1D7BD5603074271D850FAABC
              379B6E5CD83FBCE98A91C80AE0FB215E00A8F1723BF5F99CA32586C2D1A4B3F0
              41F5C5F30DD74C67756D7515374867B917A20540559E68B07FFBFA3FCA4D054B
              48E6E08BE693A79BCA4D17423A6FD5594867F92D770681180B7E371819BEBEDA
              F1AFF7975DBF6C10D5672257349B9F6C2A3516FA311DADA21ECC12E901A8136B
              4A6F1DD930B7E1EAE52324DAE79B7AD3C8FA920BF9FE98B18A63A87F1F821700
              F5CF370D374E7DF1544B7D75A9D06D0B41B56144C5A50B6722B0835CC9085A00
              8ADDF30C35E7F70F696B6E6814B25D2128AAF381FAFEF57CF385D34962B9C67F
              18B4501FFECA6D134A2B8B4EF6EB6C6F13ED80A8ABE8B2C34CC7C1956F5F2F3A
              F317473AF90002F5009A9C210D66E385183BC33846BFF80828D3B7B75B0FAD5E
              546B3CBE8D7496AEE0B500106301A79C2156A3D1E8CB673BA450053BEA5B0EE7
              4CBF515A90473A4B57F15600A8B5C64A6F7FB6C46834C6F3D5C683601E373FA2
              4EAEAB683EB229BBB1AAE42C5F6D08819F8521B58616D836F94B73F17962279F
              4FE8F007458DFB578D76F4930F004003A2F09D7501DC40970FD4D9F6BDBDEA6A
              49E1FF7076501141796F9D6A38F669764B636D15E92C5CA0317077C14A15ECAC
              683FB0F2F59A72D3E75C1D534C9CD63E61A9AABA32F6F6AD6651CEEB77056763
              00EAC85F4B9A8F6F9BD978AD5C7A6BF2994E80DD0BBF32198A9E061EBF6A9904
              4E0A40F1DD1F0CF567BEC96C69B82EAA6E9193190E8C59F5A65115572E19A64B
              EDE403705000F4AE19A66B05070775B436B77011484C68731EA3FC6159BBC950
              DC837416BED08FB341886AF3988AF2E233925C9C4999F6B6B41E5A3BB7D6582C
              C9F1CCCFBAD603B07670CA496BBF64324A7271A6A27047DDAD036B9EBB5156B4
              9F7416BE3D720120EB6D506DCCA837198ABAF1118834747C95B9E9E896694D57
              CD0E7F8DFF301EAD006E565A143B679C2931140DE6290F5154DE5B050D273E9B
              74EB46F565D25984F2D00580AACF37E33DBFDF556ACC5FC86720226CEDA0D8FB
              EAD99A73B94FB6B5DC6C201D474834B00F5E17405DDC5763C95BF16EB5B9E8EF
              4284129A7ADBD31515C673699D168BE46E553FC8037B00EACCE6B2D643AB5FAC
              AF340BB26181A030669DD60C604C466304E928A4DCB700143FAC30359EFC34FB
              664DD5E3EF492A36B7AADB95DBB3CB4D46631CE92824FD660128BE7EC150979F
              3BBCB5A95E72DFD2459FDDD2603FB5E9DBD292A2D9A4B39076CF02506ECF3657
              5DF831D9D2D6DA2E7420BEB12579A71B0EAC9E77B3EA9224979C3F2A1AA35F7E
              BDAA7AC3889ACB867C1D4378D9321F50DEDB27ACF9BB57DDBC56299FFC9FFCB7
              07B05BC179DD1360325D0C74B4071B1F86D3FAA12D9565E6F16DAD2D92B995CB
              050A0000B535B2AAF5E96546A30949EEE4DBADB7E99CE1C74C85E73CE493FFFF
              5180318B3EC9CEBD545C28BD3B5E4CA7B37AF3E89A72C3D934D251F840D59700
              D8DA016C963BCF2C309D00762B80DD06C0323FBDEC009885DF7A3C1269B5DAC8
              E6E6E63281B30B42A3D1B8308CAD8361EC92BB91EFEBEB3BD0D33F64250540B3
              182B10422A0458010853C0028D00D3180185305600000D806984318D00D30821
              8A65ED1492C866E132994C2693C96432994C2693C96432994C2693C9643299EC
              5EFE0D27E44B8E9130DFE80000000049454E44AE426082}
          end>
      end
      item
        Name = 'pause'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D49484452000000C0000000C0080600000052DC6C
              0700000CAA49444154789CEDDB7D7014F51DC7F1EFEEEDDEF32597E707484820
              81044290511EAA3C69B1CA8C0E828CB6A2B61DAD55713A7D70706A6D9DD6B654
              6D6D6DA5E38CCED85A1FA0A21D81C1A10129501015058140803C91843C419EEF
              7277B9DDFDF58F360E45490224F96DF87E5E7F67763FB9BBF75DF6EEA2D018E6
              F3F952DCDE409E3F39EDEB9AA64D5115259188B4737EC4B084E88A1BC6C1DE8E
              D6CDA1AECEC3D1582C226BEF58E072B93C0949C9D7B813D2E6B8DDFACD9A159F
              AE58F1542222CBE16CB1C8D11089196F47BACEEC0B7575EC8F46A361D99B2F87
              227BC0C572B99CEE8C9C8247FD2EE5A7B1E2A5154AEEAC122BAD48154E3F91EA
              A0FFFF950491659212ED24B5BDDA522AB656396B76147644E99ED6BA936F1A86
              61CAFA3DEC44D7753D3BAFE0299FC7F5505FF6AC469ABEBC40F852352B218BE8
              F3DB95882C83C88891DAD5404AE88C41C7369F70D7EE9CDC1EB1EEEF68ACF947
              2412E996FB9B5CBC311380AEEB5A4EE1B4971DE3665C6D2E7AB44424E55DF2B1
              1C8D0748DDF55C4DB4B5F6F533A78E3F3B16EFB8E1909890909B9D3B619F995E
              D26BDCF8E424919045A4A8177D1CB5F100D1671B0E1AB51FEF68ACD8BF3A1E8F
              1B233077448C8900B2F20A97FB73A73F65DEF2CC54E1CF18B6E32A6D55A4EC59
              BB237474C7B32D7595EF0DDB81C7802953A79DE89B7157275DB76AD6E7CFF097
              4969AB226DC79AD3A2A9BCB2B2A27C911062588E3B926C1D80AE6BDAA42953EB
              E24B9EF658F9F38223751EB5727BA7B9ED99374E1DFE60D558B8D32E47725AFA
              CCCCCCCCBDD10777B985323C0FFC2F88852CE7ABCB4ED5561C9E1A8B84A32373
              92E161DB001282C1DCF4A239AF9B77AF9F375CCF500351DA6BC8B9E181FA8ACF
              3ECA25618DF8F964481E37694670D1037F11D73D7CD5689C4F7F6755C5E90365
              0BC36D4DADA371BE4B61CB009C2E8F33FBA655AF2B373FB962D4CFFDEAF29AC6
              A31F2DE8E9EE6A18ED738F14A7D3E9F4671796A6CEBD636B7CC10F9347F3DC8E
              B2A76ACEEC5DF7B5AE96BACAD13CEF50D92F0045A169C545A2F7918FE49CBEA7
              9968FB9AB2E67FAF5FD1DB1BBE222E8E3DE38A831313A943C66DAA845AC8ACDD
              B72FF6EEE36B9A4FD76D1CF50183B8F84BFE11A4AAAA32F9AAB9C7653DF88988
              442093C46DCFDF983D75F6564D73D8EAF6B914E959B93764DEFAD84E59B7A9F0
              67905AB2746E7042C90B0E4DB7DDED69AB41D953E7AC366FF9ED64D93B8888AC
              A5BF9F3BAEE8EA6764EFB81C4EA7534F2C9CF53C95DE5E2A7B4BECEEF539134B
              E7EE7638ECF5A4629B31FEE48C0CCFF4258F5A59D2EF2B2222122993C8B1E417
              CBB37226AC94BDE552E515CDD8652CFB5389EC1DFDC4E227AE499B30F936D93B
              CE659B002664A7D719F37F902A7BC7B944FE75F9BE71C50FEABAA60DFED3F692
              989A9967CDFCC6447205644FF99C9977ADD35B74FDF7BC5E4F50F6967EB60820
              637CDE4DD125BFB1E5A787CAB50FCD4ECAC89D277BC7C51A9799566ECEBE3F5D
              F68EF389C58F2FCCCA9DF48AEC1DFD6C1140724AF25FADFC055ED93BBE8C5170
              83339896B9565555FBBD63760189A91913E3731E3448B1E164772229E953B29C
              4EDD297B0A910D02480804C6F795DC7146F68E819825CB3C7EBF3F4BF68EA1CA
              CCCED9604CBF3D41F68E0B51AEBA73662029DD16D726D203F02665CCA209B36D
              71635C50CEAC7C5FEAB885B2670C85AEEB9A959CEF27A74FF6940B328A963833
              5212F7C8DE416483007C09C1BB4452BEEC1903B232A652C0E75D2D7BC7500482
              C9C554BAC2DE3728119981ECD30E87FC3F2BA507E0A2D8CDC29B227BC6C0740F
              6956CC169F4F0C2690927987995E6CFB77ADCC69B7797D3E5F8EEC1DD20320CB
              F0DAF262ED3C8A306D79917E3EA7EE986FFB27142212D9A559BE60EA1CD93BA4
              07A0D860C39068EE4ED9138642254A22872E7BC6A0843F935CBE84AFCADE3136
              1E7C3064829431F15D6EE14924A743BD46F60E040072686E729029FD621D0180
              1C8A4AAA3082B2672000904708E98F3FE90300644200C01A0200D61000B08600
              80350400AC2100600D01006B0800584300C01A0200D61000B0860080350400AC
              2100600D01006B0800584300C01A0200D61000B0860080350400AC2100600D01
              006B0800584300C01A0200D61000B0860080350400AC2100600D01006B080058
              4300C01A0200D61000B0860080350400AC2100600D01006B0800584300C01A02
              00D61000B0860080350400AC2100600D01006B0800584300C01A0200D61000B0
              860080350400AC2100600D01006B0800584300C01A0200D61000B08600803504
              00AC2100600D01006B0800584300C01A0200D61000B0860080350400AC210060
              0D01006B0800584300C01A0200D61000B0860080350400AC2100600D01006B08
              00584300C01A0200D61000B0860080350400AC2100600D01006B0800584300C0
              1A0200D61000B0860080350400AC2100600D01006B0800584300C01A0200D610
              00B0860080350400AC2100600D01006B0800584300C01A0200D61000B0860080
              350400AC2100600D01006B0800584300C01A0200D61000B0860080350400AC21
              00600D01006B0800584300C01A0200D61000B0860080350400AC2100600D0100
              6B0800584300C01A0200D61000B0860080350400AC2100600D01006B08005843
              00C01A0200D61000B0860080350400AC2100600D01006B0800584300208FA258
              B22720802B92903D6070C2224BD13A65CF40005798A816D84CA4C89E3138CB20
              8BD436D93310C015C615EF9A4F96217BC6A094701BF50975B7EC1D0860880489
              31715BC52D2A5762DDB2670C4AE9EBA1782C7258F60EF977AAEA88CA9E302861
              91222CE9176C43118F848E2A7D61D93306D77424146E6BDD227B86F400E2E4AC
              A07844F68C0129E1B314B134E977D65084DA5BDFA3C64321D93B06A31EDF5A17
              0E77D74ADF217B403416DDAC84CFC89E3120474BB9D1D3D6BA56F68EA10887C3
              A7D4A31B9B64EF188CDEF259415F5FBC4FF60EE9017434D7BFE0A8D87256F68E
              81884FDF38DAD5DEB25FF68EA1300CC3D4DAAB5264EF1888DA7C983AA36295EC
              1D4436082012899C1527B657C9DE71214A7713596D3547ECF06C35541D3DE1EF
              AA0DFB6D7BCDA2EE7FB5A6ADA1EA35D93B886C1080611866A4ADE115B5E990EC
              295FCA7170DDA996EA63DF97BDE362B4D4556FD0CB7E66DB5755BD76775A2C16
              B3C59B1FD20320226AABAFFC1BED7B69AFEC1D5F463FB42E2B1CEAB6F745CA79
              8410D4D7D3B98B229DB2A77C81FAE14BF50DCD4DD364EFE8678B00A2D168AF51
              B36FA7D25E63AB772F3C2FDF14AAA8A870C9DE71299AEB2ABFA394FDB24CF68E
              7329E136A24FDF3CD8DDDE5E277B4B3F5B044044545F7DE227FA5BF7D5CADEF1
              B99A3D4D1D6DAD0F5863E3EDFF2FE8ED8D7486CBCBFEA8546E6F91BDA59FF3EF
              F79EAD29FF64A9EC1DE7B24D00966589C6EA8AC562D3EA77646F51DBAB0D6BCB
              13EB9A4E55BE297BCBE568A9AFDE2CFEF9EB4D4A67BDF48AB51D6B5A1B6AAA4A
              2CCBB2D537F56CF7AD29A7D7EF2ACCCB89F63EF2919C014258CE17179D3871E4
              40B110B6BAAF2E59C1CC6B779B77AF9F479EE0E89FDC88915AF97E28B4F5E995
              2DC73FD938FA0306669B57807E46B4B7EFE8C95AD5F1F6431F53BC7754CFAD86
              5A487D79C9B6E3873FBD621EFC444435873E5CA8BD76E73E1262D45F098419EF
              34B63DBDD68E0F7E221BBE02F47379BC9EBCE2AB3E3396FDB9D04A9934E2E773
              546EEBB5CAD6BC5B5BBE7FA5DD5EA68783C3E1500B8BA757C617FC28CD2AB9CD
              3F2AE7DCF9BB16C7A1B7DA8E1F2BB7CDBB3EE7B36D00FD72A7CDFA953EFBDE7B
              AC59DFCA1991135806E95B1E3BDD7D7CEFC3CD55476CF92C355C1445A1D4BCE2
              058199B7FE81AE7D68A6F08EDC07C6CEF5DFAE683AF6E18DDDADF50D23769261
              60FB0088888229E985E9F9C56F5AB3EF2B36A72DF592323C7FB939CA37F6EA7B
              9EEBA93979223F1AEEB1F737F28691DF1F48CD2C2879838A6E2E35BFF27006E9
              EEE139702C44FA8E5FB7EA55EF074F9E3CE9EBEBEBB3FD3F268C890088FEFB12
              9E983E7E46666AF07D63EA32CB98B1225904275CFC81FAC2E438B6B9DBB5E779
              777347687EDBE91A4957DBF2F91282A9E3F327ED34F31668D69CFB278B60EEC5
              1F4458A484CE90FAC18B27D4EA9D5D7595158BA2BD3DA37BF17619C64C00E7F2
              F9034969138A7EEE71982B8D82C56151707D8E959C4FC29B4AA49DF3B9951927
              8A4748ED6922E5F4A79DEAD14DADD4DDD8D3DA787A65E7D9E6E3F27E037BF178
              DC81B4F113577BDDEE6F9A291323943F2FD3CA999D20DC8924DC8944DAFF5E21
              CC3829469494502B29CD47BAD59365CD8E33C752A37DC6BAE6BAEA1F472211FB
              FF27CE79C66400E7F278DC814052FA35DEC4E4DB9D1A2DD48551202CD3A910A9
              A6EA3A6508A5321A89BCDBD3D6BC291C0ED51B8661CADE6C578AA290A6699ACB
              ED4A4948C9BC4977FB4B754D2D7528629C22846692D26A9A566D2C1AF957A8A3
              75476F385C1F8FC7E3B2775F8EFF009364DE2F4F69715F0000000049454E44AE
              426082}
          end>
      end
      item
        Name = 'play to end'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB0000123D49444154789CED9D69781455BAC7DF73AAAA97EC7B084908490881
              00617110F71111B7EBC6CCA00333E26510B928A8E3AE1707E55196D1717CDC06
              71870BCAA841590C4C00C34EC29EA5D3E9EE74D2FBBEEFDDD555F7C39D7091CD
              2CBDA5A9DFC7EA9CF7FFA6EAFF9C3A6B1D000E0E0E0E8E2B1474A91F32B3332B
              33F24B7F2F14F06751B4F72A00608254DA5197D3F5AE43AFA8F7F97CCE18E6C9
              11252E30406676F6A8E1C5A547025317DAA0E2C62A367D18002FF5FF7E0CB800
              9B3A0189B689F9D29DA34D66DB749351BF9F65D958E7CD11217E6680CC82E28A
              EC5B167F826E7A727A9F0A4BFEA5E335AEF65B0CFA874D3AD581E8A4C8114DCE
              1A00F152A0665419EB5DD2DCEF2058DAE0E4372CE7393DBEE7B40AF9070CC370
              55C210E1AC01C68F9F10F23C76981C4C306C12FBC91F9ED2584C86054E83F248
              30180C0E3E458E6882000086578C99279CBBEE7366F8641C89A0A47437CD1EDF
              7028A81535687AA4ABC2E1301389B81C9107618C51D5941B44C13FED1813E9E0
              D82AA789EDCF4A9C7AC50A8342BA996B2C261E5820106430E537E54423389353
              4186E6D5D5A4CE59BB7ECCA4A9A6FCB2D13747438763E0E08C82D2DB99AA1905
              D114614AA7F2FC0BF7E465FD664DC3B89A9A704E49E5AFA2A9C7D177704A6ADA
              1C36A73C266274D5ADA4774913CEBDEFD543E36AC6B2C5E5558B10BAE4581447
              0C4063264CD406163516011E54076060E2BA362F6FEB130E93D9F48045D37330
              E6097000AAA9191BF62D698E48EB7FA0E0CE9D6EAA71B547A3D14DF658F57A6E
              1C2176600410D7870F00C054DF911658D4585874C75259D5A469A2CCBC61A518
              63EEDD1003D0B89AB1031AFD8B2664D33A273AF38DD2AA55CE331BB5A7E29D4F
              32939006E805B56E3192473F5298345D8FD88CFA9678E7938C24B4010000C0EF
              002C6930E0A64FBA345DA2BBBD4E9B2DDE292513896F805E7C76E01D5D6B27DB
              EB32E42A5D96CF6577C53BA56420EE0DC03E23CC82E0F417B3BC4B9A71E9AD0B
              7AAA265DBB2F27AF606CBCD31AEA0C9D1AE07C7C76C01D3B54F8C47AB9B64BF4
              1B8FD36E8D774A4391A16B807F83BC56209AD61970E74E93A6A76B86DB6937C6
              3BA7A1C49037C059423E209AD669C8D6EFBC6A85FC06B7D3C119A10F248F017A
              A103401EF98702B76DF1A9E4D2EBBD1E17F76AB80CC967805EE8001007DEE9C6
              929D3A95B4E3769FD7E38E774A8948F21AA097800BC8C6BF2A98EE23C78CDDE2
              A52E97431FEF941289E437C0BF416E03A0535F8969D1CE7A93ECD40AAFC76B8F
              774E89C01563805E90590AE8F466092DDDBFC3D2DDBADAED765FD18DC52BCE00
              BD204B17A0D6BA3624DAAE504A5AEF0F064374BC738A0757AC01CEE2B301B5E3
              050DA16FA1D42A45ADCBE536C43BA558C219A0179601F4D39BC748D15650754B
              66F87CFE2B62AE8133C0F9847C801B569C66E5073BD432D17F26FBE616CE0097
              0079CC80772E1387B41D5BD49233CB9275730B67805F0059E540D5BFAC0A5955
              07BBC5AD73936D730B67803E82BC16106C9A6BF77A5D1B9492F6279365E12A67
              807E829C5AE0D52D32849CA6232AB9F4C1A1DE46E00C304050C00978EB332702
              EAB66F355DA23543B546E00C3048B0A50BA86D7F56F96CFA7F2AA41DCFC63B9F
              FEC2192042208786116E9CCD18DDF44C9B5A7A80A6E970BC73EA0B43674D6082
              C3661663EF6387C9CCFB57EC29FFD5AD270BCAAA67F078142FDE79FD125C0D10
              2508E96E1A8E7F79D4A7167DAD53C83E4CD43602678028830C223FB5ED199DDD
              AC5B64507635C43B9FF3E15E0151862DAC11041FA92F4F9BFDF7ADE3274C0865
              178D188F12684F3C678018C1544E1778161F26F3EE5B7E6CF4A469D2CC82E291
              F1CE09803340CCA16B1F100417365416DCF55C7B4DED64475149D903F1CC876B
              03C4139601AC6A36F3773C87757AFDB536935E12EB14B81A209E200CCC886BF2
              7C8B0FE4E4DEF7EAA1EA8957C953337373639902678004213CE50F79C105BBCA
              8BEF785C5235E9BA7DC2B4CCB458E872AF8044C46703EAC0DFCD8CE2E8494B4F
              E7E3369B55162D29CE00090CF2580089B64A89E35F5A15D2F69B037EBF3FD21A
              DC2B208161537381993ABF2AB460C7B4B25B1E968C9C306D2D8FC7A322A9C1D5
              004308645701B177A582D6B6371A7A3A9FF27A07BFB98533C01004B90D008D6F
              EF0B74FEF49DA6ABE3BD41C5E20C3074C17A5190F7C312BB58D45AC88606D63C
              E0DA00431866580DCFFFC8AE82B1B557D9304F38A0F905CE00431D8202DF9FEA
              B3C654577907529C3340328010047EF799A0B466EAF2FE16E50C902430F9D520
              183EE6211E45F5AB9BC8192089606E585A995F5AB9A03F65380324114CDE68C8
              48E1BFDA9F329C0192094C000236B55F45A2950B477C6030D5AFDE0067806482
              6500B3A17E2D45E70C90442097017C0CF96D7FCA7006482290A9D3EE3269FFA7
              3F6538032411E4DE5526ABD9B8BF3F6538032409F8F4D73A935631BBBF3B9038
              032401D82A0FD207D76EB21A3467FA5D361A0971C40EAC38E20D6F5EB85E213A
              31A0ADE9B13F2D92232220BB02F04F6F9D727735BDA997777C35D0389C01861A
              212F50F52F6B82AA963A8DACE5F9402030A885A29C01860A213F40C70E11FFD0
              BB01B944746D30E00F44222C678044271C042CD9DD4DEEFFABCFA255CEEF3699
              22BA7E8F3340028324BB0CD49E955EAB51FBB0C9A03F100D0DCE000908D1B1DD
              CA6B5C0326B3E9F7269DA6319A5A9C011208DCF1A39DFFD3EBA4C16CB9C3A2D7
              1E8B85266780040075ED73F21B5E099A4C967BCC3AE5D1586A73068823445B9D
              9F3CBA4E69336A9E90AB7B76C52307CE00F1C022F3E21F5F3E6E5376FCD9A653
              9E8AE717C43803C41042BE3F08873F6C0EEA253FAA553D6F8642F13FA6863340
              0CC0666910FEF5DA5197B26DA555A7DC1B0A8542F1CEA917CE005184501FA705
              DB9E008737B8CCA094BF134CA007DF0B6780284074D6337062E3318FA6F33D59
              B77863BCF3B91C9C012208563531FC9D2FB98D56F73D0EADEC482255F5978233
              400440463143FDF882C261D6BDD425EFD81CEF7CFA03678041805D5A40DB9E3F
              EDD74BD7F7C8C5EF24EA07A12F0767800140E85A000E7D7094569F39A4E996BC
              9808DDB981C219A01F608F11D88637F6FBBA8F6D342B25EB07BB182311E00CD0
              07B0B103785B9FB4FA3DAE6F740AD9337EBFDF13EF9C22056780CB803527011F
              FEB0C5A7E9582F97B6FE2DD9CE0C04E00C7071FC0E407B561FF4C90E6E30CBDB
              3F4FC4019C48C119E01CB0AA19D0898DA758D531B54E219BE7F5FAECF1CE29DA
              70060000645300AFFE4595C3A45D6EED69FF3A1008F8E29D53ACB8A20D806C0A
              20F7BC2E0968C55BA4D2D69793F580E8CB71451A001BC5809A3F3D4DF734EDE9
              96B6BD3414866CA3C5156500E4D203DEBBAA2DA03CF3B5A9BBFD9D64EACE0D94
              2BC3003E3BF0BE7F5C17B0A87668BA444B233580439224C1E3F1D22982480700
              08D2211B4D87FDB11A193C5F9F66C2DE5088768542A1605FBBACC96D003A0078
              CFCA1690EE55C83A5BEF8FC43B9E20085C5239E62F297C7269386BA48D29AA15
              4066493A00CB2093D4C15ABB5D7C8BB8C611249E362A3AD70683C188ECE03957
              BFB87CF4B25421EFC9706699852DAA15B05925E90000AC5367C126A98B348BF3
              5DFEF0DF1C3AF92697CB65B85CBCE4FC5834CB02F5FD1215D29EB1A97BA4BFF6
              7822F0597584A074EC94D5C29CE1F34277AE2A62B34A01D0A53757636307E0A3
              EBBAC39A332754E2D37307DBCEE0F3F982C2F2B1FF2DCC2D7E3874D79AD2BEE8
              A38E1F45BCF6EF4A548A9E6A97CBA5BFE8FF954C06400E0DA0D63AB1A065D330
              A94452100C0623D2B8CBCC1B3EAAA8B4EC50F0B76B0BD89C8AFEE5E43101B1E3
              059143D6FCB451AD18D0CA5F24C84015D36E6F80DB5E99C16497F7AF30CB02EC
              59B5DFDEB4F9499B467EFA82D8C9620072DF5B0A5ADC70C0D2D3FEA2D3E1D044
              2A6E66716565EECD0BB7B3D73F3E6650813AEABBC23B5FDDAC57C856F4E7B590
              33BC6C4A5156CA89C13E237C72A3C1D9B876AE49767AEFB9D787B601821EA01A
              D7984969438A42A92CF3B89CE64886CF2B1A714DFADDCB3E45A36EA961D30B07
              1D2FE5FDAB41660DA705F4923EF53EB2F38BC664DDFED426B8EEB1C983160700
              DCF28D5DB5FD9DE14175CBD981AE21FB8510A2E96323F5F9BD2DAADD9F958BDA
              DB5223FDF053535373D3AF9AF53A4C9E1391870F00E05DD20C45F7BE7820BF68
              F88DBFF4B742A1202D7BE26DEF46EAE1030030B5B3B386FFF6D5E3C34A46CCEA
              BD36B40CC0D0803A761885EF5FCD18B7AD9A2A39D33CD1E776B8A32155523EEA
              20DCF6CA8C48C74593664FCE2E19FD21411097BDF7C51563EAD8BB56CE8CB87E
              F5CC9AF491135FA1289204184A06501F370A3E9A61707EF3CCFD225107E1B49A
              94D192120A53D29851338440F2A3129FBE6B4DCDB0B2AA472FF53B9FCFE7A3D2
              291520C8888A7EF8CE559387578C7D0D60088C0360F5092BDEF5972E8F51F15E
              B74AB121169A232A463506A7BF5416ADF86C610D4ECFC8FC0B4268EDC5066C4A
              2A466FA267BE561935FDEC32E067E4CDC6182F4B580320F57127B96BB9DC6D52
              BD6DD02837C66AA2862008CCA6E5F38112445587AE7D00A77589869DDF3F4708
              214A903A3920CC8AAA3E73D5438519B29651096700A43CEAA61A56A89D26F56B
              468D6273381CDB95B6023E3F2B5C7A4DBF3EB83C10D88A9B0A330B4A67BB5CA2
              9F1DFBC6E7F353E8A2C9AE68EB3323A6656416143F923006403D07DD54C36B06
              A7C5F07C8F5AB1255E4BAC054261092A9D322ADA3A4C66310804FC5900F03303
              F078BC3C28993232DAFA6CFA301052781609083110C7C62096EE76F2F6BEE1B2
              5ACC8F1A358A7A36CE0BEF2861FA0856981DFDFB41098142CCE80B2EF3F87990
              5E189DD6DFB9103C20D86025C9224A070C5D0C38B695016EDF6AE71F780B1B4D
              E67B2D7AF5BE84597089300F10110B210004171CF084098A0F3816FA00EE8CCA
              4FC9008B8F209FE3776C6A6EF415191A88D35F9BF947DECBD39B1D332C06CDC9
              E88BF60F26E433233A06CBFDD930B02C729C7F391CF2DB51C84B43B47B682C0B
              A9AE9E39D8E771D72147D4BAD467218F7F61E67F748BC1BC65F935EDED229488
              0F1F00C0EF75CB588348176D1DE4774190612FB80701BF5FCF6A5B14D1D68790
              174240B660BB51B3134BF7446CF2E47C50F741036FDD4C91F187D7A7895B4F0D
              B35B8C5DD1D28A045EAFCF88BB1A6DD1D6C14E0D789D8EEFCEBFEE0FF86DB8E7
              5038DAFAC8A5039FD7FB0DF67ABD367E7B5D6406BBCFC528B6A77C308DF16E5A
              F45FD296E6F10E8B411E718D2840D3348DED2A0C7444D7715C002BDED9E6B299
              7E3AFF7A38CCB08CD7A600FF056F878882648D5D4EB3B60E0300A80DD61AE2D8
              67C68804B676FB890D0F1EA4BF9CB3B2BD5D44E835CAEF87DAAE59A356330BB7
              D545E47E5C1486069E787BBEC7E3B9E8049641AD988F4F6D54454D1F0004C73F
              2E773A5D4A0C00603769A44CD3E7FB90DB38E0B56CC8DAC3105F3DD4447F317B
              B5E278C37455B7ECCDC8A51B5B6C1683188EAD3F8D3CA6A8C4478A2683CD6A59
              7CA9DF5D76AB8669DBBE17D9A3D414D0B5D91D6EFF1200809F1D395E513B6D23
              3BEF9F77434A4E9FFBA1A4780703C737B4048CF21F740AD91BC9B2C43A232B7B
              44DE9DCFFEC0DEF8C4A448C7A6D64E3F2D6B3B39E57235636A6A6A6EE1CCC5F5
              EC6DCBA7465A9FFCE4CEFDF23347A687C361E68233E7ABC68CDBC556DC38929D
              F6C86826BFFAE2115816B06CB793DABBCA6FB2DAEF77E8BA9B699A8E7AC325D6
              E4968FBF2EFBF6A7EBC3B5B3233630436D9C23E96EDE55130A857EF17E65168F
              AE2998B9F8003DF90F39400923A24F7EFBA84871A86E72301008029C5703F422
              100884F915139E4F4949991F1E7B370939238B819702C8A976E3B6ED26ECE8C9
              35992C779A0DDAC311C92A81291B37F56DFCC70D0B21B3386DB0B152DEBF1AC4
              721511F6BBFB3CB1553266F20BD4BC8D2F4256695624F4A54AA320E8B69C6DE1
              5ED400BD608C516A6A6A218FCFCF43989711F4B9941EAF577BA56DA1AA183BF1
              0BE6DEB76E4665D70C788A98DA3457D27DA2717C38E0A1FBDB282EAF1EFF317B
              CF5B37A18AEB2F183AEEB3FE577FECEA3EB9BF86F13B42E74EB05DD6001CFF4F
              7159C58294E2B14F841FFCB496A5FA783E73C807D4892FEDC489F58C4C222EE8
              4BB57F49FD1123E7A7148F5DCACC5C36911956DBE7B90AB2E9633775F20B5A22
              16E7D1A1E005FA9C01FA014992C4C851D5F5905B99C54E9953CD0E9F94C1A6E6
              C3D995432C03C867036CEA04D4FA9D86D09CF66834CA5B5D667D44BA74244912
              8565D50B8485E5F3D19439A3C3C553727EA60F00E0B30361140192352A086903
              6875BA5F3B4D9A4B762738030C008AA2C8F4ACAC711939450F0B28FC1F24D015
              0C13C62CA6AC0196DCEF71393EB5E9557B22BD2BE85CFDB48CAC9A8CBC61F384
              14714FAF3E20C21F005EA3DBEDFA87CBA43EE0F3F91D0933C9C6C1C1C1C19168
              FC2FAA4CD918150CAFF70000000049454E44AE426082}
          end>
      end
      item
        Name = 'Play'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB00000CFD49444154789CEDDD799813E51DC0F1DF3B333916505CCBA11C8288
              288BA0D5EAD34A6D553C9FF629551FAD3768BDC5FAB4526F052DA0785B8BB50A
              2A2A22D5AA28F7DE5CEE2EBB4BD8DDEC26D9DCC964329373B39964AE24FDA30F
              16916B77934C8EF7F31F9BDD797FCF932F93C9ECCE04002B6BE8700F68341A6A
              D8889193469D3CEE250D419C47A6C5498008492287358942620BEBB2BE218A62
              329FC362D977C800264F3DE34D6ACCD40B60E635B352D3AE1806DA1100A4E67F
              0F0A7D80F820907B56D1846397C430CCA5B120E3CCE3CC5816FD2880E9336606
              849BD769A172E2F147FDE994049461ADA0D9F3BE904C26D7799DD605B22C2B39
              9914CB891F04307DE6395EE1BEC6F18088816F281E48931B17762558E73F596B
              C77B8AA2A4B236259633DF0770E6F4B3ACD2038D9332A4961ACA0609BA1DC89D
              6FBA8840AFE87258CF4D2693FCD0C7C472850200A8A818363C35ED326AA84F3E
              00407AFCB990FEC3EA49909261FCB645EDB2AB750B6B313C2E08497CC0588010
              00C0D499E76D4BDDB1FE72D08FCCFE02211B902D2B698DBDBED24BFB66C4A211
              67D617C1060D69341ACDA4D9D7B4A66E58352BD78B11CD2B6D54FB6AF03A1D17
              F0FD7DE15CAF871D1D1A3D66EC85236F7BAF3A75DA25C3F2B2624A0272C71BAC
              AEEB8BB136173D42E063F81841454445E5D84BD3279C929F271F0080D442EAE2
              47C72616B4C0A439F3DD5533668823469E303A6FEB633F40E8B49A2B3323C6A8
              B2B874D5D213930F36694FFECDC2AED3CFF9C5AECA5163A6A932481943D3CF9A
              1512EEDF71E260DEFB6795D00744F7B70CD1F6918BF3586FED0B066CEA0E541E
              5055D5F45472418BCACFFE01843E20BBBE6651DBC7CEFE80F70596F1ADCF6432
              6A4F55B2D08CAAE999C48216B5E7F8312106046D70696A1649613F7D1FC73275
              6A8F548A0A378003204B0D5D51FDF46817ED9F108F86026ACF534A0A67D77F04
              9969978D4F3CD8A41D77F5C39633CEFE9975F449E367AB3D53A9288A3DC00F28
              22205B1DA7D9F15A38E4F3DC11F4D34D6A8F54CC8A2F80FDE40490D6FA20B9F3
              8D20E3765EDE1F66BDF86071E08A3780FDE40450ED9FC449C3DA88CFE7FB752C
              E073A83D523129FE000E40B67E10D736BF4BF9C3B18BC28CBB55ED798A414905
              B01FD9B321A16958AE04C3D1B901DAD9A0F63C85AC2403D88FB4D624A8DA65F1
              7038742BE7B157AB3D4F212AE900F623EC8D82B67A513C188EDC10F0D8EBD59E
              A79014C57980A14A4FF9B55EB8B761D409D7BFBEA5EAAC59FCF853A7DDA7F64C
              85A22CF6000723FCDD92FECBBB21C28BF7F81CE6D56ACFA3A6B2D8031C2C7D52
              9536F1C02E6DC52D2B57565555A5269E76E6E304411CF622995256967B8083A1
              902DAD59FFB027120ADCD3475B1B454912D59E295F70000720AD35E94CFB674D
              0ADDB98376589E5614A5E42F72C1011C0211A381D8F06857D26F7BDF67EF7923
              9D4E97EC39661CC01110413368363DE61122EC26A7B9AB24DF39E0008E01C173
              A05B73539C4F0A6FBB2D9D8F95D22F9D70000380A26ED07D7177584CC6B778AC
              3DF34AE142581CC020203E04D48685269EB5BD1DF5983FE5F94448ED99060B07
              300404D301998EFFECA47AAB29AFD37A7522918CAA3DD340E100B2414E0259BB
              740F58EBA3B4C3726D3229C4D51EE958E100B249EC07B2765947C6BED341DB4D
              370B8290507BA4A3C101E442320A54EDD2EEB4ABB99BB6F5DC2E0842C15E1A8F
              03C821C48780AC5B664979DAF6FAACC6F98220086ACF74301C401E203E0064DD
              8BB6B4A7BD95B67615540838803C42710EC886976C29775BBBCFDA35AF105E1A
              70002A407C008886576C19774B376D35DE24A8781F251C808A50220CC4F6D76C
              C8BEC3EB30775EA6A8706611075008C47ED06E788443FE2ED1E3B49FCDF37C24
              5F4B0FF9AE605816E88E03E9BA77C7405A8193EA5F6A42E66D2E8FD53857CCC3
              3102DE031422A10FB475CB3C92BBBD9136EDBD53924439574BE1000A188AF980
              AA5BCA887EEB7A9FA9F5215992B27E8C8003280228E202AAE10516F98D0187B9
              E73C4912A5AC6D1B0750441411B41B17B224DDAA73BBDD67C463316EA89BC407
              81C584D28134F7ADB190C9C0D8EDAF368E337EC37BEDE6398944A26FB09BC47B
              80622627806C78B917F5D6310E73E79CC19C47C0019402B11F34DFFE994971D6
              E680D37C6F2C1E3FE697061C4009417C0850CB4A83DC53F36DC8D1F9FAB19C50
              C2019420823301183E33642CB5BDB4AD67DE913EDB090750C2101F02A2E6F90E
              D1B1E72BDA6A7CEE5017B8E000CA00117182E6AB073DF1B07FB9D76E59F183C7
              D41A0ACB9F74E56410EFDC3851F3FB579F1837ED9C3B0F7C0C07504EA65E3C5E
              336FCDE229D3A6AFD9FF251C4099212A4F99484D993D5BA71FA607C0019425F9
              77AF4F3A6DCAE408000EA06C29A7FE2AA2D7E9F4388032953AFF8F27FF64C294
              BB7100652A3D6A2A1C57A17D040750AE080AC2A3CF7F1A0750C64673BB57E300
              CA95C4834CE8DB7000658A089821CE0B6FE200CA14D9BA9A097A7AFF8D032847
              E91410DE3D8424CB320EA00CE9D6DD12ECB598C601E03F0A2D2F621C3211A727
              E1B3AE4AC9721A0007505EA21E9BB8F6DEC58CCDFCC9FE2FE100CA008ABA80D8
              F2AC21CD183B99DEFF3FF9003880D2A68840D42D6B53CC75F51EABF14959967F
              748D210EA014C90980A6957B341DEB34B4D37605CFF3E1C37D2B0EA084A0180D
              C48EBFDB08D7EE20EBB6DFD0178BB98FF63338801280222ED0342E6765BF658B
              D7B2EFFE81DC7B080750C4508C01AA6E0923F9ADEBEDA6D63FC99234E0FB08E0
              008A919C04B2668923ED6AFECE6932CC1FCA0D247000450485ED00DD1B3BB41D
              9FA79C36D345D9B8BB180EA008A07E3F50B57F63247FEF1761A7F1A5582CE6CD
              D6B67100854CE281AC5D6A4B3B9B9B1D66C3FCC1BCC61F0D0EA000115C0F647A
              361B28E3D7A2DB669A93CB1B49E2000A0811300355BB844B46B87723CECE15FD
              FDFDFE5CAF89032800286403AAFA793A19A2DF7799DB162B8A92CED7DA380015
              A1A80BA86DCFB98480F3538FC5F08C2CCBA97CCF800350018A31406E5B6491FD
              964D76CBBEBFAAF909A538803C427C00C86D8BBB14BA6397B3D7F8D0A17E3B97
              6F38807C484680DCBAB82DE56EED72DB4DF716D28753E3007249E80362CBA2DD
              E06EA1BD0ECB3CE108F7EA510B0E200790D807B0F9D9EDC8DD1CA49DB6DB0541
              50ED03218E06079045281901CDE777399488B7CDE7B2DF91140AFFF303710059
              405AB6A6A16D4D5B9A3599AD36CBBC542A95B7F7F14385031802D2DBA668363F
              110D4622374469DBCE4238AA1F281CC02020CE24909B1FB7F29C7739E3B47C52
              CC1F278F031800226016D0E6A7F609AC7D0DE3B6AF28A65DFDE1E0008E0169FC
              3A815A3E342603AE8FFD5EE7DB8AA2E4FD946DAEE0008E00F90C51ED86857D1C
              EBBB2616F0ED5394E2FF1F7F301CC02150BB57C435864F211AEBFF8BC3E3FCA0
              985FE38F06077000C256CFE9B63E35C2C304A6F587FC8CDAF3E4030E000034BB
              DF8AA28E2F43D1A0FF7E9BCF5BADF63CF954D601107BD7B0E49E0F199FDB7A15
              1F09B1A5BCAB3F9CB20C8030AC65F53B5F1FED0B842FEE0B05CC87BA8F7EB928
              AB00888ECF39FDF69747F9D8F0A59110DBADF63C85A02C0220BABEE42AB6BF7C
              22ED0FCE8904FD5D6ACF53484A3A00C2F835A76B587EBC9F0B5E610BF8F7A93D
              4F212AC90090F11B56DFF8E2703F17BC2ACC317BD59EA790955400A8FB5BB662
              FB721DC372BF0DB34CABDAF314839208009936B1BABA652417E0E6DA59A659ED
              798A495107804C9B585DFD8B880BB0D784FCBEEFD49EA718156500C8B499D5D6
              BF00218EBDD6CEFA76AB3D4F312BAA00889E8D8CB66139110C70D705FCF42EB5
              E72905451100327EE3D16D7F45CB71FEEB422C8377F55954B801483C10E6AD0E
              ED8E578FE338EEFA10E7C707773940F123A7AE440077A93DC8F7326940867516
              4DF3BB7C88F1DC1D0CB06D6A8F54CAA8E1FD8E5B136A4F01002811066ADB330C
              49B76BFC7EFF759150109FB2CD034A415A0BC8C959A0A950650014F3016A5965
              004BADCB61E9BC3E17B741C10E8F1253996A22CECDCA544ECAEFCAB200DA4F6F
              64A4FEF037ACD3FC249F481CF676A658EE50422CBC7B4432F2482A4F0190CC3E
              A0363DCAA5F8A8B5D762FA6539FF2EBE1020BD5E3FFCB429A7C6130B5A72BA10
              11710151B3642FEF35BECD58BB5696E35FDF14224A96E5A4420D37812C9C091A
              7DD61740212B505B9FB5089C63ADDF695926499294F545B04143000015C7551E
              3F61CEFC5EE58AE7C7646BC3046782CC9E0F1B65EB8E6AC6D6FD62295D4C514A
              280080647F24C65B763E39FCCCA67794537E3EB493437212C88D8F75096EC39A
              B0DBFCAF442211C9CAA4584EA003FF3179D6852BD08DABEE8413260CF8B580F0
              ED05E2BB77BA11D31973D92C9788A228646F4C2C57D0C15F983A7DE6C6F485F7
              4FCE9C775BD5B16C80743529E9D68F76099ECEB54167F707F835BEB8FC280000
              80CA1347559D34617C4DFA94D94A6AC6DC89A9713F05A0F4000801C84940C928
              80799B4DDBF6211589461FEAE3BC75857C1B14ECF00E19C07E3A9D4E5F39EED4
              2B470EAF584482723AA495610A59D12589425D5F80FE47341AB3E1B7731856C4
              FE0B5FCEEF0849E34C560000000049454E44AE426082}
          end>
      end
      item
        Name = 'previous'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB00000E4F49444154789CEDDD79541457BE07F0DFADAE6A9A455904690491B5
              D9174109114DE2C63851141D353A8931C6681C4D5E26DB4CF4BD7826999937D1
              6C93D171490813351297C4B80C3AD12CAE0C6A64B11B9A5D9620FB22486F555D
              F7FD8178E64D98B850DD555DDCCF391C387475D5AFA8EFA9BA75EBDE06802008
              82200882200882200882200882200882200882200882200882900914131D8501
              0030A22C0088C708592884781E0387116211069E07CA028039409415636C0144
              F1009805002B0664E96CAEFF4D475BDB4591F745700C43D34AA5937B5F5F5F87
              D8B5D882AFDA6F060D006078EE120080120000305601E0FE25307FEB3B0600DC
              FFFDF6CFFDAF3197B301B56CC1F62DDDF65CDD5C47058E0B2DC698E7CB4A7581
              62D7232484106862C7EB69AB31921AE4550044F57F5174FF9782015028016827
              004605C03803285D0194AEC0AB6344D805DB0A080A5DA39EBAF2A069E5097F5E
              A16C16BB1E21A95CDC5C221252AE5B569D8C0400A0C52E486AC262124F5833DE
              8FE103278C054B9FD8E508CA734C60A277DCCCBDE6797FF61BF81D09C02D2E6E
              6E1E019AC433DCB2FDF1E03452EC7204373622E135E5E4356BB8E427C6FDEBEF
              490000C0D5DBDF5BFDC0FCBFB3D3D7CBEEE0F75FEF134BD8053B8278DF68977F
              7F7DD807C02F2279895BF4B42DDCCC8DDE62D72234958B9B4B70644C8DE9A95C
              5FA09D065D66D806806118263036E5309ABE610617F29052EC7A84E6A50E4C18
              953023C734EF03DF9F5A6E580640E1E4428D4B493FCB67BC9BCABB8D16BB1CC1
              8DD5C4FF56F9D0AFD671494F8CFDA9E530003FEC02E03A3A501D1812AE372DDD
              E321762D42BB757FAF65176C0BE17D637E74BD1FCCB00A404854FC6E2666F66C
              D3B40D1E62D72238050391F1E39B4D4FE5FA02A3BAEBB70D9B0004254FDD8117
              7FB4C832C2F7EEFF3A0E62848FBF7FA0DABBD6B0EA9B7B3E9EB20F00AD542934
              51D19DA6CCF746E2113FD91E72380821888C8C6AE6129720C39417EFF9582284
              E41D80913EFE81EA88A43CE3D24F4702FA71AFB723532A954C70645C8979F529
              4F4C31F77D1723DB00F869129E749DB0F82D76F27FF9DD7969C7E2E631CA571D
              FF70AE65C9AEF0A1AE4B960108894F398C66BD39D31A9476572D6147E21D18FE
              B07BCAA21DD669EB2385589FAC02A0A0192A32229C352EDB4FF1AEF2EAD84308
              4140F4C4FF719AFAC20BD6E8B982EC1C42947CFA015C3D7CBC02A2261418961D
              90D7C5FE164D5C52153B7F4BB0D5375AD0FD934500BCC7454EF21C3F3BC792FE
              BB71775EDAB130CE23E8708DA6CBF8EC69375BACDFA103D07F5A4C794D3565CD
              AB5CFC422FB1EB119AFB98D050BFB0B87CE3E24F6C72F0011C3C00117149556C
              E6FBC19C3A4E56A77D84108C894A79CE3579C1EFCD0FAEF5B0E5B61C32004A67
              37262C2CB4C7B8E6B4EC7AF5104210119F5CC1CDFE53301B30D1A6C787C7D8F1
              1A81014161CFBB0425FED6B8285B7607DF75A4A7D7B8D0B06BC655DFDA6D548A
              4305606C64E27A3AF3BD156CE0447FB16B119A7740C8C31E13E6EF30A6FFCEAE
              43921C22000CC3306362276D56CCDDBC1A0F32ACC9D18D8B4A7C5B31F5E5A5D6
              D84CBB075BF20170717573F78B9DFC053CFA87E9BC4F84D8E5080A210411B1E3
              6B2D8BB37DF1A850BB5FD210483C009EA3FD345E133277F17336A78A5D8BD054
              2E6E2EC111B115A6A78FFB838211AD0EC906401D1295E93279E5263EF5598DD8
              B508CDC33720C62731FD8069DE07A2B765241980C098944D4CFA8667F8F0E9B2
              EBDC09D0C43DAF9AFCECCBDC84E592E8B5945C00C2C74FBA649DBF3599F70E97
              55E70E0040786CD2196EDE9F13ADFEE32531F90003924E3F00ED3C42111112C8
              19961D0050B98B5D8EA018A5920ED74474999EC97503A5CD7A75EF8B2402E0A6
              0E558F0D8D28313CBE5FEC520437D26B74806F4CDA57C6A5BBA575E46F11FD34
              3B3AFAC18C3169BF28373DBE5FA2D77BC4DFEF3BD5C1510B7C66AEFD865BBA3B
              5AC88A8424EA192068E2CC6C2675C572362A43F4200A2D2426690F35EB8D59D6
              D047243D32459400D02A574558644CB365EE666F6E54981825D80C4D2B284D44
              549FE9C9FD4AEB08B5D4836DFF46A0BB3A28C42F2CEAA2F9B1BDDE627680D882
              EB480F4FFFA809178DCBBF74980755760D406474AC9E1BFFB89739ED39499F16
              EF878F7F489A7B72C687ECAC3F0C79A4AE3DD92D0031B1B146E3EAEF284CAB64
              3713775C64E21FE9A92F2EB7C62D10BD67EF5ED93C008CCB08659826AAC9B0FA
              1B87392DDE2D84106862122AD8C57F1BCB7B8739D6FE610C60EB8E208F8070CD
              684DD269D3C22C89DEE2DD3F271757E7604D6CB579E5713F5038EE49CD6601D0
              C4C417E2E42743D8D46725D1ED29248FD101513E09D33F37CFDFEAF0B38E040F
              00A295283A3AA6D3B8EA9407560CFEB1248ECC3F3C6E8D2AED99DF70294F078B
              5D8B10040D806F9026C36BB43AC7F0E45137A01442AE5A12C26293BEE6E7BE37
              910F4896C5590D2381FA013000048F9F924D4D7D659E296C9A24FBBC87826618
              5A1311D96B5A794C8565F62962430E00327482DADBE3A271E176E03D25F1885B
              5094825687A4CED61A97EE71AC56FE5D12AEAB92E7045B95F4C8EEA3906F1B72
              00B08B17B4B4773F603DB8F67DC5A5AC56218A9212DECA35D7E41F8F73DD3689
              43A66EB1CB119C606780BAAB792FB59D78278DF96C599950EB940A8E65399D4E
              CBA0EC79B954ED854EB1EB110A4248D8F100375A1AABAEE5E7C6A9B64DEA51D4
              E659845CB71454EB0AE618BF78E945EAC2D64AB16B118AE08F2B5996E5F43AAD
              7BDF91F5ABF8EBC5B2F9430DB85E5DBABBFDAB0FD2E9032B4BC5AE4508367B5E
              DD545EB01B3E5BB10F5FCA3E6BAB6D88E5467B736D5DDE9144E71D0FF580B957
              EC7286C4A60316EAAA2B37DE3CF1D62BD4915F7F67CBED88C16231B3A5570BDD
              E9EC8CF3D058D823763DF70E0302E06D3E62A5BDA5E9F2F57339F398AC9F5FBD
              FD2F6864A4527B658AE5C0DA0DD4A58FAF895DCBFDB0CB9025A3C1D85B559497
              E8BC7D7227537258768DC3C64ADD5FDB4FBCFD28FDE53A876B17D86DCC1ACFF3
              B854A71DD5F9F55F3250E9B1267B6DD75E6EB43496D59FFB3C59F5E1F456604D
              629773D7EC3E68B1BDFCF2C9DE231B9FC04507F2EDBD6D5B339B0CA6B2E2CBBE
              CAAC9FE9504BA941EC7AEE84C77668030CA6ADA1EADBBEA31BD72BF6AF281463
              FBB6843186726D411CBB6FF5EFA982BD7562D77327A20D5B6E6B6E3C5DFFCFA3
              0FD0598FE62319F6B5379417BFD595FBA7F9F4B19725DD2E1075DCBAC562616B
              8AF3D29CFE3AA9157A9ADBC5ACC5163A9BEA0A1BCEE6A43865A537809515BB9C
              41893E71C16AB5F2FA129D2F953DF734BA945D21763D4233F5DDEC2B2FCC0F74
              DA39AD0EB5574BAE75287A00065457E817751DDF3C9FD9BBA40EACF2BA53C418
              4399AE28C89AF3D4FB94F650A3D8F5FC0B711A81FF49576B6369CDA553A1AAAC
              598D54AB5EEC7204575756B4A1E7E81B8F294E6C904CBB4052010000E0588B55
              5F7C39803DFCCA3BB4F6A0E44E9943D5D65873E1FAE9DD93947FCBB826859E51
              C90560407DD1D9573B4F7E30933EB95176834C0CBD376E545E391BAADA3EA593
              EAAE1775289564030000D0515D7CBEF1DCBE28E5DE25B2EB39E4791EEB755747
              59F73CB113E973EDBF7F180348AD0D301843475367D5F7DF8E75DEF948CFADA2
              65A5565FF8DCCD23AF2F577CFDA62823A9241F000000ABD9682D2DBEE2EEBC3D
              AD1BCCBDB26B17B4D6579E6AFA266B0AB3FB1776BF0D7688000C28D5693D998F
              7E56A43CB9B15BEC5A84D677A3ABBDE6FB6FA39CB7A65A506FB3DD5A870E1500
              00808A52ED830D17BE08577DBA5036833307701CC797969638C1EEC7721455DF
              D9A16754E041A1F66268AB6FAFBC72CEC779EB033C986C3B18078BD0F0A82929
              58D67BE8D5558AD36FDBFC92E090010000E0CC06BEB4B45441EF5A70916AAF90
              57D72100B4D4961F6E39B5FD11E567BFB469E3D0610330A0B2F8622AFBD9AACD
              A8EC84EC6E157BBBDA9AAAF3FF11EBBAED419B4D4A71F8000000D4EB0B5EBFF9
              E586A7A833EFCA6E7C01C7B2569D4EC750D9F372A9DAF382B77B6411000080D6
              86AA936D27B764BA6C9B24CB498A55BA823986CF5F7A813ABF45A0B916183002
              AB6C020000D0D3D5515FA2D332F487E97954B34E76ED82A61AFDA71D5FFD259D
              3EF0B4600F936415800135DA4B532C07D76D84BAFC86A1AE0B09519080BA3B9A
              6B6BF38E26AAB64F1164528A2C0360B55AF9067DC126F6C0DA3FAA7665768B5D
              8FD0588B99D56B8BDCE98FE79C453F140CE93E58960118F0C3B5CA9D1545F9A3
              5CB6A60058FAC42E477095BA8287CD07D7BD465DCCAABE9FF72324F300000058
              CD7D7C49A91E293FC928A4DA2B65D72E68ACD46DEFFCC73B7314877EA5BB9FF7
              CB3E0003CA8B2E27B1392B3723DDE121B70BA4A6ABA5B1ACE1FCA189AA9DD35A
              8135DED37B874D000000EACB0A5FBF71E4F55F52C73714022BF9791BF7C46C32
              98F4C5977D9559B3AEA29692BBDEB961150000808EC6DAF3D7BFFB649A72D782
              6AE0CC629723B8726D4102BB6FF59B7735298577800121B660ECEBED2E2FB810
              A6FC68860EF775748B5D8FD01ACAAF6EEAFEFBFF662A8EFCFA8EED8261198001
              E5DAA238E6E3D9F9D4C52CD9CD47E868AE2F6A38B73FF54E935286750000002A
              CB4A7EDE797C5386F3CE6937C5AE45686643FFA414E5CEE9D7507BD5A023A986
              7D000000BADA9A2BF457BF1FC1EC9C71057AAECBAA75883186725D61883567C5
              7B94F68B1F4D4A2101B805630C55DACB13D1270BF7D167DE95D2EC1D41D49515
              FD77F7B13716D1C7D7DF7E8E80111A9E8DC0FF84E7795C53A65DD9746AFB0438
              F4FC31B1EB115AC70FD7FED97866CFFF9B9432F86705DF1E05856FFD8CFFED35
              7C7B19AAADDC76158BE466674B339FB77FD9B8A6EF2B780C3E62D723A4814929
              11C6A9AD18108F62A2A33006E01142800171FDFF28117140211E63E00080C308
              591102C01871801187017300941510E60110D7D1D2B8AEBDB5E5BCD83B273486
              6168A552E9D1D7D727BBA9EB0821F0F4F24A10BB0E8220088220088220088220
              088220088220088220088220088220084230FF07AA702140364BDD8700000000
              49454E44AE426082}
          end>
      end
      item
        Name = 'stop'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB000002DE49444154789CEDD7CF4A1B511886F1EF9BC4508D12513145455795
              9A08C12CC4EB7053C4DC815E4EAE405004375E44E9421009B6FE59498B951014
              0D314123C9E9A658EBDACE50DEE7B79C73162FCCB398717B653837969F9C99AB
              0EDAE3AA8510BD3EC77FC8BDDFB5CC97FACFEF9FEE9B775721843F472FEF158A
              8BEDA7A5F54EAFB43611B2E3B1EFC43FD46D5BEA70AB91AEEDB4CE8F6B1FC2EF
              0ADCCCCCDDBDB0F0B1DFD93C4876246231545DB66F27A76E6616B9BBCD174BE7
              BC7C1D9DCD032B1417DB6666D1486E74AA57AEE4921E85783D2DAD77867363F9
              E8FDF4EC5EAF5C994C7A10E2D52BAD4DE467E6AAD140E8AE58269BF41EC42C64
              C7ED9D3DAE4666C6AF9EAA10225EBE3802104700E208401C018823007104208E
              00C411803802104700E208401C018823007104208E00C411803802104700E208
              401C018823007104208E00C411803802104700E208401C018823007104208E00
              C411803802104700E208401C018823007104208E00C411803802104700E20840
              1C018823007104208E00C411803802104700E208401C018823007104208E00C4
              11803802104700E208401C018823007104208E00C411803802104700E208401C
              018823007104208E00C411803802104700E208401C018823007104208E00C411
              803802104700E208401C018823007104208E00C411803802104700E208401C01
              8823007104208E00C411803802104700E208401C018823007104208E00C41180
              3802104700E208401C018823007104208E00C445E69EF4062428B210FA498F40
              42DCFBD1830FEE7BE726E929885BB76DDD30F0396A5C5E6CA46ABBD749EF41BC
              52875B8DFAD58FB5A8D5BCADA78FB633490F42BCD2B59DD67DF3EEEAF90BB058
              58089DCD832437212643D5653B393D8B4208E1390077F7F962E9BC57AEE47AE5
              CAA465B2496EC41BF3CE8DA56ABBD7E9A3EDCCE9D7E3DCF3F3BF2EB9DB486E74
              2A3F3DBB9709DD15738F2C84F8D7E2EDB89B85D07FF0C1FDC6E5C546AB795B7F
              79FC0B9EBF9027335BF29D0000000049454E44AE426082}
          end>
      end
      item
        Name = 'zoom in'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB0000000467414D410000B18E7CFB5193000000206348524D0000870F00008C
              0F0000FD520000814000007D790000E98B00003CE5000019CC733C857700000A
              2F694343504943432050726F66696C65000048C79D96775454D71687CFBD777A
              A1CD30D2197A932E3080F42E201D045118660618CA00C30C4D6C88A840441111
              014590A08001A3A148AC88622128A8600F48105062308AA8A86446D64A7C7979
              EFE5E5F7C7BDDFDA67EF73F7D97B9FB52E00244F1F2E2F059602209927E0077A
              38D3578547D0B1FD0006788001A6003059E9A9BE41EEC140242F37177ABAC809
              FC8BDE0C0148FCBE65E8E94FA783FF4FD2AC54BE0000C85FC4E66C4E3A4BC4F9
              224ECA14A48AED3322A6C6248A194689992F4A50C472628E5BE4A59F7D16D951
              CCEC641E5BC4E29C53D9C96C31F788787B86902362C447C405195C4EA6886F8B
              58334998CC15F15B716C3287990E008A24B60B38AC78119B8898C40F0E7411F1
              720070A4B82F38E60B1670B204E243B9A4A466F3B971F102BA2E4B8F6E6A6DCD
              A07B723293380281A13F9395C8E4B3E92E29C9A94C5E36008B67FE2C19716DE9
              A2225B9A5A5B5A1A9A19997E51A8FFBAF83725EEED22BD0AF8DC3388D6F787ED
              AFFC52EA0060CC8A6AB3EB0F5BCC7E003AB6022077FF0F9BE6210024457D6BBF
              F1C57968E279891708526D8C8D3333338DB81C9691B8A0BFEB7F3AFC0D7DF13D
              23F176BF9787EECA89650A93047471DD58294929423E3D3D95C9E2D00DFF3CC4
              FF38F0AFF3581AC889E5F0393C5144A868CAB8BC3851BB796CAE809BC2A37379
              FFA989FF30EC4F5A9C6B9128F59F0035CA0848DDA002E4E73E80A21001127950
              DCF5DFFBE6830F05E29B17A63AB138F79F05FDFBAE7089F891CE8DFB1CE71218
              4C6709F9198B6BE26B09D08000240115C80315A001748121300356C016380237
              B002F88160100ED602168807C9800F32412ED80C0A4011D805F6824A5003EA41
              236801274007380D2E80CBE03AB809EE800760048C83E76006BC01F310046121
              324481E42155480B3280CC2006640FB9413E5020140E454371100F1242B9D016
              A8082A852AA15AA811FA163A055D80AE4203D03D68149A827E85DEC3084C82A9
              B032AC0D1BC30CD809F68683E135701C9C06E7C0F9F04EB802AE838FC1EDF005
              F83A7C071E819FC3B3084088080D51430C1106E282F82111482CC24736208548
              395287B4205D482F720B1941A69177280C8A82A2A30C51B6284F54088A854A43
              6D4015A32A514751EDA81ED42DD4286A06F5094D462BA10DD036682FF42A741C
              3A135D802E4737A0DBD097D077D0E3E837180C8686D1C158613C31E19804CC3A
              4C31E600A615731E338019C3CC62B15879AC01D60EEB87656205D802EC7EEC31
              EC39EC20761CFB1647C4A9E2CC70EEB8081C0F97872BC735E1CEE2067113B879
              BC145E0B6F83F7C3B3F1D9F8127C3DBE0B7F033F8E9F27481374087684604202
              6133A182D042B844784878452412D589D6C4002297B88958413C4EBC421C25BE
              23C990F4492EA4489290B4937484749E748FF48A4C266B931DC91164017927B9
              917C91FC98FC5682226124E125C196D8285125D12E3128F142122FA925E924B9
              563247B25CF2A4E40DC96929BC94B6948B14536A835495D429A961A959698AB4
              A9B49F74B274B17493F455E94919AC8CB68C9B0C5B265FE6B0CC4599310A42D1
              A0B85058942D947ACA25CA381543D5A17A5113A845D46FA8FDD4195919D965B2
              A1B259B255B267644768084D9BE6454BA295D04ED08668EF97282F715AC259B2
              6349CB92C12573728A728E721CB942B956B93B72EFE5E9F26EF289F2BBE53BE4
              1F29A014F415021432150E2A5C529856A42ADA2AB2140B154F28DE578295F495
              0295D6291D56EA539A555651F6504E55DEAF7C51795A85A6E2A892A052A67256
              654A95A26AAFCA552D533DA7FA8C2E4B77A227D12BE83DF4193525354F35A15A
              AD5ABFDABCBA8E7A887A9E7AABFA230D8206432356A34CA35B63465355D35733
              57B359F3BE165E8BA115AFB54FAB576B4E5B473B4C7B9B7687F6A48E9C8E974E
              8E4EB3CE435DB2AE836E9A6E9DEE6D3D8C1E432F51EF80DE4D7D58DF423F5EBF
              4AFF86016C6069C035386030B014BDD47A296F69DDD2614392A193618661B3E1
              A811CDC8C728CFA8C3E885B1A67184F16EE35EE34F2616264926F5260F4C654C
              5798E6997699FE6AA66FC632AB32BB6D4E367737DF68DE69FE7299C132CEB283
              CBEE5A502C7C2DB659745B7CB4B4B2E45BB6584E59695A455B555B0D33A80C7F
              4631E38A35DADAD97AA3F569EB77369636029B1336BFD81ADA26DA36D94E2ED7
              59CE595EBF7CCC4EDD8E69576B37624FB78FB63F643FE2A0E6C074A87378E2A8
              E1C8766C709C70D2734A703AE6F4C2D9C499EFDCE63CE762E3B2DEE5BC2BE2EA
              E15AE8DAEF26E316E256E9F6D85DDD3DCEBDD97DC6C3C2639DC7794FB4A7B7E7
              6ECF612F652F9657A3D7CC0AAB15EB57F47893BC83BC2BBD9FF8E8FBF07DBA7C
              61DF15BE7B7C1FAED45AC95BD9E107FCBCFCF6F83DF2D7F14FF3FF3E0013E01F
              5015F034D0343037B03788121415D414F426D839B824F841886E8830A43B5432
              3432B431742ECC35AC346C6495F1AAF5ABAE872B8473C33B23B011A1110D11B3
              ABDD56EF5D3D1E6911591039B446674DD69AAB6B15D626AD3D132519C58C3A19
              8D8E0E8B6E8AFEC0F463D6316763BC62AA6366582EAC7DACE76C4776197B8A63
              C729E54CC4DAC596C64EC6D9C5ED899B8A77882F8F9FE6BA702BB92F133C136A
              12E612FD128F242E248525B526E392A3934FF1647889BC9E149594AC94815483
              D482D491349BB4BD69337C6F7E433A94BE26BD534015FD4CF50975855B85A319
              F61955196F3343334F664967F1B2FAB2F5B377644FE4B8E77CBD0EB58EB5AE3B
              572D7773EEE87AA7F5B51BA00D311BBA376A6CCCDF38BEC963D3D1CD84CD899B
              7FC833C92BCD7BBD256C4B57BE72FEA6FCB1AD1E5B9B0B240AF805C3DB6CB7D5
              6C476DE76EEFDF61BE63FF8E4F85ECC26B452645E5451F8A59C5D7BE32FDAAE2
              AB859DB13BFB4B2C4B0EEEC2ECE2ED1ADAEDB0FB68A974694EE9D81EDF3DED65
              F4B2C2B2D77BA3F65E2D5F565EB38FB04FB86FA4C2A7A273BFE6FE5DFB3F54C6
              57DEA972AE6AAD56AADE513D77807D60F0A0E3C1961AE59AA29AF787B887EED6
              7AD4B6D769D7951FC61CCE38FCB43EB4BEF76BC6D78D0D0A0D450D1F8FF08E8C
              1C0D3CDAD368D5D8D8A4D454D20C370B9BA78E451EBBF98DEB379D2D862DB5AD
              B4D6A2E3E0B8F0F8B36FA3BF1D3AE17DA2FB24E364CB775ADF55B751DA0ADBA1
              F6ECF6998EF88E91CEF0CE81532B4E7577D976B57D6FF4FD91D36AA7ABCEC89E
              29394B389B7F76E15CCEB9D9F3A9E7A72FC45D18EB8EEA7E7071D5C5DB3D013D
              FD97BC2F5DB9EC7EF962AF53EFB92B76574E5FB5B97AEA1AE35AC775CBEBED7D
              167D6D3F58FCD0D66FD9DF7EC3EA46E74DEB9B5D03CB07CE0E3A0C5EB8E57AEB
              F26DAFDBD7EFACBC333014327477387278E42EFBEEE4BDA47B2FEF67DC9F7FB0
              E921FA61E123A947E58F951ED7FDA8F763EB88E5C89951D7D1BE27414F1E8CB1
              C69EFF94FED387F1FCA7E4A7E513AA138D936693A7A7DCA76E3E5BFD6CFC79EA
              F3F9E9829FA57FAE7EA1FBE2BB5F1C7FE99B593533FE92FF72E1D7E257F2AF8E
              BC5EF6BA7BD67FF6F19BE437F373856FE5DF1E7DC778D7FB3EECFDC47CE607EC
              878A8F7A1FBB3E797F7AB890BCB0F01BF784F3FB3704291E0000000970485973
              00002E2300002E230178A53F760000036E69545874584D4C3A636F6D2E61646F
              62652E786D7000000000003C3F787061636B657420626567696E3D27EFBBBF27
              2069643D2757354D304D7043656869487A7265537A4E54637A6B633964273F3E
              0D0A3C783A786D706D65746120786D6C6E733A783D2261646F62653A6E733A6D
              6574612F223E3C7264663A52444620786D6C6E733A7264663D22687474703A2F
              2F7777772E77332E6F72672F313939392F30322F32322D7264662D73796E7461
              782D6E7323223E3C7264663A4465736372697074696F6E207264663A61626F75
              743D22757569643A66616635626464352D626133642D313164612D616433312D
              6433336437353138326631622220786D6C6E733A64633D22687474703A2F2F70
              75726C2E6F72672F64632F656C656D656E74732F312E312F223E3C64633A6372
              6561746F723E3C7264663A53657120786D6C6E733A7264663D22687474703A2F
              2F7777772E77332E6F72672F313939392F30322F32322D7264662D73796E7461
              782D6E7323223E3C7264663A6C693E416E746F6E6973205A696F6761733C2F72
              64663A6C693E3C2F7264663A5365713E0D0A0909093C2F64633A63726561746F
              723E3C2F7264663A4465736372697074696F6E3E3C7264663A44657363726970
              74696F6E207264663A61626F75743D22757569643A66616635626464352D6261
              33642D313164612D616433312D6433336437353138326631622220786D6C6E73
              3A657869663D22687474703A2F2F6E732E61646F62652E636F6D2F657869662F
              312E302F223E3C657869663A4461746554696D654F726967696E616C3E323032
              362D30352D32305431393A34343A35362E3631393C2F657869663A4461746554
              696D654F726967696E616C3E3C2F7264663A4465736372697074696F6E3E3C72
              64663A4465736372697074696F6E207264663A61626F75743D22757569643A66
              616635626464352D626133642D313164612D616433312D643333643735313832
              6631622220786D6C6E733A786D703D22687474703A2F2F6E732E61646F62652E
              636F6D2F7861702F312E302F223E3C786D703A437265617465446174653E3230
              32362D30352D32305431393A34343A35362E3631393C2F786D703A4372656174
              65446174653E3C2F7264663A4465736372697074696F6E3E3C2F7264663A5244
              463E3C2F783A786D706D6574613E0D0A3C3F787061636B657420656E643D2777
              273F3EBFB05DAB00000021744558744372656174696F6E2054696D6500323032
              363A30353A32302031393A34343A3536C4096C1900001B4249444154785EED9D
              797C54D5D9C79F7B66EEDC993B5B3293CC24211008847D299BA2A0144404696B
              C5A2B8A0585FAD4A178B756113AB7541ABF2AAADA2ADFABEC8DB0A2A52B11554
              5E3615D9050221C89210924C269399CCCC5DE7DE73DF3F28BE700890997B6726
              21F97E3EFCC1F33B2461EE2FE79EE539CFA1344D83F60042A888A6E99E2693A9
              0C39F37B01450D060D8A00CB1EACAA364A4D383455A141C348C32A02008A4226
              154C1611686B9832332728137D0073C12DAAC8EF4A24120731C6CDE4F7E96850
              6DD50056AB750065754D46B4F546CC358EB0140D6AA0BB8FA0E8AE437229A79F
              367BBA0165730265B10385CC0066062884C82F031A56414B08A0F1CDA036D781
              DA7804278E6C69960E6DA2D478082336E7531CA9592A8AE2668C719CFCF7173B
              6DCA0056AB759039B7CB03381AB8C33A6062A375D8B43CBA6484C99453483635
              044D912051BB1FA4039FC5852D4B55D0E0982645FF2844C3AB30C631B2FDC548
              9B3000EB2FB99352A4454CD95860C7DE976FE93E826C9211D4683D887B5673DC
              BA5764B0D8DE97EB2ADF9365F90BB2DDC544D60C801032D94B7E305B09543CE7
              9EFAAC6C1B79B385B2D8C8665943FAEE4B90CA3F3D217CF3AE4553C4DBF958EC
              53B2CDC540C60D60B3D9FA9B3C5DE76A5CF846E7F54F9BD94B6EA6C8366D092D
              2142FCF3179AF8AF960A8A2A4D95C2C1AD649BF64CC60C8010B2D87D25FF652A
              E837CA31F9D1124BB7616DFAC19360310EB18FE644E4A35BCBB99A033FC61887
              C936ED91B41B0021E470960EBB5109D7BCEAB9F7430B5D3CD844B6694F28C123
              107E6B468CA29997E387B73FDBDE670E6935009B5F388102FA7F1CE367B9ED3F
              9C6521F5F68CB87B156E5E39276CB2FAC647ABB7EF21F5F6425A0C8010F2D84B
              472E647A8EBAD9F5D3A7F249FD6222FCCE4C4E3EB821204443FD30C632A9B775
              0C3780DBEDCE53D8BC5D393F7BBE88E93FF1EC95998B104D8CE1C01383798D66
              460A0D3515A4DE9631D400768FFF15E42ABC2DFF91CD39A4D61108BF39BD51E3
              9B1E8A547CF50EA9B5550C3380DDE5D99FFB1FCB9C96B22B8A49AD2311FF6231
              27EE5BFB5FD18A8DB348AD2D628801DC65972CCDBD7FE58F90D5DD217FF349A4
              F2354A6CCDF3DFC40F6F9DDCD69794751B806559D573DF878AA5D7988B6A94AF
              9744DD01082F9916E483D57E8CB1BE0F398DE81AA4398BFB6EF52DDC873B1FFE
              D9D085FDC0F7F8BE7C9BDB2BA09BDE6FB36B1F29F700767F8F5DF9BFFD6C2072
              1798492D9D6031064AA012D4BAFD58AED91357028712385A8F3445A234593451
              0801585805D95C1ACA2DD6687F1FC65C34C061F6F701737E2950E6CC7A55C32A
              342EBEBA5EA9ABBC4788473E26F56C9392011C85A51BBDB33EBED4E42DC9C8A7
              99A8DD0FD2AEF723FCF61594A6C851C43837242227D66A8A5C99482402001005
              80040028FFFE270C00300CC3785455ED42BBF2875016C7559A10BE1CB9FCAA6D
              F8342B3370324B17F623BE537A501A8F42E8C5F162FF5EDD5DDBB66D4B907A36
              49DA008E821EEFE5DEB5EC5ABA78B083D48C24517700A47DFF0C715FBCCC22AB
              F39F52B8F6354551BED1BBF48A10F23276FB65C8E1BB1BE28DD7B257DC15B75D
              76678E39AF07D9D4709A5E9BBA4FACDC788B288A7B492D5B246500477ED767DC
              372D9EC90CB8A680D48C423AF005F05B9656AB7507CA71B86A09CFF3AB31C62A
              D9CE08104294D56AFD2172172DD4C4E8A89C3BFE4A337DC6E91A175D88C0DCD2
              26A1B9B10BC65824B56CD06A03D8EDCE19CE2973E7B3E37ED59BD48C4013A310
              FAF3F5414D119725EA0EBE238AE2B7649B74821032DB0A7A2E32591DD3ED6367
              F96D974C4FCBC04D136372C3EF07577191605A3EC76469BD01BC4511DFE37BDD
              94992125DDC4D73E1FE2D6BF1E149A83E331C675A49E49104205F6D291779AEC
              39BF744C7AB4C8D27D24D94437D17F2C8C89951B6E8D1FDE9EF54161AB0C60F7
              1454E4CFDBDE1BB13986EEE16B1843E8A5AB1AE558F32C3150B99CD4B389CD66
              2BA34B86FFD1ECE9363167C61B5652D74BF3FFCC3A18DFFAF7FF90246933A965
              920B1AC0DEFBD2CBAD05FDD6BA6F7ED54E6A7A50EA2A94D0E28932D2123D63B1
              583DA9B71572865F7F3960E97DF78D8B0B4D3945A4AC8BFADFF9559EE3323A8D
              26B9A0015857AEEC7FB69AA628E37EF9F9CD6F46E2FFFBDA57F1DACA29A4D616
              B1B9DD7D696FCF8F9D3FF97D2FA6CF38524E19B9E28B58E4DDFBFF140F9D9843
              6A99E2BC235E57EF517FF1DCF5AEA10FBFE9CFD707E39BDE7CB4BD3C7C0000A1
              B9B9227A646719B7FEF5E59A18336CCFDFD2F72AA729B7680642C8D8AE2509CE
              D903B0ACA787A56CE46ECFBD1FB8482D15B018D302734B29CA6AEDC587C38749
              BDBDE0F0161C714D7DAED83A6C2A4D6AA9A0846BB4A697AEDE1C0F1EBF92D432
              C1397B009493F7A9FBD6D70D79F84AD37108BD3CB91C633CBA3D3F7C00003EDC
              303AB2627600000CE909CCB9C594A5EFF8EE0CC35C426A99A04503B0795D26D9
              864D2D32398DC9E68AFCE5E6135CD59EAB2549FA8AD4DA1B18E33A3ED2D835F8
              CCA85D6AE81829A7847DEC7D5D697FCFF9643C13B4F80A60DDDEA8FFA9C34ECA
              A47F80DAB0A04F821F7C8D0BAF7B2B2D2B5F0306F49D02A09D67CF9D2A2C2FAF
              788F8CEA052144DB5C9E26FF33C70C59126F5E39E7786CFD923B6459FE5F524B
              276719C09EEB9F6EBFFAC1371CE3EE779E21A44074E53C4E39B17B7AA47CC36A
              52338A81232EDF83F3FAF4C49EEE12A951B17ADA54F535ECDBB35BF7FFA5259C
              4EE71466F4DD2FB8AE7BA20FA9258B1A0B42E373A377718DB5C3482D9D9C6D00
              576EDCF74C95BDA593B6C990A8DE01CDCB677F183DBCE30652339201975C512E
              DEB4ACBFC67A480940C3C02E19CBEFFB7697A16B18A763F7142CCE99F9CE0CA6
              6C4C0B3F4072845E99521BABD8341A636CCCBBA5159CF1949D4EE71476DC7D9C
              DE870F00D0B87812A4FBE1B705B8A6FA0762ABE66F491CDF4D4A49C35E7A6B81
              AD6448463FB3339E34A66D2FD9C7FED2777A2C15A2AB16C4CCDEAE93C8F8C54A
              FCE8CE7BA2EFFF4EF76AA6ED925B100E1C7C9E8CA793EF0D8010B200858A914D
              DFCC4F69AA0669DF3F0FC46A2AD790DAC50AC6F8842670CFF15BDED53DD0755D
              F764A3DD6EBF958CA78BEF0D6075E7DEEDFAE933BA97FC224BEF8970B587AE27
              E3173BD1E37B5FE2D6BD5CABC61A4829292C3D2ECD479E1E53C978BAF8FF1EC0
              E19F4677FB81AE5D2FB96A076822F719C6B896D43A0442F46971CFEAF34C492F
              0CDDF5078063F5D72284D2928F4082E064F7EFA74C963E665F19A92705BFE9CD
              3AB96EFF2232DE518835D6FC35FAC123BAD705D8D13FE7CC66B371BB4EE701C1
              C9DA3C03AD0327E99A2B276AF640A2E1E05E499276905A4702D93D0F0A3B3ED0
              3516B00E9FE6A573FCBF20E3E9E0640FE02AB883193445D75C99DBF4269F0855
              676D5BB3AD2034D5BD16FB689EAECC5FB3AF1768123F818CA70304008085C84F
              E82E03492D29A4BDAB418E04DB4CB66BB6C0188B40B3ABF5AC0B50261A4CB985
              2A42C84B6A468310425E534E914C9952DFDD94BEFB124CB95D97638C7539FF62
              4109573F135FFFE708194F06A6DF24B3D96C1E44C68D06D1343D90E9334E57DA
              B5B47FAD28050EBE4DC63B2AA228EE95F7AFB5683AB2D9AD03AE71D30ECF4FC9
              B8D120CA6CF69BF37BEAEA6AA43D1F271282B08B8C7764288B7D176E4E3DC119
              B97C40D99C83C9B8D1209323EF87E6A281A9F7FF00809BEBD8B67E0C3AD32822
              F78AB86775CA4923264F09685C53DA2B66220AD125149B4BC65B4DA2E65B409E
              EE59CF6F6F6BC8F1A66DF281CFA264BCB5502633508C434308B1A466240814B1
              BFC99D7A2D5E2550099AD09CD124867642B55CB553D7A210EDEF2B0240EA0FA7
              155036777EA3FFC903DE544FFC44573F21443F5B7CAD2CCBEB49ED5C2084A8BE
              7DFBEAFA704E8118C77EE1B6F78B5BCC07C02AD8965C29694AC290DCB68A8A0A
              3199998E3DD71FF23DB1DF93EA671BFB686E5374FD92EB2549DA486A4641B10E
              97E45B54634935F53BF2DF7735F2BB568D4FE6C42B4288EEDFAFAFA439FDBAEB
              F56BC84C4B3F5A6CD7724B4809202100FBDEADA2A62674ADCC0100505CA353C3
              F1AEE5E5475B3DB2731494EEF6FE76ED10932BB5B3B4DCA6257CF387F3668AA2
              B882D48C82B25AAD5AE18B4132DE6A82CF8D0973557B7A638C1B49ED5C2084CC
              FD070F8BF2BF58DF76AA435F00EB7B331AA9E0EEC14919A0A8EC53CF3DCBAF31
              FB53DB6311777F049165F7CEE2E3F13F939A5120FBF8073E2083C9A0491C0500
              67E5E37502A00115D7141D9D8F99018A71A6B5F016E2D7BFA26BEF5E13A3964E
              03B48CDEC43ACAC28206485F86CE054040A1D497AB00004EDECFA3EF6B5CA468
              806D60D25345870264322037FF3C20CA644E681893F1D643216C80D92F4A284D
              7352746A33008093B3188CD5B4F6AE084C741C141DDFC364C1009091EC95F686
              A669B9149DFA38174B71D0B09AD67B09287B7EF1C1BC87BFEC8DEC2DCCA35B41
              F0D9CB22DCF1F29E18E326523B1708217AC0C0418238F149038C4381DA651880
              D54D0A005801D3D14D0070F6E9A76461D63F2B6A425D6932B300BDEB00C29677
              71F4FD0767721CB794D48C827214966EC8BDEFA32B53AD92157AE3A650ECDB7F
              8DC2187F476AE7A2B4B4D46A75BA67219345FFAB43951708B7AF729E6B21C8FE
              FA1855A359DD892A58953124A4BFEDDFBFBF55F98E082193CD99C3F99FAD4EED
              E903407CDD2BB1D8EA276E1704E12352330ACA5958F6B66BC61B3353BDA92BF6
              C91FB8E6B52FFE4496E575A49609B27D32E85C20849C6C61CF1ADFFC5D298FE2
              23CBEE6FE4B72FBF4614C59DA466144895B972B5B955A66E1173F1103BEDF2A5
              E69E8B189AA6FB58CBC69E2A5C99128913BB912CCB5564DC48901A0FD56A5C53
              CAA340BAA83F508CADC39C026A2D66AB63023360520B0393D6839B033400E82A
              8C792190A66995F2B1ED296F5B9AF24A01471B4693F18E0EE5C8BF1C79BAA53C
              C8D51222006802C638E55FCED6801289C4E1C4B16D292F3650140574F7115184
              507752EBC8687C78ACD9D78B0CB71A25781828B3B5D53BACA98200208AA375A9
              4F560180BDE436B735D7F72332DE51B15AAD832C6557F07A2A93CB47B7F00A17
              4ADBE8FF140863AC02E3A8D473A68DE937814626CB6FC87847C5EC2D1E63ED3F
              41D7296B69C707315910BE24E34673F26088C9B25C3EF20DA9B51A64CF05E42E
              CC4508A5B6F17D914181E9014BBFAB535EE3D0B00A89DA7207C6B89AD48C0601
              0048A1EAEDCA89BD21524C869C9B5FCDB5E6FA5E22E31D0D84900718B68BC9E5
              27A55693A8DA0E60732F23E3E9000100288AB24BDCBBBAD5A94E2D612EEC8728
              8D9A82104A79E5EB62C0EE2B793BE7B637752D3C095B968695F08937C8783A38
              79340CE3064DE4826A545F910BDB88691647C9E03164BC23A1C6823FA60BFB92
              E1A41077AD7466EA90EDF7EF292C46572B7515BA7A01E794058C1A0BB6A9AADF
              99C45536E201F7CF9ED7B5F324556E007015FE898CA78BD30C10FB1BFFD5DB81
              33E5E4A02C36704E59C03A8AFBFC9AD43A024ADDC1176CA366A43CF883937980
              F54AE351C3EB1A9E8BEF7F585114F74A073EF7E84A0E010076D46D56D0602142
              48D732687B2367F0D54FB9A7BFACEBE1ABD17A900E6E6C9224E96B524B1767FE
              C094E905B9723D7F462C05F21E58E3B1790A3690F18B15BBDD3DC6E42DFDB96D
              F834524A0AE19BBF492A961790F174728601C478E4F1F05BB7EB3A270800801C
              79C0F4BDAAD451322C2B0590338DC9D7E32DC7C40775AF81C4D72CA285FAA31F
              92F17472860130C698B23AFEA5341CD235900100C8B9F53527EDEDF2DF56AB75
              08A9190DD5780820219EF5870AA77527150000DC8327CFB55F71774FBDB78948
              15EBB029B74BC6D751CE2A158B10EAE51A386183E7BE0FF5FD8FFE4DBAAF4519
              3074F8060AD1E7AED5ABCAF17DBB77A6BE2B731EECFE9205AEEB9EFA956DE84F
              751F3D0BBF7DC75161CF275345514CBDB4480A9C6500000087BFDB1AEF2F3F99
              684A314DEC74D458506C5C74F97E2E54379CD4DA3368D0648F3D5C753C7FDE56
              DDA77795FA0A08BF397D55ACF6BBB417842069D10008A1AECEDE976FF5FEE653
              DDEF3538593C52048B6D4AD3FABF66256DCC68584F51774D8C1C2D7C21F50DB4
              D36978AC9FC4874EB8D3BDF7DF122D4E5B30C6C7D5A69AD5D2D1AD86FC403933
              DEB0E2A69A8FBDE3EF1D8310D2B54B966D9023BF0B5DD47F43C1A21A524A89C4
              B16D40B1392BB2F1F0E15C3D009CEC05689BDB1BF63F7D54D7BAF6E9709BDE0C
              4A8737DF11F9E6837F915A7BC0D66B546F9AD2BECC9BFD451EA9A502E623107E
              E3C6C6D8A12D43B2555DB5C51E004EF6020900EA6E6EDDCBC6F4730060BFE2EE
              7C64CB5DE128284DDB0512E9C235F4C7E32C56FB37463D7C0000CC3581123C62
              CED6C387F3F500A7B0E715EDC87B78F35093D3975A01811648D45708B195F3FE
              11D9B3663AA9B545EC1EFF21EB80C95DDCB7BCAA2B73EA1CE0C0FCDE012E546B
              C8AC2B592E680084500EEBEF51E17BECDBD437B85B403AB81E9AFF362BAA29EA
              FD5CA826237BDFC962F716DE4651E84FF973B739289BEB9CBDA55EB0C469C127
              7FD0C085EA0C197427C3050D0000E0707B6E60C7FDF205C7350FB75086237534
              59007EF35F82E2B7ABD7C4BEFBFA1E8CB140B6C90608A1AE366FD127F6F1BF2E
              B08FB92B3FD5A35D49911020F0FB418D5CA85EF79A4232B4CA000000ACB770B9
              F7FE8FAEA28B06B47004471FD2A14DD0BCEC3E5E4B889B8548C38D1863DDA563
              520121E460BBF479D5E4F44DC999F94E9E51D7E6B51A4582C063FD9BB8704057
              DDC66468B501000058873356F0DC090628A47BBFA025D450150EBD764333C5B0
              7F954F94AF9024692BD9261D582C96094CC9D03B800B5F9F3363899D4EC395F1
              AD4695A17E7E9F081F09A65EBB2F099232000080A364E04ECF3DCB879A3DDD48
              C930C47D9F82B8F7935AA9FC5F0899CD8F71C1DAF730C6291F5E21410859689A
              BED4ECCCBB1340BBCE36F21685E97FB58FE9D546CEB7A809A89FD72BCA3787D2
              BEA59EB4011042B96C4169B96FC1EEB4D6AF0300D0641EC45D1F28B1CFFF53C0
              E11AD6E4CCFF24116B584E61BC4392A4AAD68C19104208007C344DF741AC6B0C
              32333780229559874D8BDB2EBDC54F17F4A5285AD74529E9012B1098DB93E39A
              438694D33B17491B004E7EA87E47B741BBF21EF932ED26389D445D05248E7E2D
              4A07D6C512D53BAD9A18A529ABB34E33310D14A5C5803289006006ACD835ACE4
              81C4170056EC28BF5784E97939C5F41EEB35771D82F464EC66120DAB1098D383
              E7A34D862DC691A464000000E4741638F27B7DEB9DBDCEA7A7D4BC1E348C4113
              A380C518802282A62A0014028A6680621C80AC2ED0733AA72DA0610C0D8F7693
              B858242DDD54CA060000B0E5E4F4A630555EB0E878DAB67B3B01D0340D028F14
              CB7CACD9F0F9A8AEC50D2112A9141F7C80697C7142B59EA3659D9C1F8AA2C0BF
              A8C6C23A9CBAEA0DB484AE1EE01476BBBD04E5956ECC7FF4EBF44D0D3A010080
              FADF15609E8BA77CEC9CC410039C8275BA39CFDD7FA72D6557646750D041A89B
              9D0F822018B237A3EB15402272315774D5FC77B975AFA6B5B45947A7F0C520D8
              58565FFEFEBF31B4073885B34BEFDB91B7C713CE29F34A2CDD86917227061178
              A8100B3C67C618A7FC10D3620000009BCDD6C7D26DE84BF609B34759074ECAC8
              B26626C17C04301F8654CBEB1945E0E12E8AC0C5188C533BD19336039C82F514
              FC9ED2F0438E6BE75BED637E6EC87B2BDBA8E11A68FEFBAFEB12357B6CFEA7BE
              7319FD2A4D96FA878B65918BB218277F4D59DA0D00FF4E2F730E993C1B599DBF
              724C7CA80B5D70EE2CEEB60C6EAE83C8078FD42855DB8FF18D3577628CBF63BD
              45B5BE05BB0A1063CFAAB9038F9648422CECC018273555CC88014E61B55A87D2
              FE5ECFD3C54307BA6F7CC14F597467546704255089A32BE79E506AF61E57B8D0
              BDE4ED28766F61BD7FE11E3FE8A80B6C0481393D44211A722573AD4D460D700A
              8661869BAC8E95664F37A7E3DA796EA6FF448A4259ED455B44DCFFB9105F353F
              A2F2E16F30D7344710840AB2CD29ECDE82A0FFF1F23CC844F2C87908CC2DE58B
              7DB99E83070FB62ACB382B06380542288F2D2A7B408B051FB40E9D9AB05D7687
              D3D26D28D92CA348DF7D09E2DE7FD6F29BDE28A418E79362B4F1558C71ABEED4
              B1E7FA43FE270F78F4DD11A09FC0BC5E5C9E93C9AFAAAABAE06E69560D703A8C
              C331D2E2EDFE901A3C32CD79C3A220EDEF9B4F970CCFC8668E7C6C3B701B5F8F
              C8951B0131CEBF4B8D4797CBB29CD255786C4E7EB8E00F953990A50DB253342C
              E81BCFB182BFA6A6E6BCA7BDDB8C014EC76AB5CE347BBA5EA6F1911B4D79DD15
              66C84F2C4CCFD12EB3AF0C905DDF8C120BCDA0D41D00F9D04651D8B142561A8F
              3991BBE02D3552B75896E5C3ADC931B810ACDBDB5CF0F46117A0ECEE91353CD6
              2FE6A2D5C2DADA5A8ED44ED1260D703A08213FC3309720877732A569576131DA
              D3945F1A3217F4D3685F6FC6E4E9E2A058AF996258A04C16000A81A62600D404
              6031A6A9A1A3A2DA743C9E38F1ADA6D655B8298BBD0E2CB62F70B86685288A5B
              D2957F68777BE3BEA78FD82964D8B27D4A343C3E20CAF34D7D712CD6E23D076D
              DE002408210A00F22C164B114551459AA6F94D8CB390B2301E0DD10E8AA24C94
              8645554DC43531D6006AE230C638944824AA01A02E95B972AAB0AE5CDEFF4C95
              2DDB03DCC63F5E5917BFFDBA62BC70E1598B45EDCE00ED0DD69923FA171D6752
              BD98D308B01085C617C685F87B6EF19126E8344006601D2EB9E0F9DAAC8E0A71
              3C044DAF4EA98B56ED3BE3045276FBA60E021F8F5AEA1F2ACCD8ABA72590C30B
              B9F7AD2C7414F73B7046FCF4BF74923EF878CC5CF7A02FABDDADC95D089EBBDE
              2D7316F75F7B2AD669800C22F03CAA9B9DE1D34604E6823E26C7A48787D93CFE
              D9D06980CC23080295ED9E8019708D17D1B687A0D300D941E0791478A8F0AC29
              59A6405627D847CF74DA72BC3FEE9C056409841065B33B65FF7327B2B25CA846
              EBA1F18FE3B677F600590263AC095C8C093CD25526B54C80D85C00452EED3440
              16C1186321DECC061E2D69D5D6AD9150660680B6263A0D906530C6AA100B3B02
              73BAEBDE844A168D0BE5771AA00D8031568468933B30B7F4BC5BB746A2291250
              0C1BEE34401B01639CF0E73ABC0DF3CBCEB9756B246AA41628C6B5AFD3006D88
              23478E885E87253F30BF4F8CD48C46A9DE8941E63FEC34401BA3AAAA4AC8B551
              050D8FF537AC224A4B705F2F8DF0E1FA559D066883D4D4D4F02E5A290A2CECDF
              9C389E9EE2E189A35FBB31C6559D0668A3D4D6D672986FFA79F493A72A35D9D8
              B161FCF3FF8C2136673A74E603B47D58962DA56C397B7C4F1EB41B9154A23455
              43D392693BE3D5E5C3A1732FA0EDC3F3FC11E1D7BF7035CC294918D11304FF30
              1CF89A03234EFDBDB30768272084289BB74BD07BEF0AAFB96820295F100D63A8
              FF9D1FCC03A714C5B6BDFF7D8268A701DA19CE9E23D6587B5F798563F25C5B6B
              CBDBC987BF82F05F6E9184FCBEDDE0F0573CC6387E4AEB34403BC4D96BE4142D
              52BB8C19729DC936F22687D9DB1D289B1B28D3C98D454DD34093E29038B60DC7
              3E79320258FD387A64E74CF2EB40A701DA370E876314387DBF0045B914CBF162
              506456C32A42664B42A3D95A40A6656253ED2B18E373DE08FB7F9C8D8EC3AE33
              657C0000000049454E44AE426082}
          end>
      end
      item
        Name = 'zoom out'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB0000000467414D410000B18E7CFB5193000000206348524D0000870F00008C
              0F0000FD520000814000007D790000E98B00003CE5000019CC733C857700000A
              2F694343504943432050726F66696C65000048C79D96775454D71687CFBD777A
              A1CD30D2197A932E3080F42E201D045118660618CA00C30C4D6C88A840441111
              014590A08001A3A148AC88622128A8600F48105062308AA8A86446D64A7C7979
              EFE5E5F7C7BDDFDA67EF73F7D97B9FB52E00244F1F2E2F059602209927E0077A
              38D3578547D0B1FD0006788001A6003059E9A9BE41EEC140242F37177ABAC809
              FC8BDE0C0148FCBE65E8E94FA783FF4FD2AC54BE0000C85FC4E66C4E3A4BC4F9
              224ECA14A48AED3322A6C6248A194689992F4A50C472628E5BE4A59F7D16D951
              CCEC641E5BC4E29C53D9C96C31F788787B86902362C447C405195C4EA6886F8B
              58334998CC15F15B716C3287990E008A24B60B38AC78119B8898C40F0E7411F1
              720070A4B82F38E60B1670B204E243B9A4A466F3B971F102BA2E4B8F6E6A6DCD
              A07B723293380281A13F9395C8E4B3E92E29C9A94C5E36008B67FE2C19716DE9
              A2225B9A5A5B5A1A9A19997E51A8FFBAF83725EEED22BD0AF8DC3388D6F787ED
              AFFC52EA0060CC8A6AB3EB0F5BCC7E003AB6022077FF0F9BE6210024457D6BBF
              F1C57968E279891708526D8C8D3333338DB81C9691B8A0BFEB7F3AFC0D7DF13D
              23F176BF9787EECA89650A93047471DD58294929423E3D3D95C9E2D00DFF3CC4
              FF38F0AFF3581AC889E5F0393C5144A868CAB8BC3851BB796CAE809BC2A37379
              FFA989FF30EC4F5A9C6B9128F59F0035CA0848DDA002E4E73E80A21001127950
              DCF5DFFBE6830F05E29B17A63AB138F79F05FDFBAE7089F891CE8DFB1CE71218
              4C6709F9198B6BE26B09D08000240115C80315A001748121300356C016380237
              B002F88160100ED602168807C9800F32412ED80C0A4011D805F6824A5003EA41
              236801274007380D2E80CBE03AB809EE800760048C83E76006BC01F310046121
              324481E42155480B3280CC2006640FB9413E5020140E454371100F1242B9D016
              A8082A852AA15AA811FA163A055D80AE4203D03D68149A827E85DEC3084C82A9
              B032AC0D1BC30CD809F68683E135701C9C06E7C0F9F04EB802AE838FC1EDF005
              F83A7C071E819FC3B3084088080D51430C1106E282F82111482CC24736208548
              395287B4205D482F720B1941A69177280C8A82A2A30C51B6284F54088A854A43
              6D4015A32A514751EDA81ED42DD4286A06F5094D462BA10DD036682FF42A741C
              3A135D802E4737A0DBD097D077D0E3E837180C8686D1C158613C31E19804CC3A
              4C31E600A615731E338019C3CC62B15879AC01D60EEB87656205D802EC7EEC31
              EC39EC20761CFB1647C4A9E2CC70EEB8081C0F97872BC735E1CEE2067113B879
              BC145E0B6F83F7C3B3F1D9F8127C3DBE0B7F033F8E9F27481374087684604202
              6133A182D042B844784878452412D589D6C4002297B88958413C4EBC421C25BE
              23C990F4492EA4489290B4937484749E748FF48A4C266B931DC91164017927B9
              917C91FC98FC5682226124E125C196D8285125D12E3128F142122FA925E924B9
              563247B25CF2A4E40DC96929BC94B6948B14536A835495D429A961A959698AB4
              A9B49F74B274B17493F455E94919AC8CB68C9B0C5B265FE6B0CC4599310A42D1
              A0B85058942D947ACA25CA381543D5A17A5113A845D46FA8FDD4195919D965B2
              A1B259B255B267644768084D9BE6454BA295D04ED08668EF97282F715AC259B2
              6349CB92C12573728A728E721CB942B956B93B72EFE5E9F26EF289F2BBE53BE4
              1F29A014F415021432150E2A5C529856A42ADA2AB2140B154F28DE578295F495
              0295D6291D56EA539A555651F6504E55DEAF7C51795A85A6E2A892A052A67256
              654A95A26AAFCA552D533DA7FA8C2E4B77A227D12BE83DF4193525354F35A15A
              AD5ABFDABCBA8E7A887A9E7AABFA230D8206432356A34CA35B63465355D35733
              57B359F3BE165E8BA115AFB54FAB576B4E5B473B4C7B9B7687F6A48E9C8E974E
              8E4EB3CE435DB2AE836E9A6E9DEE6D3D8C1E432F51EF80DE4D7D58DF423F5EBF
              4AFF86016C6069C035386030B014BDD47A296F69DDD2614392A193618661B3E1
              A811CDC8C728CFA8C3E885B1A67184F16EE35EE34F2616264926F5260F4C654C
              5798E6997699FE6AA66FC632AB32BB6D4E367737DF68DE69FE7299C132CEB283
              CBEE5A502C7C2DB659745B7CB4B4B2E45BB6584E59695A455B555B0D33A80C7F
              4631E38A35DADAD97AA3F569EB77369636029B1336BFD81ADA26DA36D94E2ED7
              59CE595EBF7CCC4EDD8E69576B37624FB78FB63F643FE2A0E6C074A87378E2A8
              E1C8766C709C70D2734A703AE6F4C2D9C499EFDCE63CE762E3B2DEE5BC2BE2EA
              E15AE8DAEF26E316E256E9F6D85DDD3DCEBDD97DC6C3C2639DC7794FB4A7B7E7
              6ECF612F652F9657A3D7CC0AAB15EB57F47893BC83BC2BBD9FF8E8FBF07DBA7C
              61DF15BE7B7C1FAED45AC95BD9E107FCBCFCF6F83DF2D7F14FF3FF3E0013E01F
              5015F034D0343037B03788121415D414F426D839B824F841886E8830A43B5432
              3432B431742ECC35AC346C6495F1AAF5ABAE872B8473C33B23B011A1110D11B3
              ABDD56EF5D3D1E6911591039B446674DD69AAB6B15D626AD3D132519C58C3A19
              8D8E0E8B6E8AFEC0F463D6316763BC62AA6366582EAC7DACE76C4776197B8A63
              C729E54CC4DAC596C64EC6D9C5ED899B8A77882F8F9FE6BA702BB92F133C136A
              12E612FD128F242E248525B526E392A3934FF1647889BC9E149594AC94815483
              D482D491349BB4BD69337C6F7E433A94BE26BD534015FD4CF50975855B85A319
              F61955196F3343334F664967F1B2FAB2F5B377644FE4B8E77CBD0EB58EB5AE3B
              572D7773EEE87AA7F5B51BA00D311BBA376A6CCCDF38BEC963D3D1CD84CD899B
              7FC833C92BCD7BBD256C4B57BE72FEA6FCB1AD1E5B9B0B240AF805C3DB6CB7D5
              6C476DE76EEFDF61BE63FF8E4F85ECC26B452645E5451F8A59C5D7BE32FDAAE2
              AB859DB13BFB4B2C4B0EEEC2ECE2ED1ADAEDB0FB68A974694EE9D81EDF3DED65
              F4B2C2B2D77BA3F65E2D5F565EB38FB04FB86FA4C2A7A273BFE6FE5DFB3F54C6
              57DEA972AE6AAD56AADE513D77807D60F0A0E3C1961AE59AA29AF787B887EED6
              7AD4B6D769D7951FC61CCE38FCB43EB4BEF76BC6D78D0D0A0D450D1F8FF08E8C
              1C0D3CDAD368D5D8D8A4D454D20C370B9BA78E451EBBF98DEB379D2D862DB5AD
              B4D6A2E3E0B8F0F8B36FA3BF1D3AE17DA2FB24E364CB775ADF55B751DA0ADBA1
              F6ECF6998EF88E91CEF0CE81532B4E7577D976B57D6FF4FD91D36AA7ABCEC89E
              29394B389B7F76E15CCEB9D9F3A9E7A72FC45D18EB8EEA7E7071D5C5DB3D013D
              FD97BC2F5DB9EC7EF962AF53EFB92B76574E5FB5B97AEA1AE35AC775CBEBED7D
              167D6D3F58FCD0D66FD9DF7EC3EA46E74DEB9B5D03CB07CE0E3A0C5EB8E57AEB
              F26DAFDBD7EFACBC333014327477387278E42EFBEEE4BDA47B2FEF67DC9F7FB0
              E921FA61E123A947E58F951ED7FDA8F763EB88E5C89951D7D1BE27414F1E8CB1
              C69EFF94FED387F1FCA7E4A7E513AA138D936693A7A7DCA76E3E5BFD6CFC79EA
              F3F9E9829FA57FAE7EA1FBE2BB5F1C7FE99B593533FE92FF72E1D7E257F2AF8E
              BC5EF6BA7BD67FF6F19BE437F373856FE5DF1E7DC778D7FB3EECFDC47CE607EC
              878A8F7A1FBB3E797F7AB890BCB0F01BF784F3FB3704291E0000000970485973
              00002E2300002E230178A53F760000036E69545874584D4C3A636F6D2E61646F
              62652E786D7000000000003C3F787061636B657420626567696E3D27EFBBBF27
              2069643D2757354D304D7043656869487A7265537A4E54637A6B633964273F3E
              0D0A3C783A786D706D65746120786D6C6E733A783D2261646F62653A6E733A6D
              6574612F223E3C7264663A52444620786D6C6E733A7264663D22687474703A2F
              2F7777772E77332E6F72672F313939392F30322F32322D7264662D73796E7461
              782D6E7323223E3C7264663A4465736372697074696F6E207264663A61626F75
              743D22757569643A66616635626464352D626133642D313164612D616433312D
              6433336437353138326631622220786D6C6E733A64633D22687474703A2F2F70
              75726C2E6F72672F64632F656C656D656E74732F312E312F223E3C64633A6372
              6561746F723E3C7264663A53657120786D6C6E733A7264663D22687474703A2F
              2F7777772E77332E6F72672F313939392F30322F32322D7264662D73796E7461
              782D6E7323223E3C7264663A6C693E416E746F6E6973205A696F6761733C2F72
              64663A6C693E3C2F7264663A5365713E0D0A0909093C2F64633A63726561746F
              723E3C2F7264663A4465736372697074696F6E3E3C7264663A44657363726970
              74696F6E207264663A61626F75743D22757569643A66616635626464352D6261
              33642D313164612D616433312D6433336437353138326631622220786D6C6E73
              3A657869663D22687474703A2F2F6E732E61646F62652E636F6D2F657869662F
              312E302F223E3C657869663A4461746554696D654F726967696E616C3E323032
              362D30352D32305431393A34343A35362E3631393C2F657869663A4461746554
              696D654F726967696E616C3E3C2F7264663A4465736372697074696F6E3E3C72
              64663A4465736372697074696F6E207264663A61626F75743D22757569643A66
              616635626464352D626133642D313164612D616433312D643333643735313832
              6631622220786D6C6E733A786D703D22687474703A2F2F6E732E61646F62652E
              636F6D2F7861702F312E302F223E3C786D703A437265617465446174653E3230
              32362D30352D32305431393A34343A35362E3631393C2F786D703A4372656174
              65446174653E3C2F7264663A4465736372697074696F6E3E3C2F7264663A5244
              463E3C2F783A786D706D6574613E0D0A3C3F787061636B657420656E643D2777
              273F3EBFB05DAB00000021744558744372656174696F6E2054696D6500323032
              363A30353A32302031393A34343A3536C4096C1900001A5549444154785EED9D
              797C54D5D9C79F7BEEDCB933F7CE929949329305022121ECC8A6885A0BA282BC
              B5158B75A36AADD4A50B2F8AEC626BD52A5AA9DA5A976E2FD256902AAFD88A0B
              45440564512040822C0921C9643299C92C77EE36E7BE7F507CF1B025F7CE96E5
              FB5F9EDF2193CFBD3F9E39E73C67A1344D83AE0042A898619801344D57227B41
              0550D408D0A018B0ECC6C9A4954A2A362DA932A061A4E12402008A42741268B3
              088C254499D8E314CDECC7F1C096A428EC5214A50663DC4E7E4E4F83CA550358
              2C96A194C5311531961B70BC75ACB978780BD36F2CC5F419E9A2EC5EC6E4EE0B
              94D50E9499070A99004C2C500891BF06349C044D498026B443B2BD0992AD87B1
              72784BBB74F0232A190B62C4E5BD83C30D2B4451DC8C318E91FFBEBB935306B0
              582CC34DAE92D938E2BFCD32F4AA56CBE819F94CD9589ACE2B229BA6044D9540
              69DC07D2FEF762892D2B92A0C1514D8A3C958884D6628CA364FBEE484E1880F3
              96DD41A9D2136CE5E5C05D7E4F81B9DF58B2494648469A41DCBD2E1EDFF09C0C
              66EBEB7253ED6BB22C7F40B6EB4E64CD0008219A2FBB608EEA3FF0A473FAAF64
              EBB89BCC94D94A36CB1AD2971F8354FDCEF1C4D657CD9A2A7E5F8846DF21DB74
              07326E00ABD53A8476F759A8C54337D8AF7BCCC45D781345B6C925344584D8FB
              4FB7099FAC48A84969BA140A6C23DB74653266008490992F2CFB0BED1B3CDE36
              757E99B9EFE89C7EF124588C41F4CD0561F9C8B6EA78C3FE6F618C43649BAE48
              DA0D8010B2D9CB47DFA0861A9E77DFFD0F33533A8226DB7425D4C06108FD7166
              9462D8676387B6FFAAAB8F1CD26A00AEA0683205CC5F6D93EE73F2DFBCCF4CEA
              5D19F1F3B5B8FD8D0521DA52382952BF7D37A97715D2620084909B2F1FB7941D
              30FE26C7771E2D20F5EE44E8CFB7C7E59A0FFD89487030C65826F55C27E50670
              3A9DF92A97BF2BEFBBCB8AD921579D3E33D30DD1C428F6FF6284A031ECB8444B
              C30152CF65526A00DEED7D0E398A6E2D98B7398FD47A02A1976F6CD584B6B9E1
              039FFC99D4729594198077B8F7B97EB8D26EAEBCAC94D47A12B10F96C7C5BDEF
              FE257260D37DA4968BA4C400CECA0B57B8EE7DE3BF90C5D923FFE79348D5EBD5
              E8FA655B6387B64DCDF52965C306E0382EE9BEE71FAAB9E2D26ED5CB378AD2B4
              1F422FCE0808817A2FC6D8D8434E23863A69F6D241DB0A97EEC5BD2FFF7498A2
              C150F8F0DE02ABD39340DF7B3D67E73E746700DEDB7F57C17FBF370C397D2652
              4B27588C82EAAF8564D33E2C37EC8EA9FE830A8E34234D95284D16690A210033
              A722AB4343AE528DF156B1A6E2A13693B70A4C05E5409932EB550D27A175F995
              CD6A53EDAC442CFC16A9671B5D06B015956FF2DCF7D645B4A72C234F5369DC07
              D2AED7C3C2F6D594A6CA11C4DA3F54C2C7DFD554B95651143F004400400100F5
              3FFF8405009665597732992C611C052329B3ED0A2D119A801CDEA475CC0C0B3B
              6C2AC7140D263E293DA8AD4720F8EB49E2908A7E8ECF3EFB4C21F56CD26903D8
              7CFD5F73DDB9F21AA674848DD45289D2B41FA4BDFF0CC63F78964316FB3FA550
              E30BAAAA6E353AF58A10F2B03C7F31B215DE05B1D66BB8CBEE8C592FBE23CF94
              DF9F6C9A72DA5E98BE57ACDD74B3288A7B482D5B74CA00B6823E8F3BBFB7FC76
              76E8D53E524B15D2FE0F40D8B2A23ED9B4BF1A87EA5E1404611DC63849B64B05
              0821CA62B17C13398B976A62647CDE6D7F60D8AA8986FA45E7C3BFB0BC2DD1DE
              5A823116492D1B74D8003C6F9F699FB6703137F12703492D1568620482BFBB2E
              A0A9E24AA5A9E6CFA2287E41B64927082193D537E009DA62BB91BFFC3EAFF5C2
              1BD3D271D3C4A8DCF2F31175F170202DCFB1B374DC009EE270E1C37B9C948925
              25C3C4DE5D168C6FFC7D20D11E9884316E22F54C8210F2F1E5E3EEA0F9BC1FDB
              A6CC2F36F71B4736314CE47F9746C5DA0F6F891DDA9EF54E61870CC0BB7D070A
              166D1F88B8BC94D6F0358C21F8CC15AD72B4FD3ED15FBB8AD4B389D56AAD64CA
              C63C6572F7BD2A6FE64B1652374AFB5FEFAB896DFBFB0F2549DA4C6A99E4BC06
              E0075E34C1E21BFCAEF3A6E779523382DA74400D2EBF4A469A32201A8D36937A
              AE9037E6BA0980A5D79D372C2FA2F38A49D910CD0F7893423C9ED16134C9790D
              C0395CB2F757F50C45A5EE3FBFB0F9E570ECDF2F7C126BAC9D466AB988D5E91C
              C47806BC65BFF6E7156CD54452D68D7CE08368F8D57B7F1B0B1E5F406A99E29C
              3D5EC7C0F1AFB8EF7C35A52FBFED77D705621FBD3CBFABBC7C0080447BFB81C8
              E19D95F18DBF5FA589D194D5FCCD83AEB0D3AEE29908A1D4A6964E70D60CC071
              EEFEE6CA719FBBEF5EE320353D6031AAF917965394C5522184428748BDAB60F3
              F80E3BA63F596A193D9D21353DA8A106ADED992B37C702C7BE416A99E0AC1900
              E5E5BFE3BCE5F72979F96ADB31083E3BB51A637C49577EF9000042A8E592F0EA
              397E0048492630B94A29F3A049FD5896BD90D432C1190DC0E5974CB18E9E5E4C
              DB53B39A2BFCCA4DC7E375BBAF9424E91352EB6A608C9B84706B9FC0E3E37725
              8347495917FCE5F7F461BC031693F14C7046038022AEB24D999F92A9DE962555
              4AACFFE80A8C71CEF6F4F5106FD87759EB53DF34342D7D12A66418B083AEB8C0
              6C36A7AE87D9414E3300EFF2DE68BB7A1E50B4F1D149E48D457193B7623ADEF0
              C79C98F64C2518630525A51B236B1FAA21353DD826CFE9C338F29F26E3E9E634
              0340527E85BFFC6E3B19EE2C4AFD0E900F6D5E1FAEFE701DA97517A2D1E8DB89
              6D7F7D473AB8B98DD43A0B6D2F005361A51721D48FD4D2C9D70C60B7DBA77113
              EF899F699B7567695D3E052287765C4FC6BB1BF1B6E6D9D1B58BB728C73E27A5
              4EC35D748BCF5A3632A3CFEC6B6F1A33D667F8CB7F5C786A4C0F91B54BA2264F
              9F2964BCBB123BB27356E4F5070CF771AC17DE8CB0BF6619194F275F19002164
              060A9522ABB1919FDA560FD2DE7FEE8F36D4AE27B5EE0AC6F8B896883F296C79
              D5705FC7F1ED475A799EBF858CA78BAF0C6071BAEE727CE771C3537EE115B3C2
              F1C683D791F1EE4EE4D89E67E21B9E6D4C465B48A95398FB5F5480DCFDA793F1
              74F1FF19C0E69DC1F4BDC050D54BAEDB019A187F0F63DC486A3D8244E43171F7
              3A43CBC0993E17008E365F83104ACB7A04120427D2BF97A2CD55A6C24A52EF14
              C2472F37C94DFB9E20E33D85686BC31F226BE6199E3FE12EF941DC643265644E
              00C189B3798659864D3134F4531A7683D252B34792A41DA4D69340BCFBFEC48E
              3586FA029631333C4C9EF747643C1D9CC8000EDF6DECF06986EAFDF18F5E1694
              607DD6CA9AB942A2ADE985E89B8B0CADFC35155680260993C9783A4000003811
              BE962919466A9D42DAB30EE470206756BB660B8CB1080CB7CEC8BC00453340BB
              8A9208210FA9A51A8410F2D079C53245EBAF6E4A5F7E0CB4ABCF2A8CB121E777
              17D450FDE3B18DBF0B93F1CEC00E9E6232994CC3C978AA410CC30C63AB261A5A
              762DED7B5794FC357F22E33D155114F7C8FBDE356B0656B35B865EED646CEEEF
              90F154832893C96B2A186028D548BBDF529444621719EFC950667E176ED7BFC0
              19390A81B2DA4790F15483685BFE374DC5C3F4E77F00C0ED4D5CAE6F83CE34AA
              187F4EDCBD4EF7A211DA5D065ABC2DED276652BC6FC0DBAE59AF5DC3F8AA48AD
              43280D5F4078C5DD6F46EBF7746AF60F2164AAAAAABA888CE72A34C6C2DE9A9A
              0E67398450B973F8955B5D77AFC927B58ED2F2F0D088103856843116482D5550
              7C7EC991FC05DBFAE9AD012476AC86E8DAA53F8B05EA9F25B5738110A2870E1D
              2A2BC3AE8F905AAE818EEFB05231FF43D53BB73D496A67032164B23A3C51EFE3
              4774CFAE865EB8BEA57DEF7B1330C6695B4647599D05ADDE47F67BF4EEF889AC
              FB4522F2DEF26B6459DE486AE70221440F19312A2EFCE8437D1F9C41E843FF06
              F3C647E7576FDFD2A9594EDEE50D16FE629F5BEFB38DBEB9B02DB2F1C5EB2449
              DA446AA9025149C90EB4FE5DDEB8AD2E8E100A92F15E0028963F8605FD078A22
              4F9985A2282F194F2508ABB2D9C8BA7FA5B9869665597F77B73B83E8662DA1BF
              6F4CDBBD1C329952B332F72C207ED2EC3564B03368529C0200898CF702A00115
              D354036501130B146B4FEBC15B48D8F85CA77AEF249A1831F71AE0CC185D5847
              9939D000E9EB9D77100414D23F5D050070E27E1E63BFA39BA201B61AE95F0150
              80E8142CCF3E0788A24D8A863119EF3814C229307BB784D2343BC5E81B010000
              004E02C6C9B4665704341303D5C067D0660C001959BDD2D5D034CD4531FA6F41
              C1520C349CD43F8CE800883299C39A9220E31D06F12E15003832DE0B8026C58B
              1167A00F9768C7488AFAC9702A4194C9DC8C13FAAFCF43EEBE49007093F19E0E
              428806ACF07A278100009242289EEE1A0B652FAAFC9363E64BB7EBBDA92BFAF6
              2FE3EDEFFEFA5A59963790DAB94008D143060F523447B1A1BA794610DB394AC3
              8BF77EBEE329523A1B08213B5734A0A170F12EDDBDF8F0CA7B5B85EDABAE1645
              7127A9A50A8AF3143FE0F8EEB265D691D7925A87487CF116445E9F3B2FDEDAD0
              E1797238F180A8F2F272DD0F27D3B0AC64AAAE3ED6E1194F9665C7DA2F9EB9DE
              F1BDE5BAB363E0C9096DF1BABD0331C61DFEDCCE42B12C7B73DE8CA7FEC84DB8
              5D57AE520387A0EDC5EFFE3B76FCE02452EBC9F04ECFFCBC5B5FFC253B6C8AEE
              0EB27FD18068221C28C0181BE8A59F1BA4695AAD7C74BBEE8A1C9D5F0E38D272
              0919EFE950B68209C8DD57F7CBD7141100B4443A5F3E00005214E59072F433DD
              930D144501D36F6C24D3BB5A731D4D085D6E2AAC20C31D460D1C02CA64E95485
              550F08002238D2A47FB00A00DC85B73A2DAEC2FF22E33D158BC532DC5C799960
              E46472F9C816418D07DF24E3A906618C93C0DA6A8DEC6963074F66106DFE1919
              EFA9983CA5975A864C36B4CB5ADAB1262A27121F93F154736263086D5E251FDE
              4A6A1D06F12E40CE221742286D8748772528A0679B075FA97B7A5CC349501AAB
              6D18E37A524B350800400AD66F578FEF3134D4C8BBE97997C555F80C19EF6920
              84DCC07225B443FF3A0EA56E3B80D5B9928CA7030400A0AAEA2E71CF3A439B3A
              4C458311A551D31042BA8693DD05BEB0EC4F79B7BE6C689B5D62CB8A901A3AFE
              12194F0727B68661DCA289F1403262EC900BEBD819665BD9884BC9784F22190D
              7C8B291A44863B85B8EB0D7BA636D97EF53D85C5C83AB5E980A12C609FB6844D
              46033975EA772671548E9DEDFCEEB2331FBDDA41A4DA0F011C45BF25E3E9E214
              0344FF267CF227439527CA6C05FBB4259CADB4EAA7A4D613509B6A9EB68E9FA9
              BBF30700207EFE66B3DA7AE435329E2EBEFA634551DC23ED7FDF6D6871080070
              E36FB580064B11424E52EBCEE48DB8F251E78DCF1A7AF9C9483348359BDA2449
              FA94D4D2C5D7FF608A7E5AAEDD6878174AFEECF56EABDBF72119EFAEF0BCF352
              DA53FE03EB9819A4D429125BFF2625B1BC848CA793AF9D168E104216DE21FA9E
              6C30B457100020BCF29EA87CAC7A72AC6EE73652EB6E38FA5F50EB9AB5AAD2E8
              8512CD0FF8B0108FE9AE1FE8E16B1900638C298BED5F6ACB41431D190080BC5B
              5EB0339E92FFB1582C2349AD3BE11C3175217FD95D038CBE7CE9C0064CBB4A32
              3E8F72DA775622D8787F64CDBC946CF470DDF5B72A44D31919CE6403DE5BB684
              1B7FCB6CEBC5B79DF61C3B8BF0E95FEA94D6BA57C978BA39ED0FC7187FA9FA0F
              EC4DB61E21255D142CDDABF09EA26E6702347CAA1B31FC7CEBA8EF18DEB9A336
              1F00B5E18BDDA228EA3F57462767BC310421D4C73E70C236CFCFDE49C9DC7E78
              C52C11CCD6696D1BFFD0A96563B90AE72EEEA789E123454FEB2FA09D4ACB4383
              252178DC99EEDAFF99382D03C0892C702CD9D6B04E3AB22D257F50DECC972CB8
              ADE12DCFA4BB2F450819AA92651B642B28618A877CE87BA2819474A11CFD0C28
              2E6F75365E3E9C2D03C0892CC0589D9E90F7B12386E6B54F25FED1CB01E9D0E6
              DBC25BD7FC8BD4BA02D68AF103194AFB387FCE07BA0F7D38152C8421F4D20DAD
              D1835B4666EB74D53366003891051400EAAEF886675393E70080BFECAE026475
              ADB6F9CABBDC1D028E51DF9A68B6F05B53F5F2010070BC0DD4C06153B65E3E9C
              2B039C84CF2FDE91FFE0E651B4BD50FF1E7202A5F94022FAC6A2FF0DEF5E7F23
              A9E522BCDB7BD032746A89F3E6E70DAD9C3A0BD8BF78A03F1E6C34368ED4C979
              0D8010CAE3BCFD0F143EF485FE02F719906A3642FBDFEE8B686AF2DE78B02123
              B5EFCEC27B8A6EA528F4DB82859FD928ABE3ACD9D228588A6B81472E6889079B
              52D2E9EE0CE735000080CDE9BE9E9BF8E3A76D573F58466A46D0E404089B5F09
              885FAC5B1FFDF2D3591863FD7BD4520842A88FD553FC363FE9A73EFED23B0B8C
              ECEEE9304A02FC3F1FDE1A0F361B1E5676860E19000080F314ADF2DCFBE6154C
              F150DD1B1DCE8674F023685F798FA029E2E644B8E5068CB1FEBD6A064008D9B8
              92AAE7697BE1B4BCDBFF9C9FAA6BF33A8C2A81FFA1216DF190DFD0B98D9DA1C3
              060000E06CF6A8EFC9E32C50C870ADE04C24837538F8C2F5ED14CBFD413E5EBD
              5A92A48CD411CC66F364B66CD46D100F5D9737F3459E49C395F11D262943F3E2
              AAB0100EB848291D74CA000000B6B2613BDDB3568D32B9FB9252CA10F7BE03E2
              9EB71BA5EA7F2164323D140F34BE8631D6BD79850421646618E622933DFF0E00
              EDDBD67137ABEC902B0BD98A1CD9DF9254A079514544680FA6BDA4DE69032084
              5C9CAFBCBA70C9E745A4966A34590071D71A35FAFE6F1238D4C0D1F682B79568
              CB2A0AE31D9224D575A4CF8010420050C8304C15E21C9722137B3DA852A565F4
              8C98F5A29BBD8C6F104531BA8FF24B1F5805FFC201F1787BD0F00514E7A2D306
              80130FD56BEB3B7C57FEBC8FD36E8253519A0E8072E45351DABF21AAD4EFB468
              6284A12CF6268D665B284A8B02458B006002ACF21A56F341127C80551E155484
              D901132876E0E51E539F91C8C88ADD4CA2E124F817F41784485BCA26E3487419
              000000D9ED3E5B41C5179E391B0A8D1C356F040D63D0C40860310AA08AA02555
              000A01C5B040B13640160718D99D930B681843CBFCBE523C1A4E4B9AD26D0000
              006B5EDE400A53D5BE278EE9DE5BD8CBF9D1340DFCF34A6521DA9EF2F1A8A1C9
              8D44385C2BDE3F9B6DFDF5E47A235BCB7A3937144581F789063367B3ABA46614
              4319E0243CCF97A1FCF24D05F33F4DDFD0A01780342C1B4B89014EC2D99D71F7
              5D7F67CC959765A753D043689A530089442225B519435F0124623CEA88AC5DFC
              6A7CC3F3693DDAACA753F4EB005839CED8FAFDFF90D20C70127BC9C0EF234FFF
              5FD8A72D2A33F71D4DCABDA408FFDC229C10E2268CB1EE97981603000058ADD6
              2A73DF51CFF093E78CB70C9B929169CD4C828530602104A6FCFEA49451FC0F96
              A8897894C558DF8E9EB419E0249CDBF7734AC3736DD72CB6F097FE2025DF5BD9
              26196A80F6BFFFB44969D86DF53EFAA523D55FA59DA5F9C152598C47388C3B7F
              4D59DA0D00FF595E661F39750EB2D87F62BB6A6E89DEFB89B20D6E6F82F09A79
              0D6ADDF6A3426BC31D18E32F394F7163E1925D3EC4F25935B77F7E999488866C
              18E34E0D1533628093582C96518CB76219533A6A98F386A7BD94B96B9C30ABFA
              6B71E48D85C7D5863DC7D478F06E5114BF76432AEF296AF62EDDED0503E702A7
              02FF82FE6222127474E602CF8C1AE0242CCB8EA12DB6374CEEBE76DB358B9CEC
              90AB280A65358B9E1171DFFB89D8DAC5E1A410DA8AE36D0B1289C401B2CD4978
              8F2FE07DB83A1F32B178E41CF817960BA5852E774D4D4D87561967C500274108
              E573C595B3B568E07ECBA8E98AF5E2DBECE6BEA3C8661945FAF26310F7FCB351
              F8E8A5228AB53F22465A9FC71807C8766782777983DE47F6BB8DDD11601CFFA2
              8A78BE9D2DA8ABAB3B6FB534AB063815D6661B67F6F49B9B0C1C9E61BFFE8900
              E31D54C0948DC94831473EBA1DE29B7E1F966B370162ED7F975A8FAC9265F9DF
              64BB8EC0E515847CBFACCD832C15C84ED2B264502CCF02DE86868673EEF6CE19
              039C8AC562B9DDE4EE73B126846FA0F3FBA9ECC86BCDEC804B1CA6C24A40BCB1
              11254EB483DAB41FE4839BC4C48ED5B2DA7AD48E9CBE3F26C34DCB65593ED491
              3506E783737ADA7D8F1D7200CA6E8DACE5A1C15107932C6A6C6C8C93DA4972D2
              00A78210F2B22C7B21B279A6529A7605162303E882F2A0C93758630A07B2B4BB
              C446711E13C57240D166000A81965400920A6031AA258347C464DBB19872FC0B
              2DD974C04999F926305B3FC0A186D5A2286E49D7FA43DEE989153E7698A750CA
              A6ED75D1F2F0D08820B40DC2D1E81937FCE6BC014810421400E49BCDE6628AA2
              8A354DF3D2ACBD8832B36E0D31368AA2684AC36232A9C43431DA0249E510C638
              A8284A3D0034E9192BEB8573B804EFE375D66C77705B9FFA4653ECFBDF2EC54B
              979E3659D4E50CD0D5E0EC79A2F78963AC91BB198D821311687D7A6250987573
              2169825E036400CEE6907DCB1AB3DA2BC4B120B43D3FAD2952B7F76B3B90B29B
              9B7A08422C626E9E5B94B1AF9E33816C1E70DDF34691AD74F0FEAFC54FFDA197
              F421C4A2A6A6FB0BB39A6E696711B8EF7CB5D25E3AE4DD93B15E0364908420A0
              A63919DE6D4460F255D1B6290F8EB6BABD73A0D7009927914850D9CE04ECD0AB
              3D88B1CE855E036487842020FFDCA2D38664990259ECC05F72BBDD9AE7F956EF
              28204B2084282B6F97BD4F1ECFCA746132D20CAD4F4DDCDE9B01B204C6584BC4
              A3AC7F5E1F99D43201E25C00AA5CDE6B802C8231C689583BE79F5FD6A1D26D2A
              A14C2C0063517A0D906530C6C9443464F32FE867B808D559B478B0A0D7003900
              C6584D44DA9CFE85E5E72CDDA6124D958062B950AF0172048CB1E275D93C2D8B
              2BCF5ABA4D25C9702350AC636FAF017288C3870F8B1E9BB9C0BFB82AAD378603
              00A8F53B31C8C23F7A0D9063D4D5D5255C56CAD7F2D090949D887226E29FAE08
              0BA1E6B5BD06C8411A1A1A0407A316FB970E69578EA5E7FC68E5C8A74E8C715D
              AF017294C6C6C63816DA7E1079FBD15A4D4E6DDF30F6FE6FA288CBBB117AD703
              E43E1CC79553D6BCDD858FD4F0A95854A2B6D543DB8B3376C6EAABC7406F2D20
              F71104E170E2A73F72B42C285352910902BF1C0342C3FEB1277FEECD005D0484
              1065F594043C77AFF6988A8791F279D13086E607BC601A36AD38FAD9EB5F2D10
              ED354017C33E60EC7ACBC06F5C669BBAD0DAD1E3EDE4439F40E8959BA544C1A0
              BE70E81301631C3BA9F51AA00B62AF18374D0B37AE64477E9BB68EFB9ECDE4E9
              0794D509147DA2B0A8691A68520C94A39FE1E8DB8F840127DF8A1CDE793BF97B
              A0D7005D1B9BCD361EEC853F0255BD08CBB15250654EC349844C664563B84640
              F44AB1ADF1398CF1596F84FD3F01440E44EB9324EF0000000049454E44AE4260
              82}
          end>
      end
      item
        Name = 'zoom selection'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB0000000467414D410000B18E7CFB5193000000206348524D0000870F00008C
              0F0000FD520000814000007D790000E98B00003CE5000019CC733C857700000A
              2F694343504943432050726F66696C65000048C79D96775454D71687CFBD777A
              A1CD30D2197A932E3080F42E201D045118660618CA00C30C4D6C88A840441111
              014590A08001A3A148AC88622128A8600F48105062308AA8A86446D64A7C7979
              EFE5E5F7C7BDDFDA67EF73F7D97B9FB52E00244F1F2E2F059602209927E0077A
              38D3578547D0B1FD0006788001A6003059E9A9BE41EEC140242F37177ABAC809
              FC8BDE0C0148FCBE65E8E94FA783FF4FD2AC54BE0000C85FC4E66C4E3A4BC4F9
              224ECA14A48AED3322A6C6248A194689992F4A50C472628E5BE4A59F7D16D951
              CCEC641E5BC4E29C53D9C96C31F788787B86902362C447C405195C4EA6886F8B
              58334998CC15F15B716C3287990E008A24B60B38AC78119B8898C40F0E7411F1
              720070A4B82F38E60B1670B204E243B9A4A466F3B971F102BA2E4B8F6E6A6DCD
              A07B723293380281A13F9395C8E4B3E92E29C9A94C5E36008B67FE2C19716DE9
              A2225B9A5A5B5A1A9A19997E51A8FFBAF83725EEED22BD0AF8DC3388D6F787ED
              AFFC52EA0060CC8A6AB3EB0F5BCC7E003AB6022077FF0F9BE6210024457D6BBF
              F1C57968E279891708526D8C8D3333338DB81C9691B8A0BFEB7F3AFC0D7DF13D
              23F176BF9787EECA89650A93047471DD58294929423E3D3D95C9E2D00DFF3CC4
              FF38F0AFF3581AC889E5F0393C5144A868CAB8BC3851BB796CAE809BC2A37379
              FFA989FF30EC4F5A9C6B9128F59F0035CA0848DDA002E4E73E80A21001127950
              DCF5DFFBE6830F05E29B17A63AB138F79F05FDFBAE7089F891CE8DFB1CE71218
              4C6709F9198B6BE26B09D08000240115C80315A001748121300356C016380237
              B002F88160100ED602168807C9800F32412ED80C0A4011D805F6824A5003EA41
              236801274007380D2E80CBE03AB809EE800760048C83E76006BC01F310046121
              324481E42155480B3280CC2006640FB9413E5020140E454371100F1242B9D016
              A8082A852AA15AA811FA163A055D80AE4203D03D68149A827E85DEC3084C82A9
              B032AC0D1BC30CD809F68683E135701C9C06E7C0F9F04EB802AE838FC1EDF005
              F83A7C071E819FC3B3084088080D51430C1106E282F82111482CC24736208548
              395287B4205D482F720B1941A69177280C8A82A2A30C51B6284F54088A854A43
              6D4015A32A514751EDA81ED42DD4286A06F5094D462BA10DD036682FF42A741C
              3A135D802E4737A0DBD097D077D0E3E837180C8686D1C158613C31E19804CC3A
              4C31E600A615731E338019C3CC62B15879AC01D60EEB87656205D802EC7EEC31
              EC39EC20761CFB1647C4A9E2CC70EEB8081C0F97872BC735E1CEE2067113B879
              BC145E0B6F83F7C3B3F1D9F8127C3DBE0B7F033F8E9F27481374087684604202
              6133A182D042B844784878452412D589D6C4002297B88958413C4EBC421C25BE
              23C990F4492EA4489290B4937484749E748FF48A4C266B931DC91164017927B9
              917C91FC98FC5682226124E125C196D8285125D12E3128F142122FA925E924B9
              563247B25CF2A4E40DC96929BC94B6948B14536A835495D429A961A959698AB4
              A9B49F74B274B17493F455E94919AC8CB68C9B0C5B265FE6B0CC4599310A42D1
              A0B85058942D947ACA25CA381543D5A17A5113A845D46FA8FDD4195919D965B2
              A1B259B255B267644768084D9BE6454BA295D04ED08668EF97282F715AC259B2
              6349CB92C12573728A728E721CB942B956B93B72EFE5E9F26EF289F2BBE53BE4
              1F29A014F415021432150E2A5C529856A42ADA2AB2140B154F28DE578295F495
              0295D6291D56EA539A555651F6504E55DEAF7C51795A85A6E2A892A052A67256
              654A95A26AAFCA552D533DA7FA8C2E4B77A227D12BE83DF4193525354F35A15A
              AD5ABFDABCBA8E7A887A9E7AABFA230D8206432356A34CA35B63465355D35733
              57B359F3BE165E8BA115AFB54FAB576B4E5B473B4C7B9B7687F6A48E9C8E974E
              8E4EB3CE435DB2AE836E9A6E9DEE6D3D8C1E432F51EF80DE4D7D58DF423F5EBF
              4AFF86016C6069C035386030B014BDD47A296F69DDD2614392A193618661B3E1
              A811CDC8C728CFA8C3E885B1A67184F16EE35EE34F2616264926F5260F4C654C
              5798E6997699FE6AA66FC632AB32BB6D4E367737DF68DE69FE7299C132CEB283
              CBEE5A502C7C2DB659745B7CB4B4B2E45BB6584E59695A455B555B0D33A80C7F
              4631E38A35DADAD97AA3F569EB77369636029B1336BFD81ADA26DA36D94E2ED7
              59CE595EBF7CCC4EDD8E69576B37624FB78FB63F643FE2A0E6C074A87378E2A8
              E1C8766C709C70D2734A703AE6F4C2D9C499EFDCE63CE762E3B2DEE5BC2BE2EA
              E15AE8DAEF26E316E256E9F6D85DDD3DCEBDD97DC6C3C2639DC7794FB4A7B7E7
              6ECF612F652F9657A3D7CC0AAB15EB57F47893BC83BC2BBD9FF8E8FBF07DBA7C
              61DF15BE7B7C1FAED45AC95BD9E107FCBCFCF6F83DF2D7F14FF3FF3E0013E01F
              5015F034D0343037B03788121415D414F426D839B824F841886E8830A43B5432
              3432B431742ECC35AC346C6495F1AAF5ABAE872B8473C33B23B011A1110D11B3
              ABDD56EF5D3D1E6911591039B446674DD69AAB6B15D626AD3D132519C58C3A19
              8D8E0E8B6E8AFEC0F463D6316763BC62AA6366582EAC7DACE76C4776197B8A63
              C729E54CC4DAC596C64EC6D9C5ED899B8A77882F8F9FE6BA702BB92F133C136A
              12E612FD128F242E248525B526E392A3934FF1647889BC9E149594AC94815483
              D482D491349BB4BD69337C6F7E433A94BE26BD534015FD4CF50975855B85A319
              F61955196F3343334F664967F1B2FAB2F5B377644FE4B8E77CBD0EB58EB5AE3B
              572D7773EEE87AA7F5B51BA00D311BBA376A6CCCDF38BEC963D3D1CD84CD899B
              7FC833C92BCD7BBD256C4B57BE72FEA6FCB1AD1E5B9B0B240AF805C3DB6CB7D5
              6C476DE76EEFDF61BE63FF8E4F85ECC26B452645E5451F8A59C5D7BE32FDAAE2
              AB859DB13BFB4B2C4B0EEEC2ECE2ED1ADAEDB0FB68A974694EE9D81EDF3DED65
              F4B2C2B2D77BA3F65E2D5F565EB38FB04FB86FA4C2A7A273BFE6FE5DFB3F54C6
              57DEA972AE6AAD56AADE513D77807D60F0A0E3C1961AE59AA29AF787B887EED6
              7AD4B6D769D7951FC61CCE38FCB43EB4BEF76BC6D78D0D0A0D450D1F8FF08E8C
              1C0D3CDAD368D5D8D8A4D454D20C370B9BA78E451EBBF98DEB379D2D862DB5AD
              B4D6A2E3E0B8F0F8B36FA3BF1D3AE17DA2FB24E364CB775ADF55B751DA0ADBA1
              F6ECF6998EF88E91CEF0CE81532B4E7577D976B57D6FF4FD91D36AA7ABCEC89E
              29394B389B7F76E15CCEB9D9F3A9E7A72FC45D18EB8EEA7E7071D5C5DB3D013D
              FD97BC2F5DB9EC7EF962AF53EFB92B76574E5FB5B97AEA1AE35AC775CBEBED7D
              167D6D3F58FCD0D66FD9DF7EC3EA46E74DEB9B5D03CB07CE0E3A0C5EB8E57AEB
              F26DAFDBD7EFACBC333014327477387278E42EFBEEE4BDA47B2FEF67DC9F7FB0
              E921FA61E123A947E58F951ED7FDA8F763EB88E5C89951D7D1BE27414F1E8CB1
              C69EFF94FED387F1FCA7E4A7E513AA138D936693A7A7DCA76E3E5BFD6CFC79EA
              F3F9E9829FA57FAE7EA1FBE2BB5F1C7FE99B593533FE92FF72E1D7E257F2AF8E
              BC5EF6BA7BD67FF6F19BE437F373856FE5DF1E7DC778D7FB3EECFDC47CE607EC
              878A8F7A1FBB3E797F7AB890BCB0F01BF784F3FB3704291E0000000970485973
              00002E2300002E230178A53F760000036E69545874584D4C3A636F6D2E61646F
              62652E786D7000000000003C3F787061636B657420626567696E3D27EFBBBF27
              2069643D2757354D304D7043656869487A7265537A4E54637A6B633964273F3E
              0D0A3C783A786D706D65746120786D6C6E733A783D2261646F62653A6E733A6D
              6574612F223E3C7264663A52444620786D6C6E733A7264663D22687474703A2F
              2F7777772E77332E6F72672F313939392F30322F32322D7264662D73796E7461
              782D6E7323223E3C7264663A4465736372697074696F6E207264663A61626F75
              743D22757569643A66616635626464352D626133642D313164612D616433312D
              6433336437353138326631622220786D6C6E733A64633D22687474703A2F2F70
              75726C2E6F72672F64632F656C656D656E74732F312E312F223E3C64633A6372
              6561746F723E3C7264663A53657120786D6C6E733A7264663D22687474703A2F
              2F7777772E77332E6F72672F313939392F30322F32322D7264662D73796E7461
              782D6E7323223E3C7264663A6C693E416E746F6E6973205A696F6761733C2F72
              64663A6C693E3C2F7264663A5365713E0D0A0909093C2F64633A63726561746F
              723E3C2F7264663A4465736372697074696F6E3E3C7264663A44657363726970
              74696F6E207264663A61626F75743D22757569643A66616635626464352D6261
              33642D313164612D616433312D6433336437353138326631622220786D6C6E73
              3A657869663D22687474703A2F2F6E732E61646F62652E636F6D2F657869662F
              312E302F223E3C657869663A4461746554696D654F726967696E616C3E323032
              362D30352D32305431393A34343A35362E3631393C2F657869663A4461746554
              696D654F726967696E616C3E3C2F7264663A4465736372697074696F6E3E3C72
              64663A4465736372697074696F6E207264663A61626F75743D22757569643A66
              616635626464352D626133642D313164612D616433312D643333643735313832
              6631622220786D6C6E733A786D703D22687474703A2F2F6E732E61646F62652E
              636F6D2F7861702F312E302F223E3C786D703A437265617465446174653E3230
              32362D30352D32305431393A34343A35362E3631393C2F786D703A4372656174
              65446174653E3C2F7264663A4465736372697074696F6E3E3C2F7264663A5244
              463E3C2F783A786D706D6574613E0D0A3C3F787061636B657420656E643D2777
              273F3EBFB05DAB00000021744558744372656174696F6E2054696D6500323032
              363A30353A32302031393A34343A3536C4096C1900001F2849444154785EED9D
              797C54D5D9C79F7366EE32F7CE9299493259088140089B20288AA2A5A22848AD
              5BA568B56AAD54C5F6A52AB288A2756941516BADD6B5F6556A0B5AA44A2B56A8
              226E8820C8BE27842493C96426B3DCB9739773DE3F30BCC94D8624B325817C3F
              9FFB479EE7DCC9CD9C5FCE3DE739E73907514AA13780312E62186690C9642AC7
              B6BCC180D028A050044471115DB7205DB5525D6380124C898E0100216CD2C1C4
              CAC0F00164E68E2213B38B447D5FE8B2B44555D53D849026E3EF39D5403D5500
              3CCF8F40BC7D2A66F8E924DA70265B745A3D33E04CC4948C76229B8731BBFA03
              B2D800B122206C0630738030367E0C50A203556340A526D09B6A416F3848D483
              5F34C5F77D82F4889F6021E77D12AC7E5D96E50D849088F1FE939D1E25009EE7
              4F333B8B679390F7467EC4C50DFCD86B7299D2334DA69C4263D1B440B538A835
              3B21BEEB3F91D817AFEB40E1308D879E888502AB08216163F993911E2100C153
              7A33D2E28BB9F289204CBC3D8F1D70A6B14856D04375206F7B2F1A5DF7070558
              CB5B4AEDDEBF2B8AB2D658EE64A2DB0480313689A5A7DFA579772F715CF53BC5
              32EE5A16B11663B16E23BEFF5388EF78FF68ECCB3758AAC93F95C2E1F78D654E
              06B22E008BC532DCE42A5940A381E9B62B1F330B675D8B8C657A12549521F2E1
              D246E9B3D7639A1EBF2A1EF06D3496E9CD644D00186356CC2FFD8BA960D878EB
              D479A56CFFB13DBAE28D103902E177E60795431B7744AB775D46080918CBF446
              322E008CB1D5563676BA16A87ED675DB3F58A6DF2893B14C6F42F31D84C0AB37
              8411C33D1339B0E977BD7DE4905101087985172160FE6A9D34CB217E7F166BF4
              F766E46F5691A695F303263E7F52A86AD336A3BFB7901101608C5D62D9B845DC
              A0F1D7DAAF7834CFE83F9908BC765354D9F3B13716F20F238428467F4F27ED02
              70381CB99A90BB25E7478F1771C32F6E1B993909A17298787F334AA20C372E56
              5FBDDBE8EFC9A45500A2CBF3076C2FBC3E6FEE861CA3EF5420F0D28C062A35CE
              09EEFEEC35A3AFA79236018876D74EE7CF97D9D8F2F3FB197DA71291B54F47E5
              ED1FFC25B47BFD2CA3AF2792160138CACF7ADD79C7CA1F60DE714AFEE71B89EF
              58A385D73CFE65E4C0C6A93D3DA49CB2000441D05DB7FF4363079F7752F5F253
              45ADDD058117AEF149BE2A0F2124B52F3983A4D449B3F51BBA317FD176D257F9
              6D610A8741FE83DBF32C0E770CFFF8AD1E1BFB48BA05103D03B7E4FDFA3F23B1
              A3C06CF46512228741F3EE05BD762751AAB74534EF3E9584EA30D5E2882AB209
              610CC00A1AB6D82976F6A38CA78233178DB09A3D1560CE2B0364CEAE5629D1A1
              E1E9C9755AEDDE99B148F05DA3BFBB494A00D6C2B2F5EE59EF9E6D729766E5DB
              546B76427CCB5B4169D30A4435258439DBC76AF0E8075453F6AAAAEA05801000
              A800A07D770B07001CC7712E5DD78B197BDE68C45A2FA4B1C0B9D8EED12D675C
              C37323A70A4CE130C36FCA0C5AC321F03F39491E3E7880FDABAFBE528DFEEEA4
              CB02B0160CFCBBF396659732FD46598DBE74A2D6EE82F8F67FF9A36B9F11306F
              FB573C50F3BCA6695FA61A7AC518BB39513C075BF36F8548C3A5C2F9B7442CE7
              DC9C63CE1D682C9A761A9FBF6ABBBC77FD75B22C7F6BF475175D128035AFE4B7
              8E1F3F7D1337E29202A32F5DC477AD05E98BD7ABF4DA5D3B48A0F2054992DE23
              84E8C672E900638C789EFF3E76142DA272687CCE8DAF305CC50529F58B3AC2BB
              A0AC31D6D4504C08918DBEEEA0D3021045DB0DB6690B160A17FC7288D1970EA8
              1C02FF7357FAA8262F536BF7BC26CBF25663994C8231365B0A062D36F1D619E2
              C4591ECB593332D271A37258A97F68546534E8CBC8F7D8553A2F00775130FFC1
              6F1DC8CC195D2913F9E0717FF4A33FF9624DBE4984905AA33F9B608C0BC4B271
              379BC49C3BAD53E615B103C6198BA44CE89F8BC2F2DE8F7F1239B0A9DB3B859D
              1280E82AD89D77DFA62158C849EB1C3E2504FC4F5DD8A0849B66C9DEBDCB8DFE
              EEC462B19433A5673C6176F5BF38E7861779A33F559AFE3A6B4F64E3DF7E1E8F
              C737187DD9A443018843CE3E972F18F681E3DA6745A32F15B4DADD9AFFE98B15
              4CD541E170B8CEE8EF29E49C71E5B940E26F39A63F5D68CA2932BA53A2EE1E8F
              2E45A3591D461BE9500082DDA9787E57C52094BE7F7E69C34BC1C87F9FFF2C52
              B3779AD1D713B1381C4319F7A0776D3F7C6830577181D19D34CAEEB5E1E01B77
              FC31E23F3ADFE8CB1627ECF1DA878C7FD975CB1B69ADFCC6E7AEF4453E79695E
              6FA97C00805853D3EED0C1CDE5D18FFEB49CCAE1B4CDF9B3432FB4999C453760
              8CD3DBB47481842D8020B806B2E5E3BE71DDF6B6DDE84B062287A9774119423C
              3F580A040E18FDBD05ABBBE0A0FDAA25FDF8B15731465F3268816ADAF8D4E40D
              11DF91EF197DD920610B807372DF77FCE44F69A97CADF108F89F99BA831032A1
              37573E008014A89F105C71971700D2D212989DFD103B74D2008EE3CE32FAB241
              BB0210728BA758C65E5564B2A5673557F0E56B8F462BB74D8EC7E39F197DBD0D
              4248AD146C28F1FD76FC16DD7FD8E84E0A71E2ED258C67D042A33D1BB42B0050
              E5E5D629F3D212EAADBFBF428D0C1C3B9810D2637BFAC910ADDE797EC313DF4F
              292CDD0C533C12B8A1179ECEB26CFA7A989DA48D0044A76786F592B9804CA98F
              4E422BEF8B9A3D83AF22EB5EED1161CF74420851B11E9F115AF5C01EA32F19AC
              17DD55C2D873971AED99A68D0040575E1627DE66339ABB8A5AF535280736AC09
              EEF8F83DA3EF64211C0EAF8E6DFCEBFBF17D1B1A8DBEAE62B2E58139BFDC8331
              1E60F465925602B0D96CD3840B6E8FB69766DD551A9E9E02A1035F5F6DB49F6C
              441BEB6687572DFC423DF28DD1D56584B37F5260291D9DD5EFAC554D13C6F294
              38F1CEFC96B66408ADBA3F6C76974C31DA4F56228736CF0CBD754FCA7D1CCB59
              D761E2DDF3B8D19E498EC70130C6ACC5991FF43CB23FA5145DADB10A02CF5FB9
              315CBDE7EC967684908858FE163073893B179AA65325FA1EA5F4F85011213408
              B1E20FC06C4E3C3B4708A172781DA5F478860E426802E26DE3009FA03923B48A
              CAA18F29A5BE6613426834E26D179CF0BEB8E4219A32B7A5C95E72DAAF8549B3
              1E13C65F9FD2BC4174FD0BBEC83F1FF875341A5D66F46582E302109CEE598EAB
              9E78C272E63529FD010DBF9F128CECFD6C0421A4A6A51D21C401C385F36F7C29
              610025F0F67C590D1C3D9D527ABC6385101AC2388BB73AAFFE6DC2E70AAE7E4C
              516A774FA2947EDA6C43085DCE979DF5967DD29D090517FCD762BF52B3E33C4A
              E9F1640E84D004B670E8DA9C690BDA9DF6547D8720B06A11A594B61188AD64F8
              01D72FDF2B33D9926F44D523DF40F0F5DBFE113EB23D2BAF82E302B0960CFFC8
              F5F36513CDF9E5C6329D46A9FC1A9AFE367B45F8F096E9461F42883389CE86FE
              8F57251C5ED63DF7235F6CFB9AF38D0210465CBCC133EBED844189C6950B434D
              FFF9FDE594D28F9A6D08A1CB5D573EFCA663F2EC842D5ACD92EF37C40F7F3D9A
              527A5CAC08A173EDDFBBF53DF78C279DAD4BFF3F87EEB0B52F80DC7EB70853EE
              7D4A9CF0B3943AD1DEF903E458A8D19AA985302DC170ACF9F720135B914AE503
              00489FBC54ABD4EE5C6CB4671ACC8A26004858D18940AC40BF5B3F9816C20DD5
              AF84DE9E9B50E09D4598F0B3A8D96CCE4A4C00C3B1BD7946F223A7A4A45AB57A
              1BA8F57BBE8DC7E35F1B7D9906F1360C0082D1DE1198B7530048F86A49062CBA
              EE8E7DFD764A710FFE8C6BDC4C8EE717467B2638D602D80B6EE44E9B96D27C7F
              F4939724D55FD53DD39ABAAAB75811DC69A816A70090D66636D658FB7CF89DFB
              525AF96BCE1F0C342E5D64B46702442905C1E10A7A1E3DE040A684FDB30EF12E
              1828C59AFC39849076FFF8447D80D8AE75105CFD4880EABAAED4ECB453551ED5
              B20F0000E0BCE857AF37FDF78FD7B325A737B4B437C30F3E774DF0C33F5C6FB4
              DBCFB9FEF3F8E14DC31027B679A678E5E65CC725773F187CFF89875ADA114213
              1027AE650B2AC2C864665CD3973AB8FEA7B72C92B00FD08CB570C85F9D37BF7A
              2D53D2FABEAEE05B3CDE1FADDA594108F11B7DE9042184DC62C9F05D79F3BE48
              D8C9EA88F8FE4F21BC72FE6BA1839B6F36FA9A492400F9E046A87BF68A4FA91C
              6EEE388629A5ADF2E91042230020D1962CB6EFEE6935EA8063F71501403F00A8
              36FABE83A7941E6C694008399BFB1326C1BEAEF0DEF5154CFEA096453A1400CF
              F3A759C65EB5DE79C38B49E74A86FEF9605368ED3357288A72BC639B0930C330
              23B98A0B526A06E33B3F90E3DE3D7F36DA8D1035CE684D5E6879C9FB3E01B360
              DF4B29ADF9EE6A934C4929DDD1C26FBCF6B457F970ECBE1A4AE9C676EE69BE5A
              55FE77F7049AFDC0DA8EC6F6AE6FF5BCF1CA2DC65BDA20CBF2B7CACE0F589A42
              279E1F718983B1BAAE30DAD30DE204617ACE158FBE219CF7F3A4DB7FDF2363C3
              D1DAFDC527CA844508E5208B7D8D8915DAF4D67539BC86C89139467B77832DF6
              D74C9C38D668D7A526208A34CA686F8935BF74837BF69A09266772D9F29AEF00
              34BEF0A3FF468EEE9B64F4A51324E4F77FCEF9D3576E67CBC61B7D9DC63BA750
              8F46C209032EA722BC3DF7C78E4BE7FDAF38F1B6A4D2E7A8AE41FDC241E168D0
              9F96453989C00833A5484818F3E810B57A2B60D7806E5FDFDED350228D5F29BB
              FE1332DA3B0B32990171568A31EEF2F0B62B60D0E4E12647F27BF16ADEBD4063
              4DFF35DAFB802AA572734A4121C633540680E42BA71360A22A36C4241F0C536B
              77C594A6BA5EBB4D5AA620846880B044B5B8D1D569CC85156686618A8DF67482
              911EB78129A9D714000090C6CA28C6B8C3B12A42C86E169D2B1857C96AE38539
              F13E63F99E00166C4B8DCFCAB84A569B2DD60F8D65DB0371E21122251ABD760C
              7697F208218FD19E4E10CFF3B4F0C9E3B3A15DC6B7E4BC40B472DB104248BB41
              9A6610421C622DA1A2B91FB7525BE4CB3741DAB4FCCF8ABFFA672DED3D01B3B3
              DF5AFBC499938451538FDB347F15789FFBD109E300CD588BCADF77CD5C7E89D9
              93DC1C8BFCCD3B105C76DB2C291279CEE84B17589C34FB6DA3B12BD078140140
              A7DA39CCF00A5B380C5A5EC2A81F188BF528C43197B77EDE9197188B2484028A
              502D856901330788B3251D4CEA0C58FAE80F571A8D5D81CA21B6B30238D5E8B0
              89E800C40A40016776180808271FAE020038763E4F6A9F719242815852E95F01
              20C0A6342CCF3E011899CC2A25C468EF3C08933488FDA404519AD2080B880E84
              E8196D5D31989808A4305401134B0020F17ABD53184AA913316D22DF9D86C423
              40899EFC30A21360646683548D19ED9D068B4E2D99C518A702341E2DC2420A7D
              B85813C1F1B0D7684E271899D93A124BFEF83CECEAAF0380CB686F0FA22966A2
              48D0F2A29A0C5AC8F77D63D99E00C200548DB57A5EADF188B158BB608C4D4054
              31952D757429103DD1045B3A40B6C2F23FDB6F78F1A6644FEA0AAF7E24DAF4C1
              933F5414659DD1D71284900BB1962DD8CCB7FE46282144662B08A9CFE81F9A0C
              650F55F2554B4E3F04D07A8304A24A8428F20973FA31C636A1705075FEC22D49
              F7E283CBEE6890362DBF4496E5CD465FBAC0BA12DDA137B53B9DDE29CCFD468B
              8C3DBF43F5504A1B495C2AD5A28D05AD2E2958D4132B1F00E0E0A252598B060A
              8DCFDC51E50300300C53C1974FECF232B596A847BFC18AA2541AEDE904EB117F
              0D8D3626DD0B648A8603E22CA74C16506731F3D68BB811531C467B57204D5E06
              00D292819C084C29DDAB1CDE94F4B4A529B70C48A87E82D17EAA83AC79E76257
              FFA4474754950180C6082149FF737606ACAAEA01F5F05749071B1042C00C3833
              94EDACD69E0E950213CDF9838DE64EA3F90E0032F3195D0F08DF05704224549B
              FC60150084B3AE77F0CEFC1306F511422ECC099566D1E96D796121A7A6A76EA7
              9E33F926B75974D6B67966963F61A789E7F9D3D8F2F3A5547626570E7D216951
              FF3B467BBA41945210F3FB6FCDBDE7A351C9E6B49168001A964CD81FA9AF4A38
              ED8510E2102706FB2F3ED42A11237EF82BF0BD76EBAB5AE0E82D2DED3D0126AF
              ECDD823B57FEA0E5FE8024D20047160E3FE16CA0B578F0EDB6C9F73C6B39FBFA
              84653AA2F1994BBDA13D1BCE228454197DE9E4586288895DAE1CFCD2E8EB3458
              740276143A31C627DC441A9B590DB316687921330FA0CA45A805C6FBBA0BAA29
              0200B47A5EB3ABC458AC0D084CB3D9619393AE7C4A74506B7658335DF9D02C80
              B8BF6A9376F4DB0E17759C889C6B9F75F2CEFCA78CF68ED0834781C42393C1CC
              28DF4D2AB5DA441921749DD996B7C76CCFDF97F0129D3B1042ADEEC3ACF0689B
              72860B0B8EB46F5A8531760127149BECC9AFE3502B3701581CD94B0FC718E78B
              FD476ECD9BFBD909FF833BC27B5F793816F4E6B5D7734D9418D29204D9C19759
              CFB8FA2DD78C2713BE506B1F9B105503D58329A5C73769303B3C4B6CDFBB758E
              7DE2CCD6855B5075EF4002940894D236CF0BDF2D08299CBD7A525712436C0503
              57E5CC5CF143A670A8D1D5699ADEBC3310F9F2CDC9D9C8B3C4706CFD5A3D95A3
              3E3D94DA26179633AF61ADA5A3CE33DA538432C5233593E882449739B734D64E
              962FE5078E6B53B6E58558BEE5292369410FFB2E4BA5F20100E42D2B6DD9A87C
              68160000009143EF69B5BBDBE4D07505DBB4FB393DECCBFEAEDFAC4892C9F2C5
              665E0180A413628CD8CBCF9CEDF8D1E3ED6FBDDA49E27B3F06B017FED168CF14
              2D04107E53FAECCF29CD3C21D602B669F70BD67E15BF32FA3209663804005D8F
              659898B4AE65D06AF72CB58CBF21A5CF93BF79A74E6B38F477A33D531C7F5859
              96BF8DEFFAD095D2E2100010C65FCF03854518E3366150A2CAAC52B313125DBA
              EF607BD3CA88EA2A254A0C125D7AB006B5491EA504A8A6B629DBEA3EA9510480
              13CE8547B7AC6AF58CD2F635C622000090336AF2A38E19CFA454F97AA80EE27B
              D637C6E3F1CF8DBE4CD16AB368C1EEFA8DF3E6D7EEE6864E6AAF223A0D893480
              6FF1B95BA30D35C7F3A31142769390F30AE2AC09834E5453543D5CFF20A5B4D5
              7131668BB58650B06013D3E6154528A5254BAB2654DE6EDFDFD28E314698B7D5
              02A566C0A6B6AAA6947A96548F3C7AA735E192682CD8969AF89C0AA39DC602BC
              168B1CCFDF1745C779FC59335638A62F4DA9131DF9CF53F1F067AF5E17AB3BF4
              0FA32F53B41200C618F3A25D2E58529DF27B31B8ECF6B07264C74591CACD1B8D
              BE930DFBC0D3F73A672E2F4FF54089BA7B0A88148D64352ADAAAC9228410C45B
              FFADD5EF4BA923030090F393E76D8CBBF87F799E1F6DF49D4C38464D5D209E7F
              EBA0542B3FBE7B1D31398BBB1C47499536EFAC98BFE6EED0DB73D3727093F3D6
              372BB0C99495E14C77207A4AEF17C6FF64B6E59C1BDB7C8F5D45FAFC2F956A43
              E51B467BA669F3E08490FD9A77F776BDE190D19514798BB6ABA2BBF0A413013E
              6DAA0B33E23CCB982B92DE59A519AD6E3768D55BB7C9B29CFA7EB35DA4DD1343
              30C625B621E76E74FFCFFB29756A9A09BE3E5306D632ADF1A3574EB86CACB720
              B88A06503978A87069BDD19514F50F0C8B4BFEA38EF622A899A64D0B00C75A81
              237A63F57BF1431BD3F2403937BCC893C6EA77DD936E3B0F639CDC94630F015B
              F38A99A2E11F172C4EB4ED50D7500F7F0548C859D11D950F895A0038D60A3016
              873BE079EC504ADBC7B524FAC94BBEF8810D3706BF7CFBDF465F6FC03278FC10
              06D14F73EF5A9B6BF4250391821078717A4378DF17A38D5BEB668B765B0038D6
              0AA800E8D6E8BA67D2D3CE018078FEAD79D8E25C612D28EB756708D8C75C7601
              CB8B5FA6ABF2010048B41134DF417377553E9CA8056846CC2DFA3AF7DE0D634C
              B6FCB4CDD3AB75BB63E195F7FD33B86DCD0CA3AF2722BA3CFBF811538B1DD73D
              9B30889502C4BB708837EAAF496D1C99241D0A00639C237806EECE7F606BF213
              DCED10DFF31134BD392B4435FD8EA8BF3A2B73DF5D4574175E8F10FE63DE82AF
              ACC8624FD85AA60A8947A9EFE1D3EBA3FEDAB474BABB4287020000B03A5C570B
              17DCB9D47AC9BDA5465F2A502506D286977DF2D6F7D684F77F3E931072C2B87C
              B6C0189758DC45ABC549BF2A10CFBB252F95EC9E4EA3C6C0FBD0690D517F5DCA
              C3CAAED02901000008EEC2E5EE3BDEB990291AD1A934B0AE10DFF709342DBB5D
              A2AABC2116AC9F4E08493E572D0530C656A1B8E259932D7F5ACE4DAFE5A6EBD8
              BC4EA3C5C1FBC0F0C668C0EB36BA3245A705000020586DE1822547394038E5B9
              82F6D0FD95C4FFFCD54D88135E518EEE58118FC7B3328FC0B2EC455CE9981B21
              1AB832E7861744260347C6771A5D81BA85154129E84B7EEFBE2ED02501000058
              4B476E76CD5C3EC6ECEA6F74A50D79FBFB207FBBBA26BEE3DF189BCD0F447D35
              7F2784249DBC620463CC320C73B6D9967B3300BDDC32EE3A8D1B3E399F1BDC43
              F25B7415EAEE1B1C929AFC6DA6D4D34D97058031760A05653BF2EFFF26A3FBD7
              010050450279CBDB5AF8C3DFC748A05A30D9F256ABE1FAE58890AFE3F1786567
              FA0CF8D8D93FF90CC35460C17E1E36735783162FE7C75E13B19C7D9D8729188A
              10D3E5C544998768E05D30281A6DF2275C43990EBA2C0038F6A57AACFD4FDB92
              3BF7D38C8BA0256AED6E500F7D2EC777AD0BAB559B792A8718C4DB6AA989AB47
              8886019964003003D1444AB45C884B05403411E70D0E7283CE45DC90896E73C9
              689CCA8ADD6C42890EDEF9032529D498B6609C91A4040000806DB6026BDEE0AD
              EEBBD6E5A772CE402A504280CA21207218409381EA1A00C280180E106705CCDB
              2195EC9C9E002504EAE7F58F47C3C18C3453490B0000C09293330411B4A360F1
              91AEAFC7EBA3D3504AC13BB79F22859BD23E1E4D29B8110B06F7CA77CFE61A9E
              BCA84A0FA72D62DC87018410781657B382D596D625EC906A0BD08C288AA538B7
              6C7DDEBCCF333734E8032003CBC6D2228066049B23EABAF56F0C5B7E7EF7740A
              4E116AEFCA83582C9696B999945E0146E468D81E5AB5F08DE8BA6733BAB5D9A9
              4EE1933EB00842DB95CE4990D616A0195BF1909F62F7C0DFD8A6DD57CAF66F73
              E24A1F69C23BA790C4A4A899109274256644000000168BA582ED3FE629F1A2BB
              C6F323A76425AC994D8814042205C09C3BD0E8CA2ADE7B8BB55834CC11925C46
              4FC604D08CE02A78085132C77AE9425E3CEF6769796F75377AA01A9AFEF6AB5A
              B57A9BC5F3E87E7BBA5FA55DA5EEDE7E8A1C0D09C99C359C7101C077CBCB6CA3
              A7DE8579DB2FAD17CF29660ADA24DBF40A48532D04DF9E5BAD556E3A2C3554DF
              4C08D92FB88B6AF2EFDF528039B15BC5ED9D571A8F850356424897868A591140
              333CCF8F613C831F67FA8D19E998BED483D89432D0B286E6DD4B422B171CD5AA
              BF3DA245FDB7C9B2FC6D4BBFE82EACF32CDAE68114F6054E07DEF903E558C86F
              4F747A6B7B645500CD701C778689B7AE34BBFADBAC97DEE7E0865F8C10EED656
              B45DE49D1FC622AB16067529F0258936CE8FC562BB8D659A11DD053ECF833B72
              211B8B474E80774199D42FDFE9DAB3674FA75619778B009AC118E70A45E5B369
              D877373FE62AD572CE8D36B6FF1863B1AC12DFFF29C8DFFEAB46FAE4C542C4D9
              1E96430DCF1242122690B644747AFC9E8777B9523B232075BCF70D8EE6DAB8BC
              CACACA0E674BBB55002DE1ACD671AC7BC01CDD77F01ADBD58B7D8C67681E537A
              4656267394C39B20BAFE4F4165EF7AC09CED6FF18643CB154549EA283C21272F
              50F0C8DE1CE8A609B266EAEF1F1AC9E1C1535D5D2D197D2DE931026809CFF337
              995D25E7502938DD943B40E346FF90E5064DB09BF3CB018BA98D2849AC09B4DA
              5DA0EC5B2FC7BE5EA1680D876DD851F0AA1EAC7D5A5194039D5963D01182C3DD
              54F0D8013BE0EE9D23AB7F6058D8CEE88535353551A3AF991E298096608C3D1C
              C79D85ADEEA988D20B891C1A64CA2BF39B0B8651267F086772155B91E036234E
              006462011006AAAB00BA0A440E53DD7F48D61B8F44D4A35BA95EBBDB8158B116
              58CB5A12A85E21CBF217995A7F283ADC91FCC70E8A08A72D6C9F14F50F8E0849
              52E350120EB79BF0DBE3056004638C00209765D922845011A5D463E26C8588E5
              5C1433568490095122EBBA1AA172B81E74F50021C4AFAA6A1500D42633564E16
              C1EE943CBFADB4747707B7E189EFD5467E7A793FB268519B6051AF13406F43B0
              E5C89EC547B8EEDCFF92C442D0B0F402BF34F3BA7CA308FA04900504AB5D2978
              BCA65B7B8524E287C667A7D5862AB7B7CA40EADEB6E914418A84D8BA3985597B
              F5B407B6BAC179FBCA426BBF61BB5AD95BFED047E690226173EDDDF9DDDADC9A
              1C85E0BAE58D725BBFE11F34DBFA0490456292846BEFCA72B69101734185C93A
              E5DEB11697E72EE81340F689C562A8BB5B026EC4256ECC58E6409F00BA879824
              61EF9CC23643B26C81791B88136EB25972DC97F58D02BA098C31B28836C5B3E4
              68B7840BF5501D343C71C1A6BE16A09B2084D05834CC79E79628465F36C08213
              4053CAFA04D08D1042482CD22478E795766AEA369D203307C0F06A9F00BA1942
              881E0B07ACDEF903529E84EA2A34EACFEB13400F8010A2C5428D0EEF82B2134E
              DDA613AAC5017142A04F003D044288EA715ADDF50BCB134EDDA6133D580388B3
              6FEF13400FE2E0C183B2DBCAE679175664FC2C65AD6A330145FA479F007A1895
              959531A70515D43F303C6D3BA2B447F4F3D78352A06E559F007A20D5D5D5929D
              D18ABC8B8637A94732B37FB47AE8730721A4B24F003D949A9A9A28911A7F165A
              FDE85EAAA4B76F18F9F0F7612CE4CC80BEF5003D1F4110CA9025675BFEC37BC4
              742C2AD11AABA0F1856B3647AA769C017D73013D1F49920EC67EF50B7BFDFC52
              351D2D81EF913340AADE7566F3CF7D2D402F01638C2CEE629FFBB6156E73D148
              A3BB43282150778F07CC23A71585BF7AEBF802D13E01F4326C83CE5CC30FF9DE
              F9D6A90B2C9DDDDE4E39F019045EBE2E1ECB1BDA1F0E7C26114222CDBE3E01F4
              426C83C74DA3C19A65DCE8CB4D96713FB69ADD0300591C804CC7261629A540E3
              11500F7F45C2AB1F0E02D1DF0D1DDC7C93F173A04F00BD1BABD53A1E6CF9BF00
              4D3B9B28917EA02902253AC66656A58C5003D8B44C6EACF9032124E189B0FF07
              3438105796DAD3D60000000049454E44AE426082}
          end>
      end
      item
        Name = 'zoom all'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB0000000467414D410000B18E7CFB5193000000206348524D0000870F00008C
              0F0000FD520000814000007D790000E98B00003CE5000019CC733C857700000A
              2F694343504943432050726F66696C65000048C79D96775454D71687CFBD777A
              A1CD30D2197A932E3080F42E201D045118660618CA00C30C4D6C88A840441111
              014590A08001A3A148AC88622128A8600F48105062308AA8A86446D64A7C7979
              EFE5E5F7C7BDDFDA67EF73F7D97B9FB52E00244F1F2E2F059602209927E0077A
              38D3578547D0B1FD0006788001A6003059E9A9BE41EEC140242F37177ABAC809
              FC8BDE0C0148FCBE65E8E94FA783FF4FD2AC54BE0000C85FC4E66C4E3A4BC4F9
              224ECA14A48AED3322A6C6248A194689992F4A50C472628E5BE4A59F7D16D951
              CCEC641E5BC4E29C53D9C96C31F788787B86902362C447C405195C4EA6886F8B
              58334998CC15F15B716C3287990E008A24B60B38AC78119B8898C40F0E7411F1
              720070A4B82F38E60B1670B204E243B9A4A466F3B971F102BA2E4B8F6E6A6DCD
              A07B723293380281A13F9395C8E4B3E92E29C9A94C5E36008B67FE2C19716DE9
              A2225B9A5A5B5A1A9A19997E51A8FFBAF83725EEED22BD0AF8DC3388D6F787ED
              AFFC52EA0060CC8A6AB3EB0F5BCC7E003AB6022077FF0F9BE6210024457D6BBF
              F1C57968E279891708526D8C8D3333338DB81C9691B8A0BFEB7F3AFC0D7DF13D
              23F176BF9787EECA89650A93047471DD58294929423E3D3D95C9E2D00DFF3CC4
              FF38F0AFF3581AC889E5F0393C5144A868CAB8BC3851BB796CAE809BC2A37379
              FFA989FF30EC4F5A9C6B9128F59F0035CA0848DDA002E4E73E80A21001127950
              DCF5DFFBE6830F05E29B17A63AB138F79F05FDFBAE7089F891CE8DFB1CE71218
              4C6709F9198B6BE26B09D08000240115C80315A001748121300356C016380237
              B002F88160100ED602168807C9800F32412ED80C0A4011D805F6824A5003EA41
              236801274007380D2E80CBE03AB809EE800760048C83E76006BC01F310046121
              324481E42155480B3280CC2006640FB9413E5020140E454371100F1242B9D016
              A8082A852AA15AA811FA163A055D80AE4203D03D68149A827E85DEC3084C82A9
              B032AC0D1BC30CD809F68683E135701C9C06E7C0F9F04EB802AE838FC1EDF005
              F83A7C071E819FC3B3084088080D51430C1106E282F82111482CC24736208548
              395287B4205D482F720B1941A69177280C8A82A2A30C51B6284F54088A854A43
              6D4015A32A514751EDA81ED42DD4286A06F5094D462BA10DD036682FF42A741C
              3A135D802E4737A0DBD097D077D0E3E837180C8686D1C158613C31E19804CC3A
              4C31E600A615731E338019C3CC62B15879AC01D60EEB87656205D802EC7EEC31
              EC39EC20761CFB1647C4A9E2CC70EEB8081C0F97872BC735E1CEE2067113B879
              BC145E0B6F83F7C3B3F1D9F8127C3DBE0B7F033F8E9F27481374087684604202
              6133A182D042B844784878452412D589D6C4002297B88958413C4EBC421C25BE
              23C990F4492EA4489290B4937484749E748FF48A4C266B931DC91164017927B9
              917C91FC98FC5682226124E125C196D8285125D12E3128F142122FA925E924B9
              563247B25CF2A4E40DC96929BC94B6948B14536A835495D429A961A959698AB4
              A9B49F74B274B17493F455E94919AC8CB68C9B0C5B265FE6B0CC4599310A42D1
              A0B85058942D947ACA25CA381543D5A17A5113A845D46FA8FDD4195919D965B2
              A1B259B255B267644768084D9BE6454BA295D04ED08668EF97282F715AC259B2
              6349CB92C12573728A728E721CB942B956B93B72EFE5E9F26EF289F2BBE53BE4
              1F29A014F415021432150E2A5C529856A42ADA2AB2140B154F28DE578295F495
              0295D6291D56EA539A555651F6504E55DEAF7C51795A85A6E2A892A052A67256
              654A95A26AAFCA552D533DA7FA8C2E4B77A227D12BE83DF4193525354F35A15A
              AD5ABFDABCBA8E7A887A9E7AABFA230D8206432356A34CA35B63465355D35733
              57B359F3BE165E8BA115AFB54FAB576B4E5B473B4C7B9B7687F6A48E9C8E974E
              8E4EB3CE435DB2AE836E9A6E9DEE6D3D8C1E432F51EF80DE4D7D58DF423F5EBF
              4AFF86016C6069C035386030B014BDD47A296F69DDD2614392A193618661B3E1
              A811CDC8C728CFA8C3E885B1A67184F16EE35EE34F2616264926F5260F4C654C
              5798E6997699FE6AA66FC632AB32BB6D4E367737DF68DE69FE7299C132CEB283
              CBEE5A502C7C2DB659745B7CB4B4B2E45BB6584E59695A455B555B0D33A80C7F
              4631E38A35DADAD97AA3F569EB77369636029B1336BFD81ADA26DA36D94E2ED7
              59CE595EBF7CCC4EDD8E69576B37624FB78FB63F643FE2A0E6C074A87378E2A8
              E1C8766C709C70D2734A703AE6F4C2D9C499EFDCE63CE762E3B2DEE5BC2BE2EA
              E15AE8DAEF26E316E256E9F6D85DDD3DCEBDD97DC6C3C2639DC7794FB4A7B7E7
              6ECF612F652F9657A3D7CC0AAB15EB57F47893BC83BC2BBD9FF8E8FBF07DBA7C
              61DF15BE7B7C1FAED45AC95BD9E107FCBCFCF6F83DF2D7F14FF3FF3E0013E01F
              5015F034D0343037B03788121415D414F426D839B824F841886E8830A43B5432
              3432B431742ECC35AC346C6495F1AAF5ABAE872B8473C33B23B011A1110D11B3
              ABDD56EF5D3D1E6911591039B446674DD69AAB6B15D626AD3D132519C58C3A19
              8D8E0E8B6E8AFEC0F463D6316763BC62AA6366582EAC7DACE76C4776197B8A63
              C729E54CC4DAC596C64EC6D9C5ED899B8A77882F8F9FE6BA702BB92F133C136A
              12E612FD128F242E248525B526E392A3934FF1647889BC9E149594AC94815483
              D482D491349BB4BD69337C6F7E433A94BE26BD534015FD4CF50975855B85A319
              F61955196F3343334F664967F1B2FAB2F5B377644FE4B8E77CBD0EB58EB5AE3B
              572D7773EEE87AA7F5B51BA00D311BBA376A6CCCDF38BEC963D3D1CD84CD899B
              7FC833C92BCD7BBD256C4B57BE72FEA6FCB1AD1E5B9B0B240AF805C3DB6CB7D5
              6C476DE76EEFDF61BE63FF8E4F85ECC26B452645E5451F8A59C5D7BE32FDAAE2
              AB859DB13BFB4B2C4B0EEEC2ECE2ED1ADAEDB0FB68A974694EE9D81EDF3DED65
              F4B2C2B2D77BA3F65E2D5F565EB38FB04FB86FA4C2A7A273BFE6FE5DFB3F54C6
              57DEA972AE6AAD56AADE513D77807D60F0A0E3C1961AE59AA29AF787B887EED6
              7AD4B6D769D7951FC61CCE38FCB43EB4BEF76BC6D78D0D0A0D450D1F8FF08E8C
              1C0D3CDAD368D5D8D8A4D454D20C370B9BA78E451EBBF98DEB379D2D862DB5AD
              B4D6A2E3E0B8F0F8B36FA3BF1D3AE17DA2FB24E364CB775ADF55B751DA0ADBA1
              F6ECF6998EF88E91CEF0CE81532B4E7577D976B57D6FF4FD91D36AA7ABCEC89E
              29394B389B7F76E15CCEB9D9F3A9E7A72FC45D18EB8EEA7E7071D5C5DB3D013D
              FD97BC2F5DB9EC7EF962AF53EFB92B76574E5FB5B97AEA1AE35AC775CBEBED7D
              167D6D3F58FCD0D66FD9DF7EC3EA46E74DEB9B5D03CB07CE0E3A0C5EB8E57AEB
              F26DAFDBD7EFACBC333014327477387278E42EFBEEE4BDA47B2FEF67DC9F7FB0
              E921FA61E123A947E58F951ED7FDA8F763EB88E5C89951D7D1BE27414F1E8CB1
              C69EFF94FED387F1FCA7E4A7E513AA138D936693A7A7DCA76E3E5BFD6CFC79EA
              F3F9E9829FA57FAE7EA1FBE2BB5F1C7FE99B593533FE92FF72E1D7E257F2AF8E
              BC5EF6BA7BD67FF6F19BE437F373856FE5DF1E7DC778D7FB3EECFDC47CE607EC
              878A8F7A1FBB3E797F7AB890BCB0F01BF784F3FB3704291E0000000970485973
              00002E2300002E230178A53F760000036E69545874584D4C3A636F6D2E61646F
              62652E786D7000000000003C3F787061636B657420626567696E3D27EFBBBF27
              2069643D2757354D304D7043656869487A7265537A4E54637A6B633964273F3E
              0D0A3C783A786D706D65746120786D6C6E733A783D2261646F62653A6E733A6D
              6574612F223E3C7264663A52444620786D6C6E733A7264663D22687474703A2F
              2F7777772E77332E6F72672F313939392F30322F32322D7264662D73796E7461
              782D6E7323223E3C7264663A4465736372697074696F6E207264663A61626F75
              743D22757569643A66616635626464352D626133642D313164612D616433312D
              6433336437353138326631622220786D6C6E733A64633D22687474703A2F2F70
              75726C2E6F72672F64632F656C656D656E74732F312E312F223E3C64633A6372
              6561746F723E3C7264663A53657120786D6C6E733A7264663D22687474703A2F
              2F7777772E77332E6F72672F313939392F30322F32322D7264662D73796E7461
              782D6E7323223E3C7264663A6C693E416E746F6E6973205A696F6761733C2F72
              64663A6C693E3C2F7264663A5365713E0D0A0909093C2F64633A63726561746F
              723E3C2F7264663A4465736372697074696F6E3E3C7264663A44657363726970
              74696F6E207264663A61626F75743D22757569643A66616635626464352D6261
              33642D313164612D616433312D6433336437353138326631622220786D6C6E73
              3A657869663D22687474703A2F2F6E732E61646F62652E636F6D2F657869662F
              312E302F223E3C657869663A4461746554696D654F726967696E616C3E323032
              362D30352D32305431393A34343A35362E3631393C2F657869663A4461746554
              696D654F726967696E616C3E3C2F7264663A4465736372697074696F6E3E3C72
              64663A4465736372697074696F6E207264663A61626F75743D22757569643A66
              616635626464352D626133642D313164612D616433312D643333643735313832
              6631622220786D6C6E733A786D703D22687474703A2F2F6E732E61646F62652E
              636F6D2F7861702F312E302F223E3C786D703A437265617465446174653E3230
              32362D30352D32305431393A34343A35362E3631393C2F786D703A4372656174
              65446174653E3C2F7264663A4465736372697074696F6E3E3C2F7264663A5244
              463E3C2F783A786D706D6574613E0D0A3C3F787061636B657420656E643D2777
              273F3EBFB05DAB00000021744558744372656174696F6E2054696D6500323032
              363A30353A32302031393A34343A3536C4096C1900001ACD49444154785EED9D
              7B7814D5DDC77F7376666777F696DDCDEEE606E19210EE3701F142554005A9AD
              E20BA2D5AAAFAFBE5A5AAB288280526BC5E2A55AB555ABB5F6516B0B5AA5625F
              51A18A880A287742C23510B2D9249BDDECEEECCEF5CCFB0786070E419299BD05
              F2791EFEE0F73D49F6C97C73E65C7EBF73284DD3A03B80102A6118A6BFC964AA
              440E5F0550D470D0A004B0E4C1AA6AA554D9AEA90A031A461A561100501432A9
              60320BC0582214CD1EA14C4C35E69BBF5285E46659966B30C66DE4CF39DBA0F2
              D500168B650865714E458C6526E65BC6984B8635317DC6504CAF116ECA116068
              4F6FA0AC0EA0CC36A0100D40B34021447E1BD0B00A9A9C022DD9066A5B10D496
              FD58DEFF559BB8E7734A4D8431E20A3EC4D1FAD705415887314E905F7FA69357
              06B0582CC36877E9DD3816BAC932E4B216CBE819854CF91893A9A0986C9A1634
              4504B9611788D51F27525FBDAE8206073531F6642A165981318E93EDCF44F2C2
              005CA0FC164A1197B295170177D19D3E739F316493ACA0C61A41D8B692E7D73C
              2781D9FAB614ACFD872449ABC976671239330042C8642B1F394709ED7EDC35FD
              B79275EC7566CA6C259BE50C71EF1720EEFCF048EAEB37CC9A22FC34198F7F48
              B63913C8BA01AC56EB6093A7D7028D8FCC745CBD84E6C65D47916DF2094D1620
              F1C953ADC9F5AFA714559C2E469A37906DBA3359330042C86CF397FFD5543468
              BC7DEAFC7273EFD179FDE049B09080F87B0F44A5031B76F2F5D557628C23649B
              EE48C60D8010B23BFA8D9EA944EA9FF7DCF14F335336DC44B6E94E28CDFB21F2
              EA8D718A619F4DECDBF4DBEE3E73C8A801385FF1640A98BFD927CE76D92E9E6D
              26F5EE8CB065056E7BF78188C9E29F183BB4691BA977173262008490C7D66FEC
              62B6FFF8EB9C573DEA23F53389C86B37F352CD67A1542C3C08632C917ABE9376
              03B85CAE42852BDC5CF05F4F94B0832F3B7965E60C4413E238F4EBE1498D61C7
              A69AEA77937A3E935603D83C81E790B3F806DFBC7505A47636107979568B966C
              9D1BDDBDFE3552CB57D266009BD3B3CBFD3F6F3ACC9513CA48ED6C22B1FA195E
              D8F1D15F63BBD7CE26B57C242D0670558E7BDDFDB3777F882CAEB3F22F9F44DC
              B94A89AF7AE2EBC4BE0D53F37D49D9B001388E533D77FE5331575C78468DF28D
              2207AB21F2D28CE664F3A100C6D8D82F3983181AA439CA066EF02FDE817B1EFE
              C930C583C0FFAB1D3EABCB9B42D7BE9DB76B1FBA7B005BA0EF66DF3D1F0F45AE
              229AD4320916E2A0846A410DEEC252FDB68412DA23E35823D21491D224C14421
              0460E61464756AC85DA631812A962E1962A7035540FBFA014567D7AB1A56A1E5
              994B1B9560EDEDA944F47D52CF35BA0C602FEEB7D63BFBFD734DDEF2ACFC36E5
              865D206E7E3B9ADCB49CD214298658C76772F4C8479A22D5CAB21C02801800C8
              00A07CF7252C00B02CCB7A54552D659CBE1194D93E494B45CE47CE806A3D6786
              851D3A95638A07113F2933282D0720FCBB89C2E08A3ECE8D1B37CAA49E4BBA6C
              007B51DF7FB86F7DF30AA66CB89DD4D2891CAC0671C7BFC3FCEA67396471FC5B
              8C34BCA028CAD746975E11425ED6663B0FD9FDB741A2E50A6EC2AD09EB79B714
              D0857DC9A669A7F585E93B84DAB5D70B82B09DD47245970C60F7F57ACC75ED33
              37B3432E2F22B5742156AF86E457AF1F5283D53B71A4EEA56432B91263AC92ED
              D2014288B2582C172357C9624D888D2FB8E9CF0C5B7589A171D1E9082DE8D79A
              6A6B29C5180BA4960B3A6D009BCD71A363DA8245DC25BF18406AE940136210FE
              E3D5CD9A22BC29076B5E1304612BD926932084686B51FFA5268B7D96EDA2D901
              EBB8591919B869425C6A7A78781D1F6DCEC8EFB1AB74DE00DE92A8FF57DB5D14
              CD929261121F3D11E63F7DB139D5D63C11631C24F56C82102AB2F51B7B8BC956
              F073FB94F925E63E63C9268689FD6B715CA8FDEC27897D9B723E28EC94016C9E
              A2DDBE859B0620AE20AD7BF81AC6107E7A528B146F9B2D846A97917A2EB15AAD
              954CF9394FD29EDE9715DCF8270BA91BA5ED6FB36B121BFEFE3FA228AE23B56C
              725A03D8069C7BBEA568D047AEEB9EB7919A1194E06E25FCCC6512D2E4FEF178
              BC91D4F3858273AE3E1FB0F8B66BE633C5A68212523644E37D0135C9F3599D46
              939CD6009CD32D057E7B88A1A8F4FDF127D7BD1C4DFCE785F58986DA69A4968F
              585DAE818CB7FFFB8E1F3D5CC1565D42CABA9176AF8E47DFF8D91F12E1230F90
              5AB6F8DE11AF73C0F8573CB7BE91D687DFFAC7AB9B139FBF3CBFBB3C7C008054
              5BDBEED8FE6F2BF94F5F5CA609F1B4EDF99B074E7298DC25372284D2DBB57481
              53F6001CE7E96BAE1CBBC573C73B4E52D30316E25A68413F8AB2582A9291C83E
              52EF2ED8BD45FB9DD31F2FB38C9ECE909A1E9448BDD6FAF4A5EB12CD877F406A
              D9E0943D002A28FCD0F59317D3F2F095D6C3107E76EA4E8CF105DDF9E1030024
              234D174497CF0901405A7A02DA5D4699074EECC3B2EC3852CB061D1A802B2C9D
              621D3DBDC4E4484F3657F495EB8EF075DB2E1545713DA9753730C6C164B4A557
              F363E337ABE183A4AC0BDB4577F66202FD1791F16CD0A101401696D9A7CC4FCB
              526FD3835572A2EFE80A8C71DE8EF4F5C0D7EF9AD0F2E4C58696A5DB614A8702
              3B70D248B3D99CBE11662739C90036776096FDF27940998CCF4E62EF2EE4E940
              C574BCE6D5BC58F64C27186319A9E2ACD88A876A484D0FF6C9737A31CEC2A7C8
              78A639C900A04AAFD82EBAC34186BB8A7CE81B90F6AD5B15DDF9D94A523B5388
              C7E31FA436FCED4371CFBA5652EB2A26870F687F650021D487D432C909B30087
              C331CD32F117AF3AA62CF09FD04A07C1393E48A552C7E68F7DFAF471731C37E2
              C456DD17A4AA6D3B6A6A36030038FB8FF9C075ED335730BD4692CDBA446AC3DF
              70ECD317EEE70F6CCE5A4F7082016C1E7FAD6FD1964A643536F88FAD78302EEE
              F86046BCBE76557B6CE8C0819328DAF43E76968827B6EE7E50220F204476EED8
              597D211CDD3F2875548CDBE4BDE713C3BBA4C17BFD5A2A993CB967CE10C70C80
              10325BDDFE68E0377B0D95E82AAD8720F2C2D51BE2F535E71E1F1F3A70E0248D
              363F919ABD7ED4F1F1EE08BD77758DF9C3F92DED06000070F61A760F3771F612
              6EFC0D86F60DF8B52F3527FEF5D03D3CCFBF496A99E098D32C2EF76DCEAB1E33
              BCE4177DFDF628DFB0E76A327EA6133BBCFD697ECDB30D6ABC8994BA84B9EFB9
              3EE4E93B9D8C678A630640F6C00CA6F74843EE95EABE014DE03FC61837905A87
              483C5091BA6EF10FE414F9E94F26155B226C5B69280D9CE9351270BCF10A8450
              46F21148284DD3002114B0F51EBEC5376F9DA17758F48D3B82FCA6E5578AA2F8
              0DA975F40A30EDF9182C9F2CC69A89CDEF69A2225AC5A94B29B5EF048053BC02
              DAB15AADB8F877CD867AD2F8CA5F87DB3E7E669624499F905ABAA1344D038EE3
              26D926DEB5C2316D91EE2D5FB97E1B4497FDF2A3F89E8D97931A7C8F01D8FF2C
              F96CC7E68D179FD83ABF1872DEA4BDD284FBFA77C600B6C2D27B9C572D59623D
              E71ADDBDA91CAC86D617A7BFCD371D9E416AE90601002067D14DECB069BA1F3E
              0000FFF9CB49397C2867DB9AF942AA35F842FCBD8586327F697F056862723219
              CF04080000A7A23F624A87925A9710B7AF0429DA9C37D9AEB902632C00C3AD94
              0F6F21A54E43991830B98B55849097D4D20D4208794D05251265D2BFBB29EEFD
              024CEE5ECB30C6869C7FA6A0440E3D96F8F48F5132DE15D84153689AA68791F1
              7483188619CA565D6228ED5ADCF59120866AFE42C6CF560441D82EEDFAC8AC19
              C866B70CB9DCC5D83D5791F17483289A0ED0BEFE86BA1A71DBFBB29C4A6D26E3
              673394D9B619B7E94F70464E3F5056C770329E6E90C95E78315D32547FFF0F00
              B82DC8E57B1974B65104FE3961DB4ADD4923264F39687C6BC64FCC441462CA29
              CE4DC63B8D5CBF1590A74FCEF3DBF30D29D1BA51AAFE3846C63B0B65A28162ED
              1A428823B574824011069B5CFACFE25542B5A0A5DAFE43C67B804352DDB78692
              6A98C0400100F43F9C4E80B02C3928467FB58F1CAC4E496D8DDDF698B44C8131
              568042494DD1BFF9491757D10CC39492F1748228557480497F95376EADE31142
              6132DE0300C5DA0EE3A4FE034591B7DC425154808CA7138415C96C24EF5F6EAC
              314992A47FB87B26834C8D5A4AFFD8D8E4087088A6D393997B0A906DE2DDEF90
              C1AEA0893C0500FAFBB933180DA884A618D8E7A259A05847460FDE42C94F9F33
              B477AF0931738F013AC6685A0F65E64003642C3DEB3420A090FEE52A0080A3F7
              F318FB1E67281A60AB91F1150005C89486F4ECEF0151265AD63026E39D874238
              0D663F23A134CDD00C0BB00A18AB19ED5D119898041898AA80C98C01202BD92B
              DD0D4DD3DC14A33FC5128B09D0B0AA7F1AD10910459BA35A67D29D4E01B2B915
              00C8E86A55774513F912C41918C3A5DA3012E321329C4E10459B1B714AFFF579
              C8D35B05000F193FDB41089900CB362347EAA8C9089FE93D164481693F4EE85F
              C731970EB3D034DD9B8CF7001C65F71A78B70228C16A51D3B443643C9D2055E2
              77AA6D9D4BE2ED08BA6C848D71FA33BE6BD5DD6018A6CA527951FBC195BA908F
              6C419224D591F17482D444B841E35B753B9529190C146B9D42C6CF76688B7D32
              3B648A8B8C7705DC166200202D15C8A702699A562B1DDCA47BDBD254D80F70AC
              E902327EB643D97DE7234F6FDDB3234D1600404B618C75FF71760624CBF23EF9
              E046DD8B0D144501D3674C2CDB55ADF98E968C5C44FB2BC870A7519AF701455B
              3E25E3E90601400CC782FA27AB00C08DBBC16571FB7F48C6CF562C16CB3073E5
              84A49193C9A5035F25153EFC1E194F370863AC026BAF3552D3C60E9ACC2093F9
              9764FC6C85F6965D68193CD95089BDF8CD3B712995FA828CA79BA3852126F332
              69FFD7A4D66990CD0DC855EC4608192A2D3B53A0C074B779D0A5BA97C735AC82
              DCB0D38E31CEE81410DA0D20860F6D528E6CD7BF18000005D73DEFB6B8FD4F93
              F1B30D84900758AED4E4D49FC721D76D02B0BAB2521EDE5E1CEAB7F51EBAD537
              6FBDA1BFE0D0C2CA782A1AF27534723D556DA065F5C3B558119F38B1759EC116
              3C2A4D7EC8DF99DA404751DF1505B72FFF11533C90943A4DDB5B3F8F24BE7EEB
              D28E8A6CD3CDB10322EC45FDB779EF5935CCE4D4EF81D8BB0B4469CFDA69B103
              5B56935A470640C16DC06C7CA595325241910D4C664E1A779B0DFB8FDE30F27D
              06E06C765CF464A3FE142B0008DD5FAAF0F13643A9FA9DE59801B802DF12F7CD
              7FB98FADBA58F70FD6A414343D32B2956F397252A1494706E8AE9CCA00CECA31
              77DBCEBFF529EBF81B75BFFFC5DACF20BAECDEDFF34776DF4D6A99E0D807C542
              FCADE4FABF18DA79A2CC56704C7B90B39755DD456A67034AB0C6D0C3070010B6
              BCD7A8B41CF80719CF14C73EAC2008DBC5EA4F3C86924300801B7F830534588C
              1032B40CDADD28187EE9A3AE59CF1A7AF86AAC11C49AB5ADA2287E496A99E284
              53C238A7E7D7EE5B5EBB971D38D1D0FE3E4EB440F3D2F3B7F22D0DC7CE4DFBEE
              94B0551ACD9E3440EC6E5058459A2A7DD3FE0AB0D95C175AC6CD5AEE9AF994FE
              011400243E7E5A8CAF7FF5FA54E3817F925AA638C100082164B13985A2C7EB75
              8F03DA89BE79675C3ABC7372A2EEDB0D0000E5E5E5569665335AE4904D288A12
              6A6A6AEA01009C7D47D6BA6F5F5669F44289C6FB8A70924FE8DE3FD0C349C7C5
              DB7C652BBC3F7FFF4ADA5F6968240B001079F9BA9AD4AE8FAFCDF60550D9C435
              7CEA026EE40F1FB19E7793A1EE5FDCBD06C7DE99FB74BCBEE63E52CB24277DE8
              54B8E1DED83BF3D252E8E1BEEDAD2A6432657C2E9B2B6C81F207B9F13FB9DBE8
              C30700487EF9D73AB9A5EE0D329E694EFAE018E3BD4A68F70EB5E50029E9C2B7
              78876CF3169F712640C3A67A10639B6F1D7595E1CA1DA5713728F55BB70982A0
              FF5C199D9CF40A80A363815E8E01E76FF0FEF24343839A76A2AFDF2E80D93AAD
              F5D33FAF21B5EE08E729E9A309D103C54FE9DF403B9EA6870689C9F01157472B
              A899E6A41E008EF60287D5D6FA95E2810D69F9400537FEC9825BEBDFF74EBCE3
              428490A15DB25C83ECBE52A664F067454BEB494917F2C18D407105CB73F1F0E1
              543D001CED0518ABCB1B092C3960E8F8B8E3E13F7FB959DCB7EEA6E8D7EFFC1F
              A97507AC15E3073094F645E19CD585A4A6079C8C42E44F335BE27BBE1AD1E9D3
              55D34C873D007C77210200751BBFE6D9F4F47300609B709B0F59DDCBED45FDBA
              DD1D02CE51575E62B6D8BE4ED7C30700C07C2B28CDFBE95C3D7CF8BE1EA01D5B
              61C93785F7AF1B6572F80D4F0BDB911B77A7E2EF2EFC5774DBAA59A4968FD83C
              813D9621534B5DD73F6F2873EA14E0D0A201213EDC606C114127A7350042A880
              0BF4DDED7F68ABFE0DEE0E106B3E85B6B766C73445FD191FAECFCADE7757B179
              8B6FA028F407DF828D76CAEA3C656F69142CF25AF323239BF870302D83EEAE70
              5A030000D85D9E6BB84B7EFE94FDF2FBCB49CD089A9482E4BA579A85AD2B57C5
              F77E793BC6587F8D5A1A4108F5B27A4B3EB04DBCABC876E1AD3E23D53D9D464E
              41E8E1612D7CB8D1F0B4B22B74CA0000009CB77899F767EF4D624A86A4BD0C4C
              DCF339B4BD796752938575A968D34C8CB1FE5A35032084EC5C69D5F326877F5A
              C1CDAF15A6EBDABC4EA388107A68702B1F099DB49D9E293A6D000000CEEE8817
              3D7E84050A19DE2BE808355C87C32F5CD346B1DC9FA5233B978BA2B8816C9309
              CC66F364B67CD44DC047AE2EB8F1251B93812BE33B8D2A41E3A2AA6832DAACFF
              ECBE2ED025030000D8CB877EEBB97DD928DA93B9724061C787206CFFA041DCF9
              7F08D1F4437C73C33F30C6BA8B57481042668661CEA51D85B700683FB68EBD5E
              61075FEA672BF2A4BE4595A17161452CD916CEF8967A970D8010727345FD76FA
              1FDC92D1F3EB0000342909C2E67794F827BF4FE1483D6772F83E90E34DCB288C
              BF1145B1AE336306841002003FC3305588735E8868F61A50C44ACBE81909EBB9
              D70798A28114C5E83EDA3F736005420BFAF37C5BD8D05983A7A3CB0680A3BFD4
              80BDF7B0CD85F3BEC8B8098E470EEE06F9C0978258BD262E1FFAD6A2093186B2
              38829A896DA2282D0E944900001AB062D3B0520862B208B06243BE8A28DBFF7C
              8A1D709197EE350219C9D8CD261A5621F440DF6432D69AB6C538125D06000040
              0E4791DD57B1D53B678DDFC851F346D030064D880116E2008A009AAA00500828
              86058AB503B238C148754E3EA0610C4DF37B8B7C3C9A916E4AB7010000AC0505
              03284CED2C5A7A58776D610FA747D33408CD2B9392F1B6B4CF470D2D6EA4A2D1
              5AE1DEBBD996DF4D3E64A4B4AC87EF87A228082CAD37737687A1F3063AC2500F
              D08ECD662B4785FDD6FAE67F99B9A9410F0019481B4B8B01DAE11C2EDE73DBDF
              1973E584DC0C0ACE12C87B998D60E8154022F071676CC5A237F835CF67F468B3
              B39DE2DF358395E38CE5EF7F475A7B80761CA5037E8ABC7D7FED98B6B0DCDC7B
              3429F7902642738B712AC9D31863DD0F31230680A3376856997B8F7ADA3679CE
              78CBD0295959D6CC263819059C8C005DD89794B24AE8FE5225C5C7598CF555F4
              64CC00ED709EA287290DCFB55FB1C862BBF0BFD3F2DECA356AA41EDAFE7E5750
              AEDF660D3CBAD799EE57695769BCBF4C12F8188771D78B6C336E00F82EBDCC31
              62EA1C6471FCC27ED9DC52A6A88A6CD22DC06D4188BE33AF5EA9DB7430D9527F
              0BC6782FE72D69F03FB8B908B1B69C9A3B34BF5C4CC523768C7197A68A593140
              3B168B651413A87882291B35D435F3A90065365481963594502D8EBDBBE08852
              BFFDB0C287EF1004E1841B526DDEE2C6C0E26D0130702E703A083DD05748C5C2
              CEAE5CE0995503B4C3B2EC39268BFD5DDAD3DB61BF62A18B1D7C1945A19CF6A2
              1D22ECFA249558B128AA26235F63BEF581542AB59B6CD38ECD5BD41CF8D5CE42
              C846F2C8F7105AD02F59E6777B6A6A6A3A95659C1303B483102AE44A2AEFD6E2
              CDF75A464D97ADE7DDE430F7CEEDF101E2DE2F40D8FEEF86E4E77F2AA658C723
              42ACE5798C7133D9AE236CEE4038F048B5C7D81D01C6092DACE00B1DACAFAEAE
              EEB4BBA53935C0F1B076FB58B3B7CF5CB579FF0CC7354B9B99C0401F537E4E56
              3673A4839B805FFB6254AA5D0B8875FC5D6C39B04C92245D57E17105BE48D16F
              6A0B20471B64ED343D3830516081407D7D7D92D48E276F0C703C168BE566DAD3
              EB3C2D199D692AECA3B0237E6466FB5FE0A4FD95806CC6669438D5064AB01AA4
              3D6B85D437CB25A5E5A003B98A5E55A3C1672449DAD7991C83D3C1B9BC6D454B
              F63901E5768FACE9A1417127A316373434F0A4D64E5E1AE0781042019665C721
              BB772AA56993B010EB6FF2F50BD3458334C63F8035794AED14E7A5299603CA64
              06A01068AA0CA0CA8085B8A6860F086AEBE1847C64ABA60677BB28B32D0866EB
              6A1CA95F2E08C25799CA3FB4B9BC09FF92FD360AA56DD95E174DBF1A124B265B
              07E278BCC382DFBC3700094288028042B3D95C42515489A6690113EB28A6CCAC
              47438C9DA22813A5614155E58426C49B4095F7618CC3B22C1F0280A09EB9B25E
              38A73B1978ACCE9AEB016ECB933F08267EFAE332BC78F1498B45DDCE00DD0DCE
              512004961E668DDCCD68149C8A41CB53978493B75FEF274DD063802CC0D99D52
              D1130D391D15E244185A9F9F168CD5ED38A10229B77DD3594232113337CE2DCE
              DAABA72390DD0BEE3BDF2DB6970DAA3E217EFC7F7AC81CC9449C0EDEEBCF6977
              6B721583E7D6372A1D65833F6A8FF518208BA49249149C93E56A2302BAA8CA64
              9F72FF68AB2730077A0C907D52A91495EB9E801D72B91731D6B9D06380DC904A
              2651686EF14953B26C812C0EB05D70B3C35AE0BDB267169023104294D5E69002
              8F1FC9C972A11A6B8496272FD9D4D303E4088CB196E2E36C685E2F89D4B201E2
              DC008AD4AFC7003904638C5389362E34BFBC535BB7E984A25900C622F71820C7
              608CD5543C620F3DD0C7F0265457D1F8B0AFC7007900C65849C55A5DA105FDBE
              77EB369D688A0814CB457A0C9027608CE580DBEE6D5A5479CAADDB74A2461B80
              629D3B7A0C9047ECDFBF5FF0DACDBED0A2AA8CDE180E00A01CFA168394FC678F
              01F28CBABABA94DB4A15353D34386D27A27404FFE5EBD164A471458F01F290FA
              FAFAA493514A428B07B7C98733737EB47CE04B17C6B8AEC700794A4343038F93
              ADFF1DFBE0D15A4D4AEFD830F1C9EFE3882B98053DF900F90FC771FD286BC136
              FF2335B674249528AD87A0F5A519DF260EED3C077AF602F29F6432B93F75D7FF
              3A9B1E2897D3D11334FFE61C48D6578F69FF7F4F0FD04D400851566F69B3F78E
              E55EBA6428299F160D6368BC2F00F4D06925F18D6F1F4B10ED314037C3D17FCC
              2ACB801F4CB04F5D60EDECF176D2BEF51079E57A31E51BD81BF6AD4F628C13ED
              5A8F01BA218E8AB1D3B468C39BEC881F9BAC63AFB5D3DE3E40595D40998E6E2C
              6A9A069A9800F9E0461CFFE0912860F5FDD8FE6F6F26BF0FF418A07B63B7DBC7
              83C3FFBFA028E7622951068AC46958458836CB1AC3350032BD29B4363C87313E
              E58DB0FF0F11ACDEB2B5051DCD0000000049454E44AE426082}
          end>
      end
      item
        Name = 'zoom vertical'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB0000000467414D410000B18E7CFB5193000000206348524D0000870F00008C
              0F0000FD520000814000007D790000E98B00003CE5000019CC733C857700000A
              2F694343504943432050726F66696C65000048C79D96775454D71687CFBD777A
              A1CD30D2197A932E3080F42E201D045118660618CA00C30C4D6C88A840441111
              014590A08001A3A148AC88622128A8600F48105062308AA8A86446D64A7C7979
              EFE5E5F7C7BDDFDA67EF73F7D97B9FB52E00244F1F2E2F059602209927E0077A
              38D3578547D0B1FD0006788001A6003059E9A9BE41EEC140242F37177ABAC809
              FC8BDE0C0148FCBE65E8E94FA783FF4FD2AC54BE0000C85FC4E66C4E3A4BC4F9
              224ECA14A48AED3322A6C6248A194689992F4A50C472628E5BE4A59F7D16D951
              CCEC641E5BC4E29C53D9C96C31F788787B86902362C447C405195C4EA6886F8B
              58334998CC15F15B716C3287990E008A24B60B38AC78119B8898C40F0E7411F1
              720070A4B82F38E60B1670B204E243B9A4A466F3B971F102BA2E4B8F6E6A6DCD
              A07B723293380281A13F9395C8E4B3E92E29C9A94C5E36008B67FE2C19716DE9
              A2225B9A5A5B5A1A9A19997E51A8FFBAF83725EEED22BD0AF8DC3388D6F787ED
              AFFC52EA0060CC8A6AB3EB0F5BCC7E003AB6022077FF0F9BE6210024457D6BBF
              F1C57968E279891708526D8C8D3333338DB81C9691B8A0BFEB7F3AFC0D7DF13D
              23F176BF9787EECA89650A93047471DD58294929423E3D3D95C9E2D00DFF3CC4
              FF38F0AFF3581AC889E5F0393C5144A868CAB8BC3851BB796CAE809BC2A37379
              FFA989FF30EC4F5A9C6B9128F59F0035CA0848DDA002E4E73E80A21001127950
              DCF5DFFBE6830F05E29B17A63AB138F79F05FDFBAE7089F891CE8DFB1CE71218
              4C6709F9198B6BE26B09D08000240115C80315A001748121300356C016380237
              B002F88160100ED602168807C9800F32412ED80C0A4011D805F6824A5003EA41
              236801274007380D2E80CBE03AB809EE800760048C83E76006BC01F310046121
              324481E42155480B3280CC2006640FB9413E5020140E454371100F1242B9D016
              A8082A852AA15AA811FA163A055D80AE4203D03D68149A827E85DEC3084C82A9
              B032AC0D1BC30CD809F68683E135701C9C06E7C0F9F04EB802AE838FC1EDF005
              F83A7C071E819FC3B3084088080D51430C1106E282F82111482CC24736208548
              395287B4205D482F720B1941A69177280C8A82A2A30C51B6284F54088A854A43
              6D4015A32A514751EDA81ED42DD4286A06F5094D462BA10DD036682FF42A741C
              3A135D802E4737A0DBD097D077D0E3E837180C8686D1C158613C31E19804CC3A
              4C31E600A615731E338019C3CC62B15879AC01D60EEB87656205D802EC7EEC31
              EC39EC20761CFB1647C4A9E2CC70EEB8081C0F97872BC735E1CEE2067113B879
              BC145E0B6F83F7C3B3F1D9F8127C3DBE0B7F033F8E9F27481374087684604202
              6133A182D042B844784878452412D589D6C4002297B88958413C4EBC421C25BE
              23C990F4492EA4489290B4937484749E748FF48A4C266B931DC91164017927B9
              917C91FC98FC5682226124E125C196D8285125D12E3128F142122FA925E924B9
              563247B25CF2A4E40DC96929BC94B6948B14536A835495D429A961A959698AB4
              A9B49F74B274B17493F455E94919AC8CB68C9B0C5B265FE6B0CC4599310A42D1
              A0B85058942D947ACA25CA381543D5A17A5113A845D46FA8FDD4195919D965B2
              A1B259B255B267644768084D9BE6454BA295D04ED08668EF97282F715AC259B2
              6349CB92C12573728A728E721CB942B956B93B72EFE5E9F26EF289F2BBE53BE4
              1F29A014F415021432150E2A5C529856A42ADA2AB2140B154F28DE578295F495
              0295D6291D56EA539A555651F6504E55DEAF7C51795A85A6E2A892A052A67256
              654A95A26AAFCA552D533DA7FA8C2E4B77A227D12BE83DF4193525354F35A15A
              AD5ABFDABCBA8E7A887A9E7AABFA230D8206432356A34CA35B63465355D35733
              57B359F3BE165E8BA115AFB54FAB576B4E5B473B4C7B9B7687F6A48E9C8E974E
              8E4EB3CE435DB2AE836E9A6E9DEE6D3D8C1E432F51EF80DE4D7D58DF423F5EBF
              4AFF86016C6069C035386030B014BDD47A296F69DDD2614392A193618661B3E1
              A811CDC8C728CFA8C3E885B1A67184F16EE35EE34F2616264926F5260F4C654C
              5798E6997699FE6AA66FC632AB32BB6D4E367737DF68DE69FE7299C132CEB283
              CBEE5A502C7C2DB659745B7CB4B4B2E45BB6584E59695A455B555B0D33A80C7F
              4631E38A35DADAD97AA3F569EB77369636029B1336BFD81ADA26DA36D94E2ED7
              59CE595EBF7CCC4EDD8E69576B37624FB78FB63F643FE2A0E6C074A87378E2A8
              E1C8766C709C70D2734A703AE6F4C2D9C499EFDCE63CE762E3B2DEE5BC2BE2EA
              E15AE8DAEF26E316E256E9F6D85DDD3DCEBDD97DC6C3C2639DC7794FB4A7B7E7
              6ECF612F652F9657A3D7CC0AAB15EB57F47893BC83BC2BBD9FF8E8FBF07DBA7C
              61DF15BE7B7C1FAED45AC95BD9E107FCBCFCF6F83DF2D7F14FF3FF3E0013E01F
              5015F034D0343037B03788121415D414F426D839B824F841886E8830A43B5432
              3432B431742ECC35AC346C6495F1AAF5ABAE872B8473C33B23B011A1110D11B3
              ABDD56EF5D3D1E6911591039B446674DD69AAB6B15D626AD3D132519C58C3A19
              8D8E0E8B6E8AFEC0F463D6316763BC62AA6366582EAC7DACE76C4776197B8A63
              C729E54CC4DAC596C64EC6D9C5ED899B8A77882F8F9FE6BA702BB92F133C136A
              12E612FD128F242E248525B526E392A3934FF1647889BC9E149594AC94815483
              D482D491349BB4BD69337C6F7E433A94BE26BD534015FD4CF50975855B85A319
              F61955196F3343334F664967F1B2FAB2F5B377644FE4B8E77CBD0EB58EB5AE3B
              572D7773EEE87AA7F5B51BA00D311BBA376A6CCCDF38BEC963D3D1CD84CD899B
              7FC833C92BCD7BBD256C4B57BE72FEA6FCB1AD1E5B9B0B240AF805C3DB6CB7D5
              6C476DE76EEFDF61BE63FF8E4F85ECC26B452645E5451F8A59C5D7BE32FDAAE2
              AB859DB13BFB4B2C4B0EEEC2ECE2ED1ADAEDB0FB68A974694EE9D81EDF3DED65
              F4B2C2B2D77BA3F65E2D5F565EB38FB04FB86FA4C2A7A273BFE6FE5DFB3F54C6
              57DEA972AE6AAD56AADE513D77807D60F0A0E3C1961AE59AA29AF787B887EED6
              7AD4B6D769D7951FC61CCE38FCB43EB4BEF76BC6D78D0D0A0D450D1F8FF08E8C
              1C0D3CDAD368D5D8D8A4D454D20C370B9BA78E451EBBF98DEB379D2D862DB5AD
              B4D6A2E3E0B8F0F8B36FA3BF1D3AE17DA2FB24E364CB775ADF55B751DA0ADBA1
              F6ECF6998EF88E91CEF0CE81532B4E7577D976B57D6FF4FD91D36AA7ABCEC89E
              29394B389B7F76E15CCEB9D9F3A9E7A72FC45D18EB8EEA7E7071D5C5DB3D013D
              FD97BC2F5DB9EC7EF962AF53EFB92B76574E5FB5B97AEA1AE35AC775CBEBED7D
              167D6D3F58FCD0D66FD9DF7EC3EA46E74DEB9B5D03CB07CE0E3A0C5EB8E57AEB
              F26DAFDBD7EFACBC333014327477387278E42EFBEEE4BDA47B2FEF67DC9F7FB0
              E921FA61E123A947E58F951ED7FDA8F763EB88E5C89951D7D1BE27414F1E8CB1
              C69EFF94FED387F1FCA7E4A7E513AA138D936693A7A7DCA76E3E5BFD6CFC79EA
              F3F9E9829FA57FAE7EA1FBE2BB5F1C7FE99B593533FE92FF72E1D7E257F2AF8E
              BC5EF6BA7BD67FF6F19BE437F373856FE5DF1E7DC778D7FB3EECFDC47CE607EC
              878A8F7A1FBB3E797F7AB890BCB0F01BF784F3FB3704291E0000000970485973
              00002E2300002E230178A53F760000036E69545874584D4C3A636F6D2E61646F
              62652E786D7000000000003C3F787061636B657420626567696E3D27EFBBBF27
              2069643D2757354D304D7043656869487A7265537A4E54637A6B633964273F3E
              0D0A3C783A786D706D65746120786D6C6E733A783D2261646F62653A6E733A6D
              6574612F223E3C7264663A52444620786D6C6E733A7264663D22687474703A2F
              2F7777772E77332E6F72672F313939392F30322F32322D7264662D73796E7461
              782D6E7323223E3C7264663A4465736372697074696F6E207264663A61626F75
              743D22757569643A66616635626464352D626133642D313164612D616433312D
              6433336437353138326631622220786D6C6E733A64633D22687474703A2F2F70
              75726C2E6F72672F64632F656C656D656E74732F312E312F223E3C64633A6372
              6561746F723E3C7264663A53657120786D6C6E733A7264663D22687474703A2F
              2F7777772E77332E6F72672F313939392F30322F32322D7264662D73796E7461
              782D6E7323223E3C7264663A6C693E416E746F6E6973205A696F6761733C2F72
              64663A6C693E3C2F7264663A5365713E0D0A0909093C2F64633A63726561746F
              723E3C2F7264663A4465736372697074696F6E3E3C7264663A44657363726970
              74696F6E207264663A61626F75743D22757569643A66616635626464352D6261
              33642D313164612D616433312D6433336437353138326631622220786D6C6E73
              3A657869663D22687474703A2F2F6E732E61646F62652E636F6D2F657869662F
              312E302F223E3C657869663A4461746554696D654F726967696E616C3E323032
              362D30352D32305431393A34343A35362E3631393C2F657869663A4461746554
              696D654F726967696E616C3E3C2F7264663A4465736372697074696F6E3E3C72
              64663A4465736372697074696F6E207264663A61626F75743D22757569643A66
              616635626464352D626133642D313164612D616433312D643333643735313832
              6631622220786D6C6E733A786D703D22687474703A2F2F6E732E61646F62652E
              636F6D2F7861702F312E302F223E3C786D703A437265617465446174653E3230
              32362D30352D32305431393A34343A35362E3631393C2F786D703A4372656174
              65446174653E3C2F7264663A4465736372697074696F6E3E3C2F7264663A5244
              463E3C2F783A786D706D6574613E0D0A3C3F787061636B657420656E643D2777
              273F3EBFB05DAB00000021744558744372656174696F6E2054696D6500323032
              363A30353A32302031393A34343A3536C4096C1900001DCB49444154785EED9D
              69785455B6F7D7DE67AA31955425A94C1008844C0C0D88E0D408A28274B7AD5E
              14E759A1ED01B1116410BBED56116DB9EA75BE5E6DB4AF0D8E2DDAE2C0CBA422
              838C21031008842495B152E319F7B91F30BCB0434852E7541220BFE7C907D67F
              27E4A9F3CF3EEBECBDD63E48D7753813C01867701C378861985CEC4C190C080D
              071D3280C86EA26956A4290E5D5339D009D68986010021CC68C0F022709666C4
              0A4711C3959070FD264D8C6C5714A58C10D242FF3FE71AA8B71AC062B114214B
              C214CC59AE27E186F3F88C6175DC80F310D76F4412727A39D6DD1F90D50988B7
              03C22C002B00C298FE31A0130D74250A7AA405B4961AD01A2A8852B1A945DAB7
              0169A146826D895F107FD572511437124242F4F79FEDF42A03582C96616C52E6
              2C12F0DD6E29BAA2C1326A5A32977D1EC324A6D3434D41572550AAF78254F255
              28BA69B9063A1CD2A5C033D140F3278490203DFE6CA45718C0E6CDBE13A9D212
              21773CD8C6CF4CE1079C470FE916B4402D88BB5685C36B5E9081B7BE2FD794FF
              5396E56FE87167133D66008C3163CFFED96CD557FAB4EBDAA764EB981B79C45B
              E9613D86B4FF5B908ABF381AFDE11D5E57C5DB22C1E017F498B3816E3780D56A
              2D64DCFDE6EBE1E6EB9DD73CC1DACEBF11D1637A13BA2242E8EB679B22DF2D8F
              AA9A74ADD45CBF991E7326D36D06C018F3F6D4ECB799B482718E29F3B2F9FEA3
              7AF585A7216208821F3FE2970F6E2E0E5795FC9210D24C8F391389BB0130C60E
              67CEA8EBD5E6AA17DD333EE4B9ACE10C3DE64C42ADAF80E6376F0D224E783E74
              60EB5367FA93435C0D604B499F8480FB8763E2032EFBA50FF0B47E2623EEF884
              B47CF4483363499D1838BC7517AD9F29C4C5001863B73D67CC6261D0B81B137E
              FDD7145A3F9B687EEB8EB05CB6CE170D34161042645AEFED986E0097CB95ACDA
              92B727FEC7D20CA1F08AB62B336721BA1824BE3F0F8FE89C30265A57554AEBBD
              19530D60777B5FC009E9B7A4CCDD98486BE702CDAF4F6FD0234D73FCA5DFBD45
              6BBD15D30C604F70EF4DBAE75D279F7B4916AD9D4B84BE591616F77CF976A074
              FD03B4D61B31C500AEDCF39727FDE6A35F608BEB9CFCCBA7918A57ABC1D54B7F
              081DD83CA5B72F291B3680CD66D3DC333F54F9C1179F5559BE51949A12687E75
              5A7DA4FEB0971062EC438E238692346756FEE6D4C57B48DFC56F0B975E00A98F
              ED49B1BA3C517CC3FBBD76ED23E619C0EE1DB83DE5C1AF8662571A4B6BF18488
              41507DE5A0D5EC2572D5AE90EADBA790402DD65509E9B2C8208C01789B8AAD09
              3A4ECAD2396F9EC0661439586F1EB0293980D8EEF5AA4E3468587679AD5A537E
              5F34E4FF94D67B9A980CE048CF59EF79E0D3B18C27BB5B3E4DA57A2F48DBDFF7
              47B6AE44BA2A07B0E05CA7F88F7EA9AB72B9A2283E000800800200EA4FDF2200
              802008825BD3B44C2E216504E21D97E9D1E60B718257B38E9E6611864EB171E9
              05D4FF141FD48683D0F8B78962E1E001095BB66C5168BD27E9B2011C6903FF99
              74F7BB577159C31DB466264A4D09487B3E6F0C7FF3BC0D5B9C9F4BCDD52FABAA
              FA83D1A5578CB147B0DB2FC08ED47B21D47095ED92BB43D60BEE4C649307D243
              4DA7E9E56BF788E5EB6F12457137ADF5145D328023A5DF93AE1B96DD21145D99
              466B6621957C03914DCB0F6B3525C5A4B9F2D54824B28A10A2D1E3CC00638C2C
              16CBA5D895B1581703E3126FFF6F4EC89B60282FEA08DFFC9CA6684B43262144
              A4B59EA0D306B0DB9DB73AA7CE5F689BF0BB21B46606BA1880C697AEA9D755F1
              5DA5A6EC2D511477D263E209C698B5A60D5AC2581CD3EDE31FF05ACF9F1E97C4
              4D178372DD9F865786FDF571F91CBB4AE70DE0C9F0A73EB6DB855881960C13FA
              72696378ED2BF5D196FA8984901A5A8F85DCDCDCD47DFBF6D5D1F18EC018A7D9
              73C6DCC9D8137FEB983C2F831F30861E6298C0BF1607C5F27537870E6CEDF1A4
              B05306B0BBD34A53166C1D826D89A6EEE1EB8440E3739735C8C19607445FF90A
              5A8F95A1F9F99374063F5E52527A112184D07A67B05AADB95CF6E8675877FF2B
              126F7DCD42EB4669F9C70365A1CDEFDD2349D2465AEB4E3ABCDFD9878CBDD032
              747296D9175FAD2955EB1E1910D17DA5C3CCBCF818631E38EE650430AEA020EF
              2E5AEF2CD168745FA074E3D5448A5ED6F4DAF5359ABF9A1E6208D74DFF95C7B0
              EC5A3ADEDD746800BDB67C6DC2F417EC74DC08918DAFFB9BDEB8E9CB70A0C91E
              0C066B69DD080505790FEA840C22E923006176697676B69B1ED315FCDB3EFA4E
              AAF87662F3EBD3F74B65FF8F960DE1BEE71F118727F3493ADE9D9CD6000943C6
              BDE1BEFB1D0E21F3FEF89B5EBAA63EB4E1F579A1EAF2A9B46694214386F4C398
              7B4C1B3E0D49939F00C09CD3E9743C418FEB2AD19696D240C58FB9E1B5AFACD0
              C5A0697BFE7CFE654E2629E3568C7106AD7517ED1AC066730FC456D7347EC878
              5A8A092206F59AD92920576DBD207478EFABB46E063CCF2FD3053B278FBD1F74
              7B0AC863EF6340D7EF2B2C2C34A5CEDCBFE3B31BEAFF32F2A8F8E387A62DE6B8
              EE5A9E61F364BE47C7BB8B760D801393BF70DDFC4A021D8F05B5E908343E3FA5
              98107251A4B9F900AD9B415151DEE5A0936BA50BFFC080E004000075C474D0DD
              0308C3B2AF627C8AB6A1188834D75DE45F39DB0700A6CC046C5216E2F3270E10
              04E17C5AEB0E4EF9A1D89233275B475D9BC138CDA9E6F2BF71E3D170E5AECB25
              49FA8ED6CC0063CC23CCBF4CD286695AC12F4E1058907E3E97D135755441C190
              BB4FFC9E582184D444FC0DFDEA9F1CB75D6B3C44CB31611F3FB31FE71DB4908E
              7707A7340028E20AC7E479A62CF5D62DCA534203470D2684989AEC9D48617EFE
              433A2139F2A573DB2CDE90ACD1A0E65EA123CC2F2D2AEAE7A1F5580957EDBDA4
              E1994B0D2D4BB7C2650E0521FFB29FF13C3F81D6E24D1B03D893BCD31D57CE05
              C418DFE40B7CB420CC7A075F4BD6BC19B765CFC18307F7078679541D3E0D91E4
              532FAE2917CF42C0700E06390D2784AD104214AC49D3039F3C5A466BB1E09834
              BB1F9790FC2C1D8F376D0C009AFC867DFC8C633751032887B7817C60E36A7FF1
              BA55B4662656AB7519084E4E193B83968EA3DB93411E7B3F4374B8B7A0A0C0B4
              A5BD6030F85974F33FBE90F66D6CA2B5AEC23853804DCDF5628C07D05A3C39C9
              004EA773AA6DC2CCF0A9DAACBB4AC3B2C91038B0ED3A3A6E2685858557E844BB
              46BAE80F0C08A7BF63A9C3AF073D69006138CEB484100020DC543B2BF8C9C24D
              CA911DB4D4656C636F4EB3668F88EB674673D2074138EB73F6F1BF4D3D31160B
              814F1605594FBFC974DC4CF2F2F204CCB0C712BFFC4E2C296016A44BE731A0A9
              23F3F3F3EFA16523840EFE785FE0FD3F1ACE71ACE7DF8489AF6C291D8F27C70D
              8031E601E12C6C35F6E4A7361D0669CFE725C1AAF2D5B466261CC33C043A1928
              5D3AAF4DE2D71E247314A8B957EA98619F36332124841CD5A3E1A7239BDE319C
              EB245CFD7883DD6EBF998EC78BE306B0B892EE4DF8F5938697FCFCCBEFF387AB
              F75D43C7CDE4A7C46F916E4940DCB6B7815FBD10F8D50B01B453AFCF30FBBF3E
              3E06451B1110D58521E1297A9C110247763F175EF37CB516ECF206E449F003C7
              A660F7C06BE978BCF8FF3380C33B8DEBFF3343BB5E72E536D0C5F05784107377
              4E282C3C7F3D02D88CC4D00676FF9A0DCC81AFCAD97D5F02E8A7DEF8C30DFB80
              DDFFB5C2EE5FB38139BA63032076032018949F9F9F498F354434F084B86B95A1
              3270AEDFCF80046BAFC218777A663302D2751D30C65E7BFFE13B52E66E3454E9
              E37F67464D78EBCA5F4A92B48DD6E2495151FE6D08F0DB91191B004E51AFC06D
              7A19F8EDEFD4EDDEB5D34B6B6663B55A49FADFEA0DCDA4C1557F6E6CF96AD974
              5996BFA635B3C170EC6C9EA196A1930D3DFA2955BB40A92BDBDDDD17BFB781ED
              EE87A2DB3E30940B58464FF37089DEFBE9783CC000003821ED7661D854435BBE
              E10DAF4794C6C38FD0F1738D6853CDCBC18F179C3A19E9246CEA60D0A5C8243A
              1E0F30000089FA7FC5650EA5B52E21ED5E05B2BFBED754BBF61484101138DB2A
              23EB0288E180494AD730C6A63DA9B407C6187B98C40C19311CAD751A69FFB7C0
              24F55B410831E4FCB305B5F9F093A1B52FF9E97857100A26B32CCB0EA3E36683
              398E1B2AE44D3054762DEDFD52947C65FF43C7CF554451DC2DEFFD92D70D54B3
              5B8AAE74710EF7AFE9B8D960C4B25E366590A1A946DAF5A9A244A3DBE9F8B90C
              E2EDDB494BEC05CE38211590D5399C8E9B0D661CC997B21943639FFF0180B4D4
              D87A7B1B7477A38AE117C45DAB622E1A61DCD9A0879B4CA9643A1D18612E1BD9
              92E878A751AA7602760FE8F1FAF6DE861C6ADA22977C15A0E39D05312C20C1A1
              638C6DB466261854B19071C57E16AFEA2B073DDA626EB9ECD9C161B9F2C7D36F
              517600E7CD170120F68BD30930516427E2DAAE9E7516A5A6242AB7D49EB1C7A4
              C50B42880A08477455A2A54EC3A6E7B11CC799BB5C4D819126398189BDCB9B34
              558631C68D74BC27E0373C07DCFA67DA7C318737D143BB0524D88F9048EC078A
              624FB6052114D7E56B4C54993752F7AFD49631B22CC79EEE9A80AEE366C06C29
              57BAAA9C2FFEB8CD17D378A05C275A31FD7D710733B57A34F6DC98717A6D9865
              CDA9CC6D07E4B96ADEFB09BF581073154ADDE323FD91DA03FDFB9E02DA62CF18
              F2BEFBAEB7AFE332635BCF11F7FC1B5ADEFBFD8270638D69B58C3438B2F60543
              7BF7BA18E00120F61BDD598CD1BA33C4DB40076CAC42A70330201CFB721500C0
              B1F7F318FB1967293A10AB91FC0A0001664C28CF3E0D1831ACA2C7D6417D0C84
              8909663F2B41BA6EE8090B88068468719D5D912D29D597BA784F6AAC6FEBF02D
              CA0F459BAA537AF2C8938C8C0CBB3B31B1C3CE1A519697EDDFBFDF47C7E38523
              2D67B7E7C1AF863209B125F2D19D9F827FC58373A24DB5CFD09A5960C4F27E5D
              89D2F14E83ED492A00C475B5AA239C4EA70D10CC039B6B8EEE4C79A8CD972DF1
              8F80609E20A0B866D434BA14CEC0360387A7465B08968271352C462C5F4BA2B1
              BF3E0FBBFB6B0060A807DF2CA44BE733D13B3EE3E82FE9AA67E27A1F3D151863
              0688623772A48E16690EC7FBE90A23602A4828F6751C3E73988565D9FE74BC0F
              B02187C7D0FD5BAD2991745D3F4CC7CD046B72B8586B89BD8897CD1A61E71252
              E3BE6B75A6C1715C9E25777CEBC19531A11CDD816559AEA4E36682B55063B51E
              6E8AD9A95C462120C11AD72EA03311D6E29824144D76D1F1AE405A7C1C0098D2
              81DC1E58D7F572F9D0D698B72D99E41C2081BA8BE8F8B90E72A45C88DDFD63AE
              EDD7151100F4282124E63FCECE80154539A01CDA1273928410026EC07981EEEE
              6AEDEDE891E6F16CEA603ADC69D4FA0380584BDC4F11C3001020819AD816017E
              C276FE2D2E4B52EA0947739CDB582C96617CEE2511232793CB073745D470E3C7
              74DC6C30214403C1516EA4A74D2898C46186FF031D3F57613D59175B0A2719EA
              B296B67D1094A3D16FE9B8D91C6B0C61F81572C50FB4D669B03D09B02B3D0963
              6CA8B5EC6C0101338B2FB83CE6E5719D68A054173B0821717D04845603488D87
              B7AA4777C7BE1800008937BE9864494A7D8E8E9F6B608CDD20D832635DFE0500
              502AB702585DEFD2F1788001005455DD2EEE5E65A8A9834D2FC048475331C6B1
              2F7D9D05D853B3FF27F196D70DB5D945372D6F569B8FBE46C7E3C1F1C3A21D69
              8376791E5C3D8C49887D160F7C345F92F7AD9F1A38B8E31B5A3393FCFCFC9FB1
              189FD83B6707048F4953968036A8ED415BB86617583EB80740876701E0F8491E
              04E0BBBD7BF79A7A749DCDEE2069CFD4C65E620500BE8733D570B0C550A97E67
              397E9F226260955A536A6816704E5D2468C17AD30E7E6E0F59960F01C60F0382
              A5C0094F01272C02CEA2437B2DF50801B0161D38611670C25380D152C0F84F9A
              A6997A8F4DC83D6F96EB3F96767CFCFA6990CAD70124A4FF171D8F17C767008B
              C532CC3A7CEAE74977BE6DE8C58F914DEF88A16F9E9B1BAA2A7B9ED6CCA4A828
              FF7604F82DF1572F00E93F9696DB05D79781F0CFDB740032AFB8B8E4695A3782
              CDE1D4D296D6C49CFC0100B4AC78B036F4DDDFAF9524E97B5A8B07C77F595114
              774B255FBB0D158700806DDC2D16D06131C6D8D0326847949494FF1D18F60761
              DD12ADBDA361DAA0EBC0AF7D5203C4EC2F29293335614D1C7EF95F5DD39F3774
              F1B5402D4865EB9BBAEBE2C38906000000C43C2B97AF8D9C148B81E459ABDD56
              77DA3A3A6E2684105D95E5FB71A01AB13B3A9730B3259F02F6ED65902ACF34B3
              93D96E775DCC7872EEB28E9E464B5D22FAC3FF4A1A9117D1F178729201C490FF
              B1E6376F339C7C60473208F997E538B247C5F500E4D2D2D29D08C84BC2963709
              EAA86E420C00FFDD0B1A20BC724F69A9A9492A933AF04DC7150FC59E3DFF4468
              F5122E5A7BF0433A1E4F4E32002184208BE3DF6ADD3E43890C0040E2CD2F3B39
              4FE6DF2D16CB085A339350445CA46B6A33BFE1D9D3FECEFC0FAF0092C3B2AAAA
              0FD29A115CC3A7CCB75F72EF2026D1D891FF52E91AC224659A7A5BEA0C6DEE59
              D1C6EA87021FCC35A5D123E9DEFFCDC30C13D733832A2A2AFCBA2ECF662AD622
              DC4E0710AE2B0566F707BAAEA98B4B4B4B8FD27AACD8BDD98B6CE36E9E65BDE0
              F6369F6357897CFF76A5D250F90E1D8F376D7E7142C87ED557BA476B38484B31
              91B2788F62F7A4C7D5042525E5CB0133DF0BEB9E6E9B10EA3AF06B9FD20033FB
              F696962E3B598C1D3C6C8A1B73F679D691BF365C67A8D696825AB57397288AB1
              9F2B13236D0C000010A9AFBAC7FFEE4CC3479FC2B143902D42DE8442F7A5774F
              A435B32084E8AAA2CCC4816AC46E3FF98F882DF917E0BABD8CAEA933CC4AFC6C
              EE8C01C281758D290B369B520CDBF4D23552B8B6E2063ADE1D9CD2008490235A
              53D52AE9E066538A11126F7DCD429AAA3EF54C9C7131C6D8D02E597B949696EE
              24BAF602BFF54D825ADF43F553E28730B362EFDEBDA6B4B063474A269751B82E
              6D49152DC58472680B205BE2CA78177EB4C7290D0000106938FC1BFFEB3718AA
              693B11F7CC0F6C6C5ADE870963AE194D6B662149CA62205A536B42C86F7A1990
              1C911545994D8F8D05EBE071431CE9393B3C0F7CDCDFC85E7F2B24E287C0C70B
              1AC2478AE7D25A77D1AE018E4D97E8DEF09AE7632F14A0B05F726F0AB626AD74
              A4E5C4E51D02FBF7EF6FD189329BA95887B82D6F025BFC21E89ABAC88CC42F61
              E42F27F016FB0FC9B3BF49A6B55821E12650EB2BD8781FAD7B3A3A7C73A83D39
              635BF2C31B4732CE54431B1C27A2D49646831F2DF8977FD7EAE9B466148C312A
              2C2ADA0844BB10305BB6B778CF30A3F77EBBDBBBCF523425D375D38B862AA7DA
              81F8160EF1851BAB8D3D47C648BB33402BD1A6DACB1A9FBBDCB4590000804BCB
              B7DA27FEEE068737BBC5EEC932F5687442884E346D0642482506133FBB27FD16
              4772664BEAC2ED3971BAF800003865D1F634BB27DD94A4BBAB7438030000385C
              EEEB6C137EFBACE3CA87B369CD08BA1C85C8C637EAC59DAB5607F77F7F1F2124
              F61E358AA2A2BCCB8B8BCBBEA2E39D0163DCCFEAC9F8CC3EF1F769F68BEF4E31
              D2DDD3699428F8FE34AC21DC586BF8B1B22B74CA000000364FFA0ACF6F3EBE8C
              CB2832BD0D4CDAB7015ADE9D19D1157163D45F773D2124F65E3503608C1DB6CC
              BC171967EAD4C43BDE4A36EBB5799D4695C0F7686153B8D967E8DCC6AED06903
              C0B1EDCE60DAD3470540D8F07EC1A9D01A2B49E3CBD7B520C1F6DFF2D1E29592
              246DA6C7C4039EE72709D9236F8770F33589B7BE6AE7E2F0CAF84EA3C950BB30
              CF1FF1D7C77E765F17E8920100001CD9437F74DFB76224EB8E5F3BA0B8E70B10
              777F562D15FF1B63967D345C5FFD4F4248CCCD2B3418639EE3B8B1AC33F94E00
              FD6AEB989B54A1F0F25461702FE96FD114A85D30381069698CEB963AC462008C
              71922D2DA73875D18EB89E5F0700A0CB1110B77FA006BFFECF2869AEB231CE94
              CF9460DD0A44C83649922A3B9333FCF486B0548EE3F2B02DE162CC0AD7812AE5
              5A464D0B59C7DEE4E5D2F211E20CBD28253E10157CF30785C32D8D86CE1AEC88
              2E1B008E7DA85E47FF61DB93E77E1B77139C8852530ACAC1EF45A9644D5039FC
              A34517031CB2386B7446A843480F026244006081A8769DA8C92045D280A8769C
              32D82F0CBA100943C67BD87E23B0918ADDEE44271AF81E191889049A0C15999E
              8E980C0000809DCE3447CAE09D9ED96B528D1C356F049D10D0C500103108A08A
              A06B2A00C280380190E0006C49003356EC7A129D10A89BD75F0A07FD7199A662
              360000803531710822A8386DC991987B0BFBE8185DD7C137374B8E045B4C7F1E
              ED7021E87444FDFE72F1A15942C3DF261D36D25AD6C7E94108817749156F7338
              4DDB9B69C5D00CD08ADD6ECFC6C939EB53E67D1FBF47833E0000A0F68F692412
              0EB553FFDE754C31402B36A72BECBEF73D8ECFBDA467928273849AD929108D46
              4DD99B31740BA011C3C184C0270BDF09AF7931F61392FBE890F4BFD583D56633
              56BFFF13A6CE00AD383387DC863D03FFEC9CBA209BEF3F8A96FB3009DF9C7412
              8D84594248CC17312E0680636FD0CCE3FB8F7CCE3E69F638CBD0C9DDB2ACD99D
              90881F48A419D8E481B4D4ADF81ECE54A3E1A040486C1D3D7133402B3677DA9F
              904EE638AE5A68B15F7C9729F7AD9E466BAE8296F77E5FA354EDB27AFFBA3FC1
              EC5B6957A97D384B16C3011B215D7F4D59DC0D00C7560E39E78829B3B1C5F93B
              C7157332B9B43C7AC8190169A901FF0773ABD4CAAD87220D55771242F6DB3C19
              D5A98BB6A761C1DEA3E6F6CDCB96A2C1660721A44B8F8ADD6280562C16CB48CE
              3B7829973572A8EBFA67BD8837A5A836EEA8BE7212F868FE51B56AF71135DC38
              4314C593DE906AF7A4D77A17EFF20217AF9A91CEE17B64A0180D342674A508A6
              5B0DD08A2008A3198BE323D6DDDFE9B86A814B28BC0221DCA3B3E82911F77E1D
              0D7DB2D0AF459A7F20E1A647A2D168293DA615BB27ADDEFB5871F2A9DE5EDE9D
              F8E6E744B25293DC6565659DAA32EE1103B482314EB665E4CED283F50F59465E
              AB582FB8DDC9F71F490FEB56A4FDDF82B8FBF3EAC886D7D291E07C5C0C34BC48
              08A9A7C79D0A7B92B7D1FB7889DBD83B028CE35B30389CEC14522A2B2B3BDC2D
              ED51039C88E0708CE13D03E668F515D39CD72DA9E7BCF9295CF6E86ED9CC910F
              6D85F0FA57FC72F97AC082F33DA9E1E00A599663EA23B025A634A7FDA53C117A
              6883AC95BA45F9A1440B78ABAAAA4EDBEDDD6B0C7022168BE50ED6DDEF023DE2
              BF9E491EA00A237EC50B832E4A60537301DB8D3D5192680BA8352520EF5B2F46
              B7AD94D586434EEC4A7B53F3D72C9365F940676A0C3AC2E6F2B4A43D71200170
              CFEE91D53D5A104CE0B4F4EAEAEA30ADB5D22B0D70221863AF2008E76387670A
              D2F5CB881818C4A4E434B269053A973A4460DC990E64F3B048B0016278008441
              D714004D01220675ADF1A0A8351D09294777EA5A4DA90BF1F61AE0ADDF90E6AA
              95A2286E8A57FDA1DDE509A53E516147ED1D5BD34DD43D561488449AF2493078
              CA86DF5E6F001A8C310280649EE733104219BAAE7B19C1998E78C1AD63CE8110
              62904E444D5342BA18AC034D394008695414E53000D4C4F2AC1C2BB684A488F7
              C94A6B4F27B80DCFFCBC2674DBD55964F1E2368B45679C01CE346CCE44D1BBE4
              8860E4DD8C4621D100343C3BA13172DF4DA9B409FA0CD00DD81C0972DAD2EA1E
              CD0A49A8119A5E9C5A13A8DC73520752CFCE4DE708915080AF9D93DE6DB79E53
              811D1E489AF951BA23ABA0E4A4F889FFE8237E444241B6E6A1D41E9D6E19573A
              B8EF7E27D79955F8656BACCF00DD483412C135B3BBB9DB88824DCB631C931F1E
              65757B67439F01BA9F68348A7A7A26108AAEF460CE3A07FA0CD033442311EC9B
              93DEE691ACBBC01627D82FBAC3694DF4FCB2EF29A087C01823ABDD297B9F3EDA
              23CB855AA0161A9E99B0B56F06E82108217A341C147C73FBC9B4D61D605B1280
              2AE7F419A00721849068A8C5E69B97DDA9AD5B3341AC00C059943E03F4308410
              2D1A6C76F81E19607813AAABE8E1C6943E03F40208216A34D0E4F2CDCF39EDD6
              AD99E8AA0448B035F719A097400851BC490E4FDDC2DC76B76ECD44F357031212
              F6F419A017515151217A1C7C8A6F615E5CDF180E00A01EFE91801CF9B0CF00BD
              8CCACACA689215A5D53D5A68DA8928A722FCFD727FA4B9F6933E03F442AAAAAA
              22099C9AE15B5CD8A21C89CFF9D1CAC1EF5D8490CA3E03F452AAABABC324D274
              57E0B3BF96EBB2B9B961E8EBFF0C625BE274E8AB07E8FDD86CB61C644DDC95FA
              7899DD8CA212B5E93034BD3AEDC7D0E1E2D1D0B717D0FB89442215D1DFDF9F50
              F748B662C64C50FF97D110A92A39AFF5DF7D33C01902C618593D99F59E192B3D
              6CC6505AEE109D10A8FDA317D8A15333825BDE3F5E20DA6780330CE7A0F3565B
              86FCFC12C794F9D6CE1E6F271FF80E9ADFB8498AA6E4F78703DF450821A156AD
              CF006720CEC163A6EAFEEA7785115733D631373858CF0040561720E6D8C6A2AE
              EBA04B21500E6D21C1CF1EF703D13E0D54FC7807FD73A0CF0067360E87631C38
              53EF07551D4BE45016A8B24D271AC62CAFE89CAD1A30F3AED854FD0221A4DD77
              EAFD1F267E94449EB504B70000000049454E44AE426082}
          end>
      end
      item
        Name = 'always on top'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000084000000840806000000514483
              A70000051349444154789CEDDCEF8B14751CC0F1F7FE38F5E8F42A1FD4715989
              1615570486F4207B1251D10F1FF5D0275150FF4188104519054248904F8A0824
              E8593D30AD27D2A34BA39420CBD450CC2CBBD43BFC79EE6E0F746FE673BB73E8
              EECDEEDEDDFB350FCED9999DF9BAFB666776C6B340DABD2CE24D5EE336EEA640
              9102050A142952A24439AC5BA3468DEAD4CFFA6369F5E767FDBCBACED5F9F436
              937D54C336E3B25AC33A59E3B81EF531345F56BCEEED648D213DF666CBB3C6D3
              F87A35BE86D355A984F726FDDCFABE6B5439CEAF6C621B47986CDCC81025BEE6
              1D2E70F6DA139CE6FB34CE4976B299214A8D416C613D6738DEF5413A75763ACB
              09B6B0BE9E41F291B38A1106199EF1634CF3CF328658CD83F5D92488A52CEFCA
              80D47DA9F73E39512C4E3B8E8CF2091718EFDCA8D431FD2CE3515E9A9A4F9D9C
              969B3E016003AF72A8D9D9A7E6BCD5F4F17B2A8894EBFF3AA5F92B7574300885
              6B3006A1C020141884028350B8AF62100A922066BADBA705C34F08855BF306A1
              C020E449A5B2198402835060100A0C4281412830080506A1C020141884028350
              60100A0C4281412830080506A1C02014188402835060100A0C42814128300805
              06A1C02014188402835060100A0C4281412830080506A1C02014188402835060
              100A0C42814128488248FDD7745AB8FC845060100A0C4281412830080506A1C0
              2014188402835060100A0C4281412830080506A1C02014188402835060100A0C
              4281412830080506A1C02014188402835060100A0C4281412830080506A1C020
              141884028350D099209652E04556B096818EEC4F2DCB3F8895F4F10B7BF98263
              7CCF049B5897FB3ED5B2FC83D8C406EE604D6A7E07831472DFAF5A927F106B78
              26CC2F6680073C74F4AAFC83E867B0E1B19B5894FB7ED592FC83B8CCF9267BF5
              90D1A3CA994B9E6584938CB5B9F5122B78A4E1F1753CCC2D1C6C6BDB6ADDED2C
              CF5A941DC407FC98CB600036F16D6EDB565BBC30A5C020141884028350907D52
              F902431CE36C5B5BEFA3C84EF6B39C55E1F157B89FBD1C6D6BDB6ADD9D0CF215
              7F355B941DC401C638C464DB3BFFB3491087F99BFD5C687BDB6ACD39AE642DCA
              FF9031C1A986C72E51C97DBF6A49FE41EC6557981FE330FB18CF7DBF6A49FE41
              BCCD97ECE25D2A5CE11CFFF2328F37B998AD1E917D0E315BC6A8F2341B59C246
              0AE099436FCB3F88BA8B1DDB93DAE075080506A1C020141884A046B5FE478310
              14920EB2BF65AC659861CE74623CEAB0616ECE5A9404519D7639793B7FE43620
              F5ACE49031DEE49E831686C9E42A5112C4517EA3927D174CF3D8090ED7FF9804
              F1313BF88E0FBB322075CF6EB6B28DCFEBB3C939C4CF5C643BDB28D107408972
              FAECB32535AAD4A8CDB8FCC6B799BDBD56F6D3CAF63AA1D0E47757B2DE8FF4BA
              E9750A14A6E64B94E963097DF453A3CA04A7A851633B1F31CA44F294E956D1C7
              7DDCDAFADF4473C601FEE3C82CFC23284992B4E0F5FE6F618FB0840D3CC1004B
              B9CC256AD7A66AEA9B43FDB1F47CBBE2997B21E3ACBF719D5A6A022853A64C1F
              3FB18F4F39D8C2F72A4D79887EBEE13D4E732CBCD0736DBAC439F6F0199B79AA
              DB2FE9DCF63ECF75FDCD9CCD69375B19E8ED4FE5DEBEFD7D17F7747B08B36A98
              1156B2B8DBC398496F07713EB982362F4CF00FA77BFB42506F07B187518E32DA
              ED61CC8A2B5CE6107B39DEDBBFB5D6D3C7338AC05B3CC9633C4F8DE49B43FD1A
              7DB39FC93AD9B14FBFB751DFF6F47B2FF5F5D28FA5F75FA44491D2B5B972D87F
              8549AA5498E412552A5498E475DEE007CEDDF80BD139FF03CE7CBE70687EF93D
              0000000049454E44AE426082}
          end>
      end
      item
        Name = 'not always on top'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000084000000840806000000514483
              A70000052649444154789CEDDCCF8B94751CC0F1F733B3AB2EA95B79A865B312
              2B2AB6080CE9905D222AFAE1A9A39728A8FF2064218A320A8490202F45041274
              2BA8B42ED2C9DC28ED90E1AF7031B3CCD45D745BD799E990CFF47C66E7D9B699
              7D66C6F5FD82617DE679E6FB7C9D7933F3CCF3B82664DC014B5E81176F805B13
              28259024502A41B90C7DD96D6B50AB4135FD99DE97DD267D7CDECFCBDB941248
              B26366F651CD8ED9B0AED6B84DDE3CE6239D43CEBAD27CC7C99B4376EEF39963
              3A9F26CFD7ACE7B051152AD9D726FBD874DF35A81E879F4661FB51989935C810
              94BF80D7A7E0DCE507785BE4B70938B913B60C417956105B61E35938DEED497A
              EBECED1C9CD80A1BD30EEA6F396B61641086E77A1BD3E2B312866E837BD2E57A
              102B605577A6A46ECBBEF6F503C552C3E7C81E787F0A263A393175C600AC7C00
              9E4D97B307A77DCD1F029BE085C3CD8E3E75C5BB0DFA0F6582C89AF7D7292D5E
              D94F078350380763100A0C42814128300885EB2A06A1A01EC45C57FB74F5F01D
              42E1D2BC412830087950A97C06A1C02014188402835060100A0C428141283008
              0506A1C02014188402835060100A0C4281412830080506A1C020141884028350
              60100A0C4281412830080506A1C02014188402835060100A0C42814128300805
              06A1C02014188402835060100AEA4164FF6B3A5DBD7C875060100A0C42814128
              30080506A1C02014188402835060100A0C4281412830080506A1C02014188402
              835060100A0C4281412830080506A1C02014188402835060100A0C4281412830
              080506A1C020141884028350D091205640F20CAC5E0FCB3BB13FB5AEF020D640
              FF8F30F6318C7F0393A3B0A1E87DAA758507310A9B6E827599E5CF0721297ABF
              6A4DE141AC83C7B3CB4B61F9DD7E74F4ACC2831880C1C6FBAE812545EF57AD29
              3C888B70A1C94EFDC8E8517D792B9E80919370BACDC1CBABE1FEC6FB37C07DD7
              C1C176C656EB6E845579EB7283781BBE2B6436C0287C55D4D86A8F27A6141884
              02835060100A720F2A9F86A17138D7CEE0FD50DA09FB57C1DAECFDCFC35D6370
              AC9DB1D5BA9B61F053F8B5D9BADC200EC0E9C330D3EECE7F6912C411F86D3F4C
              B53BB65A731E2EE5AD2BFC2363124E35DE370D95A2F7ABD6141EC418ECCA2E9F
              8623FB60A2E8FDAA358507F11A7CB20BDEA8C0A5F3F0C773F0D0AC73D9EA19B9
              C7100BE534541F83CDCB607382070EBDAEF020527F756A476A8BE72114188402
              83506010A206D5F4CF0621924C07B9DF32D6C3F0309CEDC88CD451C3706DDEBA
              7A10D586D3C93BE0E702E7A41E557FAB986872CD41578799CC69A27A10E370A8
              32C755302D5E27E048FAE77A10EFC1675FC33BDD9992BA65376CDB0E1FA5CBF5
              63881F606A076C2F433F4019FA9236BF85D4A05A83DA5CEB5B183377BC56F6D3
              CA789D9034F9DD95BCD723BB6D769B049274B90C7DFDB0AC1F066A509D845335
              A8ED8077F7C064E631D15AE8BF13AE6FF72FA4DE7700FE3CBA00FF084A9224A9
              E77F0B7B04966D828797C38A8B305D835A0D6AD5CC3787F4BEEC72BBFB6D3872
              4F728EFA676D93CE259D431FF4F541FFF7B0EF0338F8BFBF56E95FF7C2C097F0
              E61918CF3ED157DA6D1ACEEF850FB7C0A3DD7E4EAF686FC193DD7E3117F2B61B
              B62DEFF177E59EBEFC7D0BDCDEED392CA4611859034BBB3D8FB9F47410173267
              D0168349F8FD4C8F9F08EAE920F6C29E63B0A7DBF3580897E0E261183BDEE3BF
              B5D6F39F67AFC2230FC253D96F0EE939FA663F2FAF6F7A3EBFF1DA4A7A8D23BD
              EFBFD6378E59827209CA0924A57FAEFDD49FCF0ACC54A13203D355A85460E625
              78F95B38BFC04FD382FA1B2C40C270F44100AB0000000049454E44AE426082}
          end>
      end
      item
        Name = 'show video'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000084000000840806000000514483
              A700000FAA49444154789CED9D7D7814D5BDC73FBB9BCD9B4978138126218444
              402E160CB51111C58257B4B1D6021715C12AB695F2C8A33EE2458A823E2DF64A
              AD9A42491F5BAE825CA8F02022F222222F620D2F0D22CA6B0209040C44901042
              4C36BB7BFF08CBBECC99DDD9DD99DDD9DDF9CC1FFBCC9933E7FC66E6BB67CEDB
              FC8E094FFA90CC8B4CA61BBD3061C684091366CC58B090E415D78913278E2BBF
              AE304F5CE7CBFDB6C769DFF74CD39D87C32B4DEF634E491C393B94E0B2417CCC
              AC381D391B3C6D171D97B3477ABFA4F7D0170776AF67E379AE2B6F270E6A39C8
              4CCA388A4D9A480F2CACE30F34D370F904638BF7ED0275AC670E3DB04805F12A
              F7729EDAA81B696C91DD1A38C5ABDCEB9281BBC82960001DC8F65B8C19C41F59
              F4A090EB5DBB6E4164D2252A0619441F8F67EFAE289A7DDE23E52CA4990B91B3
              CA2062A491C54D3C7A65DFA3729A243C0160028F5329AA7D1AC43C855839E225
              882B2D2CE5CD2983F8C5A38430046160941006F21882B0027924D10DB39F1A55
              C290D882B8992C6AD84B3536EAB0F33D366A28673D73788911DC4E2792A36D64
              B4D8CC1B5E3D588558A36D92A62403B55404ECC93B4F2D8B789C1174F633DA11
              5B1462F5BAC6ADCC731D4ADC12A2884CB2B92160BC0E643381057CCC59F6B38E
              49F48DE7578B5B10FE46FBE2116B087F867E8CE2EF1CE4205B184D8E0656459D
              C42D21AAB888C367485A2905DCC60A4EB09E39E4C54179E131349FB88238859D
              77F86D5869DCC973ECA59A07E9A58E51D127710501F0087FE351FAB292E91C61
              136DB4069D4607B259C2314A192B9A55101338114CD6D9426942B532442403D7
              93CA387AF2277E4605CB68C3A6786EC1FBCC2435DA17A100DF56C666DE904632
              0421A61B66A651CC113E51248A8FF91369D1363A00862054C002FC926B39C1EE
              80A2F88059BA7E7DF8114462D72182C10EBCC511AEE3465EE33EECB4C9C62D61
              367FE391C819A71E862082E5224E9E661577D383D3EC978D378985CC6068042D
              53054310A1F211DF721303F99A0F64E3BCC8270CA75304AD0A1B4310E1504D1B
              43B99772160A8F2791CC6236D229767A810D41844B034EEEE43176F2B6F0780E
              83799D5F47D8AA90896F4158691FE2FE81C675FE0B3829E1512AD92C3C3E9132
              7E42674D6D5089F815447F5238C0163EA3816A2E328F7164695874D7E3E0A78C
              A28193C2E3A5BCA5EBA6A88478EA8748020EF191A47FA08672CD2B7963C995ED
              9F7898424DF3564AC2754CDD4377D987D2868D3FF09F9AFE5B1732499877155B
              75715713AE63EA7A0A648F594862061BD8CC7CCDEA164FB1905AFE2D09EFCDAD
              FC92EB34C95325E25310A90A869886F15BBE603F77D155F5FC1B70F22C6384C7
              A6F2B2EAF9A9487C0A42295DE9C31AEA788512D5A7B92CA59A7FF1A6247C00F7
              EAB9C591D882003063661A1FB09D85F45259162F305D183ED9E3333A9D6108C2
              45318FB087A38C5171AEE426CE094B89129ED7B4091C0686203CE9482ECB39C1
              3CC691A2529AAFF192242C952C7E4E6F95725095C412C457BCAF28DE1496B183
              E5F455E1339D55D472923D92F0713C1C76DA1A905882788A498C26870B7C1330
              EE40C6B08BE34CF0D38455421BB098DF49C2873345B5524845124B1019A4B092
              931493CF5E56048C9F49371651C9DBFC86ABC278E7BFCB5649583A9DB9597F43
              E389258894CBAD8883B450CC58CA7848D179132963376B1918E26CC93D5CA24A
              208A91DC18527A1A92588248F6E8386E0126B384FBC9931D90F2A41FA3F89C53
              4C664048796F14B4366E62544869694862092249D055FD4F8EF323F2A96069C0
              F3D3E8C85FD9C70AA6D121C857C8C7821262103F0F2A8D08600802A0121B4378
              90BFF05F8AD219CD2B54B0851F93A138EF1D828A6C67F255EF0C0B137D0A42AB
              91488B9FEB6D05A6B29CB1E4729E1301D3EACDAD7CCA6966315C91BDB5D88593
              72FF435FEE20F5258814E01DA6708926CE7088896136F97C312BB8DE15D43298
              0276F34EC0B8C9A4339BCD7CCA9BE42890C557AC9384E5714DC0F32288BE0431
              93918C671EC9A4D3953EBCC9977453D146258200388A8DA14CE00D462BFA427C
              088FF16FBEE206D203A4FBA5242C8F9E8A6C8A10FA12C4833CEFB59F4C3A37AA
              383C1D4C35B0157892958C2697EFA80918FF1AFAB19A6D7E2B9BD55449C272F5
              D585AD1F4198813C6E968477E42AD5F208C529CA2A4E5144213BF8DF80717318
              CCE314CB1EAFE79C24AC13DD83B64943F423882C4C92353900525574FB15AA97
              9C6ADA18C6A38A5E214318217BEC3C1725613AF331AE1F41A4C9D8E2AF651049
              6CC0B3ACE423FEE8379ED5CF08458BC0557416DDC2354D4DDCFF4827C1AF42A3
              26728F3D49C5767A38D7D8876496F216453CE037DE198ECB1EB30BF2B7E862DA
              ED15DC373BDA4EC76C320F2B4D45171CA10A620205CCE7333215FC9B3F6693EC
              B11481B8DB6809C9268DD047710CD02CF3B0AE0AD0940B8660E5908189C54C66
              11958AC4F02E4FF37F1C933D9E2E789DE84C10FAE9366DC4492B9748F611C035
              2AD6C283F13A57443ACB58CDB57E2A899EE9CEE51E66B0D6AFE8BAD04112F6BD
              A0A21945F45342007CCB61495877F2544B5FA9209E6230FFE2B42231347092FB
              E9C574D6064CBD9BA057B25E411F4704D197204E08A69AE5A8F8618B3DC023EB
              82990F98C59FD94D8A8281ABDDBCC360F259AE60EC03A0177D246167149E1B21
              DC8288762B03E0A84010D7325CB5F4EDD8658FDD4E27BE602725CC0E988E0307
              6F309AA14CA02A8855870A182C093BCD29C5E747007D951087D82709EB441EB9
              2AD5756C024158803F72371B39438EE081F9728E638C269727591994574B13D0
              9FBB24E1955407918AE6E84B10FB38220C1FACD288A0CDC751583616B6B080FF
              E643612FA92FE52CA4883EAC0AE15F5D48321982EB38485DD0696988BE0451C1
              6961F8CD14A992BE670971175DD9C37E6EE1F180E7B95A11C398448D1FEF73FE
              1842AE30FC204D21A5A711FA1244356D7C2318221EAE702653209A69C502CCE1
              4ED65047574125CF977A0E5342779E654D8852686718B748C28EB19D061DD4DD
              3CD0972000B6B3481256C4035CAD82AD9DC96033F3798EF58AE6467CCEDF29A2
              3FEBA80F3BEF91023F533B147C0A1061F427884D8259451692B89BFCB0D3FE07
              FB18A6C003BE0307AF711FB7F12B6AFDB44C943290347A0986F6B7F9E9E68E12
              FA13C47A41E714C07D2ABC367C7B41459CA58AFBC8E66956A9B68CED181907A6
              9B64AE358AE84F1035B409BFAA1AC574CDFD3D6EA78C41F465B58A357F13F000
              3325E1956CE67008CB31688CFE0401B0825249582A598CE7879AE4E7C0C1CB8C
              6238935579457872075753C06D92F0F7F8B3AAF9A8843E05B19472E1B8C313CC
              55BD8C70B52266B0416529B4F3045384E1CBF84483DCC2469F82A8C2C6761648
              C2FB70076315CC526E52D8B6DFC67C6E50A91521621069DCCD0B92F07DACA282
              4B9AE4A91A7A5BB7733CF942D77E5FB326A08C47D2C5EF7A16AD34339BDB35FF
              3BACE277C2FC9F60A0C639FB47919F4ABD09C20A9C648FF086065AF4CC047CC9
              7BC2730FB281E2203EC10B95DBE828CCFF3CB5644679765A4C0A02601AC5B20E
              40037D98DF9F14BE61DF95732E52CF2C8647C4498719A86099D0F69705035C91
              266605918189331C12DED8572809787E17CC3C49114F3090AE11AC2F4D6590D0
              E60BD445D40E39625610004F5224BCB96DD874B938C975A4D0C459A1CD2FF293
              689B07C4B820ACC04136086F700DE5BAF8C7B9C8C4C401D6C9DAAADE74E1F088
              695FD736600A0F08FB257A52CC7BFC5517D2B500CB78917E325E619E668CDE1B
              9ADEE8B58470B180F1C27F9E13276FF39B689BC79B3C2C6BDF7B3C176DF3BC88
              E957868B0C4C1CE553D99B5ECAD8A8D86502E673BFAC5D757CADABD71AC48920
              006EA103365AFC961491F4FD984CBB8313397BDAB069E26D3F5CE24610003318
              2AFB009C38D9C9227A46E003A46C2C6CA7CCAF2DCF73ABE67684425C09026031
              93FD3E887A0E6BBA9CD178F2A9E7B05F1B96F38C66F9874BDC09221958CF1CBF
              0FC449FBC2EC81DCFC0443311992FB24DA36325745AF16EA1377820048476AB3
              68B36367352F30922E218D2074C0C4440AD8C6FC80793971B2957961B9418E04
              7129088054600DB3153D28274E6AA9A08C87B89F3CFA91E2351E6201AEC6CC40
              D218430E2F31824F788DEF69549CFE1A6687E8FC38B2C4AD20A0FD41BECE2F14
              3F34DFAD85265A690EF97CD756CAD898599733A67B2A0361A7DD5BDC43F456E4
              B3DA9764D2B186E194A491D34CA490A92CD764C65584897D41B858C2318AC867
              13AF462CCF4DBCCA2072592C703718A3C48F20A0DDE1E8489E612CB9ECE743CD
              F2A9A19C87E8CD489EE1A86A93F575417C09C2C50A6AB99E124693C356FE1294
              E7187F1C602DBFA63F7D19C2123FAE83E28258AD542AA13756A651CC164A69A6
              21A8CAE2313E631EE3184A56B42F4335FC542AF5E3634A4B8E62632E3B98CB0E
              52984A1199F4E707F4A1906E649345672C24D14233E7384D0D4739CC71765317
              F2D7DE314A640491898951E450C377EC8CB293AD16E0731AF99C43C0A1A8DAA2
              43B4AF43E463653FBB7897E3ECA091990CD33C4F8390D15E103399E0E5AA6726
              6B835E9EC82062682F88C13ED3CE53C8A07F04BE8B300809ED05912670D67995
              AEC702131AED05D12A985A6A365E197A45BE95F1530650C7D93053B790CB8F24
              E1C3184427FD39CB4818BACBAFD1212F88D7A9D0C41880996CD42C6D83B088CF
              AE6B8390310461E0852108032F0C411878215FA9FC193D384E4358A95B31B39E
              BD74F159A1F7575CC72E7DAD139150F4A403AB056B91E34F1007384BA50A933F
              4E0A0451C569F6D21C76DA06A1D1243F82ABFD2BA351E0D0AB251E661FC627DA
              0B62171BBCF6CF52C5175CD03C5F8390D05E10BFE77D36F03276DA68E25B1EE3
              D6D8F2939058683F41E62C0E46318354666002A3E6A06F223785EEFB88E56410
              06463F84811786200CBC300461E08521080370BA3F643204610026B70EE45B19
              3F269B6CCE47C21E8308934D47B9436E41387CBA93E3FEDB450311EE57C6058D
              161131D03F36772F915B10C739823DB1BE6334B8CC29B77F0BB720FEC1876C63
              5E540C32881E5B28A58CA5AE5D771DE24B9A59421996CB6E002C2479D63E43C2
              890327F24B193B43F0DBE02FBD50F20925BD4860127CBB22F73C3CE37AC63161
              BAB26F21092BA95849C3898346EA71E264090B28A7D17D8A2F0558E947E7D0AF
              C4206638C0B978F38063606060606060101DF4FF15F6005299C00832C8A4D563
              AD0C4FCF72AE30CFFD70F1AEB99B646AFDD2389ECEBC00924822092B7BF882B7
              38AC923FBC04E587A4F111FFC3771C0FDBF57034B7169AD8C922E67067B46F69
              6CF30A25517F986A6E5B282543DFA5B2BE87BFF3B836DA26A84A3603C88FE822
              5041A36F415C72F7A0C5058D9CE13B7D7704E95B103B29A786F2689BA10A6DB4
              52C92E6AF5FDD59AAEDF67988197B8835BB80727EE9683AB8F5EF4EB8E232F76
              DFB10D57DABE632FAE789E619EF99BB160C672792FC92B7F3B361CD8B1D18203
              3B766C4C6716BB690AFE46448EFF07C2D8E35EB88FB8D70000000049454E44AE
              426082}
          end>
      end
      item
        Name = 'hide video'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000084000000840806000000514483
              A700000FE149444154789CEDDD7BD45475BDC7F1D73C372E7211C8D000014154
              8E8641455E504A3A9251E6418E9AA2A55D24972E7365C788F2B24A3B9AC7244C
              5A16C7BC1C2D5D4A6A8A1702CD129450A314E58E6820A10222C2733B7F3CCEB3
              8661CFE599D933B39FE7D9EFB5F69A35BFFDDBBFDF77F6FECC6FFFAEDF5F420A
              23A8BB9269FD1992A02A4122415515D5D5D4A4C66DA6B999A6E467322C354EF2
              FA4C9F1FC4A94A90484D33258FA6D434D3CE35A7C7C964473E246DC870AE2ADF
              7432D9906A7B3E3626ED09B85F7BDDC3749A684C7D36A9D726F36EA66903CB67
              307B35F57B257200D58FF0E39D6CFDE082F8E8E0C73636CEE3EA03A8DE4B10D7
              73F23B6CA8B491F151DE632B6F5CCFC9491DB41639C338BC3703B21563311D8F
              5E1C309C2392DF5B05D1937E953129A6D2A43EFBD68A6255DA7B64117376B2AD
              9C86C594876EF4FA14E726BFA7564E6B822F612AE7AF0CAA7DC6B47B8653BB62
              4F41B4B6B0F26E4EC5745C524B8858103171091193994E2F885A0CA6A63F55B5
              95362602746A411C4DAF75BCB896FA8D34BE4FE36B2C99C7D55771C2A7E95357
              69232BC5026E4CEDC11ADEF2E7E9B0D461034B73F5E4BDC386DB38FF04FA661C
              EC68670CA736F5373EC9ACE4B94E5B428CA6E7003E962B5E6F064CE5E627D8F2
              128F9CC72119DBEA1D805641641BEDEB88D416F067389489BF62F972164E6660
              29ECAA349DB68458C5BB4D6943D2F9328CE3EFE5B5795C3D384BE75E7BA139E5
              3E745A41BC41E31D7CAB98344EE47B2FB2F6CB0C09C9AC8AD36905015FE597E7
              72C87D5CB682F90DEC6E6B1ABD1970276B663265EF4905ED83660193751632B3
              33B53282A8C311743D8D037FCA1797727703F5F9CE2DF83D33BA56FA47E4417A
              2B630137EE1569612C8840FA5375296357F0C77C44F1043FED5669A373100B22
              04AAF1150E7E8D25B944F1209747F9F5914D109DBA0ED1161A712B2B0EE31337
              704A230D99E24EE28A5FF2D5F259171EB120DAC8BB345FC2DC933860132F658A
              771E73A6734C396D0B83581005F218FFFA14A3FEC18399E25CC91FC7D3A78C66
              154D2C8822584BC3319CBC883941E76BA8BB9DC7FBB4A35EE0581045B295E613
              F9DAB3FC26E8FC40C6FC8C6F94D9AC82E9D082A8D532C4FD91A0852821B28DE6
              499CBB920541E7CF66F667E85B4A1BC2A2C30A62245D5E66E19FD9BA96776771
              5AAF1216DD9B69FA3C13B7F27AD0F999DC1AE5A6E85E2CEC40FD10357885C7D2
              FB07D6B1687C892B79531894A97FE21C869732EF7CE9741D535F60FF4C0FA581
              FA1FF3EFA5FCB7CEE1BCA0BC57F164146E6AA7EB983A826199CE5553339D4717
              7053A9EA16DF66CE06FE9A1E7E10C77D85C34A9167587448417425E718D338BE
              F5022F7D8EFDC2CE7F2BCDDFE5D4A07317714DD8F98549871444BEECC78887D8
              782D93C29EE572176BFFC22DE9E1877372945B1C9D5A1050D5329AF9E0D3CC19
              12F2ECA71F725950F8B494657451A3D30B22C958BEFA3CAB4F0D71AEE47CDE0A
              2A2526F1835236818B2116440AFB32E81E5E9BC5695D424AF306AE4A0FEB4AAF
              2F71504859844AA712C4DFF97D3EF12EE0EEC5DC7348CB24AAA298CB86D7793E
              3DFC34CE2936ED52D0A904F16DCE9BCCC06DFC3357DC519CFA1CEBA76669C2E6
              43036EE7FBE9E1E3B920AC52284C3A95207AD0E53E5E1FCBD017B93757FC9EF4
              BF8D95BFE19BFB14F1CEFF1D4FA68775A7EFD1111C1AEF5482E8F2412B6239BB
              C632653667E573DDD9CC5EC2C3A32868BAE4F3BCB72A401413F84421E995924E
              2588BA94EEF85D98C69DA73338D380542A8732F119DE98C6E185E4FD78406BE3
              534C2C24AD52D2A9045113D055FD5BD67F9CA14BB92BD7F5DDD8F7172CBB974B
              7BB7F115F244400971245F6A4B1AE5A0D30B0256527F145FFE39FF994F3A93B9
              76290B3F498F7CF35E1C5091EDCBD021115B0A184941946A24B23ACBEFDD8D8B
              B8670A83DEE1B55C691DC4717F62D3E58CCFC7DE0D34064DCAFDB788B9838C94
              20BAE00E2E788F1D6FF2CAD94536F9D2A9CAE3F7DECB86310C5BC21DB9E2D6D1
              FD0A16FC895B06E6A1E3BFF3487AD8603E9CEBBA72122941CC60C299CCAAA3FB
              7E8CB885BFF50FD1C67C0401ABA93F86A93732399F15E247F1B5BFF2F78FD13D
              47BA7F4B0F1BCC81F9D8542E2225882FF383D4EF7574FF4488C3D36DA905EEC6
              C5DC3799416FB32E57FC0F73E8033C95ADB2B99655E9618322D6851D19415461
              3047A787EFCB3E61E551885394B9BC319AE18BF9DF5C710732E67CC6663ABF99
              B7D2C3FAB07F5B6D2A259111442F12E97B7240D710C6139214EA25672D0DE338
              379F57C8519C90E9DC3BBC9B1E16351FE3911144B70CB6646B1994937A7C97FB
              1EE327D9E2D5B6D48D03D915E02ABA17FD43302F345AFF91814E23CA48A6A75E
              13623BBD98DF3882BABBB8753467648BF726EB339D6B0CC8BF3A6293995B6F76
              A59D8ED5677858DDF2981F992F850A622AC36EE2CF3DF3F8373FC1FC4CE7BA04
              88BBA1A5173D3244A238869D191ED63E399A726DA1AD6AE841E276A6DDC6CA7C
              C4F03B2EF93FD6643ADF3DE07512354144A6DB743BCDBB79AF2E4D001F0EB116
              DE16AF73A3E97E370F1C9CA592989AEE757C613A0F67135D3F7AA787BD1F50D1
              AC24912921E05FBC9A1EB63F83C34A3F5F417C9B317F61533E62D8CAEBA733E4
              321ECE9578FF805EC9CD79F47194934809623D4BD3C30686B8B0A5318720FA51
              F52097FF0F4BBAE43170B5843BC630F49E3CC63E600823D2C3DECCF3DA72D12A
              884AB732600D2FA4871DCCF8B0D26F6CF10C14C8A7E9F302CF4EE28A5CE934D1
              7423938F61EAAA36EC3A348C31E9619B7823DFEBCB41A44A885758961ED687C1
              8342AAEBD40708A21A3FE1A4C7797360C0034BE72DD64C66D0C5DCD716A79609
              8CE473E9E12B59DB86644A4EA404B18C1541E163421A11AC4F73143680EA85DC
              FC5FFC21A897349D45CC19CD88B905FCAB8753D723E0772C67635BD32A259112
              C4523605851FCDE830D24F2D213EC77ECFF3D2B19C9FEBBA642B621CE7ADCBE2
              7D2E1B473128287C393B0A49AF54444A106B69F867C010F1F83C6732E56227BB
              AB7135273EC4C6FD022A79E96CE6D549ECFF5D1E2A48091F308E63D3C3D6F0F4
              D608D4DD52899420E0696E4B0F1BCD191F0AC1D6BEF458C04DDF635E3E73239E
              E157A319F9089B8BCD7B42809FA9C5792C0528379113C4FC805945D5D49CC4D0
              62D3FE35CBC6E5E101BF89A61B38E578BEBE214BCB245F46D16D48C0D0FE5359
              BAB92B45E404312FA0730A4E09E1B591DE0B1AC416569DC2804B981BD62EB6A7
              667060FA4486DF5A49222788753404ADAA9AC865A5F6F7F834B38FE4900742AC
              F927700633D2C357307F4501DB31949AC80902EE65667A58577A9DC9474B915F
              134DD730713CD3C27845A4F2593E348CE3D3C3EFE78630F3098B480AE22E1605
              8D3B5CC875611711C956C4741E0D55091F7021170485FF36834FCB4A134941AC
              A2FE696E4E0F1FC167A7E4314B79479E6DFBA7B8E96321B5228238926E27F1C3
              F4F065CC5DCA7BA5C8333416446CDFCE33191AE4DAEF1F3C944BC513E8976D3F
              8BDDECBC824F97FADF3097EF07E57F21A34A9C7556F2F253193541D4E2759E0F
              BAA1B9363D4BE06FDC1F74ED721E1DDB86257885723CFB06E5FF0E1B7A567876
              5ABB14045CCAD84C0E4073ADCB1F49977FB22C79CDBB6CBE9CF1E570D25185A5
              DC1D64FB3501035CE5A6DD0AA20789377925E8C65ECBA45CD7F7A3EA62465FC8
              A8FDCA585FBA8823836CDED6D25D5EF17A5BBB15045CCCE8A09BDB40FDF8087A
              60398C2E3BD81264F3957CA6D2F6D1CE05518BE53C1A7483D7B1280AFFB8243D
              49BCCC23996C0D6DB67091B46B5FD7F5B8803382FA250E64ECFDFC220ACAADC6
              DD5C796806AF3097706AB4DB996944B58448723367666A46FE866F56DABE5B38
              27937DF7F3BD4ADB974ABB7E6524E94162357FCA74D36732A51276257013A767
              B26B23FF88D26B8D0E22083896DEF5ECCA565294D3F7639D16072799EC69A0BE
              14DEF68BA5C30802A6734CA607D04CF3B3DC76601916200DA0FA696667B3E507
              1C576A3B0AA14309026E675AB607B19957CF29E1764667327433AF66B3E11EBE
              53AAFC8BA5C309A20EF3B83ADB0369D6B2317B2E373F6D616CCB14BC1B73E5FB
              38D785E6D4A204743841D0F294F379388D343EC00F27D0AF900184DE24CE66D8
              53DC942BAF669A9F6456316E90CB418714042D7E021EE28A7C1E5433CD1B583A
              9BB34E67F0A174491D0FA9C687A81A45B75319781527FC911BDE677BBEE93FC4
              1505F93E2E331D5610B43CC89FF11FF93EB4F463173B76B3B3D0EB93C74CA6B4
              977D39DB754F652E1AB5788B3B8B83F2F1599D4E1DDD6B8B704AB29D4D6733FC
              22EE29C58CAB72D3EE0591E44ED68C66E87CAE2F579EF3B9FE4806DD1EE06EB0
              BDD26104418BC3D1097C670A835EE20FA5CA671D8BCEE2A0097C67751B567FB7
              073A942092DCCB8623983499814FF2F3B6788EC9C6CB3CFC0D461EC251776671
              1DD42168AF95CA7C3888DA4B19BB90993BD9DA96CAE21AFE3C8BD38EA157A57F
              475864AB5446C6C75429594DFD752CBE8EC55DB868343D47F291110CEFCF805E
              F4ADA666173BDF62D33A56BFCAFA256C2C74B5777BA52C82E849622203D7F1F6
              B31576B2B50BCFB0FD195ED172C4A450F23AC4506A5FE2B9DFB17E31DB6730AE
              D479C6144EC9053183A9A9AE7A66F070EF8877ED76664A2E883169D3CEBBD063
              6419D645C41446C905D12DC059E73E217AB88F0997920B6277C01AC6AAF89511
              5932B6323ECFE11BD95264E2D583F8787AF8388EEC134167199D85FDB3ECD191
              51103F0BF02A1B163378BC5469C7144787ECBA8E299C5810317B100B22660F62
              41C4EC41C64AE51739603D5B8B49BC96AA79BCD82F6D87DEAF73D87311DB27A2
              337120BD1F08D88B9C2C8278992D2B4398FCF17A802056B1E94576169B764C61
              ECC832825BF257C6F600875EBB4276FD17131E2517C4733C9AFA7D0BAB5E605B
              A9F38D298C920BE247FCFE51AE69A46107FFFA1AC7B52B3F099D8C924F90D942
              D344A677657A425C71883A659B42F77EB9328A298AB81F22660F6241C4EC412C
              88983D880511B307B12062F620632BE3930C18C03B65B425A64C0C60DF4CE75A
              05D194D69DDCE1D72EC604D2FACAD856A24D4462A24F7D4A3751AB20D6F14A63
              275BC718D3C21B29FE2D5A05F16B1E7E8A59953129A6522C64E66CEE4A7E6FAD
              432CE3FD3B995DFD811B806A6A1245B6429A696A96792BE3E602FC36644BAF90
              7C0A49AF1C2402D6AE647A1EA97153E3244824BF5753534BD75ABA35D3B49DCD
              CD34DFC9CD8BD89E72CD9E0CA3F650FA16FB8362A2CFCBBCD5D13CE0C4C4C4C4
              C4C4C45486C8AFC23E9CAE5339A1073D77A7EC9591EA592E1996FABDD87CD36A
              EE890CB5FEBDE2A43AF3821A6A6AA87D9E176EE5D550DCE175563E4AB7C7F8EF
              B7595FACEBE14A1EBBD8F12CB75DCD8995BEA7ED9A6B9954E98719E6B190993D
              225E2A477AF87B300757DA863019C0E14329E72E506D26D282782FA507AD23B0
              9D37DF8E784750A405F12C8BD6B1A8D276844103BB57F2DC8688AF5A8BFCFBEC
              2A3E7B2C5F486D3924FBE8833E53E264147BFAD84632EDE6B4B19764BCF4564B
              32BF2AAAABA84E90A86A19FB69CDBF91FA261AEBD9D5446323F59771F9127614
              714B4ACEFF03DF72E167C918EA920000000049454E44AE426082}
          end>
      end
      item
        Name = 'check errors'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB0000168449444154789CED9D77785455DEC7BFE7D6A94926994C0A61124A80
              A0184151404450119612403A48776D088AED555F450444A5576159CBA29445B0
              D7755711D4151FB1F0AE8A484208849E104832EDCE2DEF1F6192218464E6E64E
              63E7F33C3C0FF7E69EDF39C9EF7B4F3FBF0BC48913274E9C3871E2C48913274E
              9C3871E2C4F9AF8044BA005AA0E708A6F64EBC6A4C0FF3BD792DB8BE3A964AFC
              EDA8E7934F7F766E58F969C58EB22A498E7419A395981740EF8E7ACBCB77A7BF
              D3C6C6DED4D0CFABDCF2C9E9AF9EBAE18DAF2A8BC25DB65820A60530A57762BB
              7577DA7EE2686268EAD939DBCBFB3CFB56F9976128564C11B30218D5CD6CDF3C
              33A3882660024D33EB8D53D72CFFF8EC8FA12C57AC119302E8DA8637EE7AC67E
              4CC7928460D20992E2BC79DE918C6FF6BB2B4355B658838A74018225C94891AD
              0F647E1AACF30180A38961EB03995FDA12E998FBBD4345CCFD21964DB44D6B95
              CAF6549BBE8585E9BC666ADA435A96299689A926A07FBE21F593C7B34E6961AB
              60D1D18C0F7E749CD0C2562C13333500C710AC9A92B6552B7BABA7DADE35E948
              4CBD00A1206604F0F0404B8FB6696C1FADECD953D8EB9F1D612DD0CA5EAC1213
              6F40A685A6F72F6B75CCC453362DED0A92E2BCFA7F4A92F71D153C5ADA8D2562
              A206583026759AD6CE076A4605CB26A43EA3B5DD5822EA6B80AE6D78E3EE79D9
              9514099D58872E399AF9DE1EC7F150D98F66A2BE065836D1B62494CE07802513
              6C5B7836EADF859010D50218DBC39C73433BFDDDA1CEA78D8DBDE9914116D573
              0BB14CD4CA5ECF11FCBE3467B73D85BD3E1CF9393C4A5987878AD34BCF885238
              F28B16A2B606786C7072EF70391F008C3CB12E1A9F7A7FB8F28B16A2B206B05B
              19E6B7C5AD8E1B79620D77DE37CD3D62D9B5CF7536DCF9468AA8AC01168F4F7D
              2012CE078095936D7FA5A2F2B5080D5127803E57E82D23BB99170795C8094004
              A44304E2010AF26902C501C01B7CFEF9767EC43DB726750A3E656C12555AA729
              E0A7E7B3DFE964E78706F2BC5205C89504D52F7190CB29284ADDCF08AF80B1CB
              30CF14001641FDA6E5D55251BB59C5B967AA65A5E9A7639BA8AA01EEEB9B941F
              B0F3CF01C2F734CECDD5412ABBD0F900A07808BC0768543CA283E2061044DF3E
              C544B7993FCA3A26F014B14BD4D40056334DED5F9653986CA45B35F9B0007876
              3270FD83815C15D8AF6059EA0231065E1E518670ED938792F69608AEC053C51E
              5153032C186BBD2320E703904E1038B6B3013B1F002A9FD301412CF93014B895
              93D216059E2236890A01746DC31BA7F64E7C25A0873D80FBB380F781D6229593
              A0EBBB5E79FAE9637A98B383CE2C8688B8000801D64C4D5B1BF0EE5E0610F604
              2F0000F0EC0A3EDDC2F1A9DB0C7CD4B4949A1371014CEB93D8A16B6BDD84409F
              572AC9451DBE40117EA1A038834BD33299E9FAE4D094BEEA728C7E222A008B91
              220BC658DF0B268D5CAD3E3FB98C04351AF0F1F040CBF6D63696559F73F41251
              01CC1F6D1D9D6AA6DB0595A8194B358A107C3F0000742C49583A31F531F53947
              2F111340E71CDE70D72D491B824D47A5A89F9B21BC02A84C3EE41AD3FC7EF986
              884C4F8792880960CD54DB0A8602176C3AA2AFE938AA811800A2AEFF08005836
              D1B681A1D5A78F46222280C93725E476CFD5DFA926ADE200A85475A7BD19BB0C
              E854250500E465720366F6B75CABDE42F4117601241929F2C238EBBB6AD3130E
              A033D4D5E36C7BB9D9739FB387A7BC9B76191D2D0BFB2F3277A475445A02D351
              B5013D4099550AA04BF337FB24EAA916CF8F4D9DD26C4351425805909FCDE9EF
              ED9BB4B1B976F81EC13B92F00A148D66F527F54A587F5D1B9D491B6B9125AC02
              583D256DA99A8E5F7D286BF07D00CA0440A340311401B56A8A6DF5E570B02C6C
              0298D8CBDCA6677BFD3D5AD8223A8030C135034C960CC26B917B0DD7B5D14D9A
              7C5362707318514858049068A0C88BE36CEF6A654FF106DF11643A4A687EDD73
              210BC658DF4AD0C7F606B2B008E0D911D661E989F4955AD92306806D1F5C3F80
              CDD33E50587A227DE5ECE1298335371C46422E804E764E77DF6D899B34354A01
              4CBBC01D4A08405943B3BB6B46FFA42D1D32590D1B97F0127201AC9E9CB698A5
              4933A65F1A86C9095C0054B212F42A60A07034312C9F688BD903A62115C01D3D
              CDAD7BE5E9A787C236310224C0D26BDD01AC4FBF7CE31343AE3566842E87D011
              320198F51459382EF59D50D98707A003AC05982BB4EF00D627560F98864C00B3
              87A70CCAB0305785CA3E8C00D721B08E20DB21F4916263F580694804D02193E5
              67F64FFA7B286CFBC3766E5A00A1EC00D6E7F121C96F6525C7D67A614804B072
              72DADC40C2B73617BA65D38E0D6507B03E269EB2C5DA0153CD0530ACAB29B36F
              27435876CF28D500DDC40691507700EB33A6877979AF3C7D52F8726C1E9A0A40
              CF112C9D98BA4D4B9B8D41F44D0F07C3D101ACCF8A89B6F5B1323FA8A9001E1B
              9CDC3BC7CAF6D0D266A33000D7443F201C1DC0FA5C9DC38FBCFBD644CD663E43
              896602B05B19E6B182E4B7B4B217284C232301429AB787B039CC1D657D3BD914
              FDF580660258343E75868123C95AD90B14C29CDFECD90054B25273303402584D
              74EEBC51D6D191C93D70341140AF3C7DD2A86EE6A55AD80A1A19A0331B1640B8
              3B80F5B9EB96A40DF9D99C3E7225689A660B8022C0F249B6755A1446154680CB
              6BB81960AE946A620344088602B76252DA8B912B41D3345B00D3FA24E475CEE6
              235AD5B157372C80487400EB73539E7EC6E8EE267BA4CB71299A2580440345E6
              8F4A7D5BABC2A885B65FDC0444B203589F4577D8B647EB01D36609E0E9DB5306
              DB12E90E5A15462D8AE3E209212A59BB4DA0CDA56532D3F5892129B746BA1C0D
              A15A00AD6D2C7B7FBF246D377AA884F000937D6175CFB48C6C07B03E0F0F4ADA
              D6CAC644DD0153D5027861AC7526CF90E8D81ACD0286B102B8ABA5DA7FFA51DE
              887600EBA367A9A4A5136C8F8423AF34C250B731E6B4F1ACA55D019B98D59EE2
              2FF92AA86A987AB4D3257C35C75E11EA20CE4121E1C26DDF0408FC8372E1E3B6
              05A5D67FFEC759AEB55D1AC0EDACA5D53D9CF5D97CDA309ED47BB97F97DC1FAC
              114E3DBCD95B71C0FFBE2A017C3BCFFE4AB7B6BAA9CD28EF7F2DFB8E091F5FF5
              D8A1815A4624BE86D29B96E85BBEDC89D637391ADB2D3A5EFAB3AB64E631C52B
              012A0430A687397BCB8C8C432ACA19E73C0F6F3CDD75E947157BB4B0F5006FEB
              F6249FBE8341DDBE4B05907F97DC1F9428C29E6442DBBBD08609FE3F2F9585EF
              063A0A7B962A5E312801F02CC1BE25395F35E7B36DA14071D4848E114B28C827
              09880EA0ED329856724D3310654DC139977CB4FDAC62FBC973EA3F6ACD8260B5
              BEE5F411AC65B5EF9E0445D8289C99B6CA736A6BB122D4C6494D230CF5942E63
              CA3836F965DFBDBD9273635FC781094109E099E129BDE78C48D9A1B6D09A73BE
              DDAF9CCB433C75717784B00A4CD3BC603B4A40148D0800E0B59D95774E5D7722
              B0C868F5308122AF19729EBB99313FE1BB7750F6FCF36E67C9B01F6597E352E9
              2670291D96E9B27EF5F50F66BA0EB70F5800AD6D2CFBCBE2EC537A964A525368
              CD9100CF57341C5B9A5EECA78C0A129EF4846D6B5820480AC46E4F9524ED39E8
              B9A4C31AC2029ABC656CFD7A3E6DB8C377EF5F62E5BC3B9D25CF54A1E9D0B6CB
              752D274DE092FF0600DF88D52B03EEC5AF9A6C7B3A6A9C0F403E4702723E00C8
              0E02F7670C948A10172A08680266E1B8D4F9C1A449007591F3B77A2BEE1EEF2C
              9E1D88F30160A3505E3B739B4F1B46062480A1D71A330774363E1D4C61438A17
              38373BB83ADDBD938178387A46AD00D0E70AC38383BB18D30379D6048ABC696C
              B3DEDFF92B855303EF731D5E2F0691678522D6C64B35102AB5C9BF888127583E
              292DEC1B3D1AC3FB0705C51BFC08D6B99583D28C3073A160F184D4D7D926F611
              EB40B0C5D06A4557DA501B566785E7D48067DDC73F0E36BF5C4A57BB67A35416
              76372980A786A5F4CBB632DD82CD28640880E70B75DD7AA95C5D9CC050D22E9D
              EB3BA391B8430C80D70C39CFF4604C337CF7D60B6523E77A8E7FA226BF415CE2
              20DFFF7F965CEF352A80F6992CF7D040CB763519850AC50B88A5EAAB72EFBEE8
              DBB67FA9B84304C05A7DF68CDB988439BE7BAF0BE5139F701F55E5932CC232C3
              59CB32DFF53BDE8ABF37FA975C3D39EDB9A899EF3F0FA16BC6FD6A91CBA26F59
              36514FB578715CEA4551D316E9B2C6DECE26ADF45DBFED3D3BF32177E91B6AF3
              59A06BF130871A7F1E9685AF3F112B2FFD2A8DEE6EB2DFDAC91096C58BA0A0D0
              AC502F7233C4134A26DC98B0B67747BDC5773D5F9739740A97B2D977FD2FB172
              DE7DAEC3ABD40E642770291D06B2892FF8AE9F771F9FE485D2F0628E594F9125
              13B48BE8A1258A50731E402D9459BBB268094540AD9D96B69967099EE633FADD
              CBD51DACFDB758BD6A92F3D06CAFCA30A7DD6863E2425D8BEF7DD73BC4AA17DF
              14CF1E042EB11C3C7B78CAA01616A6B3AADC420D055089EA277482892B106E3A
              6472FD3FBC2A67ED83BCED53DFBDEF25E7CB639DC50FB8553A3F8770EC067DCE
              BF7D55FF09C5FBD3FDAEC3FFEBFBF94502C84D67B919FD9236D7BF1F2D1003C0
              F70966E47B21C144160937AEB758743990501B486BAFE4DC38CA517457758093
              3CF5B1139679CFD8669795AA89CBE881727682A3F8C6134ADD5AE44502583C21
              F5B168EBF8D587CD9355D502AC5D8EBA61200040019C9B59B8FCBE84F2ABE4DA
              3EDC717062A54AE767138E7DDFD8766716C57503001910EF771DBEBAFE5AC105
              02E8DBC99052D0C5344F4D86E184B2286073837F93CD8F7BA26E510832E0D8C0
              C2BDB3CEF93F4BCE3786388A46554052E5FC4E944EFFA929774F4B8AEB713E0B
              F141D7E12BDEF69E2DA9FF6CAD0008015E1C9FBA464D866187060CE304D0C981
              FD7DE8541996652ECD02456A860454BFCCC1F36D9DF3BF151D6B863A8A26A975
              FE8DB4D1F281B1ED011BA909CE2103E2C3EE23576DF256FCD1D0F3B50218D5CD
              648FF4FEFE60204620E1710FE8002287F337483521E69BDA23A800F24902F177
              0AE2EF14A4632474A2F102D52F71107EA89B98FA42AC7A7EA4B3E8FE401776EA
              F32726317DABB1CD2133A15B008000A5FA6E5749DBD78533FB2E958600004303
              BF2DCEF9576E3A778B9A8C238A0790CF1054BFCE412AAEF9802401400C0AF8DE
              22F443C49A76BF910940A51270FF8385E73BFAA24FD1119D02EE2A09BA9B25D0
              AD3452831BA85AC3C1FB475DA13EF69E7B629AABE40541656F7F109B90F9B23E
              E7008B9AC01C0E453E39C9597CE50EA9BAACB17404A809E3BAE1DE8C42553947
              094AD5F9F90119000D289EF31F876862C5D8FB0B05C72B1C6467E333840400D7
              5D8471ACB759FD08C50154ADE22116D775BFB6792BEE9BEE3ABC566DFFB48049
              CC5A6FC8DEEF737E8522158D7014E5FFDCC8E6101F04007E5994F3FE15595C4C
              47BC5483B88F42D52A1E8ADF5F5E80527D48F2EC14093C3984EB692094CD3F0D
              6D93619E2180B205FFA62A9540D5721EE2D13AE7FF4D28BFE31177E926B5331B
              C39824FB3A837DBF6FCF5FB922FE71BBA3E8EA5F647740C762C84D79FAA42F67
              B78CA2AD12E1417101E79ED6D556F9E714A9648EE7D89FB60915FB5CE7AB611A
              402FDA94F2A82E7DFEF5B4B1767C4E991598677A1A3C9276C9FCCE12542EE520
              9DAC73FE4BC2E9214FBB8FBDAFF67718C126E5BCA4B7EFA74138002893C5DF86
              3A8BAED927BB033E144F8DBD216150D38F5D7E7876D47D77D8A9C8A7063B0AF3
              5E17CED43A1FA8E93AEC90AACB073A0AEF7DCE73A2A70C8800205711542DE321
              1D096C6149A920A85C72A1F35FF49CECD31CE78F62925AFB3BFFB422FE52E02C
              EC128CF30180EADD511FF0471B2F273CDFD575C056794E8DFAB5912A5301B0D4
              73F29B69AE43AD3C502A01407612542DE7219F685C04720541E5620E92DFA6D5
              D9AE63D72DF49CF8526DD9C7B296B66B0CD9B5CE3FA9787F2E70145EBB5FF604
              F175E41A28BB95B94E6D416215A51A904ED439648BF7CC3781A47BDF7BAE74B2
              B3B89D707E5F915C4D50B98C875CDEB00894B304554B39486535792980FCA4FB
              68E735DED3DF37982000C6B396762BF5F67DD4F9CDEEC715EF0F05D545D7FFA1
              C2F900409D732AA56A0B13ABF8BF8D158A547444F106BCB8F0995875F2CFAE43
              ED25280200C86709AA5670E7EB853A942AA07259DD9BAF00F263AEA3F97F11CA
              7E565BEE495C4AC7E57AFBAF3EE71F95BDDF175417762F543C825A9BD49172EF
              4F6A13C72AFEC7C6CF2AE2A160D37FE8AD3C36CB55DA49393F4D249DA450B954
              07A5EAFC03EE9AA19E7F2DF3A4BBB4CBABDEB25FD496792A6BBD72892EEB3F3E
              E797CAC2EEC18EC21B0EFA1D005103F5F14F8ED79A632016A1FDCE07D829EEC6
              6CC2057D8E7893F7CC1FB3DDC7AEF75D4BC7092A16EB44F91441D53A0E62C985
              6DFE7AA17CAFDAF2DEC5A5E42FD4B7D8EB3BD0715816BE1EE428BCB1A499CE07
              006AE3D7955F0B52B882A94607549A0292A6C8004083707374990FA8B1F39270
              7ACF739E1375C7E44E10E6CC1C9DE8BFEF7085E7D480E6B4F9F770D62E0B7459
              3FFA9C7F4816760E7614F609A6D96A0CAAF084D7BBE09D3303B530164B180778
              6B5FD1023671D11026A9A51A3B4B3D27BF99E33EDECDD71C5052DD49C437BD15
              F7A8DDBD0B00F773B6EB9ED3B5F8C1E7FC62D9F3F96047E12DA51A391F386FF8
              B977CBBFDCBABB6A9656466301AE9B04B9B5547B4A60993EEBAB1C154D0100AC
              124E7D77AFEB705B37E433BE7B7B25E7C6075D47FEA2B67C0FF2B6EECFEA32BE
              F35D17C99ECF063B0AFBF98E756B45EDF88510E0A9DB537A3D5E90FC4E24023E
              4602B98CE0E46CEE0C2F51C9404D1085FE8E0343D4AEC6E5513ADD5F0DD95BEC
              84EB7E63F5FE966ADBE859BCADC7537C46EDD0F40FC9FDD1506751C14945D47C
              6DF2A2016C8B64869ED9DFD27F7477F35351752024441CDF8503BA4DFA5C9FC7
              3F17AB168C751EFC5FB5AF1907824E94CEF483EC527506E9513EADD7E37CFA4E
              DFF53EC9FDDE3067D1EDA743E07CA0890011B9E92CD7A5159FDE369DB3B74C61
              7312F49445C711A38E25463D47121419B2202A2E518120888A5B1015B7D3A354
              B905D9E9161597D3A3383CA2E211454514654882A80882287B6539BAB666B4D8
              63683D5DB17DE0BB7E55281FFBA8BB34E41FBCA8CFE37CDACD8FF2E99FFBAE7F
              93DD6F0F73148E2C53D4C7118813206BF5F67BCA13F215DFBF47F8B41BC399FF
              D37CC66DFEF9EF32B6DB96422E9FAF94473D1C083E34B45DEDEF84FBB8D44B9E
              D9D39267741903FCF3DD616CB7D9023AFA8E305DEE248126BB8CEDB6F91C5196
              902F4DE152AE08659EF3749905FECEFFC298FB4652DCF991C34A68EA5B63FB0F
              FD4570079BDC3E1479CDD7650EF577FE3F8DB9AF2620FABF3170D99341187A8F
              29EF0B7F1168DD1C3CC9A7DFEAEFFC4F8DB97F35C79D1F3D641196F9D994F78D
              BF939EE0D335D9343B9D4DEDEA6FF71363DB7571E747219984A5779BDA7FE4EF
              AC85BA16A39BE3A9C95C72C7B2847CC9BFC317777E149342686A87B1DD267F11
              6C36B49AADC66977B0C9EDFD9DBFDBD4FEA3F8502F063083221F18DAACF417C1
              37C6F6EFB70A62ED601C6BC93D9D90EFF5A5FFC994F75526692A3A509CA84107
              82BFE8EDD3FD455068BEB2B00F6D4A692AED3D5C6A677FE7EF35E57D6B276C94
              C52F8D1310B3785B0F7F679E4EC8F7CED36516E81B98554F250CB55E9F7DBFBF
              68F69AF276ABD980122AE29D0F150C601232D6E9B37F32122ACD77EF882CFC7B
              A1E7C4E45D62757116C519FBB109374C6253D62512BA769F41B1ECF97CA4E3E0
              9F8A35D8C9A3157101A8A42DE1B9F506FB2BFE811B1BE373B16AFE9F9D25B3CF
              A93CF51B2AE20268062C0866F2B69E0FF1B6F774A01ADC4351268BBFCFF51C1F
              B2C97BA6C1E3D991262E000DC8242C7D2F9F3AA82F63BECB4EF13D2B14B1E8FF
              24D77B9F88E7DEDC2E54EC73AA3CF11B274E9C3871E2C48913274E9C3871E2C4
              8913274E9C38DAF0FFC4DCCE1A65F1444B0000000049454E44AE426082}
          end>
      end
      item
        Name = 'translation memory'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB00000F3349444154789CED9D7B7454D5BDC77FE7316766CECCE40599CC4002
              04C8A311480812C582955BBC5220C1F010D13E6EAD5DB52A8F2EA9AD18575757
              5BD75DF65EED6D7959F5BA5CF7B2942B020542B58ABD22C552545EF20641A864
              6608634232EF397BF78F64D2491C927DCECC3E730E733E7F9133BFB3F7667EDF
              D9BF7DF6E37798B2A74FFE8D617933300CCFB02633B02C0F0CCB332C670686E5
              010080617960599E617A3E83A1C0288E318AF7FD8D501C127F6314C7184B03ED
              61803DC6A8C7064B71C0383EC05EEA573E257AFFBF1CADF2318A472EADAE6EA0
              553E093C9FE7AA059613325A2AD32B9604EC808F335A99413AB0439B18DCC818
              02C8715860184304398CE1FC1CC710408E630820C7310490E31802C871869ED5
              EB45EABE7A3AE63DF50ECDC6DC28984AAA6671F66195D96E0709C402089F7A6F
              83EFA5EF3C47B331370ACEEFBDF223DB9405CF66BB1D241821800E38DB0D20C5
              100015B02100037D600820C73104400546372BDE8600E8600820A761F5B3C2AA
              9B86EA0B2304E4368C7E04403C13A8268E5BEF1B278CAAAFEF779165588661FB
              0B361E8FB5BFFEE3CD6AB68D0486E246D24CA349018893E6368B754DBF1ECA0E
              45BADBFCBBFE7D0B0A5C456AB48B1886D54D0FA0D11040D885628C185ED0DE97
              8D8D41605AC89A47D562B865B5D8A8D468520020A75D48D2E0BCBB7E7A002A63
              0053E9242B5F38326F309BC17E229CAD6804493D0CCB99AC95B797A1682092DC
              6DE0148B31C9F5257F183AFA472F495D372A54045078D7633FB04D59407DEF00
              2388CEE207FEFB423A659C7FD8A19BEE9A0694BA2A9D2C8762ACADA7872C4045
              007D073B7316FD088B4E0F80725C0048273D20E47A08A086A49B1F009D99408C
              74D305D20023893877C1A8672E9CA2D996A1A02300A49F184805192130DBDBC7
              290D02735C003AC218036418F3B86979E2C4D9ABB3DD0E52E80800EB67109449
              84D249D6921FFEDF2146108767BB2DA450190374EDDFB43D72F1D04D72EE6118
              86059695254873597D837DDAFD2F90D876FF75E383E1F3073EE87731831D9550
              3AD1EA5EB1E3302B169467AC5015A02280C8D9BD1D91B37B3B68949D4CC19C27
              0A496D3BDF7BE1B5E8671F0568B44328AB13DDCBB71F616D85E368944F134D6E
              082145289D702BA9ADF4C5A51095368C9A6C73AFD8718CB5E68FA6513E6D74B3
              6C990A61E4C4BB48EC50B8EB73E99A2FE34F26C2A8C936D7F2ED47F5EA7C0000
              5E4F6BD7C9301607631A3EE66B24B6D1CF8FEDC874FD4259ADE85EF607DDC5FC
              8150090142E9442B975762EB7711238C11FAD2A82B7CEAFFFD4AEA308F9A5C40
              9AE12C7AF1D06E25755C0FA1AC56742FDFA12CE623291AB978F07F51B8AB1D80
              E51896F9D206528CB00490C8948A24E85D5CC308497D2B9808493D53CE1C076C
              EF26548661198E178491131BB93CE70492E6501140FED7977DDB7ECBD20D24B6
              179FA8E0A54E8FECC746F1A63BA791DA462F1D3E2CB7FCEB21944EB22A753E8E
              06DB3DEB975429153D29CEEFBD7285343F0195EE5FEABA7299D4D65A31A34C49
              1D62DDFC55A4B6A173FB2E28A963207D8F7A0A9C8F6221BF67FD3DD49D2F172A
              02887ACF9E25B575DCF190EC59334BC5F4025371F94C12DBD8D5CFF6C4AF7C1A
              935BC7404C232758DD2B761E666D451572EF45B190DFBBEE9E8AF0A9F734E57C
              004A02889CDF7F9ED4D632B6E1FBF9B356C8CA989D37F3873F20B50D1FDF4D34
              513418BDCE3F949EF3B5F5CB4F404500B1CBC7C331CFE95DA4F645CDBFF8C071
              DB77AA486C4DAE2AB3AD76DE2F49CB0E1CD9F52752DB94F58DA8B1B8576CFF58
              C9AA9DD69D0F40711EA07BFFC65F101B330C3BFC9B6B4E0E5BFCEB450C6F1ED4
              B4B0B16519D13B0B000005FC674227DFF511B763004259ADE85EB9EB30672FAE
              967BAF1E9C0F18236A02E83AF0FA8772375DE6CD7CE8F511ABF7EEB454DE9E72
              8AD7523D73986DF2DD431E194BD0BDFFD5C7415216FECDE50D0EF7CAD6E337EA
              2F3F01350148FE4BF1AE7DAF7C57EE7D82AB7AAE7B65ABDFF5E8D65F250B8115
              0B99E2FBD7EE242E08A378E79E1789C35032A6924AC1F5F0E6834A66F8F4E47C
              00CA53C157DF78F27FA48ECB1F29B9D75A336BB57B65AB7FE453FBB715DCB5EA
              36D7A35B5EE4879511CFFD078FB43E15F79D8DCAAD57185D6F1BB6F4D9A7953E
              EAE9C9F900940580C3D770FBA6554DE9ECBF17DC35F30BE7FFEC2FE631373F40
              5E318AFB773EFD5F72EB328F996A2F6A6CF9296312F3E5DE8BE3916BBEE7EFEB
              79CEE74C726FCF1AD4D7018287775CF6BFF1C454DAF52413F878DBE3B1CF3F91
              B5FA672E9F6A2F98F39355D69A3B5B2CE5531F94736FCF24CF9271A1E3EFB403
              2FC0F07B9E592AAFC5D9439585A0CE77D77EDCF9CE6F9BD4A80B00207864D736
              39F6C2E87A9BF35BEB5E33158DA91FDABA3F381AF479D72E1A1F3EB1BB1D00C0
              5A7547B17DDAB73630167D1C39536D3F807FCB933B00E379F977AE201FC82904
              C723C4437F4BC5F4829287379F64CDB612B9F5A050779B67FDA2AF44CEFEA533
              71CD56376F36C39BF32C95B797848EB47AE496A936AA2E05FBB7B6B45E79F9C1
              B12816A23A4822DDE865A99C51E87AE48D334A9C8FA3419F67DD82EA64E703C3
              023F6CCC0414EEFA5CACFADA6D72CBCC06AAEF05E83EB0E97CDB7FFC6B99D4E5
              3BAE76DDC998C7DE9AE77A78F349251B38512CE4F76CB8B72672EE836BC9D72D
              15D30BADD5331F672D8E91B6290B7FAE87AD1694F6034CB27285A5F90C67E258
              8BDDCA5AF31D5C9ED3C917968D371597D7995C5577B1D63C45AB8019695F599D
              E87A64F31146109D72EF45B190DFBB7E4965F8E49FAF0EFCCC3EA57976E2DF5C
              9E7382A5E2AB85E1D3EF7F916E7B69424500052AE507508230BADEE67E74DB61
              C5933CD7713E302C88754D2DC997EC5316CC0E9F7EFFD5349A4B1DEDF75119C4
              5CDEE070AFD8792AAD499E54CE07004BE58C22CEE1AC49BE26D636ADD67A18D0
              76EB3288B9BCC1E15AB6ED046B718C947B2FC90C9FBDBEF91B03AFF58481E9C4
              5BD7B3012D0168EA19381DE7E368B0DDBB6EF1E0D3BB0C0B625D63CA8D2DC9E3
              022DA2AB730171FFC57D1D6FFFE6211CEA0AF085A52EBE786C95C9593E99CB1F
              51C3D9878D67CD76F7C037A1A7EB7CCFBAC595E1D37B061DC8A5EAFE1388B54D
              ABE1B5C75ED56AD2105D08004783BE8E3F3DB7B8F3EDDFECC1B170E2F2A700B0
              0F005EEE67CC99FA36D49AC7DEE2703DBA95AAF3015277FF7DCDE90D0324E564
              034D0B0085BADBBAF6BEF860E7EEDFBD497CB0A377FD5F2DE703CB8138B9FFE8
              7F20F629CDB3C3A7F768F269808E00D2CC971F397FE0C5AEBF6E7C2EF0E1E613
              28D429FB04A76ACE07004BC5F4A2A1760C89754D2D5A0D039AE8017034E80B9F
              FBE0A5E0D13737058FFEF158FCEA67C4295606A2A6F30100ECF50BE60C65C339
              9C355A0D03EA0A00A3B874CD7B34E6FB745FB4EDD8FBB1CB278E853F3B783E7A
              E950003290584C6DE7F774FF8D4F92986A350C501140E79F7FFF52E0E33FBC8E
              A5581C47BA2352E08B300AF823F18ECB71A57BF486227DE72FAA943B6D4BD2FD
              27D06A18A0971F00A08346D9A9308F996A4FC3F93ECFDA8555E133F2F3190C36
              FA1F8856C380EE67028551936DAE655B3F51DBF9834DFE5C0F2D4E0AE95A0042
              599DA8F47C3E8E067D6D6B143A1F069FFCB91E625D538BD6D606B4D51A19F41C
              D1DE7E8453703E1FC7A3DD9EE7EFBB299D343672BAFF048930A0B44E1AE85200
              691DD18E47AE799FBF6F5C620F9F2208267FAE87D6C280EE04D0735053D911ED
              1EE7DF5F113AF696E2E3620000968A19C4A3FF81682D0C68A7250498464EB08E
              58D9AAE888368E853BBC1B968E4FD7F90000F69B17CC557AAFD6C2806E0490CE
              116D1C0B77789F5F5A113AFEF695B41BC2F260AB9BFF543A4568290CB0A47976
              B249C2F94A0E6AE268B0DDBB61C9F8D0F17794C7FC24ACD5770C5722C264B414
              06B4D18A41104A275A47AC6C3DACE8946E24E06D5BB3B02274E2DD94DBB89460
              AB5F98F601172D85014D0BA027278FB2B42C89499E8C662CE54C20D6CD5334FA
              1F8856C28066052094D58AEE15AD4795A665F1ACBFA7DF899D4C60ADFE17A792
              79875468250C64BF05291046D7DB143FE7C7C21DBE0DF756D248C864AF6FCED8
              F946CEE1ACB154CE28CA54794AD19C002C95330ADDCB5BCF287ECEFFFD37AB32
              19F3FBE0858C75FF0994CC26661A4D09C03A718ECBF5C8964F59ABDD2DF75E14
              0BF9BD1BEE1D9789E7FC946DFBCAD74B329D1358AC6BCCFAB901E2E56073F9CD
              8B8AFFED052A19B7138813E7AC664C9602B9F7E168D0E75DB7A89AE6312C7B7D
              F3DD992E331106B2973F10236201F045A36EB3378CD2DC89D7C4AA1ED5F713F0
              028893E612EDFC0100089F79FFB7968A19CB496CEDF5CDDF089F7A6FA3F2C6A5
              87A642805C54713E24BA7FB2C3AC31CFE95DEDAF3DF613D2B2B31D06742B0014
              0978DB7ED75CA9C69B49ECF577CF27B50D1CDCFA6CACED0471A2CC6C3F0DE852
              002812F07AD62CA88A9CDB97D1E7FC9470261027CD25DEF9133CFAD67E0080E0
              276F12654B07C8EED380EE04A0AAF3A127E70FF1E81FA3389757E21027CC2E91
              93192D9B614013E7024851DBF90000B6FAF943EEFBEF8361F992875E254E959F
              209B4F03BAE901702CDCE159BB5055E703CB8138699E2A2F81CC5618D08D0082
              C7DE7A3AD373FB43D1B3EF5F9D77FB662B0CE8460020C565A77D4D17357F95D9
              7A1AD08F00D4268D8D9F4AC94618E02F2C1FAE389B07C608D23DEA54BEA64393
              2F9AB654DE3E4CE9C64FA588939B5A60D3631B33714E92141EC723AA55A6271C
              0D4BEE56BB4ECE5E5C6DA998AEEAD380110252C0F066106B1B7F968DBAD50E03
              86005260A999E5CA56224BB1B6F1A7C0A89763CB10400AACE3A7DD9CADBAB93C
              E7045349D5E02F4ECA203A9A0954EF67C1D986BB486DFD5B5A6E897FF1770F8A
              85A30C923066588661580658966138130FBC606279B3C97AD3AC465BDDFC6748
              CAE49DE30A639E93AA641AD791005484E3C8BE1724453BDF5DF33792513B0A77
              054905C089F9B6A1AD328311025242D6DB2029DA4DFAC886A221D527B2483004
              90922C6FD49324D5F2C81802480143180218CE249297C9937FD7583D01186380
              14442E7CB81780F911E09EFE1D23840090041821C0F89FD7709C389D9DD4D176
              2D7070EB2A4058028CA4BE327B0B038C7BAE61498AFACE65E41C2309860052D0
              B97BCD4700A0E87D87D72372E140B7EF856FFF6726CBCC047A0A019ACA407EA3
              A027011850C010408E630820C7310490E31802C8710C01E438FA11409A2FA130
              488DF1A5E638BA9909348F99BAD8F9C0CBDA5B5163580E5886CB763392319737
              2C21B5CDFAEC5AF9BA2E4DEE0ACE09308A1B2120C7310490E31802C8710C01E4
              3218234300398E21801CC710408E630820C7310490E3FC03E2B508047AEFCB93
              0000000049454E44AE426082}
          end>
      end
      item
        Name = 'preferences'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D494844520000008A0000008A08060000007587D2
              6400001ED149444154789CED9D77605455F6C7CFBDAF4C4D326993DE43129210
              13962245414044042976015D5044D41FBAABAE6B5B95B5EFAE75112BEABAA828
              22485301E95569E9249924939EC9249924D35FFBFD81B8809364DACBCC847CFE
              9C77CB99E43BF7DE77EEB9E7020C212AD9D9C34D09C3721F0F0E0E89274992F0
              B53DEE827C6DC0604622914893A62FAD66C7DC1D836B0F1A70F9761DD15517D6
              63E35FE96AD17E6E369B5B388EE37D6DA7330C09E522689AA60541101886613C
              6D2B2639FD56F9C2355FF0B105FFFB50E001B75701AE39D081CE7CAF277A5A42
              7AACF697BB5AEABE349BCD3A7F15CE90507E45229148E35233D6D0B474AABEBD
              6D8EBEA1F688A76DA6E58DDD2EDCF1D50C411ED67B219E05ACAF02AC3DD881CA
              B7B76363ABB4C76C7FA55B57BFDE6C36B7F98B702E79A1C864B2A0F0A4ACFBA4
              49050BF9AB9FC915244AA0DF9F5673A6E864AA27ED22842033FFF256DBD21FD5
              2E55E459C0FA4A409A3D3AA272470F32B5931D5D5D8BDBEAAB770B82E089491E
              41FAAC673F409D98768D326BD2C368FCBD5773EAE1BF7DCE8CBD97096D7E32B7
              53AF2F76B76DB95C1ECA65CEC02E57C424F0EAE100EAE16A6EDC723532B642D0
              7F6F7FA4A349BB8F6559CE5D7B3CE592140A2D0BA233D2924CD6192FB35CEA24
              E9C5BF5361E4ED19B187DF3CDDA9D7BBFD96121C95308B4FBF2AC243530157ED
              36EB1A6A56F852240000AE2B3E8021499248CB1DF95DEA15F39B4DF71D26B9D4
              49D2DECA32B9371A14615191EEF615A4543CC84764B85BFD37A813FF31F774EA
              351E37E42197CC88129D3CECA6E0C4DCE7D9EBDFC8B0F5B5B8FC1566D2A36189
              67B6979677EA22DD591B10202431B4C21D53FF87DD049CDDA2F5E5DAE41C835E
              2841A161B14971B15ACB75AFD999A4717257EADA17AC8B48B6CE5D53535EB8E4
              E26704416089840E9248A4319444194BCAE40998A42231C6213416C6B2EA9C4E
              00F068EA413D2D603619BFF4A40D6F316885429224919499B71EF2E65F66BAE2
              4112DCF8AEBC2212E0B21B72839A6AE2049E6714AAA851AAD0A057304146720A
              B55188CE2721EEB21841164A0BB41280928240D0C0230488B579FC1D70F9F6D6
              CE96FA4F3C6EC80B0C4AA184C6A56647A68EF8869DF356569F3E0C6718B36474
              826667B13DE3DA2E216154923D6E240029010088EAAB9A37260BB27C2B6F369B
              DBBDD094C70C3AA1501449860487DCC7CE7CC573910000C8546059B24D05002A
              CF1B73015B0F708C4D2BF8C3020506E15B0FC3B06C4365D183E4D6472B7C6D8B
              27E0EE26B0984D5FF9DA8E730C3AA10000B02CCB199BAA5EC48D27EDBEB6C55D
              08ED615649C3727FD9711EB42E7C841064E58F6EB12EDDD5E75AC26FB17402EE
              D402B1EF5F5A636BDDCAA63327D6F8D29C412B140080F09884D1A137BCFC3D97
              7DBD17162BBE8368F805A86D8FE92ACA4B6338ABD1E54D428C3112CEE2B60D83
              72EA39477B73FDCFF4EE975CF29DF8235CFC28B0DEF5BD3A73E4847645548A4B
              DEE2D894CC3BB3860F379324497962C3A0160A00405D43430A79E0ED7A5FDBE1
              3104059685EB55F1E3E6968725E78EECAF78546CFCCCDCDC118C6CC187EF5B6F
              FB5C1A939CF19827DD0F7AA118BB0C2DA8687D23D84DBE36C52BD8A7AF0C0BBB
              EA9E5DD159A36E75F41C2104E939053BE537BDF986E9BE43241F9B4F0B61A910
              2CC5CF78D2EFA0170A00409DA662BA64E7B3065FDBE12DB8D18B558A994F7F90
              9433EACD739F511445260DCB5E9935F2F22EEEAE2D532173FAB0F3EB5866BF85
              63D27216BADBE7A05ECC020044C725CE53E45DFB347FCD7305E0E9269D9F81DA
              35567ADDA2CEDABAA6B4F89C313F0AD7BD72391F96D2AB13156D7D7C5FCBEE35
              73CC66B3C1E5BE3CB2D48F210802CB42D5EAF01B5FFE1CE7CDBFCAD7F68805E2
              1896DAF617AB7DF6EBCA7E0BF32C48DE9DA4292F2E4C77B59F413BF508B44248
              52AB9A07B34800000482229D12090000268119B38C57859D17CEE72483532898
              80E1A909BCF98163BEB6C4EFE047DD312C3A3EE107845C9B4C06A550B2B3737A
              CCF71DF6B5197E8B7DCEDBE1B12919CB5DA933E88492969DB7D57AD77625B8F8
              8BB994106246C8654905F7D0344D3B5BC7EF8542922441D394535F282A266E3A
              3FF5A96441122CB659018F30E1FE7C75C6A8079D2DEFF742910707C7A5E78E6A
              CDCECDEB49CBFDC3C68898F8CB298A72E88E0E0B8F580B99D3B307DAC640848F
              CD0769C6C4E5726590CA99F27E1FB8A48A4ABADB3A6FB54A084F03646E9FA36A
              3A393BF4F4D735A4AE24B4DB263CDBD552BBCE6EB51AE2E3E2DEE572E662C07E
              B12B1F1070D39E4E4929DFDC5E525AD6EF1FCDEF27F29C9C6CC17CFFD1DF3F10
              78C0BA32C0B5878CA8E95403D95E116D9BFDA68A8F1A1A505CA2F01B4DF7FABF
              DCDCAED79DE8AB985F0B452291C812262F3CC6CD7923D7D7B60C5A040164ABC7
              1B4A8B8B43FB2AE6D76B145578E455307281E7A7A886E81D848057AA7BA41289
              ACAF627EBD46518445DFC6AB129D7E851BC2359051C7D35F2D6EEBE931BED45F
              59BF168A1CD96E3505056624A35FC3DA006F7BFC285F73A8E84C45E93DCE84BE
              F9AD50E472B9CA9A394B0B0069BEB6C529CE3FF0851000260190FFCDECD4D647
              9B51CDA1566D75C554ABD5EA74908EDF0A253832F60A217D8A5F8B04EB2B001F
              F9A094AC3F1CCD036E39F7394220C102170E8800362CAD13B26626B069534841
              11EE3B5BEB8E754836AF5056D76AD3AC26A3C5D5FA7E2B145570D0BF6CE7A7B4
              F22350470D505B1EA931E91BDED63754BF67B55ACDBD9525C92232A8F4606A78
              5CEA3BC2B87BB3F8DCB97103692B0000F9E3DFF4C6139B5668EAAABF70BB0D6F
              1AE42D689AA2D9B0F4EE5F8F6EFA15F4EE970DD6B21D1F6BCB8E3FE24CDA2C96
              65D94E5D7345A7AE795A44B3F672F5BE7FECB52CDB4D0331706B747EDCF208BA
              787B3E00B82D14FF9B4401402A5746C3B0C999BEB6E36284C20D3FB71C583B4E
              5B7CECCFEEE456D3B7341C292B2D9648D65CDB2A867DBDC12BA34029A3EFF1A4
              0DBF144A685CDA0A3EE54AE782710608E97FE6591BD7FD7582A9ADA1CA937604
              9E076D79713ADEF8E0016FD9D62F08832D324743D3B4DB43B45F0A4509E63F09
              A1C9BE36E337106302A64B7790E96C665896653D6DCF62311BDB8E6F5D401E5A
              3560C748848451D11289C4ED83707E2714994C166C4D9B5EEA6B3BCE47FAE174
              6B5559E1346FB6D9DDDE5A673DB5F123AC2BF366B3BD82A286C749648A2477EB
              FB9D502432590C4E1CED376E7BDCD30C662BB34A8CB6F59AD3AFC32F9F9D14A3
              ED8B11E820A0E4416EBB1BFC4E2821E15177A08E6ABF71DBE39D7F2F6DD26A9E
              10A36D8BC5D24DD5EC8900DEE3D9AC5F047918D0B424C7DDFA7E271453A77EA3
              FDF4A655D277AFD493DFDE5F836BF6F2E08534576E61EB01683DD36DB7DB454B
              9FD1DCD23C99285CDFAB1FC66B9012C00411ED76756FDAE20DF4FAB69FF5FAB6
              9F01E0019A2AA6828B778F0F0F0F7B17931235336A31E6B366AABC9249C909B0
              BE127ABA0D6F88D987D5D8D304B587AA21FF565143290482068CB1DBC907FD4E
              28E763671846DF5CBF57DF5C3F1C0020B8B6322932EEFD37213A27148D597C25
              9F3046D4FE514BB1C1DCD17250CC3EEC76BB956C2B0B113DDB30C280101A5CAF
              C7BDD16DE8D46A4A4ECEE56B0EF7198DE5353A6A3B1986E912B30B411080648C
              3162F60100678502706908E51C668BED3B34000B40C45AB0C08BDF9120F00332
              B2D3BC6592BB7503522802C75A80F3F83A9DFE5125869214296A221E8410F0A4
              4227661F0000C8DC01D6498FE972727399F861B98F281472952BF5FD7A8DD21B
              2C63EB06C6E59D7297E153270587A8E3E7198D673E14AB0F922429363CBD0B00
              5CBBAEC54584D024104293D4E6113780A4EDCC3F624B373F42957D2731F3E4D7
              5D2D75FF34F718EA6C369BB5573BC5344E2C388EEB46C6D60E0010F5F5870F8E
              059932E47600104D28CA60559A90352341ACF61DC14766023F29338A9DF408E0
              AE86A59175471643F5812AB2E168B2D1CEBD565759F6E4C5750272EA6159D624
              7435899FD159A6021C96144F5194683FA8F098C4D7B9B429BDDEF2213642483C
              30236E2499396F645996EF972AA4F46247E50252281CC75AA0AB51FCB90700B8
              AB9F1916933C4C14CF2C455114520F4B03994A8CE65D06993BC0CAA29D8E9E05
              A450EC76C6467654860C445F7C68125049A3AE964A255E5FD4C66616BCC24D79
              6258FF250706DC5E052643FB270E9F0DB02D5E41100401180B0BDCC024A6E6E7
              AF9A989A9AD6E9CD3665AAC82049CAA80542588A379BF50854BEADB1BB53E7F0
              D2CD80140A0080CDCEED4316C380F5679FF0507758E2B051DE58AFD012191D9F
              3FF91073ED2BA2BEE9B80A59FF0BD86C7687FB4E012B14435BF3AB84F6D080E5
              BAE70A6E8B089EFFCF0FA41109B19EB4235306ABE2A62E59CFDEBCC6BF8EC932
              16E0184B7B6F477C02562816534FBD507BB87A20FB441953F2A3AF58783C333B
              B70463ECF2B9ED98E48C5BE3262F3A08D31E9F2D867D9E80F595D06334BDD6DB
              73BF3EA4DE17329954999A92D2E38B3C6D886780FA648E56D7D274435753CD09
              9EE77B3D69871002953A363F3632ECB0E5BAD7EC42D2E57E99E5071F78ABB165
              D38BF9269349EFE879C039DC24125A1A9796B3061247A7D846DFE9131B044C81
              7DC9B6A488928DC7A28EFFA7159B5A15DD0C7ED966EE390DACAD0B6322989287
              6406D1E8AF824409ECF8FB83CCC3674B01C067FE92FE202B77582D164BAFBEA9
              80195130C6283E63C4737442FE3C7EFAB3B982C2E32B85BD872000D6570032B7
              037076104829803404F8880C0884C43EC8D406F09F5B3754171DBBA1B7320131
              A244C4254F8A8849FC8C99F7EF042ED47F5E277F0321E023FDEE1892D3A0AE46
              DE6CD0F5791BAADF0A05638C2889549A9E96DA619DF6ACDD96718D5FCEED8301
              7C6A5D79675BCBB6BECAF8AD50789E17D25392CCBFE68BF5DBB97D3040D5EE4D
              EE2FB3815FBF1E779898DB89C613E247280D4250572338138A819B0BA19B21FA
              BDCBC7AF85D2ACADFA82DAFC50AF311243F441E38966F97B9380FA625123AEDE
              C3436F8E34CD9E7A4363D5BAFE9AF3DBA9E71C3DDDDD8F534DA79E80D87CF1E3
              4A070B9C1DE8BDFFB09694962192ACC02ACD892BD461C11B5945743BE45C1FCE
              258E53F1A18900941CE853FF4D301A8D6DFD351910AFC719B97F38C92CDD9E0F
              549FF9E886F8156AC3F2E69AFDDF243136CB05F1A204819142A18C098E4ABC45
              21A51791BCF5329E17EACBCACA92FB6B332084229148E8C489379C646F786F28
              896C3F20631B2F7C74FDA735678A9778B35DBF5EA39CC366B3D92D75851FE0B6
              725F9BE2DF083C48FF3BDFE86D9100F87844C118A3F3C0186302234422840840
              8004013841103896656D8220086963AFA96216AEF3438F9B7F20F9EF8D8D953F
              FF94C8318CCB497EFAC3678B598C31CACECEB6DB95315A20653C50320E2441C0
              5372004A4A0122007806C0DA6341DD0D9836D464B1AC458BEB7F063E61B4AFCC
              F65B84F2ED270D75E5CF8B2112001F8E281863346CE4841AFB926D4EE7EC907D
              32CBCC62BA91B96383DF840FFA05557BEAADDF3EFC58734D85DB39DAFA2320D6
              28E76015D1758DE52726509B5638DC0AFF1D8C15885A518F0EFB1CA2E994DDBE
              F5E957C514094080090500C06EEA36D81B0AD7A3AE865ECBA04E2DA0CD8FEEA3
              DE9F7ADCB8FEE1F9C4FA65850368E280817565C07CBFF2C3C633A7FE2D765F7E
              EF7073447355D19F127E7A693C376F55DE050F7816E0F4FA53FCC1D5BB75B565
              CF99CD962E0000BA51B36D98AED06CBE773F061C905FD921D20D4BD9D2A2C2FB
              07A22FAF8D28945446A5A60DFBC05BEDF585CD66B742C3C956B0197FFB8C6829
              B24BDF9FA2EBD9F4E4B2DAD2137F369B2D5D344DD311F129E3ED36ABADA4B898
              907E304D0FBCE80926060C3634B5992088010978F18A506899824E1E3DFD1477
              CB475911F169973B53272E36E621E46AB2789E91912429030068ACA99C2FFF70
              1AE0E62296F866F95ECBDABB5694159E8CD2EB74C700000892C2A979632B42AE
              5FF9B93A39731A0040D9E9E391B2F7AFEAE86DDF23D06067FD3321213553F469
              07C00B6F3D1279903471CC8CE3ECCD6BB20100F0C92F6A8C3B5E7BA0B5B6FC77
              F10D0441E0D8A4B43FCB838217A3E0B81076F492382E7D8AD37DE1865F004A36
              974B2A7F48EDB6F38F2929F490C0735D5A6DED38ABD5F6DB31035A2AA7930B26
              15318BBECA00004027D66ABABFFFC7427D83E608004076EE881ECB3DBB492025
              011FBE20F9F83AFD995FF6473A71418647782414A922581E3F76D651EEC6F72E
              387A804AB7D45BB63FFF64B3A6E43380B3AFC231C32E7B40191EF32776E64B29
              7C500C78BA6F83DBCE00B1E3B946E8D03635D4565E7D6E3D2255042B12464D3F
              C2DEF2F185361D79BFC2B0E3ADF91DCDDA120080ACECEC3A3EEF6660AE7C7840
              0F887B1B64EE00F4E90DDB3445BF5C276A3FEE5694058706C58F9D7D889DB7CA
              E1F91454BDAFB57DE3DFA6283173455058D4D3CCF4E7E2F8E811EE5BDA1B8C05
              F0AE174F0A15BB348D0DF58B12C6CD3DCACD7B3BCF5151BCFF8DF2B69DAB6776
              B735D500002843C2D489F1B135B6FC85AD28BE20854B1AEF7DFB060054B6B5B9
              67FDA3B7B435D7EF17AD0F772AC943C255B197CFDDDFDF5D7FF48137EC5CDA14
              9A8B71F87FF32AC8DA05D48E670CF6D96FA8FA2A47EE7AA1B479F7C7538D1DAD
              BF5D9B929494F8AC2C3EE76EDB82AF06FCE60B6F813FBF6377FDB1AD33C4CA60
              E9B250E421E16131136EDECDCF7A55FCFFBE4810DF3F59DCBC6FED2493A1BD03
              0040269305C5CD78E03477F5DF02761F09E9CA79FB678B1E6AD094BF2D46FB2E
              BD752843D5EAD8490BF606B2480000B8192FE4C68C9DB35B16A45202004895AA
              0488CB733BFDB73F20A8B370B042BA522A952AC468DF69A1288255A1519316ED
              E266BCE05F6766DD849BF3665EDCE86B0F4A644A69B03AFE5E3EB66060BCD43C
              0BC8A407DC7802C8B22D801B7EF1CA54411CFCB78E03DC4E12842839E79C7653
              7276AB8DAEFE29DA0ACF8A61874FB08D5CDC14537BEC2525B62E37A9BC33A020
              93FEEC812A8B0110C700082C609BD12EB4D7B442DD110BD1DD1862E7E1275377
              D7D716A3A1243A36F66BFBB23D79EE5E62858A37364AF6BD1AD450DF98D7D3D5
              21DA3D402EAD51088240E9051335F6255B02762E3F073AFA61A5E1C7D7E7993B
              753509339657B1D3577A1C934B7D794725D7D95062B59877B136B386B3DBBA04
              81B373765B17C3309D369BAD9365D90B5CC352A9441E7FE5823DDCDC375D8A9D
              C0ED1A3BB5E1DEC6B6E6BADBDA5B9A1C5C35EF5D5CDAF8E0384EA82E3C9291FC
              F982D3ECED6B03362C11177DABEDD9B3FADE8EE6BA92E8A4CC1BF9E1B33C1689
              64DD9D8D5587B764B30CE3D2F112ABD566666A8FED200D75A37955A25375F0F6
              274FDACB766EA8D694BDE0CC55B4DEC0E57999B1DBD8FA93BB4713DF3E502C86
              416283AAF7EBCC3FBEF2B44E5BF113004048B0F2093EDAF36517D95E11E5AA48
              CED1A0297B9AFCEEC1CA7E0B6A8F34CB578DE59B777D78557D55E9F303251200
              37F77AACA61E73EDA14D0592CF6FEBF6B64162421F7997EDD8F4CCF4731E6384
              1020925203E5E1FA8F31831DD3A7DDADCE711C6F68AA79086BF6181D3D479C0D
              F0BABB76DB3E5FFA6849492961369B454DBBEE08B757FAB1EA88476CD39E1125
              EC4E2CD8D4C9A412597FBBC94B22A1E598A0149EE68243B61E6059DEA39897D6
              3ACD36C9F77FBDF09E224100F2BB0735E43B938F371CD934B3A9BE76AD47867A
              805B42A1699AA66273A6833A4BE5657B448557678124E90FD79FF335701CCFD4
              579FB94CF2DE940AF2ABC5C5587BD88A1CE791E913D4D5086663779F87BC9DA1
              B6AE218ADAF15C3D700C50BB9EAF97AF9E60D0EE5E9B5351563CAAAFACD20381
              5B2EFCF0F8B47161F35FDAC3665DEB373775390BA12B05CB677F5CDEA8297BF7
              FCCF298AA2C222A2AE5286472DA5687A2C93358B1572E6A408CA2800AAEF4D66
              72EFBF1A1B37BF3AC26C367B9C39323EE3B28795247F4F9DB6668CD9641CF029
              A637DC124AD665A35B6DCB7EF2AB8C86AE407D3AF7B8E6973D637ABBBB182104
              0A855C1D169570AF4CAEB8850F4B6221F1F2643E695C301F9BFFBBF2F27F8F81
              92D232AF05AA638C515FE9BE7C81CB71811151D113D9294F8A164F884C7A006B
              1700C22004C5F4FB6B760721675E8AA2E2647C7767479DC3E7820046A3496734
              96AF0480951455484A8EEF5005C726CF5751C2EBBC2CAC93CB98C1F329131200
              9360608865DEB4CFDF4402E0C688929193779A59F693DB9E444790655B78A164
              7331DD7A3ACB0A926F59962D068465320A5FCFAB122D42EEDC1C2E779EDCD580
              B85E616D40BD37E554454961813BD531C6482E934528C322272A14CA9B9AB59A
              E5668BC56FA60931E8736438972253380BA8D59157132495CC784B24B61E90AC
              BD49D7D6AA9BDBD3AA3DEE608BFC498A2AA294552786C71C7AEBA0E58F5B9420
              09F2BC5F52024268B29C244B89739E5284CEFE669C714DF03C2F184DA636A3C9
              F42D007CEBB941FE8FE31185A02027335D60E56A0D004F22CE26253856228080
              99917790EC98BB3DDF7812045EFAEE15FAF2E2C22867FE390821C8CC2DA8B32D
              DFEB9588345C7F94976EFA3FCC13D20EC0240B9860006140B6EEF0B2AA1AB960
              33F9DDF0EF4B1C0A2533B7E0847DE90F0562A699203E9A75A0F6F481492CEB78
              41E908841064168C6BB2DDFD83A8B952E4ABC6F22525A5FE9FCE71007138E913
              823D0704F17C69E8E78F2BF4D5C54B5C1109C0D969A1B5493B13176F74E8C1F4
              16AC54558FCECD454300402F423129933F045A94F8170000901D5D9D61E86CEF
              7F6FC3019D2D8DA724075E133576C4E5632497000EFF200AA3D6EBF935CE810C
              F560428A559EB4C10AA804EC7D2631F408C4B1180086D628E7E15028024276D1
              0E49F10CF02CD3E1491366ABFD2BDCC7D9638F11784ABCC603138742C13C1B2C
              DA0F8AA00163E4D1ED5D8CDD5A015631DD163C1EC01DFC80C0F18842500660C5
              B90A47A09540629CEE491B088014771981036A577C2070FCD7E605D29B9ED70B
              9086008D98899E3421912B270ACA286F59F47B3012865E7A2EC4A15010707210
              EB0F85100894DCEAC93F4281D965824AC493A0021ACA967D110E85C291CA2A31
              3B65B2E7080A85D2AD7B54828283E2AC97DD56EB65932E646834F91D8E1D6EAC
              2959CC4EF9820551D129999FBA53373121A14E98B842D4C06EC49A438716B317
              E27053B0A1C33A22EE83A945F6090F9240501871361E712C2B700CCBE6DD24F7
              346B91200F037EE28ACCC88EBF5DD9D658BBCF294349925027A42EB0CC7ABD15
              003C76E1E3FA63803AB5668C102990342D9032004C8064FB5F41639107748603
              317038C61204460008050505A52184089EE7ED82207020085CD4D8B9BBD8F9EF
              6478DCB3C08350B2E5B8B0F3C51F1A34E54FF71644047076173B3231E35AF9CC
              A75E82DC395E39CE4AFEF462B36EC7EAB182C06382402426254A0498B69A7B6A
              6D76BB816118A6FF562E1D5C9E8CB3B3B32D96078E7A2D9A0877D6B2C4E647AA
              1953E72FD61EC37673A76E2FCB321641E05984301912193D5319AA7E94BBEAB1
              643E7DAAD25BFD2ADE19CF1617170D39D69CC4E53944D7D97DB5AA6AD70F5CFA
              54AF9C71E5439349FE8EF519A8A725436E6CBD5DA92BE3C1DCDE21584D362491
              4BF8D4C9118C17CEDD9C0FD65740174B3DE7D54607392E8F280441E0F451534A
              EC776EC812C3A08140FAF51243E5FE6FC359961D72AC3989CBEE4D8EE3787BB7
              6E0FEA6E16C31EF1616DC0EB352D4322710DB7FCE00D55A52B881F9F712B4CC0
              D7908756B5366AABAFF0B51D81865B42611886215B8B05E002ECC5C0DA0D50B6
              4563EC36B87ECAEB12C7ED9DB56A4D551EFDC3530175F698FAE985EEBA332553
              7D6D4720E296AF9A2008949E3F4E63BF6B7BC0E54991BD33DE5A5A5C3474E79C
              8BB82594ECBCFC4ECBBDFB555EB66560107890BF7B85A1A4A830D4D7A604122E
              4F3D393939B68015090000C26059BA4B953962A4DB692A2E455C124AD688820A
              F3B2BD017730FD6204520ACC1DEBB3D372FF70491CDEF2064E0B25362E7E91F5
              9A176CA205340D30822292E4167E3139396DD86BBEB6251070698D12959C759D
              62F6B3AB85E1D705FEEEAAAD87A7D7CC2AAD283E396228A4A07F5C9A7A5A6BCB
              B79AB7FDFD71D0EC0E50B7EC5990C5C0526B66FF7CA6E8C490489CC4E5C56C8B
              A664AD7DF3537FC7F547FB755AE1E681BDA10D7537F55FC6DCC1E28FE71CAC28
              3AEED4BD42439CC52D875B6345E16AFBB78FBC899A8B7A3D9F834C3ABB7DDB33
              AFC8DE196F266A0F8A13D2FF2B64F55E90BD37D988363CB0A34F6F714FAB157F
              3A7F6755F189C962DA3318F128383469F8C8D788DB3E5A2A44A45F1827D25163
              C45F2EDEA9293E3E0F00202A29E37A5564CC1BEC8CE713F8D87CAF25E121EA8E
              00FDFD93C676A375416B55E1770000592346D6DA966C490049D0853F82AE4633
              5ABB605B75F1F19BBCD5FFA584C751C429D9233F81456B6F8290783900006A29
              EEE0D7DFFF656DE9890B2E45C418A3A8A4F445C1AAF0A798F10F84406C9E5A08
              4D76DD60632BE053EB1A25855F46B69BB9DB5AAA4B375C5C66D8889187B9455F
              8D149451675FE53BB546F4C59D1BAB8B8F2F72EB4B0EE19D0BB2D372476E11FE
              F8CDD5D056696037FD65555DF9A995BD95C51823952A2C2F3A5A7D405046B1D6
              3F7EA772B61FF2C767EBD9F21FBF6F6BA879C26834F6B9464ACB19F90D7FEB27
              D385E01816BD77CDD735A527EE71E12B0D71115E3B9710973FF9FFC0A4B73556
              16BFEF4C799AA6E994BCB115AEDCA44E7D7D7779CD810D79CEC6B3266717BC85
              04415A53766A48241EE2B5F582AEE4E0BBFD97FA1F2CCB8A1EA3505B7A720545
              5183E7A2631FE2B53FA2BF46AD336EE6A71FE2428612C60CE114434219C2297C
              76C816638C866765BA1CE05C515945FBEB343798F97FFC8048F27769BE790000
              000049454E44AE426082}
          end>
      end
      item
        Name = 'project properties'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000080000000800806000000C33E61
              CB0000117049444154789CED9D79405357BEC7CFBD377B2061DF038484049210
              9640555CC015714505B50AA24E8B75994EA74EB76967E68D6D7DEDB4B5FA5A37
              ACD67D577C2A75DCB0AEB8A0A0B2882B08540454145942927BDF1F3C9D222039
              59C805CEE73F6E72EEF991EFEF9C7BCEBDBFDFEF02804020100844F740A554E8
              080603B7B51D081B20566AB6887F78DC181CD1A712C7910F58826EF32B8A959A
              2D2065EB444030394D6F1D73972BD54F6D6D534F00B3B501C610A08ADC4E256F
              190F045E9CDF1FE72DEF030A0A0ABBC5FF4057683F034854913BA9E4AD6DC407
              00808679D92058A5AEB6855D3D055A3B804415B9934CDE3616083CDB880F0000
              00C381764E968B3C24A2A88B4DEB31D0D601242191BB5AC4F7685FFCFF8722D8
              A079E67E596088E66457D9D693A0E5F5334015B98B4AD93E06D8BBBF56FCDF43
              91FA26E6CAC1D9778AAE0D254992B2A67D3D0986AD0D78154948E41E3279FB28
              18F10100805990011E37E83F43E2C3412B0790A8341964F2F691B0E2634F4A81
              2EFBE7CD8FEEE59FB3966D3D95D7AE01FCC4018B991C2EB32B0C91A83419D48C
              1DD0231F000098BBD372EF5F3B9B660DBB7A3A1D3A80BDB387A761DC12B97FD4
              883C1697CFB2A6111295661F3563C728CACE1DAE1F6D1D60AD1B7DA338F75C04
              9AFA4DA3DD4B80C0CDCBDF7D606AA65E3E54A1970F057E58EAE5D29CC391CD0D
              F55A4B1B200989DC4FCDD81147F1DDE0C4D73501CEA6A48AA2DC73C1A6F6CD60
              103886E184A9ED7B026D76018E1EBE32E798D9198698858ADF1F67ECFC43FEFD
              0B9951DAC6FA264B75DE22FECE388AEF0A3DC330B64EBB5672F18846D7ACD59B
              DA3F9FCF77F10B54DED23B0554997A8EEE0CB3F2AAAC9503387AFAAA1C07CFD9
              410D7857D15E03C6EEB4FCFB170EBEA1ADAF6B34B773894A73904ADD351C567C
              ACE13160ED4C2DBB9173C61790266B0F00687100CF84CFF20DFD17B89B75A26E
              0AEFC737FEB30670F611BFE134E2CF7B3A121F0000F489E92A51DFF1E7397C01
              DF9C8E4D151F0000C0A1CF8E97155E0933577C440B380000B8FA060E12C67DB0
              99ECF396ACB30686492BD53ED109E7B8F60E76A674285169324D151FDF3EEBD4
              83ECBD09F5CF9F3D36A56F445B70079F40A520FEAFEB294D4AA0B18D0C1396AB
              BDA3279EE50A1C05309D49559A43D4CCDDC3A0C56F7A0A189BA65C2ABF7030AE
              B1A1FE39545BC46BC1C9C6BAA7A0AAA81EB6A161FC32B577FFA4B33CA1B38331
              DF97AA3487C8997B86503C17E891CFDA965C589273345AAB6DB2D80214D102FE
              EC516579F5A94DF1C489AF0B611B1BC67EA7F2EA3FF9244FE8ECF4BAEF494334
              87C9997B87513C6768F1B92B073E2FBEF4AB52A7D3A18BBE15C00100E0D9A307
              E5D527D68DC64E2D81778231FF527B0D9C76D2CED1CDB5BDCFA52ACD113275EF
              108AE7047DDB99B16EDCF9C2EB79F6B0ED10C6F37217F0B4E6B79227BFAE9D80
              9FFDF126EC490CA316ABDC074DCFB277746BB59D0A54471E2367ED1D0C2DBE41
              07B00D8907EEE59DEA0F6B0B028E56B7829F54DEBFF9386BF524FCC21A682720
              E316A9DC62661CB377F6F0040000A94A73CC90BA2786E2C28F7CCE9AE115E5B9
              59897ABD81846D8B80A38D384F1E94E463C77E98EE40B0B75291338CDE190000
              0039E21F2A379C38E2703F2F837C734D0CC57584135FD708383FC555145DCFF5
              816A87309976057A5C712F073FBA749680C1DA40854D95C09C901CF6998A559E
              A322B98E709668EB00735362DE8DFCBC70B8860873E87084D694DD3A8BFDFB9B
              3401C15E47864CF0833929E913096D08B6332DB3243F67124575ED433DE2D96F
              4C432FBCAB88353D037A829BDB694898BB7FF068FE98BFAFA414634456B184D4
              03CE9A613545572FB7BB8BB0260E0E4289878FFF718061B48D8DB4163A8AB872
              A72037C1A898408F00C544DED8CFFF87928FF0B6B421E4FE0F373F3EBBF9C3BA
              BABA07963E37A2738C0E0AF5942A5338E3BFFA1A48623D2DD6FB810F0E549FD9
              32FB795D5D8DC5CE8980022A2AD85BA69EC34EF87611E5DFCFCDDC8EF13DF32E
              5464670C696A78DE60EEB910A6031D16EE230F7D8F35F1FB4F2951948BA99DB2
              372595DDBE7252ACD7361A4C3D07C232402F7ECA8BAF2ED565BCBF047B70ADD6
              940EB1C3FF385F5174310A894F0F4C4E0CF10B0EFF129FBC6A1E70573818D540
              5B07381BC637DC282AB4A3B4F52880932698BCFD292DCAFD94DC35773D5673C7
              B8E7F3677E3CFE5B79891A894F2FCC4E0DF35744A463D337BE091CFD3A8C10E2
              AE1D595B71B738FCE9939A1273FB4358168BE40606A8345BA8E4AD13DB4BE1C6
              B7CF3A7FF7DCFE684ADF8C463E0DB1C81DB0BBF997A7E39BA71DC6EAAB9A5B7D
              B025E540D98583B148FC5E8254A53912F05DA94EFADEDE7A7988E60A9BCD864E
              F342747302949AF56E7EB261388ED332F51CD1056018D21E814020101685CBE5
              DA072B55D52C0ECFAAE9EA081AE2E8E2A2120F4DCD14AFA8A3026312AFB3F9F6
              5C5BDBD413E816AB35576FBF58FEE005FF8545BF13F3E218B167EEB58A8B0707
              36D6D53EB3A56DDD1DDA3B80B348DA5738EAD3D55468A2FAD5CF88FDEF5F7B70
              3E63487D6DCD235BD8D613A0B503087D955297917FCE22C3A674188F481CFAF4
              5AE599ED71CF9F545576A56D3D05DA0643FACB554B3CA2275F7A9DF800006088
              FF52ED3E64F651A18B977F1799D6A3A0E50C200952ED344C5D178DB9051B1D84
              4A9C5A5258767895C65057D58C328A8C87763380972CF40F86E46D0360C40700
              00C3A0F715524F87468260A02D2204B42A14290E0A5947256F1E85D9B942D7EC
              61FF14575674A3D80F958B8383360E101014B2964CDE320A73F23749FC9B79E7
              91F826F0DA4B80C8CF7F2187C3B1FA0D17B15CB9869CBE390E7312C38BBF7624
              12DF0C3A7400472F711896B862A277FFC4236E9E3E83AD658058A648A7A66D1C
              8A390740671DB1D78E2CBB999B8DC43783767701AEA2C0818261EFAE25A366B6
              A4875FDD754977F4EB6DE5778BBFB764E7E2C0E09560FAA6E1C04D0E95810C80
              65C4170A85522F5FFF538002BDB25A2865D0D5B55903B8F9C9E3ED477EB49C0C
              4D12BF3C189A14C57491788876BFCB2E2BBEFA95253AF797062D21A7FE1C8BDB
              487C0000D0EBF5B5A43886DD3C62D16B6B1CF554782BFAB9B572008F00C564FE
              A8BF7D4BB69709EC1D216224ADF8C4EB7F3F7EFCDBF5D3E9E674EC27912FA292
              D287E39ECA20D8B6969EF60DF69E3AD08BCB05BF5C03780786A4F112162F6D57
              FC1778A905BCB84F96072B434CBEEDEA230EFC2396B06C2C2E0A57C1B645D77C
              CB830300808F3CF42FEC09DF2EA2A4433BCDFC35040C6434CD3BEBAA542AA053
              BB3C7D25898CD19FCFC224FDC360DB22F1AD03EEE6EE318431EE5F69947FB4F1
              5B300CC31BE65FC0E52111778D6DE2E2E5D7973B7CE1DF30C568E81230AC75F1
              A568AB671DF0AA87955986FD1F6DC41E5C87AEBFDB9C76541C18DEFF2C41741C
              014C10042E70F5F6751890BA81D2A4B479A4DB19AC75F1A5B772B3C5A4C180C4
              B7023800009415E77D61D8BD600DA8BE01175C41B0803E797BB458DDEF044110
              EDDE5370F112C5BBC4FDE98021F6834E0B51BF0A12DFFABC14ADB4E8CAC7D4CE
              399BB047F7E08A31731D80E1ED7FC7489411975FCD0510B8FBFA71C77CFE4F2A
              7A2E1AF934A5D5A82D29B8B200EC98B50BD4964157EDD04F5AA516A9FA7EF3E2
              6FA197C4DF7DF0ECD358488206F65C48FCAEA3CDB47D37FFF26C7C6B4A26A87B
              0855999B7295E18CB15FCDF596A9E77AC82392DD62665ED20F5A085D590C89DF
              B5B4FB34F04EFEE5C9D24D5332C999BB87C1947727BDC379ECE11F7D82F19D5C
              F5FE03A0F30291F85D4F870F836EE75F1E8DAF9F948D35D6425551A494E344A4
              49E28F42E2DB804E43C264EA881CDDEC5FC2018B6FB5E8A116F1CF75B9F82D6F
              0D53DCD20BFD7A654029B3BA20C8A89840794844912EED481045B02D6E84ADC4
              07A0E51E058EE3B40B8BEB4A8C0E0A0D52859534BF73C28FC22D1744644BF111
              2D40450507ABD4D54D734FBB000B94D645E2D303E8B070855255DF383F9B674E
              A7487CFA60525E8052114C352CB8685287ACB5F1F76EE5654B90F8F4C0A4B9BC
              A0B008E32EEFDBDCF9375B83C4A71F265FCC0B0B0AD89C95038D7E7884C4A727
              66ADE68AAEE70939AB633B2DF58EC4A72F662FE78BAFE7BAB2D38775F8B20724
              3EBD31DB01489204B7AEE778B3D7C597BEFA1912BF17811304268F8ABD2D5E51
              478957D45172CD80BB3841D032FB18F11F2C2A10C160E2124D6C11666866DECA
              3D83467E6FC4D1D95925100AA05E338740201008841188FCFC17DADA06848D90
              29D4B9E2BF9FAF0C5687FE666B5B105D8C7F78CC5AF1B22A8378451D25FEF109
              A550AAEA6D6D534F80F6FB74368BC596C8E435DA37B7D9918EAD3717BCE57D40
              414121EDFF073A43FB7028EFB0C11B1AE79D6B233E000034CCBF008243C29EF6
              F2A82EB3A0F5E8090E097BD834E757B7CEF2F739E943AB8AAFE578A0E4517868
              3974984C26332072C8BEA6B9A73B151F00009AD28EBBC9C2FB955A2254ADB741
              CB192048AD29D1BE7DC40F1070351F39AB622BEE16E74BB55A2D5456536F8676
              432648A57EA84D3B0E2D3E7EF2BBFC8A079503F57A3D74A4526F865633805211
              6C68587011DA29F193DFE55767AD19F7ACBAE29E35ECEAC9BCF6C7B6B7E74317
              6E349560556865C3FC0BD0ED90F8E6D1A103100C26EED477EA7FFB87F65F6B4D
              03180C0643A6D6E434CD3DED0A30B8551C12DF7CDA4DF361B0388C80884105BA
              094B65586D29080633124A6E16F9353636C2158F30027F6564263961990640BE
              6B9038B5A4B0CA4CF1793C9E83C0C5731806E978DD1D0A00AAB9E1F98DC7D595
              D7DBFCEA4C0E8FE91F31384F9FBC5DF1F220A90760DF9F8EDE3BB16D0430E82C
              668842A9AA6F9C778E033BF28953DF17569F583DF6E9C30AA38B54B5079FCF77
              F1E933E69EBEDFBC0EDF7CDE53C19F563463C717E7B69A01D85C3E4714157749
              3F7583A2F5B719004C5C3E5CF9E03255507C0BC30C3A4051E6DD739185465D6D
              4C3B6E33F15F60F00CAB27BD237A9D0390DE112C227B75C3CB1F9FC317F27DFB
              8DBB6498BAA1C3028E0DF3CF03A54C42116CAEC919A24C269329891C7C4837FB
              A0DAD6E2F776D88D5583710000E00A9C843ED113CEE913D33BADDED9B0E02290
              440CBA49B038D0F5557182C07C23871FA292D24702265C7A2112DF3AE0764EAE
              EEDE0392CE1826FC607425AFE6E45D6269F8805B049369F408F6F2F24E0AD4C4
              DE2353760CA5EC3DA08C44E25B0FDC4EE8144305C4DAC3366C4ECD104BC3FADF
              3626F4DBCEC1C5038FFB746CF3CC7DD0C1A2487CEB8257DE2BDEF9FCE0A2F978
              C18136891D9DD13CEB805816DAA7F4D5FA80BF0763F1809F97EB03A6E6CD14D8
              F323F1AD0F0E00000F4B8A32EB0EFE732E96BF0F7A4FAD7DEBB04816A2A9C4DA
              D9C7132C0E2E0F8F2E6F5870B165270101767A6961CD89F471487CEBF2F21A5E
              555A7CE8F92F5FCEC5AE67C03BC19C2C37796864E5EF6FE670F97602DFE16F65
              6A5333A05F05839D5E5AF8386BF5B8DA87E57760DB22E068B588AB2AB971F8F9
              A12FDFC1F34D7082B42CF7A0F0E8FB00C301DFC1C5D5471377160CFD7824EC79
              90F85D4B9B79B9AAA4F80895F9459A80A2D2C99089E2F61A758436354314C47A
              F3BEDEE78D26FD90BF06C21A83C4EF7ADABD305797DE3C861D5A9C660F009C13
              30B9403B659308B0A13715487C1BD1E1CAACAAA4F818F865F1DB7C925C0D4213
              8D7FB15337139F517ED11EDC3ED6D5DDD2864EF7F0AEBEB258FBF88F7FA24293
              A0DFEE65940136149FCBE1D8F1ECECA418FD02A3BA0492D453463D8375F50D1C
              641FFFF13A2A74B2459D8038BDACB0E6F8AA71B55568DAB715463F847711050E
              14C47FF4331536C5224E80C4A707505118CEBED201C2911FADA7C2A69AE50448
              7CFA001D14EA2292440BE23E5C4F454C83DEE60180C4A71BD0AB9F9AB23BE7EA
              0E7F3313BBB2F5166C5B243EFD30392CDCD927B09F306EE1064A33DDA8998038
              BDACB03A6BF5F8A70FCB6E9BDA27C2F2989517E02292F6158E58B899D424BF76
              4D80C4A72F66278638FB48FA0887BFB7918A9AD9EE7B018933CB0A6BB25627D4
              5696415F3210D6C7EC3B208FCAEF5C7876F4FB143C67631B8191F8BD08671F49
              9464D68F375F148A944EFBA2C0C14364D24E01D14D71F29144FA7E5E701689DF
              8B512A8229474FDF4EA38B110804028140D894FF03B037FF60C717E116000000
              0049454E44AE426082}
          end>
      end>
    Left = 820
    Top = 389
  end
  object VirtualImageListSmall: TVirtualImageList
    AutoFill = True
    Images = <
      item
        CollectionIndex = 0
        CollectionName = 'loop'
        Name = 'loop'
      end
      item
        CollectionIndex = 1
        CollectionName = 'next'
        Name = 'next'
      end
      item
        CollectionIndex = 2
        CollectionName = 'pause'
        Name = 'pause'
      end
      item
        CollectionIndex = 3
        CollectionName = 'play to end'
        Name = 'play to end'
      end
      item
        CollectionIndex = 4
        CollectionName = 'Play'
        Name = 'Play'
      end
      item
        CollectionIndex = 5
        CollectionName = 'previous'
        Name = 'previous'
      end
      item
        CollectionIndex = 6
        CollectionName = 'stop'
        Name = 'stop'
      end
      item
        CollectionIndex = 7
        CollectionName = 'zoom in'
        Name = 'zoom in'
      end
      item
        CollectionIndex = 8
        CollectionName = 'zoom out'
        Name = 'zoom out'
      end
      item
        CollectionIndex = 9
        CollectionName = 'zoom selection'
        Name = 'zoom selection'
      end
      item
        CollectionIndex = 10
        CollectionName = 'zoom all'
        Name = 'zoom all'
      end
      item
        CollectionIndex = 11
        CollectionName = 'zoom vertical'
        Name = 'zoom vertical'
      end
      item
        CollectionIndex = 12
        CollectionName = 'always on top'
        Name = 'always on top'
      end
      item
        CollectionIndex = 13
        CollectionName = 'not always on top'
        Name = 'not always on top'
      end
      item
        CollectionIndex = 14
        CollectionName = 'show video'
        Name = 'show video'
      end
      item
        CollectionIndex = 15
        CollectionName = 'hide video'
        Name = 'hide video'
      end
      item
        CollectionIndex = 16
        CollectionName = 'check errors'
        Name = 'check errors'
      end
      item
        CollectionIndex = 17
        CollectionName = 'translation memory'
        Name = 'translation memory'
      end
      item
        CollectionIndex = 18
        CollectionName = 'preferences'
        Name = 'preferences'
      end
      item
        CollectionIndex = 19
        CollectionName = 'project properties'
        Name = 'project properties'
      end>
    ImageCollection = ImageCollection1
    Width = 14
    Height = 14
    Left = 916
    Top = 452
  end
  object VirtualImageList1: TVirtualImageList
    AutoFill = True
    Images = <
      item
        CollectionIndex = 0
        CollectionName = 'loop'
        Name = 'loop'
      end
      item
        CollectionIndex = 1
        CollectionName = 'next'
        Name = 'next'
      end
      item
        CollectionIndex = 2
        CollectionName = 'pause'
        Name = 'pause'
      end
      item
        CollectionIndex = 3
        CollectionName = 'play to end'
        Name = 'play to end'
      end
      item
        CollectionIndex = 4
        CollectionName = 'Play'
        Name = 'Play'
      end
      item
        CollectionIndex = 5
        CollectionName = 'previous'
        Name = 'previous'
      end
      item
        CollectionIndex = 6
        CollectionName = 'stop'
        Name = 'stop'
      end
      item
        CollectionIndex = 7
        CollectionName = 'zoom in'
        Name = 'zoom in'
      end
      item
        CollectionIndex = 8
        CollectionName = 'zoom out'
        Name = 'zoom out'
      end
      item
        CollectionIndex = 9
        CollectionName = 'zoom selection'
        Name = 'zoom selection'
      end
      item
        CollectionIndex = 10
        CollectionName = 'zoom all'
        Name = 'zoom all'
      end
      item
        CollectionIndex = 11
        CollectionName = 'zoom vertical'
        Name = 'zoom vertical'
      end
      item
        CollectionIndex = 12
        CollectionName = 'always on top'
        Name = 'always on top'
      end
      item
        CollectionIndex = 13
        CollectionName = 'not always on top'
        Name = 'not always on top'
      end
      item
        CollectionIndex = 14
        CollectionName = 'show video'
        Name = 'show video'
      end
      item
        CollectionIndex = 15
        CollectionName = 'hide video'
        Name = 'hide video'
      end
      item
        CollectionIndex = 16
        CollectionName = 'check errors'
        Name = 'check errors'
      end
      item
        CollectionIndex = 17
        CollectionName = 'translation memory'
        Name = 'translation memory'
      end
      item
        CollectionIndex = 18
        CollectionName = 'preferences'
        Name = 'preferences'
      end
      item
        CollectionIndex = 19
        CollectionName = 'project properties'
        Name = 'project properties'
      end>
    ImageCollection = ImageCollection1
    Width = 18
    Height = 18
    Left = 916
    Top = 421
  end
  object ImageCollection2: TImageCollection
    Images = <>
    Left = 28
    Top = 381
  end
end
