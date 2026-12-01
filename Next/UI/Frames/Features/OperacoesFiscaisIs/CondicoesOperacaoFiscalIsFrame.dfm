object frmCondicoesOperacaoFiscalIsFrame: TfrmCondicoesOperacaoFiscalIsFrame
  Left = 0
  Top = 0
  Width = 700
  Height = 330
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  ParentColor = False
  ParentFont = False
  TabOrder = 0
  object gbTipoEmissao: TGroupBox
    Left = 0
    Top = 0
    Width = 240
    Height = 110
    Caption = 'Tipo de emiss'#227'o'
    TabOrder = 0
    object clbTipoEmissao: TCheckListBox
      Left = 12
      Top = 20
      Width = 216
      Height = 80
      ItemHeight = 13
      TabOrder = 0
    end
  end
  object gbNatureza: TGroupBox
    Left = 252
    Top = 0
    Width = 240
    Height = 110
    Caption = 'Natureza'
    TabOrder = 1
    object clbNatureza: TCheckListBox
      Left = 12
      Top = 20
      Width = 216
      Height = 80
      ItemHeight = 13
      TabOrder = 0
    end
  end
  object gbTipoOrgaoPublico: TGroupBox
    Left = 0
    Top = 120
    Width = 492
    Height = 170
    Caption = 'Tipo de '#243'rg'#227'o p'#250'blico'
    TabOrder = 2
    object clbTipoOrgaoPublico: TCheckListBox
      Left = 12
      Top = 20
      Width = 468
      Height = 140
      Columns = 2
      ItemHeight = 13
      TabOrder = 0
    end
  end
end
