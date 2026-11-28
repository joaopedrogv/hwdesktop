unit OperacoesFiscaisIbsCbsPresenter;

interface

uses
  AuthorizationService, OperacoesFiscaisIbsCbsView,
  ObterOperacaoFiscalIbsCbsPorIdUseCaseUnit, RemoverOperacaoFiscalIbsCbsUseCaseUnit,
  NextDatasetDefinition, OperacoesFiscaisIbsCbsQueryDefinition, PresenterConsultaBase;

type
  // A consulta autoriza, carrega e abre a aba; a gravacao e a conferencia do registro pertencem ao apresentador do
  // cadastro.
  TOperacoesFiscaisIbsCbsPresenter = class(TPresenterConsultaBase)
  private
    // A view pertence a tela e as demais dependencias ao container de composicao: o apresentador apenas as utiliza e
    // nunca as libera.
    FView: IOperacoesFiscaisIbsCbsView;
    FQueryDefinition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
    FRemover: RemoverOperacaoFiscalIbsCbsUseCase;
    FObter: ObterOperacaoFiscalIbsCbsPorIdUseCase;
  public
    constructor Create(const AView: IOperacoesFiscaisIbsCbsView;
      const AQueryDefinition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
      const AAuthorization: IAuthorizationService; AObter: ObterOperacaoFiscalIbsCbsPorIdUseCase;
      ARemover: RemoverOperacaoFiscalIbsCbsUseCase);
    function EnviarParaLixeira: Boolean;
    function SolicitarInclusao: Boolean;
    function SolicitarEdicao: Boolean;
  end;

implementation

uses
  System.SysUtils, EValidacaoNegocioUnit, OperacaoFiscalIbsCbsEtdUnit, StatusRegistroEnumUnit;

const
  // Codigos do cadastro legado usados por esta funcionalidade. O host recebe o processo, a acao e a tabela e nao os
  // conhece.
  ProcessoConsulta = 'MOD020';
  ProcessoInclusao = 'MOD021';
  ProcessoAlteracao = 'MOD022';
  ProcessoExclusao = 'MOD024';
  ProcessoRestauracao = 'MOD025';
  TabelaOperacoesFiscais = 'OP_FISCAIS_IBSCBS';
  SelecaoObrigatoriaMessage = 'Selecione uma operação fiscal na grade.';

constructor TOperacoesFiscaisIbsCbsPresenter.Create(
  const AView: IOperacoesFiscaisIbsCbsView;
  const AQueryDefinition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
  const AAuthorization: IAuthorizationService; AObter: ObterOperacaoFiscalIbsCbsPorIdUseCase;
  ARemover: RemoverOperacaoFiscalIbsCbsUseCase);
begin
  // O processo de pesquisa e a tabela padrao ficam na base, que tambem responde pela permissao da consulta.
  inherited Create(AAuthorization, ProcessoConsulta, TabelaOperacoesFiscais);
  if AView = nil then
    raise Exception.Create('A view de Operações Fiscais IBS/CBS não foi informada.');
  if AQueryDefinition = nil then
    raise Exception.Create('A consulta de Operações Fiscais IBS/CBS não foi informada.');
  if AObter = nil then
    raise Exception.Create('O caso de uso de carregamento de Operações Fiscais IBS/CBS não foi informado.');
  if ARemover = nil then
    raise Exception.Create('O caso de uso de remoção de Operações Fiscais IBS/CBS não foi informado.');

  FView := AView;
  FQueryDefinition := AQueryDefinition;
  FObter := AObter;
  FRemover := ARemover;
end;

function TOperacoesFiscaisIbsCbsPresenter.EnviarParaLixeira: Boolean;
var
  Selected: TOperacaoFiscalSelecionada;
  Descricao: string;
begin
  Result := False;

  if not FQueryDefinition.TryGetSelected(Selected) then
    Exit;

  Descricao := Trim(Selected.OperacaoInternaDescricao);
  if Trim(Selected.RegraFiscalDescricao) <> '' then
    Descricao := Descricao + ' / ' + Trim(Selected.RegraFiscalDescricao);
  if Trim(Selected.GrupoFiscalDescricao) <> '' then
    Descricao := Descricao + ' / ' + Trim(Selected.GrupoFiscalDescricao);

  if not FView.ShowDangerQuestion(Format('Deseja enviar a operação fiscal "%s" para a lixeira?', [Descricao])) then
    Exit;

  if not Autorizar(ProcessoExclusao, aaExcluir) then
    Exit;

  try
    FRemover.Executar(Selected.Id);
    Result := True;
  except
    on E: EValidacaoNegocio do
      FView.ShowError(E.Message);
    on E: Exception do
      FView.ShowError('Não foi possível enviar a operação fiscal para a lixeira.');
  end;
end;

function TOperacoesFiscaisIbsCbsPresenter.SolicitarInclusao: Boolean;
begin
  Result := False;

  if FView.AtivarInclusao then
  begin
    Result := True;
    Exit;
  end;

  // A negativa ou o cancelamento ja foi apresentado pelo legado.
  if not Autorizar(ProcessoInclusao, aaInserir) then
    Exit;

  Result := FView.AbrirInclusao;
end;

function TOperacoesFiscaisIbsCbsPresenter.SolicitarEdicao: Boolean;
var
  Selected: TOperacaoFiscalSelecionada;
  Id: string;
  Operacao: OperacaoFiscalIbsCbsEtd;
  Descricao: string;
begin
  Result := False;

  if not FQueryDefinition.TryGetSelected(Selected) then
  begin
    FView.ShowError(SelecaoObrigatoriaMessage);
    Exit;
  end;

  Id := Trim(Selected.Id);
  if Id = '' then
  begin
    FView.ShowError(SelecaoObrigatoriaMessage);
    Exit;
  end;

  if FView.AtivarEdicao(Id) then
  begin
    Result := True;
    Exit;
  end;

  // A permissao de alteracao e verificada antes de qualquer leitura.
  if not Autorizar(ProcessoAlteracao, aaAlterar) then
    Exit;

  Operacao := nil;
  try
    try
      Operacao := FObter.Executar(Id);
      if Operacao = nil then
      begin
        FView.ShowError('A operação fiscal selecionada não foi encontrada.');
        Exit;
      end;

      if Operacao.Ativo <> saAtivo then
      begin
        Descricao := Trim(Operacao.OperacaoInternaDescricao);
        if Trim(Operacao.RegraFiscalDescricao) <> '' then
          Descricao := Descricao + ' / ' + Trim(Operacao.RegraFiscalDescricao);
        if Trim(Operacao.GrupoFiscalDescricao) <> '' then
          Descricao := Descricao + ' / ' + Trim(Operacao.GrupoFiscalDescricao);

        if not FView.ShowQuestion(Format('A operação fiscal "%s" está na lixeira. Deseja restaurar o registro?',
          [Descricao])) then
          Exit;

        if not Autorizar(ProcessoRestauracao, aaAlterar) then
          Exit;

        // A restauracao so e persistida pela gravacao.
        Operacao.Ativo := saAtivo;
      end;
    except
      on E: EValidacaoNegocio do
      begin
        FView.ShowError(E.Message);
        Exit;
      end;
      on E: Exception do
      begin
        // O texto tecnico do banco nao deve chegar a interface.
        FView.ShowError('Não foi possível carregar a operação fiscal para alteração.');
        Exit;
      end;
    end;

    Result := FView.AbrirEdicao(Operacao);
  finally
    // A view copia a operacao para o rascunho do frame; a entidade continua pertencendo a este metodo e e liberada no
    // finally.
    Operacao.Free;
  end;
end;

end.
