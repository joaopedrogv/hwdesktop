unit EscolhaParAliquotasServiceUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/service/EscolhaParAliquotasService.java
// Somente as regras 1 a 3 do recorte 55/65; anexos III a V e fator r levantam
// ESimplesNacionalForaDoRecorte (P-01).

interface

uses
  SysUtils,
  StringNullableUnit,
  AtividadeSimplesNacionalUnit,
  DecimalCalculoNullableUnit,
  ParAliquotasSimplesUnit,
  AliquotasAnexoSimplesUnit,
  LinhaAliquotasSimplesUnit,
  TipoAliquotaSimplesEnumUnit,
  RegraAliquotaSimplesEnumUnit,
  MotivoResolucaoAliquotaUnit,
  SimplesNacionalForaDoRecorteUnit;

type
  // Java: EscolhaParAliquotasService.EscolhaParAliquotas
  EscolhaParAliquotas = record
  private
    FAnexo: StringNullable;
    FTipoAliquota: TipoAliquotaSimplesEnum;
    FRegra: RegraAliquotaSimplesEnum;
    FPar: ParAliquotasSimples;
    FCaminhoPar: StringNullable;
    FMotivo: MotivoResolucaoAliquota;
  public
    class function Create(const AAnexo: StringNullable;
      ATipoAliquota: TipoAliquotaSimplesEnum; ARegra: RegraAliquotaSimplesEnum;
      const APar: ParAliquotasSimples; const ACaminhoPar: StringNullable;
      AMotivo: MotivoResolucaoAliquota): EscolhaParAliquotas; static;
    property Anexo: StringNullable read FAnexo;
    property TipoAliquota: TipoAliquotaSimplesEnum read FTipoAliquota;
    property Regra: RegraAliquotaSimplesEnum read FRegra;
    property Par: ParAliquotasSimples read FPar;
    property CaminhoPar: StringNullable read FCaminhoPar;
    property Motivo: MotivoResolucaoAliquota read FMotivo;
  end;

  EscolhaParAliquotasService = class(TObject)
  public
    // Java: escolher (regras 1-3; fatos e situacoes das regras 4-9 fora do recorte)
    function Escolher(const AAtividade: AtividadeSimplesNacional;
      AAdmissivel: Boolean; ATpDoc: Integer;
      const ALinha: LinhaAliquotasSimples): EscolhaParAliquotas;
  end;

implementation

class function EscolhaParAliquotas.Create(const AAnexo: StringNullable;
  ATipoAliquota: TipoAliquotaSimplesEnum; ARegra: RegraAliquotaSimplesEnum;
  const APar: ParAliquotasSimples; const ACaminhoPar: StringNullable;
  AMotivo: MotivoResolucaoAliquota): EscolhaParAliquotas;
begin
  Result.FAnexo := AAnexo;
  Result.FTipoAliquota := ATipoAliquota;
  Result.FRegra := ARegra;
  Result.FPar := APar;
  Result.FCaminhoPar := ACaminhoPar;
  Result.FMotivo := AMotivo;
end;

function TextoOuVazio(const A: StringNullable): string;
begin
  if A.IsNull then
    Result := ''
  else
    Result := A.Value;
end;

function EscolhaParAliquotasService.Escolher(
  const AAtividade: AtividadeSimplesNacional; AAdmissivel: Boolean;
  ATpDoc: Integer; const ALinha: LinhaAliquotasSimples): EscolhaParAliquotas;
var
  Anexo: AliquotasAnexoSimples;
  Motivo: MotivoResolucaoAliquota;
begin
  // Java: regra 1 - DOCUMENTO
  if not AAdmissivel then
  begin
    Result := EscolhaParAliquotas.Create(StringNullable.NullInstance,
      talUnassigned, rgaDocumento,
      ParAliquotasSimples.Create(DecimalCalculoNullable.Nulo,
        DecimalCalculoNullable.Nulo),
      StringNullable.NullInstance, mraAtividadeInadmissivelNoDocumento);
    Exit;
  end;

  // Java: regra 2 - ATIVIDADE_NAO_TRIBUTADA
  if AAtividade.AnexoSemFatorR.IsNull and AAtividade.AnexoComFatorR.IsNull then
  begin
    Result := EscolhaParAliquotas.Create(StringNullable.NullInstance,
      talSemAliquota, rgaAtividadeNaoTributada, ParAliquotasSimples.Zero,
      StringNullable.NullInstance, mraAtividadeSemAnexo);
    Exit;
  end;

  if not AAtividade.AnexoComFatorR.IsNull then
    raise ESimplesNacionalForaDoRecorte.Create(Format(
      'A atividade %s (anexo %s) do tpDoc %d depende do fator "r", que ' +
      'está fora do recorte do cálculo do Simples Nacional.',
      [TextoOuVazio(AAtividade.Codigo),
       TextoOuVazio(AAtividade.AnexoSemFatorR), ATpDoc]));
  if (TextoOuVazio(AAtividade.AnexoSemFatorR) <> 'I') and
    (TextoOuVazio(AAtividade.AnexoSemFatorR) <> 'II') then
    raise ESimplesNacionalForaDoRecorte.Create(Format(
      'O anexo %s da atividade %s (tpDoc %d) está fora do recorte do ' +
      'cálculo do Simples Nacional.',
      [TextoOuVazio(AAtividade.AnexoSemFatorR),
       TextoOuVazio(AAtividade.Codigo), ATpDoc]));

  // Java: regra 3 - ANEXO_SEM_ISS
  Anexo := ALinha.Anexo(AAtividade.AnexoSemFatorR.Value);
  if Anexo.Par.PCBSSN.HasValue then
    Motivo := mraResolvida
  else
    Motivo := mraAnexoSemAliquota;
  Result := EscolhaParAliquotas.Create(
    StringNullable.Create(AAtividade.AnexoSemFatorR.Value), talParUnico,
    rgaAnexoSemIss, Anexo.Par,
    StringNullable.Create('anexo' + AAtividade.AnexoSemFatorR.Value), Motivo);
end;

end.
