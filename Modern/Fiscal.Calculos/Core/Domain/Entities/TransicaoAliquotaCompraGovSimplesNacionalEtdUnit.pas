unit TransicaoAliquotaCompraGovSimplesNacionalEtdUnit;

// Fonte: TRANSICAO_ALIQUOTA_COMPRA_GOV_SIMPLES_NACIONAL

interface

uses
  SysUtils,
  TipoComunsUnit,
  DateAndTimeNullableUnit;

type
  TransicaoAliquotaCompraGovSimplesNacionalEtd = record
  private
    FInstance: RecordInstance;
    FId: Integer;
    FFator: Currency;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
  public
    class function NullInstance(): TransicaoAliquotaCompraGovSimplesNacionalEtd; static;

    class function CreateEtd(
      AId: Integer;
      AFator: Currency;
      AInicioVigencia: TDate;
      const AFimVigencia: DateNullable
    ): TransicaoAliquotaCompraGovSimplesNacionalEtd; static;

    function IsNull(): Boolean;

    property Id: Integer read FId;
    property Fator: Currency read FFator;
    property InicioVigencia: TDate read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  TransicoesAliquotaCompraGovSimplesNacionalEtd = array of TransicaoAliquotaCompraGovSimplesNacionalEtd;

implementation

{ TransicaoAliquotaCompraGovSimplesNacionalEtd }

class function TransicaoAliquotaCompraGovSimplesNacionalEtd.CreateEtd(
  AId: Integer;
  AFator: Currency;
  AInicioVigencia: TDate;
  const AFimVigencia: DateNullable
): TransicaoAliquotaCompraGovSimplesNacionalEtd;
begin
  Result.FInstance := riNotNull;
  Result.FId := AId;
  Result.FFator := AFator;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

function TransicaoAliquotaCompraGovSimplesNacionalEtd.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function TransicaoAliquotaCompraGovSimplesNacionalEtd.NullInstance: TransicaoAliquotaCompraGovSimplesNacionalEtd;
begin
  Result.FInstance := riNull;
end;

end.
