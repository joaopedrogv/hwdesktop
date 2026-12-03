unit AliquotasSimplesNacionalProcessos;

interface

uses
  ISessionContextUnit;

const
  ProcessoPesquisarAliquotas = 'CFSN007';
  ProcessoIncluirAliquotas = 'CFSN008';
  ProcessoAlterarAliquotas = 'CFSN009';
  ProcessoSalvarAliquotas = 'CFSN010';
  // Somente a exclusão (CFSN011) exige aprovação de gerente.
  ProcessoExcluirAliquotas = 'CFSN011';
  TabelaAliquotasSimples = 'ALIQ_EFETIVAS_SIMPLES';

  DescricaoProcessoPesquisarAliquotas = 'PESQUISAR ALIQUOTAS SIMPLES NACIONAL';
  DescricaoProcessoIncluirAliquotas = 'INCLUIR ALIQUOTAS SIMPLES NACIONAL';
  DescricaoProcessoAlterarAliquotas = 'ALTERAR ALIQUOTAS SIMPLES NACIONAL';
  DescricaoProcessoSalvarAliquotas = 'SALVAR ALIQUOTAS SIMPLES NACIONAL';
  DescricaoProcessoExcluirAliquotas = 'EXCLUIR ALIQUOTAS SIMPLES NACIONAL';

function EmpresaTextoAliquotas(const ASession: ISessionContext): string;
function ChaveNegocioAliquotas(const ASession: ISessionContext; const APeriodo: string): string;

implementation

uses
  System.SysUtils, AliquotasSimplesTypesUnit;

function EmpresaTextoAliquotas(const ASession: ISessionContext): string;
begin
  Result := Trim(ASession.EmpresaNome);

  if Result = '' then
    Result := 'código ' + IntToStr(ASession.EmpresaId);
end;

function ChaveNegocioAliquotas(const ASession: ISessionContext; const APeriodo: string): string;
begin
  Result := 'Linha: ' + EmpresaTextoAliquotas(ASession) + ' / período ' + PeriodoSimplesExibicao(APeriodo);
end;

end.
