object TMCompletionHistoryForm: TTMCompletionHistoryForm
  Left = 0
  Top = 0
  Caption = 'Save to TM History'
  ClientHeight = 380
  ClientWidth = 560
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poMainFormCenter
  PixelsPerInch = 96
  TextHeight = 13
  object LabelSeries: TLabel
    Left = 16
    Top = 16
    Width = 34
    Height = 13
    Caption = 'Series:'
  end
  object LabelSummary: TLabel
    Left = 16
    Top = 345
    Width = 300
    Height = 13
    Anchors = [akLeft, akBottom]
    Caption = ''
  end
  object ComboSeries: TComboBox
    Left = 64
    Top = 12
    Width = 250
    Height = 21
    Style = csDropDownList
    TabOrder = 0
  end
  object ListViewHistory: TListView
    Left = 16
    Top = 44
    Width = 528
    Height = 282
    Anchors = [akLeft, akTop, akRight, akBottom]
    Columns = <
      item
        Caption = 'Date/Time'
        Width = 110
      end
      item
        Alignment = taRightJustify
        Caption = 'Subtitles'
        Width = 70
      end
      item
        Caption = 'File'
        Width = 240
      end
      item
        Caption = 'Kind'
        Width = 80
      end>
    GridLines = True
    ReadOnly = True
    RowSelect = True
    TabOrder = 1
    ViewStyle = vsReport
  end
  object ButtonClose: TButton
    Left = 454
    Top = 340
    Width = 90
    Height = 23
    Anchors = [akRight, akBottom]
    Cancel = True
    Caption = 'Close'
    Default = True
    ModalResult = 1
    TabOrder = 2
  end
end
