unit AliquotasNominaisImpostoSeletivoUnit;

interface

uses
  TipoComunsUnit, CurrencyNullableUnit;

type
  AliquotasNominaisImpostoSeletivo = record
  private
    FInstance: RecordInstance;
    FAdValorem: CurrencyNullable;
    FAdRem: CurrencyNullable;
  public
    class function NullInstance(): AliquotasNominaisImpostoSeletivo; static;

    class function Create(
      const AdValorem, AdRem: CurrencyNullable
    ): AliquotasNominaisImpostoSeletivo; static;

    function IsNull(): Boolean;
    function HasAnyValue(): Boolean;

    property AdValorem: CurrencyNullable read FAdValorem;
    property AdRem: CurrencyNullable read FAdRem;
  end;

implementation

{ AliquotasNominaisImpostoSeletivo }

class function AliquotasNominaisImpostoSeletivo.Create(
  const AdValorem, AdRem: CurrencyNullable
): AliquotasNominaisImpostoSeletivo;
begin
  Result.FInstance := riNotNull;
  Result.FAdValorem := AdValorem;
  Result.FAdRem := AdRem;
end;

function AliquotasNominaisImpostoSeletivo.HasAnyValue: Boolean;
begin
  Result := FAdValorem.HasValue or FAdRem.HasValue;
end;

function AliquotasNominaisImpostoSeletivo.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function AliquotasNominaisImpostoSeletivo.NullInstance: AliquotasNominaisImpostoSeletivo;
begin
  Result := AliquotasNominaisImpostoSeletivo.Create(
    CurrencyNullable.NullInstance(), CurrencyNullable.NullInstance());
  Result.FInstance := riNull;
end;

end.
