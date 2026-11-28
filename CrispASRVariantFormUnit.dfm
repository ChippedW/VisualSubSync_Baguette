object CrispASRVariantForm: TCrispASRVariantForm
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Download CrispASR'
  ClientHeight = 404
  ClientWidth = 600
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poMainFormCenter
  OnCreate = FormCreate
  TextHeight = 15
  object lblTitle: TLabel
    Left = 12
    Top = 12
    Width = 300
    Height = 15
    Caption = 'Which version of CrispASR do you want to download?'
  end
  object rbCpu: TRadioButton
    Left = 12
    Top = 42
    Width = 150
    Height = 19
    Caption = 'CPU - Standard'
    TabOrder = 0
    OnClick = VariantClick
  end
  object lblCpuRecommended: TLabel
    Left = 166
    Top = 44
    Width = 80
    Height = 15
    Caption = '(recommended)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clNavy
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblCpuInfo: TLabel
    Left = 32
    Top = 62
    Width = 556
    Height = 30
    AutoSize = False
    Caption =
      'Works on most computers from about 2013 onwards (processors with AVX2). No special drivers needed.'
    WordWrap = True
  end
  object rbCpuLegacy: TRadioButton
    Left = 12
    Top = 98
    Width = 150
    Height = 19
    Caption = 'CPU - Legacy'
    TabOrder = 1
    OnClick = VariantClick
  end
  object lblCpuLegacyInfo: TLabel
    Left = 32
    Top = 118
    Width = 556
    Height = 30
    AutoSize = False
    Caption =
      'For older processors without AVX2. Slower, but works everywhere. Choose it if Standard does not start.'
    WordWrap = True
  end
  object rbVulkan: TRadioButton
    Left = 12
    Top = 154
    Width = 150
    Height = 19
    Caption = 'Vulkan (GPU)'
    TabOrder = 2
    OnClick = VariantClick
  end
  object lblVulkanInfo: TLabel
    Left = 32
    Top = 174
    Width = 556
    Height = 30
    AutoSize = False
    Caption =
      'Graphics card (AMD, Intel or NVIDIA) with up-to-date drivers and about 2 GB of video memory. Can be faster. If it fails, VSS uses the processor instead.'
    WordWrap = True
  end
  object rbCuda12: TRadioButton
    Left = 12
    Top = 210
    Width = 150
    Height = 19
    Caption = 'CUDA 12 (NVIDIA)'
    TabOrder = 3
    OnClick = VariantClick
  end
  object lblCuda12Info: TLabel
    Left = 32
    Top = 230
    Width = 556
    Height = 30
    AutoSize = False
    Caption =
      'NVIDIA graphics cards. The usual choice for NVIDIA. If it fails, VSS uses the processor instead.'
    WordWrap = True
  end
  object rbCuda13: TRadioButton
    Left = 12
    Top = 266
    Width = 150
    Height = 19
    Caption = 'CUDA 13 (NVIDIA)'
    TabOrder = 4
    OnClick = VariantClick
  end
  object lblCuda13Info: TLabel
    Left = 32
    Top = 286
    Width = 556
    Height = 30
    AutoSize = False
    Caption =
      'NVIDIA graphics cards with a very recent driver.'
    WordWrap = True
  end
  object lblWarning: TLabel
    Left = 12
    Top = 322
    Width = 576
    Height = 34
    AutoSize = False
    Caption = ''
    Visible = False
    WordWrap = True
  end
  object btnDownload: TButton
    Left = 396
    Top = 366
    Width = 96
    Height = 25
    Caption = 'Download'
    Default = True
    ModalResult = 1
    TabOrder = 5
  end
  object btnCancel: TButton
    Left = 496
    Top = 366
    Width = 92
    Height = 25
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 6
  end
end
