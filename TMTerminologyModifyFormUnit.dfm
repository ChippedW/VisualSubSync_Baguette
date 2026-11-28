object TMTerminologyModifyForm: TTMTerminologyModifyForm
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Modify Terminology Entry'
  ClientHeight = 242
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
    Width = 68
    Height = 13
    Caption = 'Source term:'
  end
  object LabelTranslated: TLabel
    Left = 16
    Top = 64
    Width = 83
    Height = 13
    Caption = 'Translated term:'
  end
  object LabelCategory: TLabel
    Left = 16
    Top = 116
    Width = 71
    Height = 13
    Caption = 'Category (optional):'
  end
  object LabelSeries: TLabel
    Left = 16
    Top = 168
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
  object EditCategory: TEdit
    Left = 16
    Top = 134
    Width = 318
    Height = 21
    TabOrder = 2
  end
  object EditSeries: TEdit
    Left = 16
    Top = 186
    Width = 318
    Height = 21
    TabOrder = 3
  end
  object ButtonSave: TButton
    Left = 154
    Top = 208
    Width = 90
    Height = 23
    Caption = 'Save'
    Default = True
    TabOrder = 4
  end
  object ButtonCancel: TButton
    Left = 250
    Top = 208
    Width = 84
    Height = 23
    Cancel = True
    Caption = 'Cancel'
    TabOrder = 5
  end
end
