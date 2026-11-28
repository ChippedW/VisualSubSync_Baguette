object TMTerminologyForm: TTMTerminologyForm
  Left = 0
  Top = 0
  Caption = 'Terminology'
  ClientHeight = 496
  ClientWidth = 550
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  PixelsPerInch = 96
  TextHeight = 13
  object LabelSearch: TLabel
    Left = 16
    Top = 12
    Width = 100
    Height = 13
    Caption = 'Search source term:'
  end
  object LabelSeriesFilter: TLabel
    Left = 16
    Top = 60
    Width = 80
    Height = 13
    Caption = 'Filter by series:'
  end
  object LabelCategoryFilter: TLabel
    Left = 16
    Top = 108
    Width = 95
    Height = 13
    Caption = 'Filter by category:'
  end
  object LabelCategory: TLabel
    Left = 16
    Top = 160
    Width = 180
    Height = 13
    Caption = 'Category (optional, for new entries):'
  end
  object LabelTranslated: TLabel
    Left = 16
    Top = 442
    Width = 130
    Height = 13
    Anchors = [akLeft, akBottom]
    Caption = 'Translated text (selected):'
  end
  object EditSearch: TEdit
    Left = 16
    Top = 30
    Width = 200
    Height = 21
    TabOrder = 0
  end
  object ButtonSearch: TButton
    Left = 222
    Top = 29
    Width = 75
    Height = 23
    Caption = 'Search'
    TabOrder = 1
  end
  object ComboSeriesFilter: TComboBox
    Left = 16
    Top = 78
    Width = 200
    Height = 21
    Style = csDropDownList
    TabOrder = 3
  end
  object ComboCategoryFilter: TComboBox
    Left = 16
    Top = 126
    Width = 200
    Height = 21
    Style = csDropDownList
    TabOrder = 4
  end
  object ButtonClearFilters: TButton
    Left = 303
    Top = 29
    Width = 90
    Height = 23
    Caption = 'Clear Filters'
    TabOrder = 2
  end
  object ComboCategory: TComboBox
    Left = 16
    Top = 178
    Width = 200
    Height = 21
    Style = csDropDown
    AutoComplete = True
    TabOrder = 5
  end
  object ListViewResults: TListView
    Left = 16
    Top = 210
    Width = 400
    Height = 220
    Anchors = [akLeft, akTop, akRight, akBottom]
    Columns = <
      item
        Caption = 'Translated'
        Width = 120
      end
      item
        Caption = 'Source'
        Width = 120
      end
      item
        Caption = 'Category'
        Width = 80
      end
      item
        Caption = 'Series'
        Width = 80
      end>
    GridLines = True
    ReadOnly = True
    RowSelect = True
    TabOrder = 6
    ViewStyle = vsReport
  end
  object EditTranslated: TEdit
    Left = 16
    Top = 460
    Width = 400
    Height = 21
    Anchors = [akLeft, akBottom]
    ReadOnly = True
    TabOrder = 7
  end
  object ButtonSave: TButton
    Left = 430
    Top = 29
    Width = 90
    Height = 23
    Anchors = [akTop, akRight]
    Caption = 'Save'
    TabOrder = 8
  end
  object ButtonExport: TButton
    Left = 430
    Top = 60
    Width = 90
    Height = 23
    Anchors = [akTop, akRight]
    Caption = 'Export'
    TabOrder = 9
  end
  object ButtonModify: TButton
    Left = 430
    Top = 91
    Width = 90
    Height = 23
    Anchors = [akTop, akRight]
    Caption = 'Modify'
    TabOrder = 10
  end
  object ButtonDelete: TButton
    Left = 430
    Top = 122
    Width = 90
    Height = 23
    Anchors = [akTop, akRight]
    Caption = 'Delete'
    TabOrder = 11
  end
  object ButtonCopy: TButton
    Left = 430
    Top = 460
    Width = 90
    Height = 23
    Anchors = [akRight, akBottom]
    Caption = 'Copy'
    TabOrder = 12
  end
end
