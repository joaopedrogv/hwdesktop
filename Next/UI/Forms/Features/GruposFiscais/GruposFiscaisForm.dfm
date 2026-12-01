inherited frmGruposFiscais: TfrmGruposFiscais
  ClientHeight = 600
  ClientWidth = 800
  ExplicitWidth = 800
  ExplicitHeight = 600
  PixelsPerInch = 96
  TextHeight = 13
  inherited pcAbas: TPageControl
    Width = 794
    Height = 594
    inherited tsConsulta: TTabSheet
      ExplicitWidth = 746
      ExplicitHeight = 399
      inherited lbConsulta: TLabel
        Width = 781
      end
      inherited pnFiltros: TPanel
        Width = 780
        Height = 96
        ExplicitWidth = 740
        ExplicitHeight = 96
        inherited splFiltros: TSplitter
          Height = 96
          ExplicitHeight = 96
        end
        inherited fraFiltros: TfrmFilterFrame
          Height = 90
          ExplicitHeight = 90
          inherited pnFilterBottom: TPanel
            inherited pnBotoes: TPanel
              inherited lblContador: TLabel
                Height = 21
              end
            end
          end
        end
        inherited pnBotoes: TPanel
          Width = 351
          Height = 96
          ExplicitLeft = 429
          ExplicitTop = 0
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
        Top = 121
        Width = 774
        ExplicitTop = 121
        inherited btnAlterar: TSpeedButton
          OnClick = btnAlterarClick
        end
        inherited btnExcluir: TSpeedButton
          OnClick = btnExcluirClick
        end
      end
      inherited fraGrid: TfrmDataGridFrame
        Top = 174
        Width = 774
        Height = 379
        ExplicitTop = 174
        ExplicitHeight = 219
        inherited pnComandos: TPanel
          Width = 774
          inherited pnCriterios: TPanel
            Width = 687
          end
        end
        inherited dbgDados: TDBGrid
          Width = 774
          Height = 343
        end
        inherited pmCelula: TPopupMenu
          Images = imgListConsulta
        end
      end
    end
  end
end
