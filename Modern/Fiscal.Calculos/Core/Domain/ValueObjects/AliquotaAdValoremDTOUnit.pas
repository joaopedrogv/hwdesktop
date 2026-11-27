unit AliquotaAdValoremDTOUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/domain/model/dto/AliquotaAdValoremDTO.java
// Mapeamento: instância nula indica ausência de cadastro; valor nulo indica cadastro existente sem valor definido.

interface

uses
  TipoComunsUnit,
  CurrencyNullableUnit;

type
  AliquotaAdValoremDTO = record
  private
    FInstance: RecordInstance;
    FValor: CurrencyNullable;
  public
    class function NullInstance(): AliquotaAdValoremDTO; static;
    class function Create(const AValor: CurrencyNullable): AliquotaAdValoremDTO; static;

    function IsNull(): Boolean;

    property Valor: CurrencyNullable read FValor;
  end;

implementation

{ AliquotaAdValoremDTO }

class function AliquotaAdValoremDTO.Create(const AValor: CurrencyNullable): AliquotaAdValoremDTO;
begin
  Result.FInstance := riNotNull;
  Result.FValor := AValor;
end;

function AliquotaAdValoremDTO.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function AliquotaAdValoremDTO.NullInstance: AliquotaAdValoremDTO;
begin
  Result := AliquotaAdValoremDTO.Create(CurrencyNullable.NullInstance());
  Result.FInstance := riNull;
end;

end.
