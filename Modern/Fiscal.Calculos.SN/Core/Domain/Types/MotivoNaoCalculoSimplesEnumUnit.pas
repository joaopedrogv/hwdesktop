unit MotivoNaoCalculoSimplesEnumUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/enumeration/MotivoNaoCalculoSimplesEnum.java

interface

uses
  SysUtils;

type
  MotivoNaoCalculoSimplesEnum = (
    mncRegimeSomenteReceita,
    mncCAtivSNAusente,
    mncCAtivSNDesconhecido,
    mncCAtivSNInadmissivelNoDocumento,
    mncAnexoSemAliquotaCbs
  );

const
  DESCRICAO_MOTIVO_NAO_CALCULO: array[MotivoNaoCalculoSimplesEnum] of string = (
    'O optante apura o IBS e a CBS pelo regime regular, fora do Simples Nacional; o item leva ao Simples apenas a receita bruta.',
    'O código de atividade do Simples Nacional (cAtivSN) não foi informado; sem ele o IBS e a CBS do item não são calculados (NT 2026.005, §5.3.3).',
    'O código de atividade ''%s'' não existe ou não está vigente na data do fato gerador; o IBS e a CBS do item não são calculados.',
    'A atividade ''%s'' não é admitida no tipo de documento %s (tpDoc %s); o IBS e a CBS do item não são calculados.',
    'A Tabela de Alíquotas Efetivas do Simples Nacional não traz a alíquota de CBS do Anexo %s para o contribuinte no período; o IBS e a CBS do item não são calculados.'
  );

function DescreverMotivoNaoCalculo(AMotivo: MotivoNaoCalculoSimplesEnum;
  const AParametros: array of const): string;

implementation

// Java: MotivoNaoCalculoSimplesEnum.descrever
function DescreverMotivoNaoCalculo(AMotivo: MotivoNaoCalculoSimplesEnum;
  const AParametros: array of const): string;
begin
  if Length(AParametros) = 0 then
    Result := DESCRICAO_MOTIVO_NAO_CALCULO[AMotivo]
  else
    Result := Format(DESCRICAO_MOTIVO_NAO_CALCULO[AMotivo], AParametros);
end;

end.
