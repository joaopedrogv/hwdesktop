inherited frmGruposFiscais: TfrmGruposFiscais
  PixelsPerInch = 96
  TextHeight = 13
  inherited pcAbas: TPageControl
    inherited tsConsulta: TTabSheet
      inherited pnFiltros: TPanel
        Height = 96
        ExplicitHeight = 96
        inherited splFiltros: TSplitter
          Height = 96
        end
        inherited fraFiltros: TfrmFilterFrame
          Height = 90
          ExplicitHeight = 90
        end
        inherited pnBotoes: TPanel
          Height = 96
          ExplicitHeight = 96
          inherited btnNovoAcoes: TButton
            OnClick = btnNovoAcoesClick
          end
        end
        object chkLixeira: TCheckBox
          Left = 8
          Top = 64
          Width = 260
          Height = 21
          Caption = 'Pesquisar na lixeira'
          TabOrder = 2
        end
      end
      inherited pnAcoesConsulta: TPanel
        Top = 105
        ExplicitTop = 105
        inherited btnAlterar: TSpeedButton
          OnClick = btnAlterarClick
        end
        inherited btnExcluir: TSpeedButton
          OnClick = btnExcluirClick
        end
      end
      inherited fraGrid: TfrmDataGridFrame
        Top = 158
        Height = 235
        ExplicitTop = 158
        ExplicitHeight = 235
      end
    end
  end
end
