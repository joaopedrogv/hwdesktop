unit TransicaoAliquotaCompraGovSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/entity/TransicaoAliquotaCompraGovSimples.java

interface

uses
  DateAndTimeNullableUnit,
  DecimalCalculoUnit;

type
  TransicaoAliquotaCompraGovSimples = record
  private
    FFator: DecimalCalculo;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(const AFator: DecimalCalculo;
      AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): TransicaoAliquotaCompraGovSimples; static;
    property Fator: DecimalCalculo read FFator;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  TransicaoAliquotaCompraGovSimplesArray =
    array of TransicaoAliquotaCompraGovSimples;

implementation

class function TransicaoAliquotaCompraGovSimples.Create(
  const AFator: DecimalCalculo; AInicioVigencia: TDateTime;
  const AFimVigencia: DateNullable): TransicaoAliquotaCompraGovSimples;
begin
  Result.FFator := AFator;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

end.
