object CrispASRTranslateForm: TCrispASRTranslateForm
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMaximize]
  Caption = 'Translate with CrispASR'
  ClientHeight = 300
  ClientWidth = 560
  Color = clBtnFace
  Constraints.MinHeight = 320
  Constraints.MinWidth = 480
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poMainFormCenter
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object lblSourceCaption: TLabel
    Left = 12
    Top = 10
    Width = 95
    Height = 15
    Caption = 'Text to translate:'
  end
  object memoSource: TMemo
    Left = 12
    Top = 30
    Width = 536
    Height = 54
    Anchors = [akLeft, akTop, akRight]
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 0
    TabStop = False
  end
  object lblResultCaption: TLabel
    Left = 12
    Top = 94
    Width = 240
    Height = 15
    Caption = 'Translation (you can edit it before Insert):'
  end
  object memoResult: TMemo
    Left = 12
    Top = 114
    Width = 536
    Height = 104
    Anchors = [akLeft, akTop, akRight, akBottom]
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -14
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentFont = False
    ScrollBars = ssVertical
    TabOrder = 1
  end
  object lblStatus: TLabel
    Left = 12
    Top = 228
    Width = 73
    Height = 15
    Anchors = [akLeft, akBottom]
    Caption = 'Translating...'
  end
  object btnSettings: TButton
    Left = 12
    Top = 263
    Width = 90
    Height = 25
    Anchors = [akLeft, akBottom]
    Caption = 'Settings...'
    TabOrder = 2
    OnClick = btnSettingsClick
  end
  object shpStatus: TShape
    Left = 114
    Top = 270
    Width = 12
    Height = 12
    Anchors = [akLeft, akBottom]
    Brush.Color = 2105552
    Pen.Color = clGray
    Shape = stCircle
  end
  object lblPowered: TLabel
    Left = 132
    Top = 268
    Width = 158
    Height = 15
    Anchors = [akLeft, akBottom]
    Caption = 'Powered by CrispASR MADLAD'
  end
  object btnInsert: TButton
    Left = 376
    Top = 263
    Width = 84
    Height = 25
    Anchors = [akRight, akBottom]
    Caption = 'Insert'
    Default = True
    Enabled = False
    ModalResult = 1
    TabOrder = 3
  end
  object btnCancel: TButton
    Left = 464
    Top = 263
    Width = 84
    Height = 25
    Anchors = [akRight, akBottom]
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 4
  end
  object tmrPoll: TTimer
    Enabled = False
    Interval = 100
    OnTimer = tmrPollTimer
    Left = 300
    Top = 260
  end
end
