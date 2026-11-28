inherited frmRegrasFiscaisRtc: TfrmRegrasFiscaisRtc
  PixelsPerInch = 96
  TextHeight = 13
  inherited pcAbas: TPageControl
    inherited tsConsulta: TTabSheet
      ExplicitWidth = 746
      ExplicitHeight = 399
      inherited pnFiltros: TPanel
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
          Height = 96
          ExplicitHeight = 96
          inherited btnNovoAcoes: TButton
            Visible = False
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
        ExplicitTop = 121
      end
      inherited fraGrid: TfrmDataGridFrame
        Top = 174
        Height = 219
        ExplicitTop = 174
        ExplicitHeight = 219
        inherited dbgDados: TDBGrid
          Height = 183
        end
        inherited pmCelula: TPopupMenu
          Images = imgListConsulta
        end
      end
    end
  end
end
