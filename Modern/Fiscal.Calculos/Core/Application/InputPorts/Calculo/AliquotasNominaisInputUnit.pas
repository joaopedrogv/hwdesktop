unit AliquotasNominaisInputUnit;

interface

uses
  TipoComunsUnit, CurrencyNullableUnit, AliquotasNominaisImpostoSeletivoUnit;

type
  AliquotasNominaisInput = record
  private
    FInstance: RecordInstance;
    FCbs: CurrencyNullable;
    FIbsEstadual: CurrencyNullable;
    FIbsMunicipal: CurrencyNullable;
    FImpostoSeletivo: AliquotasNominaisImpostoSeletivo;
  public
    class function NullInstance(): AliquotasNominaisInput; static;

    class function Create(
      const Cbs, IbsEstadual, IbsMunicipal: CurrencyNullable;
      const ImpostoSeletivo: AliquotasNominaisImpostoSeletivo
    ): AliquotasNominaisInput; static;

    function IsNull(): Boolean;
    function HasAnyValue(): Boolean;

    property Cbs: CurrencyNullable read FCbs;
    property IbsEstadual: CurrencyNullable read FIbsEstadual;
    property IbsMunicipal: CurrencyNullable read FIbsMunicipal;
    property ImpostoSeletivo: AliquotasNominaisImpostoSeletivo read FImpostoSeletivo;
  end;

implementation

{ AliquotasNominaisInput }

class function AliquotasNominaisInput.Create(
  const Cbs, IbsEstadual, IbsMunicipal: CurrencyNullable;
  const ImpostoSeletivo: AliquotasNominaisImpostoSeletivo
): AliquotasNominaisInput;
begin
  Result.FInstance := riNotNull;
  Result.FCbs := Cbs;
  Result.FIbsEstadual := IbsEstadual;
  Result.FIbsMunicipal := IbsMunicipal;
  Result.FImpostoSeletivo := ImpostoSeletivo;
end;

function AliquotasNominaisInput.HasAnyValue: Boolean;
begin
  Result := FCbs.HasValue or FIbsEstadual.HasValue or FIbsMunicipal.HasValue
    or FImpostoSeletivo.HasAnyValue;
end;

function AliquotasNominaisInput.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function AliquotasNominaisInput.NullInstance: AliquotasNominaisInput;
begin
  Result := AliquotasNominaisInput.Create(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotasNominaisImpostoSeletivo.NullInstance());
  Result.FInstance := riNull;
end;

end.
