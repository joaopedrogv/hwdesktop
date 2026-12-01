inherited frmRegraFiscalIbsCbsCadastroFrame: TfrmRegraFiscalIbsCbsCadastroFrame
  Width = 750
  Height = 404
  Font.Height = -11
  inherited pnCampos: TPanel
    Height = 300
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
    object lblRegraFiscalTribRegular: TLabel
      Left = 39
      Top = 83
      Width = 73
      Height = 40
      Alignment = taRightJustify
      AutoSize = False
      Caption = 'Regra Fiscal da Tributa'#231#227'o Regular'
      WordWrap = True
    end
    object lblRegraFiscalTribRegProblem: TLabel
      Left = 118
      Top = 129
      Width = 495
      Height = 13
      Cursor = crHandPoint
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clHighlight
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = []
      ParentFont = False
      Visible = False
    end
    object lblPDifCbs: TLabel
      Left = 21
      Top = 153
      Width = 91
      Height = 13
      Alignment = taRightJustify
      AutoSize = False
      Caption = '% Diferimento CBS'
    end
    object lblPDifIbsUf: TLabel
      Left = 274
      Top = 151
      Width = 104
      Height = 13
      Alignment = taRightJustify
      AutoSize = False
      Caption = '% Diferimento IBS UF'
    end
    object lblPDifIbsMun: TLabel
      Left = 500
      Top = 151
      Width = 134
      Height = 13
      Alignment = taRightJustify
      AutoSize = False
      Caption = '% Diferimento IBS Munic'#237'pio'
    end
    object lblInicioVigencia: TLabel
      Left = 30
      Top = 178
      Width = 82
      Height = 13
      Alignment = taRightJustify
      AutoSize = False
      Caption = 'In'#237'cio da vig'#234'ncia'
    end
    object lblFimVigencia: TLabel
      Left = 39
      Top = 205
      Width = 73
      Height = 13
      Alignment = taRightJustify
      AutoSize = False
      Caption = 'Fim da vig'#234'ncia'
    end
    object lblEmpresas: TLabel
      Left = 66
      Top = 232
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
    object btUnlockRegraTribRegular: TSpeedButton
      Left = 703
      Top = 83
      Width = 23
      Height = 22
      Cursor = crHandPoint
      Flat = True
      Glyph.Data = {
        36030000424D3603000000000000360000002800000010000000100000000100
        18000000000000030000C40E0000C40E00000000000000000000FFFFFFFFFFFF
        FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
        FFFFFFFFFFFFFFFFFFFFD5D5D58D8D8D8C8C8C8C8C8C8C8C8C8C8C8C8C8C8C8C
        8C8C8C8C8C8C8C8CC5C5C5FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF2640531387D8
        1289D91289D91289D91289D91289D91289D91289D91289D90F3C5EF3F3F3FFFF
        FFFFFFFFFFFFFFFFFFFF1648670CABFB0BACFB0BACFB0BACFB0DAAFB0BACFB0B
        ACFB0BACFB0BACFB095684E8E8E8FFFFFFFFFFFFFFFFFFFFFFFF134D6807B2FC
        07B3FD07B3FD07B3FD0F599208B1FC07B3FD07B3FD07B3FD055C85E8E8E8FFFF
        FFFFFFFFFFFFFFFFFFFF10516902BAFE02BAFE02BAFE05B3F7041D2E06A2E202
        BAFE02BAFE02BAFE016387E8E8E8FFFFFFFFFFFFFFFFFFFFFFFF10536900BEFF
        00BEFF00BEFF01BFFD007C9601B9F300BEFF00BEFF00BEFF006587E8E8E8FFFF
        FFFFFFFFFFFFFFFFFFFF10556900C5FF00C4FF00C4FF00C4FF00C4FF00C4FF00
        C4FF00C4FF00C4FF006A87E8E8E8FFFFFFFFFFFFFFFFFFFFFFFF1C515900D7F8
        00D9FA00D9FA00D9FA00D9FA00D9FA00DAFB02DCFD00D9FA045E6CF0F0F0FFFF
        FF7A7A7A3D3A37333130C3C3C37171717070707070707070707070707070703B
        3531B2AAA4353535AEAEAEFFFFFFFFFFFF6D6D6DB4ABA2454240FFFFFFFFFFFF
        FFFFFFFFFFFFFFFFFFFFFFFFFFFFFF423E3AB4ABA36F6F6FFFFFFFFFFFFFFFFF
        FF656565BAB0A8454140FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF48
        4746C6BEB7484644C5C5C5F3F3F3BFBFBF4E4A48C5BDB64E4D4CFFFFFFFFFFFF
        FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA5A5A57A7471CFCAC67874725D5A587D79
        76D2CDC9706B69B1B1B1FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
        FFFF8989895D5958B4B0AFC8C5C4B1AEAD575554939393FFFFFFFFFFFFFFFFFF
        FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFE3E3E39C9C9C8C8C8C9E9E
        9EE6E6E6FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
        FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF}
      Enabled = False
    end
    object edInicioVigencia: TMaskEdit
      Left = 118
      Top = 175
      Width = 67
      Height = 21
      EditMask = '!99/99/0000;1;_'
      MaxLength = 10
      TabOrder = 3
      Text = '  /  /    '
    end
    object edFimVigencia: TMaskEdit
      Left = 118
      Top = 202
      Width = 67
      Height = 21
      Enabled = False
      EditMask = '!99/99/0000;1;_'
      MaxLength = 10
      TabOrder = 4
      Text = '  /  /    '
    end
    object ckFimVigencia: TCheckBox
      Left = 188
      Top = 202
      Width = 21
      Height = 21
      TabOrder = 5
      OnClick = ckFimVigenciaClick
    end
    object edPDifCbs: TEditHw
      Left = 118
      Top = 148
      Width = 85
      Height = 21
      TabOrder = 6
      Text = '0,0000'
      Formato = fNumber
      FormatSize = '0.4'
      Nullable = True
    end
    object edPDifIbsUf: TEditHw
      Left = 384
      Top = 148
      Width = 85
      Height = 21
      TabOrder = 7
      Text = '0,0000'
      Formato = fNumber
      FormatSize = '0.4'
      Nullable = True
    end
    object edPDifIbsMun: TEditHw
      Left = 640
      Top = 148
      Width = 85
      Height = 21
      TabOrder = 8
      Text = '0,0000'
      Formato = fNumber
      FormatSize = '0.4'
      Nullable = True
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
    inline fraRegraFiscal: TfrmRegraFiscalSelecaoFrame
      Left = 118
      Top = 83
      Width = 584
      Height = 37
      TabOrder = 2
      ExplicitLeft = 118
      ExplicitTop = 83
      ExplicitWidth = 584
      ExplicitHeight = 37
    end
    inline fraEmpresas: TfrmEmpresaChecklistFrame
      Left = 118
      Top = 229
      Width = 395
      Height = 59
      TabOrder = 9
      ExplicitLeft = 118
      ExplicitTop = 229
      ExplicitWidth = 395
      ExplicitHeight = 59
    end
  end
end
