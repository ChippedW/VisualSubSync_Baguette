object CrispASRDownloadForm: TCrispASRDownloadForm
  Left = 0
  Top = 0
  BorderIcons = []
  BorderStyle = bsDialog
  Caption = 'Downloading'
  ClientHeight = 132
  ClientWidth = 480
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poMainFormCenter
  OnCloseQuery = FormCloseQuery
  OnDestroy = FormDestroy
  TextHeight = 15
  object lblWhat: TLabel
    Left = 12
    Top = 12
    Width = 456
    Height = 15
    AutoSize = False
    Caption = 'Downloading...'
    EllipsisPosition = epPathEllipsis
  end
  object lblBytes: TLabel
    Left = 12
    Top = 36
    Width = 456
    Height = 15
    AutoSize = False
    Caption = ''
  end
  object pbProgress: TProgressBar
    Left = 12
    Top = 60
    Width = 456
    Height = 18
    Max = 1000
    TabOrder = 0
  end
  object btnCancel: TButton
    Left = 376
    Top = 94
    Width = 92
    Height = 25
    Cancel = True
    Caption = 'Cancel'
    TabOrder = 1
    OnClick = btnCancelClick
  end
  object tmrPoll: TTimer
    Enabled = False
    Interval = 200
    OnTimer = tmrPollTimer
    Left = 200
    Top = 90
  end
end
