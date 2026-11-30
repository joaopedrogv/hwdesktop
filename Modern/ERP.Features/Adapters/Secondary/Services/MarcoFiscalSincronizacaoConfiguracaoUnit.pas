unit MarcoFiscalSincronizacaoConfiguracaoUnit;

interface

uses
  ISincronizacaoConfiguracaoProviderUnit,
  SincronizacaoTypesUnit;

type
  TMarcoFiscalSincronizacaoConfiguracao = class(TInterfacedObject,
    ISincronizacaoConfiguracaoProvider)
  public
    function Obter: TConfiguracaoRotinaSincronizacao;
  end;

implementation

uses
  MarcoFiscalConstantsUnit;

function TMarcoFiscalSincronizacaoConfiguracao.Obter: TConfiguracaoRotinaSincronizacao;
begin
  Result.ChaveEstado := MARCO_FISCAL_SINCRONIZACAO_KEY;
  Result.EmpresaId := MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID;
  Result.FrequenciaSucessoMinutos := MARCO_FISCAL_FREQUENCIA_SUCESSO_MINUTOS;
  Result.FrequenciaFalhaMinutos := MARCO_FISCAL_FREQUENCIA_FALHA_MINUTOS;
  Result.LeaseTTLMinutos := MARCO_FISCAL_SYNC_LEASE_MINUTES;
  Result.TimeoutConexaoMs := MARCO_FISCAL_HTTP_CONNECT_TIMEOUT_MS;
  Result.TimeoutRespostaMs := MARCO_FISCAL_HTTP_RESPONSE_TIMEOUT_MS;
  Result.TamanhoPagina := MARCO_FISCAL_TAMANHO_PAGINA;
end;

end.
