unit ResolucaoAliquotaItemDomainUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/output/ResolucaoAliquotaItemDomain.java

interface

uses
  TipoComunsUnit,
  IntegerNullableUnit,
  StringNullableUnit,
  DecimalCalculoNullableUnit,
  TipoAliquotaSimplesEnumUnit,
  RegraAliquotaSimplesEnumUnit,
  MotivoResolucaoAliquotaUnit;

type
  ResolucaoAliquotaItemDomain = record
  private
    FNumero: IntegerNullable;
    FCAtivSN: StringNullable;
    FAnexoAplicado: StringNullable;
    FTipoAliquota: TipoAliquotaSimplesEnum;
    FRegraAliquota: RegraAliquotaSimplesEnum;
    FPIBSSN: DecimalCalculoNullable;
    FPCBSSN: DecimalCalculoNullable;
    FMotivo: MotivoResolucaoAliquota;
    FAvisos: TArrayString;
  public
    class function Create(const ANumero: IntegerNullable;
      const ACAtivSN, AAnexoAplicado: StringNullable;
      ATipoAliquota: TipoAliquotaSimplesEnum;
      ARegraAliquota: RegraAliquotaSimplesEnum;
      const APIBSSN, APCBSSN: DecimalCalculoNullable;
      AMotivo: MotivoResolucaoAliquota;
      const AAvisos: TArrayString): ResolucaoAliquotaItemDomain; static;
    // Ausencia de resolucao no item (regime que nao calcula tributos).
    class function NullInstance: ResolucaoAliquotaItemDomain; static;
    property Numero: IntegerNullable read FNumero;
    // Java: cAtivSN
    property CAtivSN: StringNullable read FCAtivSN;
    property AnexoAplicado: StringNullable read FAnexoAplicado;
    property TipoAliquota: TipoAliquotaSimplesEnum read FTipoAliquota;
    property RegraAliquota: RegraAliquotaSimplesEnum read FRegraAliquota;
    // Java: pIBSSN
    property PIBSSN: DecimalCalculoNullable read FPIBSSN;
    // Java: pCBSSN
    property PCBSSN: DecimalCalculoNullable read FPCBSSN;
    property Motivo: MotivoResolucaoAliquota read FMotivo;
    property Avisos: TArrayString read FAvisos;
  end;

  ResolucaoAliquotaItemDomainArray = array of ResolucaoAliquotaItemDomain;

implementation

class function ResolucaoAliquotaItemDomain.Create(const ANumero: IntegerNullable;
  const ACAtivSN, AAnexoAplicado: StringNullable;
  ATipoAliquota: TipoAliquotaSimplesEnum;
  ARegraAliquota: RegraAliquotaSimplesEnum;
  const APIBSSN, APCBSSN: DecimalCalculoNullable;
  AMotivo: MotivoResolucaoAliquota;
  const AAvisos: TArrayString): ResolucaoAliquotaItemDomain;
begin
  Result.FNumero := ANumero;
  Result.FCAtivSN := ACAtivSN;
  Result.FAnexoAplicado := AAnexoAplicado;
  Result.FTipoAliquota := ATipoAliquota;
  Result.FRegraAliquota := ARegraAliquota;
  Result.FPIBSSN := APIBSSN;
  Result.FPCBSSN := APCBSSN;
  Result.FMotivo := AMotivo;
  Result.FAvisos := AAvisos;
end;

class function ResolucaoAliquotaItemDomain.NullInstance:
  ResolucaoAliquotaItemDomain;
begin
  Result.FNumero := IntegerNullable.NullInstance;
  Result.FCAtivSN := StringNullable.NullInstance;
  Result.FAnexoAplicado := StringNullable.NullInstance;
  Result.FTipoAliquota := talUnassigned;
  Result.FRegraAliquota := rgaUnassigned;
  Result.FPIBSSN := DecimalCalculoNullable.Nulo;
  Result.FPCBSSN := DecimalCalculoNullable.Nulo;
  Result.FMotivo := mraResolvida;
  Result.FAvisos := nil;
end;

end.
