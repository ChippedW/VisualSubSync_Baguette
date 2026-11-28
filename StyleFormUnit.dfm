object StyleForm: TStyleForm
  Left = 330
  Top = 211
  AutoSize = True
  BorderStyle = bsSingle
  BorderWidth = 4
  Caption = 'SSA/ASS Style Editor'
  ClientHeight = 618
  ClientWidth = 587
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Microsoft Sans Serif'
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = False
  Position = poOwnerFormCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnKeyDown = FormKeyDown
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object TntLabel3: TTntLabel
    Left = 192
    Top = 427
    Width = 393
    Height = 13
    Alignment = taCenter
    AutoSize = False
    Caption = 'Colors'
    Color = clBlack
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWhite
    Font.Height = -11
    Font.Name = 'Microsoft Sans Serif'
    Font.Style = [fsBold]
    ParentColor = False
    ParentFont = False
    StyleElements = []
    Transparent = False
  end
  object TntLabel4: TTntLabel
    Left = 192
    Top = 32
    Width = 393
    Height = 13
    Alignment = taCenter
    AutoSize = False
    Caption = 'Font'
    Color = clBlack
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWhite
    Font.Height = -11
    Font.Name = 'Microsoft Sans Serif'
    Font.Style = [fsBold]
    ParentColor = False
    ParentFont = False
    StyleElements = []
    Transparent = False
  end
  object TntLabel5: TTntLabel
    Left = 192
    Top = 499
    Width = 89
    Height = 13
    Alignment = taCenter
    AutoSize = False
    Caption = 'Outline'
    Color = clBlack
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWhite
    Font.Height = -11
    Font.Name = 'Microsoft Sans Serif'
    Font.Style = [fsBold]
    ParentColor = False
    ParentFont = False
    StyleElements = []
    Transparent = False
  end
  object TntLabel6: TTntLabel
    Left = 192
    Top = 443
    Width = 40
    Height = 13
    Caption = 'Primary :'
  end
  object TntLabel7: TTntLabel
    Left = 272
    Top = 443
    Width = 57
    Height = 13
    Caption = 'Secondary :'
  end
  object TntLabel8: TTntLabel
    Left = 352
    Top = 443
    Width = 41
    Height = 13
    Caption = 'Tertiary :'
  end
  object TntLabel9: TTntLabel
    Left = 432
    Top = 443
    Width = 31
    Height = 13
    Caption = 'Back :'
  end
  object TntLabel10: TTntLabel
    Left = 192
    Top = 4
    Width = 58
    Height = 13
    Caption = 'Style name :'
  end
  object TntLabel13: TTntLabel
    Left = 288
    Top = 499
    Width = 89
    Height = 13
    Alignment = taCenter
    AutoSize = False
    Caption = 'Shadow'
    Color = clBlack
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWhite
    Font.Height = -11
    Font.Name = 'Microsoft Sans Serif'
    Font.Style = [fsBold]
    ParentColor = False
    ParentFont = False
    StyleElements = []
    Transparent = False
  end
  object TntLabel14: TTntLabel
    Left = 384
    Top = 499
    Width = 97
    Height = 13
    Alignment = taCenter
    AutoSize = False
    Caption = 'Spacing*'
    Color = clBlack
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWhite
    Font.Height = -11
    Font.Name = 'Microsoft Sans Serif'
    Font.Style = [fsBold]
    ParentColor = False
    ParentFont = False
    StyleElements = []
    Transparent = False
  end
  object TntLabel15: TTntLabel
    Left = 488
    Top = 499
    Width = 97
    Height = 13
    Alignment = taCenter
    AutoSize = False
    Caption = 'Angle*'
    Color = clBlack
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWhite
    Font.Height = -11
    Font.Name = 'Microsoft Sans Serif'
    Font.Style = [fsBold]
    ParentColor = False
    ParentFont = False
    StyleElements = []
    Transparent = False
  end
  object TntLabel11: TTntLabel
    Left = 192
    Top = 539
    Width = 169
    Height = 13
    AutoSize = False
    Caption = '* available with ASS format only'
  end
  object lblFileStyles: TTntLabel
    Left = 0
    Top = 0
    Width = 185
    Height = 13
    Caption = 'File Styles'
  end
  object lstStyles: TTntListBox
    Left = 0
    Top = 14
    Width = 185
    Height = 260
    ItemHeight = 34
    Style = lbOwnerDrawFixed
    TabOrder = 29
    OnClick = lstStylesClick
    OnDrawItem = lstStylesDrawItem
  end
  object bttCopyToStorage: TTntButton
    Left = 0
    Top = 276
    Width = 185
    Height = 22
    Caption = 'Copy to Storage v'
    TabOrder = 30
    OnClick = bttCopyToStorageClick
  end
  object lblStorageStyles: TTntLabel
    Left = 0
    Top = 304
    Width = 185
    Height = 13
    Caption = 'Storage Styles'
  end
  object lstStorageStyles: TTntListBox
    Left = 0
    Top = 318
    Width = 185
    Height = 238
    ItemHeight = 13
    TabOrder = 31
    OnClick = lstStorageStylesClick
  end
  object bttCopyToFile: TTntButton
    Left = 0
    Top = 558
    Width = 127
    Height = 22
    Caption = 'Copy to File ^'
    TabOrder = 32
    OnClick = bttCopyToFileClick
  end
  object bttDeleteFromStorage: TTntButton
    Left = 129
    Top = 558
    Width = 56
    Height = 22
    Caption = 'Delete'
    TabOrder = 33
    OnClick = bttDeleteFromStorageClick
  end
  object pbPreview: TPaintBox
    Left = 192
    Top = 48
    Width = 393
    Height = 200
    OnPaint = pbPreviewPaint
  end
  object bttFont: TTntButton
    Left = 510
    Top = 256
    Width = 75
    Height = 25
    Caption = 'Font'
    TabOrder = 2
    OnClick = bttFontClick
  end
  object lblFontInfo: TTntLabel
    Left = 192
    Top = 263
    Width = 308
    Height = 13
    Caption = ''
  end
  object grpAlignment: TTntGroupBox
    Left = 192
    Top = 304
    Width = 112
    Height = 118
    Caption = ' Alignment : '
    TabOrder = 3
    object bttAlign7: TSpeedButton
      Left = 8
      Top = 18
      Width = 28
      Height = 28
      GroupIndex = 100
      AllowAllUp = False
      Flat = True
      Caption = #8598
      Tag = 7
      OnClick = bttAlignmentClick
    end
    object bttAlign8: TSpeedButton
      Left = 39
      Top = 18
      Width = 28
      Height = 28
      GroupIndex = 100
      AllowAllUp = False
      Flat = True
      Caption = #8593
      Tag = 8
      OnClick = bttAlignmentClick
    end
    object bttAlign9: TSpeedButton
      Left = 70
      Top = 18
      Width = 28
      Height = 28
      GroupIndex = 100
      AllowAllUp = False
      Flat = True
      Caption = #8599
      Tag = 9
      OnClick = bttAlignmentClick
    end
    object bttAlign4: TSpeedButton
      Left = 8
      Top = 49
      Width = 28
      Height = 28
      GroupIndex = 100
      AllowAllUp = False
      Flat = True
      Caption = #8592
      Tag = 4
      OnClick = bttAlignmentClick
    end
    object bttAlign5: TSpeedButton
      Left = 39
      Top = 49
      Width = 28
      Height = 28
      GroupIndex = 100
      AllowAllUp = False
      Flat = True
      Caption = #8226
      Tag = 5
      OnClick = bttAlignmentClick
    end
    object bttAlign6: TSpeedButton
      Left = 70
      Top = 49
      Width = 28
      Height = 28
      GroupIndex = 100
      AllowAllUp = False
      Flat = True
      Caption = #8594
      Tag = 6
      OnClick = bttAlignmentClick
    end
    object bttAlign1: TSpeedButton
      Left = 8
      Top = 80
      Width = 28
      Height = 28
      GroupIndex = 100
      AllowAllUp = False
      Flat = True
      Caption = #8601
      Tag = 1
      OnClick = bttAlignmentClick
    end
    object bttAlign2: TSpeedButton
      Left = 39
      Top = 80
      Width = 28
      Height = 28
      GroupIndex = 100
      AllowAllUp = False
      Flat = True
      Caption = #8595
      Tag = 2
      OnClick = bttAlignmentClick
    end
    object bttAlign3: TSpeedButton
      Left = 70
      Top = 80
      Width = 28
      Height = 28
      GroupIndex = 100
      AllowAllUp = False
      Flat = True
      Caption = #8600
      Tag = 3
      OnClick = bttAlignmentClick
    end
  end
  object TntGroupBox2: TTntGroupBox
    Left = 320
    Top = 304
    Width = 65
    Height = 49
    Caption = ' Margin L : '
    TabOrder = 4
    object edLMargin: TTntEdit
      Left = 8
      Top = 20
      Width = 49
      Height = 21
      TabOrder = 0
      OnChange = checkChangedSender
    end
  end
  object TntGroupBox1: TTntGroupBox
    Left = 466
    Top = 304
    Width = 81
    Height = 49
    Caption = ' Margin V : '
    TabOrder = 6
    object edVMargin: TTntEdit
      Left = 8
      Top = 20
      Width = 65
      Height = 21
      TabOrder = 0
      OnChange = checkChangedSender
    end
  end
  object edOutline: TTntEdit
    Left = 192
    Top = 515
    Width = 89
    Height = 21
    TabOrder = 7
    OnChange = checkChangedSender
  end
  object chkOpaqueBox: TTntCheckBox
    Left = 192
    Top = 563
    Width = 393
    Height = 17
    Caption = 'Opaque box background (hides burned-in subtitles underneath)'
    TabOrder = 28
    OnClick = chkOpaqueBoxClick
  end
  object bttNew: TTntButton
    Left = 0
    Top = 593
    Width = 41
    Height = 25
    Caption = 'New'
    TabOrder = 8
    OnClick = bttNewClick
  end
  object bttDelete: TTntButton
    Left = 96
    Top = 593
    Width = 41
    Height = 25
    Caption = 'Delete'
    TabOrder = 9
    OnClick = bttDeleteClick
  end
  object bttClose: TTntButton
    Left = 512
    Top = 593
    Width = 75
    Height = 25
    Caption = 'Close'
    TabOrder = 10
    OnClick = bttCloseClick
  end
  object pnlPrimaryColor: TShape
    Left = 192
    Top = 459
    Width = 73
    Height = 25
    OnMouseDown = pnlColorMouseDown
    Brush.Color = clBlack
    Pen.Color = clBtnShadow
  end
  object pnlSecondaryColor: TShape
    Left = 272
    Top = 459
    Width = 73
    Height = 25
    OnMouseDown = pnlColorMouseDown
    Brush.Color = clBlack
    Pen.Color = clBtnShadow
  end
  object pnlOutlineColor: TShape
    Left = 352
    Top = 459
    Width = 73
    Height = 25
    OnMouseDown = pnlColorMouseDown
    Brush.Color = clBlack
    Pen.Color = clBtnShadow
  end
  object pnlBackColor: TShape
    Left = 432
    Top = 459
    Width = 73
    Height = 25
    OnMouseDown = pnlColorMouseDown
    Brush.Color = clBlack
    Pen.Color = clBtnShadow
  end
  object bttCopy: TTntButton
    Left = 48
    Top = 593
    Width = 41
    Height = 25
    Caption = 'Copy'
    TabOrder = 15
    OnClick = bttCopyClick
  end
  object edStyleName: TTntEdit
    Left = 264
    Top = 0
    Width = 321
    Height = 21
    TabOrder = 16
    OnChange = checkChangedSender
  end
  object edShadow: TTntEdit
    Left = 288
    Top = 515
    Width = 89
    Height = 21
    TabOrder = 17
    OnChange = checkChangedSender
  end
  object bttApply: TTntButton
    Left = 192
    Top = 593
    Width = 75
    Height = 25
    Caption = 'Apply'
    TabOrder = 18
    OnClick = bttApplyClick
  end
  object bttReset: TTntButton
    Left = 272
    Top = 593
    Width = 75
    Height = 25
    Caption = 'Reset'
    TabOrder = 19
    OnClick = bttResetClick
  end
  object gbScaleX: TTntGroupBox
    Left = 320
    Top = 373
    Width = 65
    Height = 49
    Caption = ' Scale X* : '
    TabOrder = 20
    object edScaleX: TTntEdit
      Left = 8
      Top = 20
      Width = 49
      Height = 21
      TabOrder = 0
      OnChange = checkChangedSender
    end
  end
  object gbScaleY: TTntGroupBox
    Left = 393
    Top = 373
    Width = 81
    Height = 49
    Caption = ' Scale Y* : '
    TabOrder = 21
    object edScaleY: TTntEdit
      Left = 8
      Top = 20
      Width = 65
      Height = 21
      TabOrder = 0
      OnChange = checkChangedSender
    end
  end
  object edSpacing: TTntEdit
    Left = 384
    Top = 515
    Width = 97
    Height = 21
    TabOrder = 22
    OnChange = checkChangedSender
  end
  object edAngle: TTntEdit
    Left = 488
    Top = 515
    Width = 97
    Height = 21
    TabOrder = 23
    OnChange = checkChangedSender
  end
  object bttHValue: TTntButton
    Left = 536
    Top = 443
    Width = 49
    Height = 17
    Hint = 'Hue'
    Caption = 'H=0'
    ParentShowHint = False
    ShowHint = True
    TabOrder = 24
    OnClick = bttHSLButtonClick
  end
  object bttSValue: TTntButton
    Left = 536
    Top = 459
    Width = 49
    Height = 17
    Hint = 'Saturation'
    Caption = 'S=0'
    ParentShowHint = False
    ShowHint = True
    TabOrder = 25
    OnClick = bttHSLButtonClick
  end
  object bttLValue: TTntButton
    Left = 536
    Top = 475
    Width = 49
    Height = 17
    Hint = 'Lightness'
    Caption = 'L=0'
    ParentShowHint = False
    ShowHint = True
    TabOrder = 26
    OnClick = bttHSLButtonClick
  end
  object TntGroupBox3: TTntGroupBox
    Left = 393
    Top = 304
    Width = 65
    Height = 49
    Caption = ' Margin R : '
    TabOrder = 27
    object edRMargin: TTntEdit
      Left = 8
      Top = 20
      Width = 49
      Height = 21
      TabOrder = 0
      OnChange = checkChangedSender
    end
  end
  object FontDialog1: TFontDialog
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Microsoft Sans Serif'
    Font.Style = []
    Options = [fdAnsiOnly, fdEffects, fdScalableOnly]
    Left = 8
    Top = 280
  end
  object ColorDialog1: TColorDialog
    Options = [cdFullOpen]
    Left = 8
    Top = 312
  end
end
