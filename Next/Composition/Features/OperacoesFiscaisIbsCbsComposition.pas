unit OperacoesFiscaisIbsCbsComposition;

interface

uses
  Winapi.Windows, Vcl.Controls, NextBaseForm, EditorCadastro;

type
  TOperacoesFiscaisIbsCbsComposition = class
  private
    class function CriarEditorIbsCbs(AParent: TWinControl;
      const AHost: IEditorCadastroHost): TWinControl; static;
    class function CriarEditorIs(AParent: TWinControl;
      const AHost: IEditorCadastroHost): TWinControl; static;
  public
    class function CriarConsulta(AParent: HWND): TfrmNextBase; static;
    class function CriarEditor(const AChave: string; AParent: TWinControl;
      const AHost: IEditorCadastroHost): TWinControl; static;
  end;

implementation

uses
  OperacoesFiscaisIbsCbsForm, LocalPreferences,
  OperacoesFiscaisIbsCbsQueryDefinition, NextDatasetDefinition,
  OperacoesFiscaisIbsCbsPresenter, OperacoesFiscaisSelecoesBuilder,
  OperacaoFiscalIbsCbsCadastroFrame, OperacoesFiscaisIbsCbsCadastroPresenter,
  OperacaoFiscalIsCadastroFrame, OperacoesFiscaisIsCadastroPresenter,
  RegraFiscalDetalhesBuilder, SelecaoEntidadeOption, RegraFiscalSelecaoOption, EmpresaOption,
  AuthorizationService, NextSetup, EmpresaOptionsBuilder, ChaveEditorTributo,
  TipoTributoFiscalEnumUnit, ListarOperacoesInternasUseCaseUnit, ListarGruposFiscaisUseCaseUnit,
  ListarGruposFiscaisIsUseCaseUnit, ListarRegrasFiscaisUseCaseUnit, ListarRegrasFiscaisIsUseCaseUnit,
  ListarEmpresasUseCaseUnit, SalvarOperacaoFiscalIbsCbsUseCaseUnit, SalvarOperacaoFiscalIsUseCaseUnit,
  ObterOperacaoFiscalIbsCbsPorIdUseCaseUnit, ObterOperacaoFiscalIsPorIdUseCaseUnit,
  RemoverOperacaoFiscalIbsCbsUseCaseUnit, RemoverOperacaoFiscalIsUseCaseUnit,
  ObterRegraFiscalIsPorIdUseCaseUnit, ObterClassificacaoTributariaIsUseCaseUnit,
  ResolverRegraFiscalIbsCbsUseCaseUnit, ResolverRegraFiscalIsUseCaseUnit;

class function TOperacoesFiscaisIbsCbsComposition.CriarConsulta(AParent: HWND): TfrmNextBase;
var
  View: TfrmOperacoesFiscaisIbsCbs;
  Preferences: ILocalPreferences;
  Definition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
  Presenter: TOperacoesFiscaisIbsCbsPresenter;
begin
  Preferences := NextSetupInstance.Resolve<ILocalPreferences>;

  View := TfrmOperacoesFiscaisIbsCbs.CreateParented(AParent);
  try
    // A definicao e transiente: cada tela resolve a propria instancia e a compartilha com o apresentador.
    Definition := NextSetupInstance.Resolve<INextDatasetDefinition<TOperacaoFiscalSelecionada>>;

    Presenter := TOperacoesFiscaisIbsCbsPresenter.Create(View, Definition,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<ObterOperacaoFiscalIbsCbsPorIdUseCase>,
      NextSetupInstance.Resolve<RemoverOperacaoFiscalIbsCbsUseCase>,
      NextSetupInstance.Resolve<ObterOperacaoFiscalIsPorIdUseCase>,
      NextSetupInstance.Resolve<RemoverOperacaoFiscalIsUseCase>);
    try
      // A tela so assume a posse do apresentador no fim de ConfigurarTela; uma falha anterior mantem a posse aqui.
      View.ConfigurarTela(Definition, Presenter, Preferences, TOperacoesFiscaisIbsCbsComposition.CriarEditor);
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

class function TOperacoesFiscaisIbsCbsComposition.CriarEditor(const AChave: string; AParent: TWinControl;
  const AHost: IEditorCadastroHost): TWinControl;
var
  Tributo: TipoTributoFiscalEnum;
  Id: string;
begin
  // A chave escolhe o editor pelo tributo; uma chave invalida interrompe a montagem da aba.
  LerChaveEditor(AChave, Tributo, Id);

  if Tributo = tfIS then
    Result := CriarEditorIs(AParent, AHost)
  else
    Result := CriarEditorIbsCbs(AParent, AHost);
end;

class function TOperacoesFiscaisIbsCbsComposition.CriarEditorIbsCbs(AParent: TWinControl;
  const AHost: IEditorCadastroHost): TWinControl;
var
  Frame: TfrmOperacaoFiscalIbsCbsCadastroFrame;
  Presenter: TOperacoesFiscaisIbsCbsCadastroPresenter;
  CarregarOperacaoInterna: TCarregarSelecaoEntidade;
  CarregarGrupoFiscal: TCarregarSelecaoEntidade;
  CarregarRegraFiscal: TCarregarRegraFiscalSelecao;
  CarregarEmpresas: TCarregarOpcoesEmpresas;
begin
  CarregarOperacaoInterna := CriarCarregadorOperacoesInternas(
    NextSetupInstance.Resolve<ListarOperacoesInternasUseCase>);
  CarregarGrupoFiscal := CriarCarregadorGruposFiscais(
    NextSetupInstance.Resolve<IListarAtualeTodosGruposFiscaisUseCase>);
  CarregarRegraFiscal := CriarCarregadorRegrasFiscais(NextSetupInstance.Resolve<ListarRegrasFiscaisUseCase>);
  CarregarEmpresas := CriarCarregadorEmpresas(NextSetupInstance.Resolve<ListarEmpresasUseCase>,
    NextSetupInstance.SessionContext);

  Frame := TfrmOperacaoFiscalIbsCbsCadastroFrame.Create(AParent, AHost);
  try
    // Somente o Grupo Fiscal aceita a opcao vazia, que representa o vinculo nulo no rascunho.
    Frame.fraOperacaoInterna.ConfigurarCarregamento(CarregarOperacaoInterna, False);
    Frame.fraGrupoFiscal.ConfigurarCarregamento(CarregarGrupoFiscal, True);
    Frame.fraRegraFiscal.ConfigurarCarregamento(CarregarRegraFiscal);
    Frame.fraEmpresas.ConfigurarCarregamento(CarregarEmpresas);

    Presenter := TOperacoesFiscaisIbsCbsCadastroPresenter.Create(Frame,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<SalvarOperacaoFiscalIbsCbsUseCase>,
      NextSetupInstance.Resolve<ResolverRegraFiscalIbsCbsUseCase>);
    Frame.ConfigurarPresenter(Presenter);
    Result := Frame;
  except
    Frame.Free;
    raise;
  end;
end;

class function TOperacoesFiscaisIbsCbsComposition.CriarEditorIs(AParent: TWinControl;
  const AHost: IEditorCadastroHost): TWinControl;
var
  Frame: TfrmOperacaoFiscalIsCadastroFrame;
  Presenter: TOperacoesFiscaisIsCadastroPresenter;
  CarregarOperacaoInterna: TCarregarSelecaoEntidade;
  CarregarGrupoFiscal: TCarregarSelecaoEntidade;
  CarregarRegraFiscal: TCarregarRegraFiscalSelecao;
  CarregarEmpresas: TCarregarOpcoesEmpresas;
  ConsultarDetalhesRegraFiscal: TConsultarDetalhesRegraFiscal;
begin
  CarregarOperacaoInterna := CriarCarregadorOperacoesInternas(
    NextSetupInstance.Resolve<ListarOperacoesInternasUseCase>);
  CarregarGrupoFiscal := CriarCarregadorGruposFiscaisIs(
    NextSetupInstance.Resolve<ListarGruposFiscaisIsUseCase>);
  CarregarRegraFiscal := CriarCarregadorRegrasFiscaisIs(
    NextSetupInstance.Resolve<ListarRegrasFiscaisIsUseCase>);
  CarregarEmpresas := CriarCarregadorEmpresas(NextSetupInstance.Resolve<ListarEmpresasUseCase>,
    NextSetupInstance.SessionContext);
  ConsultarDetalhesRegraFiscal := CriarConsultaDetalhesRegraFiscalIs(
    NextSetupInstance.Resolve<ObterRegraFiscalIsPorIdUseCase>,
    NextSetupInstance.Resolve<ObterClassificacaoTributariaIsUseCase>);

  Frame := TfrmOperacaoFiscalIsCadastroFrame.Create(AParent, AHost);
  try
    // Somente o Grupo Fiscal aceita a opcao vazia, que representa a operacao padrao no rascunho.
    Frame.fraOperacaoInterna.ConfigurarCarregamento(CarregarOperacaoInterna, False);
    Frame.fraGrupoFiscal.ConfigurarCarregamento(CarregarGrupoFiscal, True);
    Frame.fraRegraFiscal.ConfigurarCarregamento(CarregarRegraFiscal);
    Frame.fraRegraFiscal.ConfigurarDetalhes(ConsultarDetalhesRegraFiscal);
    Frame.fraEmpresas.ConfigurarCarregamento(CarregarEmpresas);

    Presenter := TOperacoesFiscaisIsCadastroPresenter.Create(Frame,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<SalvarOperacaoFiscalIsUseCase>,
      NextSetupInstance.Resolve<ResolverRegraFiscalIsUseCase>);
    Frame.ConfigurarPresenter(Presenter);
    Result := Frame;
  except
    Frame.Free;
    raise;
  end;
end;

end.
