inherited frmRegraFiscalIsCadastroFrame: TfrmRegraFiscalIsCadastroFrame
  Width = 750
  Height = 404
  Font.Height = -11
  inherited pnCampos: TPanel
    Height = 230
    object lblClassificacao: TLabel
      Left = 51
      Top = 16
      Width = 61
      Height = 13
      Alignment = taRightJustify
      AutoSize = False
      Caption = 'Classifica'#231#227'o'
    end
    object lblDescricao: TLabel
      Left = 66
      Top = 59
      Width = 46
      Height = 13
      Alignment = taRightJustify
      AutoSize = False
      Caption = 'Descri'#231#227'o'
    end
    object lblInicioVigencia: TLabel
      Left = 30
      Top = 84
      Width = 82
      Height = 13
      Alignment = taRightJustify
      AutoSize = False
      Caption = 'In'#237'cio da vig'#234'ncia'
    end
    object lblFimVigencia: TLabel
      Left = 39
      Top = 111
      Width = 73
      Height = 13
      Alignment = taRightJustify
      AutoSize = False
      Caption = 'Fim da vig'#234'ncia'
    end
    object lblEmpresas: TLabel
      Left = 66
      Top = 165
      Width = 46
      Height = 13
      Alignment = taRightJustify
      AutoSize = False
      Caption = 'Empresas'
    end
    object edDescricao: TEdit
      Left = 118
      Top = 56
      Width = 608
      Height = 21
      CharCase = ecUpperCase
      Color = clWhite
      MaxLength = 128
      TabOrder = 1
    end
    object edInicioVigencia: TMaskEdit
      Left = 118
      Top = 81
      Width = 67
      Height = 21
      EditMask = '!99/99/0000;1;_'
      MaxLength = 10
      TabOrder = 2
      Text = '  /  /    '
    end
    object edFimVigencia: TMaskEdit
      Left = 118
      Top = 108
      Width = 67
      Height = 21
      Enabled = False
      EditMask = '!99/99/0000;1;_'
      MaxLength = 10
      TabOrder = 3
      Text = '  /  /    '
    end
    object ckFimVigencia: TCheckBox
      Left = 188
      Top = 108
      Width = 21
      Height = 21
      TabOrder = 4
      OnClick = ckFimVigenciaClick
    end
    inline fraClassificacao: TfrmClassificacaoTributariaSelecaoFrame
      Left = 118
      Top = 13
      Width = 608
      Height = 37
      TabOrder = 0
      ExplicitLeft = 118
      ExplicitTop = 13
      ExplicitWidth = 608
      ExplicitHeight = 37
    end
    inline fraEmpresas: TfrmEmpresaChecklistFrame
      Left = 118
      Top = 162
      Width = 395
      Height = 59
      TabOrder = 5
      ExplicitLeft = 118
      ExplicitTop = 162
      ExplicitWidth = 395
      ExplicitHeight = 59
    end
  end
end
