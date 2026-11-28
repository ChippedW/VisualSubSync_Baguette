object TMImportConflictsForm: TTMImportConflictsForm
  Left = 0
  Top = 0
  Caption = 'Import: entries that differ'
  ClientHeight = 420
  ClientWidth = 780
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poMainFormCenter
  PixelsPerInch = 96
  TextHeight = 13
  object LabelInfo: TLabel
    Left = 12
    Top = 10
    Width = 756
    Height = 28
    Anchors = [akLeft, akTop, akRight]
    AutoSize = False
    Caption = ''
    WordWrap = True
  end
  object ListViewConflicts: TListView
    Left = 12
    Top = 44
    Width = 756
    Height = 330
    Anchors = [akLeft, akTop, akRight, akBottom]
    Checkboxes = True
    Columns = <
      item
        Caption = 'Term'
        Width = 170
      end
      item
        Caption = 'Yours'
        Width = 200
      end
      item
        Caption = 'In the file'
        Width = 200
      end
      item
        Caption = 'Difference'
        Width = 120
      end
      item
        Caption = 'Series'
        Width = 60
      end>
    GridLines = True
    ReadOnly = True
    RowSelect = True
    TabOrder = 0
    ViewStyle = vsReport
  end
  object ButtonSelectAll: TButton
    Left = 12
    Top = 384
    Width = 90
    Height = 23
    Anchors = [akLeft, akBottom]
    Caption = 'Select All'
    TabOrder = 1
  end
  object ButtonSelectNone: TButton
    Left = 108
    Top = 384
    Width = 90
    Height = 23
    Anchors = [akLeft, akBottom]
    Caption = 'Select None'
    TabOrder = 2
  end
  object ButtonUpdate: TButton
    Left = 546
    Top = 384
    Width = 120
    Height = 23
    Anchors = [akRight, akBottom]
    Caption = 'Update Selected'
    ModalResult = 1
    TabOrder = 3
  end
  object ButtonKeepMine: TButton
    Left = 672
    Top = 384
    Width = 96
    Height = 23
    Anchors = [akRight, akBottom]
    Cancel = True
    Caption = 'Keep All Mine'
    ModalResult = 2
    TabOrder = 4
  end
end
