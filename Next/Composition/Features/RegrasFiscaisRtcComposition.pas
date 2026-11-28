unit RegrasFiscaisRtcComposition;

interface

uses
  Winapi.Windows, Vcl.Controls, NextBaseForm, EditorCadastro;

type
  TRegrasFiscaisRtcComposition = class
  public
    class function CriarConsulta(AParent: HWND): TfrmNextBase; static;
    class function CriarEditor(const AChave: string; AParent: TWinControl;
      const AHost: IEditorCadastroHost): TWinControl; static;
  end;

implementation

uses
  RegrasFiscaisRtcForm, LocalPreferences, RegrasFiscaisRtcQueryDefinition,
  NextDatasetDefinition, RegrasFiscaisRtcPresenter, AuthorizationService, NextSetup,
  ObterRegraFiscalIbsCbsPorIdUseCaseUnit, RemoverRegraFiscalIbsCbsUseCaseUnit,
  RegraFiscalIbsCbsCadastroFrame, RegraFiscalIbsCbsCadastroPresenter,
  ClassificacaoTributariaSelecoesBuilder, RegraFiscalDetalhesBuilder, SalvarRegraFiscalIbsCbsUseCaseUnit,
  ListarClassificacoesTributariasUseCaseUnit, ObterTratamentoClassificacaoUseCaseUnit,
  ObterClassificacaoTributariaIbsCbsUseCaseUnit, ObterPercentualDeReducaoUseCaseUnit,
  ClassificacaoTributariaSelecaoOption, RegraFiscalSelecaoOption, EmpresaOption,
  OperacoesFiscaisSelecoesBuilder, EmpresaOptionsBuilder, ListarRegrasFiscaisUseCaseUnit,
  ListarEmpresasUseCaseUnit, TipoTributoEnumUnit;

class function TRegrasFiscaisRtcComposition.CriarConsulta(AParent: HWND): TfrmNextBase;
var
  View: TfrmRegrasFiscaisRtc;
  Preferences: ILocalPreferences;
  Definition: INextDatasetDefinition<TRegraFiscalRtcSelecionada>;
  Presenter: TRegrasFiscaisRtcPresenter;
begin
  Preferences := NextSetupInstance.Resolve<ILocalPreferences>;

  View := TfrmRegrasFiscaisRtc.CreateParented(AParent);
  try
    // A definicao e transiente: cada tela resolve a propria instancia e a compartilha com o apresentador.
    Definition := NextSetupInstance.Resolve<INextDatasetDefinition<TRegraFiscalRtcSelecionada>>;

    Presenter := TRegrasFiscaisRtcPresenter.Create(View, Definition,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<ObterRegraFiscalIbsCbsPorIdUseCase>,
      NextSetupInstance.Resolve<RemoverRegraFiscalIbsCbsUseCase>);
    try
      // A tela so assume a posse do apresentador no fim de ConfigurarTela; uma falha anterior mantem a posse aqui.
      View.ConfigurarTela(Definition, Presenter, Preferences, TRegrasFiscaisRtcComposition.CriarEditor);
    except
      Presenter.Free;
      raise;
    end;

    Result := View;
  except
    View.Free;
    raise;
  end;
end;

class function TRegrasFiscaisRtcComposition.CriarEditor(const AChave: string; AParent: TWinControl;
  const AHost: IEditorCadastroHost): TWinControl;
var
  Frame: TfrmRegraFiscalIbsCbsCadastroFrame;
  Presenter: TRegraFiscalIbsCbsCadastroPresenter;
  CarregarClassificacao: TCarregarClassificacaoTributariaSelecao;
  CarregarRegraFiscal: TCarregarRegraFiscalSelecao;
  CarregarEmpresas: TCarregarOpcoesEmpresas;
  ConsultarDetalhesClassificacao: TConsultarDetalhesClassificacao;
  ConsultarDetalhesRegraFiscal: TConsultarDetalhesRegraFiscal;
  ObterClassificacao: ObterClassificacaoTributariaIbsCbsUseCase;
  ObterTratamento: ObterTratamentoClassificacaoUseCase;
  ObterPercentual: ObterPercentualDeReducaoUseCase;
  ListarClassificacoes: ListarClassificacoesTributariasUseCase;
begin
  ListarClassificacoes := NextSetupInstance.Resolve<ListarClassificacoesTributariasUseCase>;
  CarregarClassificacao := CriarCarregadorClassificacoes(ListarClassificacoes, tbtCBS);
  CarregarRegraFiscal := CriarCarregadorRegrasFiscais(NextSetupInstance.Resolve<ListarRegrasFiscaisUseCase>);
  CarregarEmpresas := CriarCarregadorEmpresas(NextSetupInstance.Resolve<ListarEmpresasUseCase>,
    NextSetupInstance.SessionContext);
  ObterClassificacao := NextSetupInstance.Resolve<ObterClassificacaoTributariaIbsCbsUseCase>;
  ObterTratamento := NextSetupInstance.Resolve<ObterTratamentoClassificacaoUseCase>;
  ObterPercentual := NextSetupInstance.Resolve<ObterPercentualDeReducaoUseCase>;
  ConsultarDetalhesClassificacao := CriarConsultaDetalhesClassificacao(ObterClassificacao,
    ObterTratamento, ObterPercentual, ListarClassificacoes);
  ConsultarDetalhesRegraFiscal := CriarConsultaDetalhesRegraFiscal(
    NextSetupInstance.Resolve<ObterRegraFiscalIbsCbsPorIdUseCase>, ObterClassificacao,
    ObterTratamento, ObterPercentual);

  Frame := TfrmRegraFiscalIbsCbsCadastroFrame.Create(AParent, AHost);
  try
    Frame.fraClassificacao.ConfigurarCarregamento(CarregarClassificacao);
    // A opcao vazia representa a tributacao regular nao informada no rascunho.
    Frame.fraRegraFiscal.ConfigurarCarregamento(CarregarRegraFiscal);
    Frame.fraRegraFiscal.ConfigurarOpcaoVazia(True);
    Frame.fraClassificacao.ConfigurarDetalhes(ConsultarDetalhesClassificacao);
    Frame.fraRegraFiscal.ConfigurarDetalhes(ConsultarDetalhesRegraFiscal);
    Frame.fraEmpresas.ConfigurarCarregamento(CarregarEmpresas);

    Presenter := TRegraFiscalIbsCbsCadastroPresenter.Create(Frame,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<SalvarRegraFiscalIbsCbsUseCase>,
      ObterTratamento);
    try
      Frame.ConfigurarPresenter(Presenter);
    except
      Presenter.Free;
      raise;
    end;

    Result := Frame;
  except
    Frame.Free;
    raise;
  end;
end;

end.
