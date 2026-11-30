unit OperacoesFiscaisIsCadastroPresenter;

interface

uses
  AuthorizationService, OperacoesFiscaisIsCadastroView, SalvarOperacaoFiscalIsUseCaseUnit,
  OperacaoFiscalIsEtdUnit, PresenterCadastroBase;

type
  // Nao conhece a consulta, a grade nem as abas; tambem nao carrega o registro.
  TOperacoesFiscaisIsCadastroPresenter = class(TPresenterCadastroBase)
  private
    // A view pertence ao frame do editor e as demais dependencias ao container de composicao: o apresentador apenas as
    // utiliza e nunca as libera.
    FView: IOperacoesFiscaisIsCadastroView;
    FSalvar: SalvarOperacaoFiscalIsUseCase;
  public
    constructor Create(const AView: IOperacoesFiscaisIsCadastroView;
      const AAuthorization: IAuthorizationService; ASalvar: SalvarOperacaoFiscalIsUseCase);
    function Salvar(const ARascunho: OperacaoFiscalIsEtd): Boolean;
  end;

implementation

uses
  System.SysUtils, EValidacaoNegocioUnit, CreateEntityUseCaseOutputUnit;

const
  // Codigos do cadastro legado usados por esta funcionalidade. O host recebe o processo, a acao e a tabela e nao os
  // conhece.
  ProcessoGravacao = 'IS010';
  // A operacao padrao (sem grupo fiscal) exige uma autorizacao adicional de gerente.
  ProcessoGravacaoPadrao = 'IS013';
  TabelaOperacoesFiscaisIs = 'OP_FISCAIS_IS';

// A chave de negocio usada na auditoria identifica a operacao e a regra sem depender do identificador interno.
function IdentificacaoOperacao(const AOperacao: OperacaoFiscalIsEtd): string;
var
  OperacaoInterna: string;
  RegraFiscal: string;
begin
  OperacaoInterna := Trim(AOperacao.OperacaoInternaDescricao);
  if OperacaoInterna = '' then
    OperacaoInterna := 'não identificada';

  RegraFiscal := Trim(AOperacao.RegraFiscalDescricao);
  if RegraFiscal = '' then
    RegraFiscal := 'não identificada';

  Result := 'IS - ' + OperacaoInterna + ' / ' + RegraFiscal;

  if not AOperacao.GrupoFiscalId.IsNullOrWhiteSpace() then
    Result := Result + ' / ' + Trim(AOperacao.GrupoFiscalDescricao);
end;

// A operacao padrao nao possui grupo fiscal; o rotulo a distingue das operacoes especificas.
function IdentificacaoOperacaoPadrao(const AOperacao: OperacaoFiscalIsEtd): string;
begin
  Result := IdentificacaoOperacao(AOperacao) + ' / IS - Padrão';
end;

constructor TOperacoesFiscaisIsCadastroPresenter.Create(const AView: IOperacoesFiscaisIsCadastroView;
  const AAuthorization: IAuthorizationService; ASalvar: SalvarOperacaoFiscalIsUseCase);
begin
  inherited Create(AAuthorization, TabelaOperacoesFiscaisIs);
  if AView = nil then
    raise Exception.Create('A view do cadastro de Operações Fiscais de IS não foi informada.');
  if ASalvar = nil then
    raise Exception.Create('O caso de uso de gravação de Operações Fiscais de IS não foi informado.');

  FView := AView;
  FSalvar := ASalvar;
end;

function TOperacoesFiscaisIsCadastroPresenter.Salvar(const ARascunho: OperacaoFiscalIsEtd): Boolean;
var
  Resultado: CreateEntityUseCaseOutPut;
begin
  Result := False;

  if ARascunho = nil then
  begin
    FView.ShowError('O rascunho da operação fiscal não foi informado.');
    Exit;
  end;

  if not Autorizar(ProcessoGravacao, aaSalvar, TabelaOperacoesFiscaisIs, IdentificacaoOperacao(ARascunho)) then
    Exit;

  // A negativa da operacao padrao nao desfaz a autorizacao anterior: a aba e o rascunho permanecem sem persistir.
  if ARascunho.GrupoFiscalId.IsNull then
    if not Autorizar(ProcessoGravacaoPadrao, aaSalvar, TabelaOperacoesFiscaisIs,
      IdentificacaoOperacaoPadrao(ARascunho)) then
      Exit;

  Resultado := nil;
  try
    try
      Resultado := FSalvar.Executar(ARascunho);

      if Resultado.Validation.IsValid then
        Result := True
      else
        // A validacao volta para o editor que iniciou a gravacao.
        FView.ShowValidation(Resultado.Validation);
    except
      on E: EValidacaoNegocio do
        FView.ShowError(E.Message);
      on E: Exception do
        // O texto tecnico do banco nao deve chegar a interface.
        FView.ShowError('Não foi possível salvar a operação fiscal.');
    end;
  finally
    // O resultado do caso de uso libera a entidade persistida; o apresentador nunca a devolve nem a retem.
    Resultado.Free;
  end;
end;

end.
