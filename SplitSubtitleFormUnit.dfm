object SplitSubtitleForm: TSplitSubtitleForm
  Left = 300
  Top = 180
  BorderStyle = bsDialog
  Caption = 'Split subtitle'
  ClientHeight = 232
  ClientWidth = 460
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Microsoft Sans Serif'
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = False
  Position = poOwnerFormCenter
  OnKeyDown = FormKeyDown
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object lblInfo: TTntLabel
    Left = 16
    Top = 14
    Width = 428
    Height = 16
    AutoSize = False
    Caption = 'lblInfo'
  end
  object lblNumParts: TTntLabel
    Left = 16
    Top = 50
    Width = 260
    Height = 16
    AutoSize = False
    Caption = 'Number of parts (equal in lines):'
  end
  object lblBaseName: TTntLabel
    Left = 16
    Top = 88
    Width = 260
    Height = 16
    AutoSize = False
    Caption = 'Name of the files / folder:'
  end
  object lblPreview: TTntLabel
    Left = 16
    Top = 140
    Width = 428
    Height = 40
    AutoSize = False
    WordWrap = True
  end
  object edNumParts: TTntEdit
    Left = 284
    Top = 47
    Width = 60
    Height = 21
    TabOrder = 0
    Text = '2'
    OnChange = edNumPartsChange
  end
  object edBaseName: TTntEdit
    Left = 16
    Top = 108
    Width = 428
    Height = 21
    TabOrder = 1
    OnChange = edBaseNameChange
  end
  object bttSplit: TTntButton
    Left = 272
    Top = 190
    Width = 84
    Height = 27
    Caption = 'Split!'
    Default = True
    ModalResult = 1
    TabOrder = 2
    OnClick = bttSplitClick
  end
  object bttCancel: TTntButton
    Left = 364
    Top = 190
    Width = 80
    Height = 27
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 3
    OnClick = bttCancelClick
  end
end
