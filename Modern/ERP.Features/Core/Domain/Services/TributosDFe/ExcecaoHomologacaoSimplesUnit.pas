unit ExcecaoHomologacaoSimplesUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  MarcoFiscalTypesUnit;

// TEMP-HOM NT2026.005: referência temporária da parametrização do Simples
// Nacional em homologação; remover no I9.
function DataReferenciaParametrizacaoSN(ADataDocumento: TDate;
  const AAmbiente: AmbienteExecucao): TDate;

implementation

uses
  SituacaoSimplesDocumentoTypesUnit;

function DataReferenciaParametrizacaoSN(ADataDocumento: TDate;
  const AAmbiente: AmbienteExecucao): TDate;
begin
  if (AAmbiente.Tipo = aeHomologacao) and
    (ADataDocumento < InicioTributacaoSnRtc) then
    Result := InicioTributacaoSnRtc
  else
    Result := ADataDocumento;
end;

end.
