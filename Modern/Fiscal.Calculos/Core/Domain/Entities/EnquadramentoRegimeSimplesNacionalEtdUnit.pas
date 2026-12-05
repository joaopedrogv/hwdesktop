unit EnquadramentoRegimeSimplesNacionalEtdUnit;

// Fonte: ENQUADRAMENTO_REGIME_SIMPLES_NACIONAL

interface

uses
  SysUtils,
  TipoComunsUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit;

type
  EnquadramentoRegimeSimplesNacionalEtd = record
  private
    FInstance: RecordInstance;
    FId: Integer;
    FVocabularioRegime: string;
    FCrt: IntegerNullable;
    FTpRegimeIbsCbs: IntegerNullable;
    FOpSimpNac: IntegerNullable;
    FRegApIbsCbsSn: IntegerNullable;
    FRegimeId: Integer;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
  public
    class function NullInstance(): EnquadramentoRegimeSimplesNacionalEtd; static;

    class function CreateEtd(
      AId: Integer;
      const AVocabularioRegime: string;
      const ACrt: IntegerNullable;
      const ATpRegimeIbsCbs: IntegerNullable;
      const AOpSimpNac: IntegerNullable;
      const ARegApIbsCbsSn: IntegerNullable;
      ARegimeId: Integer;
      AInicioVigencia: TDate;
      const AFimVigencia: DateNullable
    ): EnquadramentoRegimeSimplesNacionalEtd; static;

    function IsNull(): Boolean;

    property Id: Integer read FId;
    property VocabularioRegime: string read FVocabularioRegime;
    property Crt: IntegerNullable read FCrt;
    property TpRegimeIbsCbs: IntegerNullable read FTpRegimeIbsCbs;
    property OpSimpNac: IntegerNullable read FOpSimpNac;
    property RegApIbsCbsSn: IntegerNullable read FRegApIbsCbsSn;
    property RegimeId: Integer read FRegimeId;
    property InicioVigencia: TDate read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  EnquadramentosRegimeSimplesNacionalEtd = array of EnquadramentoRegimeSimplesNacionalEtd;

implementation

{ EnquadramentoRegimeSimplesNacionalEtd }

class function EnquadramentoRegimeSimplesNacionalEtd.CreateEtd(
  AId: Integer;
  const AVocabularioRegime: string;
  const ACrt: IntegerNullable;
  const ATpRegimeIbsCbs: IntegerNullable;
  const AOpSimpNac: IntegerNullable;
  const ARegApIbsCbsSn: IntegerNullable;
  ARegimeId: Integer;
  AInicioVigencia: TDate;
  const AFimVigencia: DateNullable
): EnquadramentoRegimeSimplesNacionalEtd;
begin
  Result.FInstance := riNotNull;
  Result.FId := AId;
  Result.FVocabularioRegime := AVocabularioRegime;
  Result.FCrt := ACrt;
  Result.FTpRegimeIbsCbs := ATpRegimeIbsCbs;
  Result.FOpSimpNac := AOpSimpNac;
  Result.FRegApIbsCbsSn := ARegApIbsCbsSn;
  Result.FRegimeId := ARegimeId;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

function EnquadramentoRegimeSimplesNacionalEtd.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function EnquadramentoRegimeSimplesNacionalEtd.NullInstance: EnquadramentoRegimeSimplesNacionalEtd;
begin
  Result.FInstance := riNull;
end;

end.
