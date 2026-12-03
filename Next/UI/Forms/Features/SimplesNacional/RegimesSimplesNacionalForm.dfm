inherited frmRegimesSimplesNacional: TfrmRegimesSimplesNacional
  PixelsPerInch = 96
  TextHeight = 13
  inherited pcAbas: TPageControl
    inherited tsConsulta: TTabSheet
      ExplicitWidth = 746
      ExplicitHeight = 399
      inherited pnFiltros: TPanel
        ExplicitWidth = 740
        inherited fraFiltros: TfrmFilterFrame
          inherited pnFilterBottom: TPanel
            inherited pnBotoes: TPanel
              inherited lblContador: TLabel
                Height = 21
              end
            end
          end
        end
        inherited pnBotoes: TPanel
          ExplicitLeft = 429
          ExplicitTop = 0
          inherited btnNovoAcoes: TButton
            OnClick = btnNovoAcoesClick
          end
        end
      end
      inherited pnAcoesConsulta: TPanel
        ExplicitTop = 91
        inherited btnAlterar: TSpeedButton
          OnClick = btnAlterarClick
        end
        inherited btnExcluir: TSpeedButton
          OnClick = btnExcluirClick
        end
      end
      inherited fraGrid: TfrmDataGridFrame
        ExplicitTop = 190
        ExplicitHeight = 203
        inherited pmCelula: TPopupMenu
          Images = imgListConsulta
        end
      end
    end
  end
end
