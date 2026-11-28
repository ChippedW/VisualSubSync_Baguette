object TMNomenclatureModifyForm: TTMNomenclatureModifyForm
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Modify Nomenclature Entry'
  ClientHeight = 190
  ClientWidth = 350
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
    Width = 72
    Height = 13
    Caption = 'Source name:'
  end
  object LabelTranslated: TLabel
    Left = 16
    Top = 64
    Width = 87
    Height = 13
    Caption = 'Translated name:'
  end
  object LabelSeries: TLabel
    Left = 16
    Top = 116
    Width = 64
    Height = 13
    Caption = 'Series name:'
  end
  object EditSource: TEdit
    Left = 16
    Top = 30
    Width = 318
    Height = 21
    TabOrder = 0
  end
  object EditTranslated: TEdit
    Left = 16
    Top = 82
    Width = 318
    Height = 21
    TabOrder = 1
  end
  object EditSeries: TEdit
    Left = 16
    Top = 134
    Width = 318
    Height = 21
    TabOrder = 2
  end
  object ButtonSave: TButton
    Left = 154
    Top = 156
    Width = 90
    Height = 23
    Caption = 'Save'
    Default = True
    TabOrder = 3
  end
  object ButtonCancel: TButton
    Left = 250
    Top = 156
    Width = 84
    Height = 23
    Cancel = True
    Caption = 'Cancel'
    TabOrder = 4
  end
end
