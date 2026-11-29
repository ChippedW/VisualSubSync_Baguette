object AboutForm: TAboutForm
  Left = 384
  Top = 180
  AutoSize = True
  BorderIcons = [biSystemMenu]
  BorderStyle = bsSingle
  BorderWidth = 4
  Caption = 'About...'
  ClientHeight = 488
  ClientWidth = 345
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Arial'
  Font.Style = [fsBold]
  KeyPreview = True
  OldCreateOrder = False
  Position = poOwnerFormCenter
  OnCreate = FormCreate
  OnKeyDown = FormKeyDown
  PixelsPerInch = 96
  TextHeight = 14
  object TntLabel1: TTntLabel
    Left = 0
    Top = 0
    Width = 345
    Height = 33
    Cursor = crHandPoint
    Alignment = taCenter
    AutoSize = False
    Caption = 'VisualSubSync_Baguette'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlue
    Font.Height = -24
    Font.Name = 'Arial'
    Font.Style = [fsBold, fsUnderline]
    ParentFont = False
    OnClick = TntLabel1Click
  end
  object Bevel1: TBevel
    Left = 0
    Top = 32
    Width = 345
    Height = 9
    Shape = bsBottomLine
  end
  object TntLabel2: TTntLabel
    Left = 8
    Top = 72
    Width = 109
    Height = 14
    Caption = 'Copyright 2003-2026'
  end
  object TntLabelFansubbers: TTntLabel
    Left = 0
    Top = 90
    Width = 345
    Height = 40
    Cursor = crHandPoint
    Alignment = taCenter
    AutoSize = False
    Caption = 'Based on VisualSubSync 2'#13#10'by fansubbers (www.fansubbers.gr)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlue
    Font.Height = -16
    Font.Name = 'Arial'
    Font.Style = [fsUnderline]
    ParentFont = False
    OnClick = TntLabelFansubbersClick
  end
  object TntLabelItaliansubs: TTntLabel
    Left = 8
    Top = 134
    Width = 300
    Height = 14
    AutoSize = True
    Caption = 'Based on VisualSubSync Enhanced by Italiansubs.net (www.italiansubs.net)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object TntLabelCredits: TTntLabel
    Left = 8
    Top = 148
    Width = 300
    Height = 14
    AutoSize = True
    Caption = 'christophe.paris@free.fr, Kickaha, Nixxo, Red5goahead, Rock3r'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object TntLabelContributors: TTntLabel
    Left = 8
    Top = 164
    Width = 300
    Height = 14
    AutoSize = True
    Caption = 'Contributors: trias, Antonis, Guilbert, nathbot'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object TntLabelSpirit: TTntLabel
    Left = 8
    Top = 186
    Width = 300
    Height = 14
    AutoSize = True
    Caption = 
      'Checks, presets and tools of VisualSubSync Spirit edition by Spi' +
      'rit, improved'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object TntLabelPlugins: TTntLabel
    Left = 8
    Top = 202
    Width = 300
    Height = 14
    AutoSize = True
    Caption = 
      'Check plugins: Spirit, Nathbot, Toff, Thyresias, Dapitch666, Kic' +
      'kaha, Rock3r, trias'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object LabelVersion: TTntLabel
    Left = 8
    Top = 48
    Width = 97
    Height = 19
    Caption = 'Version 0.0.0'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Arial'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Bevel2: TBevel
    Left = 0
    Top = 449
    Width = 345
    Height = 10
    Shape = bsBottomLine
  end
  object TntLabel4: TTntLabel
    Left = 8
    Top = 226
    Width = 289
    Height = 14
    AutoSize = False
    Caption = 'Thanks to the authors of the following components :'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
  end
  object lblVTV: TTntLabel
    Left = 8
    Top = 242
    Width = 217
    Height = 14
    AutoSize = False
    Caption = '- Virtual Treeview by Mike Lischke'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object TntLabel6: TTntLabel
    Left = 8
    Top = 258
    Width = 217
    Height = 14
    AutoSize = False
    Caption = '- Tnt Unicode Controls by Troy Wolbrink'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object lblJS: TTntLabel
    Left = 8
    Top = 274
    Width = 273
    Height = 14
    AutoSize = False
    Caption = '- JavaScript Bridge / SpiderMonkey JavaScript Engine'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object TntLabel8: TTntLabel
    Left = 8
    Top = 290
    Width = 273
    Height = 14
    AutoSize = False
    Caption = '- VSFilter by Gabest'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object TntLabel5: TTntLabel
    Left = 8
    Top = 306
    Width = 273
    Height = 14
    AutoSize = False
    Caption = '- Hunspell by L'#225'szl'#243' N'#233'meth'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object TntLabel10: TTntLabel
    Left = 7
    Top = 322
    Width = 273
    Height = 14
    AutoSize = False
    Caption = '- Matroska (http://www.matroska.org)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object TntLabel12: TTntLabel
    Left = 7
    Top = 338
    Width = 322
    Height = 14
    AutoSize = False
    Caption = '- MKVToolNix (https://mkvtoolnix.download/)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object TntLabel14: TTntLabel
    Left = 7
    Top = 354
    Width = 322
    Height = 14
    AutoSize = False
    Caption = 
      '- Lav Filter 0.82.0 (https://github.com/Nevcairiel/LAVFilters/rele' +
      'ases)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object TntLabel15: TTntLabel
    Left = 7
    Top = 370
    Width = 287
    Height = 14
    AutoSize = False
    Caption = '- Ararat Synapse (http://www.ararat.cz/synapse/doku.php/start)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object TntLabel16: TTntLabel
    Left = 7
    Top = 386
    Width = 287
    Height = 14
    AutoSize = False
    Caption = '- KAZip (http://kadao.dir.bg/)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object TntLabel18: TTntLabel
    Left = 6
    Top = 402
    Width = 287
    Height = 14
    AutoSize = False
    Caption = '- MediaInfo (https://mediaarea.net/MediaInfo)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object TntLabel19: TTntLabel
    Left = 6
    Top = 418
    Width = 287
    Height = 14
    AutoSize = False
    Caption = '- FFMpeg (https://ffmpeg.org)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object TntLabel7: TTntLabel
    Left = 6
    Top = 434
    Width = 287
    Height = 14
    AutoSize = False
    Caption = '- Subtitle Edit (http://www.nikse.dk/subtitleedit)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Arial'
    Font.Style = []
    ParentFont = False
    Transparent = True
  end
  object bttOk: TTntButton
    Left = 8
    Top = 463
    Width = 329
    Height = 25
    Caption = 'OK'
    TabOrder = 0
    OnClick = bttOkClick
  end
end
