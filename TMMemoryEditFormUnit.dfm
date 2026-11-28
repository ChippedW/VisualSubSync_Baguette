object TMMemoryEditForm: TTMMemoryEditForm
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Translation Memory Entry'
  ClientHeight = 238
  ClientWidth = 400
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  PixelsPerInch = 96
  TextHeight = 13
  object LabelSource: TLabel
    Left = 16
    Top = 12
    Width = 92
    Height = 13
    Caption = 'Source text (VO):'
  end
  object LabelTranslated: TLabel
    Left = 16
    Top = 82
    Width = 82
    Height = 13
    Caption = 'Translated text:'
  end
  object LabelSeries: TLabel
    Left = 16
    Top = 152
    Width = 64
    Height = 13
    Caption = 'Series name:'
  end
  object MemoSource: TMemo
    Left = 16
    Top = 30
    Width = 368
    Height = 44
    ScrollBars = ssVertical
    TabOrder = 0
  end
  object MemoTranslated: TMemo
    Left = 16
    Top = 100
    Width = 368
    Height = 44
    ScrollBars = ssVertical
    TabOrder = 1
  end
  object EditSeries: TEdit
    Left = 16
    Top = 170
    Width = 368
    Height = 21
    TabOrder = 2
  end
  object ButtonSave: TButton
    Left = 200
    Top = 204
    Width = 90
    Height = 23
    Caption = 'Save'
    TabOrder = 3
  end
  object ButtonCancel: TButton
    Left = 294
    Top = 204
    Width = 90
    Height = 23
    Cancel = True
    Caption = 'Cancel'
    TabOrder = 4
  end
end
