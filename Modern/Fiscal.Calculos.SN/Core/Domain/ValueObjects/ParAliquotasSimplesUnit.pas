unit ParAliquotasSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/aliquotasimples/model/ParAliquotasSimples.java

interface

uses
  DecimalCalculoUnit,
  DecimalCalculoNullableUnit;

type
  ParAliquotasSimples = record
  private
    FPCBSSN: DecimalCalculoNullable;
    FPIBSSN: DecimalCalculoNullable;
  public
    class function Create(const APCBSSN,
      APIBSSN: DecimalCalculoNullable): ParAliquotasSimples; static;
    class function Zero: ParAliquotasSimples; static;
    // Java: pCBSSN
    property PCBSSN: DecimalCalculoNullable read FPCBSSN;
    // Java: pIBSSN
    property PIBSSN: DecimalCalculoNullable read FPIBSSN;
  end;

implementation

class function ParAliquotasSimples.Create(const APCBSSN,
  APIBSSN: DecimalCalculoNullable): ParAliquotasSimples;
begin
  Result.FPCBSSN := APCBSSN;
  Result.FPIBSSN := APIBSSN;
end;

class function ParAliquotasSimples.Zero: ParAliquotasSimples;
begin
  Result := ParAliquotasSimples.Create(
    DecimalCalculoNullable.Create(DecimalCalculo.Zero),
    DecimalCalculoNullable.Create(DecimalCalculo.Zero));
end;

end.
