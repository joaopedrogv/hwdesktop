unit LinhaAliquotasSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/aliquotasimples/model/LinhaAliquotasSimples.java

interface

uses
  SysUtils,
  TipoComunsUnit,
  BooleanNullableUnit,
  AliquotasAnexoSimplesUnit;

type
  LinhaAliquotasSimples = record
  private
    FFatorR: BooleanNullable;
    FImpedimentoSublimite: Boolean;
    FAnexoI: AliquotasAnexoSimples;
    FAnexoII: AliquotasAnexoSimples;
    FAnexoIII: AliquotasAnexoSimples;
    FAnexoIV: AliquotasAnexoSimples;
    FAnexoV: AliquotasAnexoSimples;
    FInstance: RecordInstance;
  public
    class function Create(const AFatorR: BooleanNullable;
      AImpedimentoSublimite: Boolean;
      const AAnexoI, AAnexoII, AAnexoIII, AAnexoIV,
      AAnexoV: AliquotasAnexoSimples): LinhaAliquotasSimples; static;
    class function NullInstance: LinhaAliquotasSimples; static;
    function IsNull: Boolean;
    // Java: anexo(String)
    function Anexo(const ANome: string): AliquotasAnexoSimples;
    property FatorR: BooleanNullable read FFatorR;
    property ImpedimentoSublimite: Boolean read FImpedimentoSublimite;
    property AnexoI: AliquotasAnexoSimples read FAnexoI;
    property AnexoII: AliquotasAnexoSimples read FAnexoII;
    property AnexoIII: AliquotasAnexoSimples read FAnexoIII;
    property AnexoIV: AliquotasAnexoSimples read FAnexoIV;
    property AnexoV: AliquotasAnexoSimples read FAnexoV;
  end;

implementation

class function LinhaAliquotasSimples.Create(const AFatorR: BooleanNullable;
  AImpedimentoSublimite: Boolean;
  const AAnexoI, AAnexoII, AAnexoIII, AAnexoIV,
  AAnexoV: AliquotasAnexoSimples): LinhaAliquotasSimples;
begin
  Result.FFatorR := AFatorR;
  Result.FImpedimentoSublimite := AImpedimentoSublimite;
  Result.FAnexoI := AAnexoI;
  Result.FAnexoII := AAnexoII;
  Result.FAnexoIII := AAnexoIII;
  Result.FAnexoIV := AAnexoIV;
  Result.FAnexoV := AAnexoV;
  Result.FInstance := riNotNull;
end;

class function LinhaAliquotasSimples.NullInstance: LinhaAliquotasSimples;
begin
  Result.FFatorR := BooleanNullable.NullInstance;
  Result.FImpedimentoSublimite := False;
  Result.FAnexoI := AliquotasAnexoSimples.NullInstance;
  Result.FAnexoII := AliquotasAnexoSimples.NullInstance;
  Result.FAnexoIII := AliquotasAnexoSimples.NullInstance;
  Result.FAnexoIV := AliquotasAnexoSimples.NullInstance;
  Result.FAnexoV := AliquotasAnexoSimples.NullInstance;
  Result.FInstance := riNull;
end;

function LinhaAliquotasSimples.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

function LinhaAliquotasSimples.Anexo(
  const ANome: string): AliquotasAnexoSimples;
begin
  if ANome = 'I' then
    Result := FAnexoI
  else if ANome = 'II' then
    Result := FAnexoII
  else if ANome = 'III' then
    Result := FAnexoIII
  else if ANome = 'IV' then
    Result := FAnexoIV
  else if ANome = 'V' then
    Result := FAnexoV
  else
    raise Exception.Create('Anexo inválido: ' + ANome);
end;

end.
