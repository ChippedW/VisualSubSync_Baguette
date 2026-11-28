object CrispASRSettingsForm: TCrispASRSettingsForm
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'CrispASR'
  ClientHeight = 212
  ClientWidth = 600
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poMainFormCenter
  TextHeight = 15
  object lblInfo: TLabel
    Left = 12
    Top = 10
    Width = 576
    Height = 34
    AutoSize = False
    Caption = ''
    Visible = False
    WordWrap = True
  end
  object lblEngineCaption: TLabel
    Left = 12
    Top = 58
    Width = 39
    Height = 15
    Caption = 'Engine:'
  end
  object shpEngine: TShape
    Left = 70
    Top = 60
    Width = 12
    Height = 12
    Brush.Color = 2105552
    Pen.Color = clGray
    Shape = stCircle
  end
  object lblEngineText: TLabel
    Left = 90
    Top = 58
    Width = 72
    Height = 15
    Caption = 'crispasr.exe'
  end
  object btnEngineDownload: TButton
    Left = 476
    Top = 53
    Width = 112
    Height = 25
    Caption = 'Download...'
    TabOrder = 0
    OnClick = btnEngineDownloadClick
  end
  object lblModelCaption: TLabel
    Left = 12
    Top = 94
    Width = 38
    Height = 15
    Caption = 'Model:'
  end
  object shpModel: TShape
    Left = 70
    Top = 96
    Width = 12
    Height = 12
    Brush.Color = 2105552
    Pen.Color = clGray
    Shape = stCircle
  end
  object lblModelText: TLabel
    Left = 90
    Top = 94
    Width = 160
    Height = 15
    Caption = 'madlad400-3b-mt-q4_k.gguf'
  end
  object btnModelDownload: TButton
    Left = 476
    Top = 89
    Width = 112
    Height = 25
    Caption = 'Download...'
    TabOrder = 1
    OnClick = btnModelDownloadClick
  end
  object lblFolderCaption: TLabel
    Left = 12
    Top = 133
    Width = 36
    Height = 15
    Caption = 'Folder:'
  end
  object edtFolder: TEdit
    Left = 70
    Top = 130
    Width = 398
    Height = 23
    ReadOnly = True
    TabOrder = 2
  end
  object btnChange: TButton
    Left = 476
    Top = 129
    Width = 112
    Height = 25
    Caption = 'Change...'
    TabOrder = 3
    OnClick = btnChangeClick
  end
  object btnClose: TButton
    Left = 476
    Top = 175
    Width = 112
    Height = 25
    Cancel = True
    Caption = 'Close'
    Default = True
    ModalResult = 1
    TabOrder = 4
  end
end
