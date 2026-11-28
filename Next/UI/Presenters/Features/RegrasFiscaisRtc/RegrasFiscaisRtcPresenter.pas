unit RegrasFiscaisRtcPresenter;

interface

uses
  AuthorizationService, RegrasFiscaisRtcView, ObterRegraFiscalIbsCbsPorIdUseCaseUnit,
  RemoverRegraFiscalIbsCbsUseCaseUnit, NextDatasetDefinition, RegrasFiscaisRtcQueryDefinition,
  PresenterConsultaBase;

type
  // A consulta autoriza, carrega e abre a aba; a gravacao e a validacao pertencem ao apresentador do cadastro.
  TRegrasFiscaisRtcPresenter = class(TPresenterConsultaBase)
  private
    // A view pertence a tela e as demais dependencias ao container de composicao: o apresentador apenas as utiliza e
    // nunca as libera.
    FView: IRegrasFiscaisRtcView;
    FQueryDefinition: INextDatasetDefinition<TRegraFiscalRtcSelecionada>;
    FObter: ObterRegraFiscalIbsCbsPorIdUseCase;
    FRemover: RemoverRegraFiscalIbsCbsUseCase;
  public
    constructor Create(const AView: IRegrasFiscaisRtcView;
      const AQueryDefinition: INextDatasetDefinition<TRegraFiscalRtcSelecionada>;
      const AAuthorization: IAuthorizationService; AObter: ObterRegraFiscalIbsCbsPorIdUseCase;
      ARemover: RemoverRegraFiscalIbsCbsUseCase);
    function EnviarParaLixeira: Boolean;
    function SolicitarInclusao: Boolean;
    function SolicitarEdicao: Boolean;
  end;

implementation

uses
  System.SysUtils, EValidacaoNegocioUnit, RegraFiscalIbsCbsEtdUnit, StatusRegistroEnumUnit;

const
  // Codigos do cadastro legado usados por esta funcionalidade. O host recebe o processo, a acao e a tabela e nao os
  // conhece.
  ProcessoConsulta = 'MOD014';
  ProcessoInclusao = 'MOD015';
  ProcessoAlteracao = 'MOD016';
  ProcessoExclusao = 'MOD018';
  ProcessoRestauracao = 'MOD019';
  TabelaRegrasFiscais = 'REGRAS_FISCAIS_IBSCBS';
  SelecaoObrigatoriaMessage = 'Selecione uma regra fiscal na grade.';

// A chave de negocio usada na confirmacao e na auditoria identifica a regra sem depender do identificador interno.
function IdentificacaoRegra(const ACClassTrib, ADescricao: string): string;
begin
  Result := Trim(ACClassTrib) + ' - ' + Trim(ADescricao);
end;

constructor TRegrasFiscaisRtcPresenter.Create(const AView: IRegrasFiscaisRtcView;
  const AQueryDefinition: INextDatasetDefinition<TRegraFiscalRtcSelecionada>;
  const AAuthorization: IAuthorizationService; AObter: ObterRegraFiscalIbsCbsPorIdUseCase;
  ARemover: RemoverRegraFiscalIbsCbsUseCase);
begin
  // O processo de pesquisa e a tabela padrao ficam na base, que tambem responde pela permissao da consulta.
  inherited Create(AAuthorization, ProcessoConsulta, TabelaRegrasFiscais);
  if AView = nil then
    raise Exception.Create('A view de Regras Fiscais da RTC não foi informada.');
  if AQueryDefinition = nil then
    raise Exception.Create('A consulta de Regras Fiscais da RTC não foi informada.');
  if AObter = nil then
    raise Exception.Create('O caso de uso de carregamento de Regras Fiscais da RTC não foi informado.');
  if ARemover = nil then
    raise Exception.Create('O caso de uso de remoção de Regras Fiscais da RTC não foi informado.');

  FView := AView;
  FQueryDefinition := AQueryDefinition;
  FObter := AObter;
  FRemover := ARemover;
end;

function TRegrasFiscaisRtcPresenter.EnviarParaLixeira: Boolean;
var
  Selected: TRegraFiscalRtcSelecionada;
begin
  Result := False;

  if not FQueryDefinition.TryGetSelected(Selected) then
  begin
    FView.ShowError('A regra fiscal a enviar para a lixeira não foi identificada.');
    Exit;
  end;

  if not FView.ShowDangerQuestion(Format('Deseja enviar a regra fiscal "%s" para a lixeira?',
      [IdentificacaoRegra(Selected.CClassTrib, Selected.Descricao)])) then
    Exit;

  if not Autorizar(ProcessoExclusao, aaExcluir, TabelaRegrasFiscais,
    IdentificacaoRegra(Selected.CClassTrib, Selected.Descricao)) then
    Exit;

  try
    FRemover.Executar(Selected.Id);
    Result := True;
  except
    on E: EValidacaoNegocio do
      FView.ShowError(E.Message);
    on E: Exception do
      // O texto tecnico do banco nao deve chegar a interface.
      FView.ShowError('Não foi possível enviar a regra fiscal para a lixeira.');
  end;
end;

function TRegrasFiscaisRtcPresenter.SolicitarInclusao: Boolean;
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

function TRegrasFiscaisRtcPresenter.SolicitarEdicao: Boolean;
var
  Selected: TRegraFiscalRtcSelecionada;
  Id: string;
  Regra: RegraFiscalIbsCbsEtd;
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

  Regra := nil;
  try
    try
      Regra := FObter.Executar(Id);
      if Regra = nil then
      begin
        FView.ShowError('A regra fiscal selecionada não foi encontrada.');
        Exit;
      end;

      Descricao := IdentificacaoRegra(Regra.CClassTrib, Regra.Descricao);

      if Regra.Ativo <> saAtivo then
      begin
        if not FView.ShowQuestion(Format('A regra fiscal "%s" está na lixeira. Deseja restaurar o registro?',
          [Descricao])) then
          Exit;

        if not Autorizar(ProcessoRestauracao, aaAlterar, TabelaRegrasFiscais, Descricao) then
          Exit;

        // A restauracao e persistida somente pela gravacao.
        Regra.Ativo := saAtivo;
      end;

      if not Autorizar(ProcessoAlteracao, aaAlterar, TabelaRegrasFiscais, Descricao) then
        Exit;
    except
      on E: EValidacaoNegocio do
      begin
        FView.ShowError(E.Message);
        Exit;
      end;
      on E: Exception do
      begin
        FView.ShowError('Não foi possível carregar a regra fiscal para alteração.');
        Exit;
      end;
    end;

    Result := FView.AbrirEdicao(Regra);
  finally
    // A view copia a regra para o rascunho do frame; a entidade continua pertencendo a este metodo e e liberada no
    // finally.
    Regra.Free;
  end;
end;

end.
