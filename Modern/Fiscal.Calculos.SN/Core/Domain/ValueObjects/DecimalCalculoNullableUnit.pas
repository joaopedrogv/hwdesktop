unit DecimalCalculoNullableUnit;

// Java: sem classe correspondente; alíquota anulável sobre DecimalCalculo (DA-05 (a))

interface

uses
  TipoComunsUnit,
  CurrencyNullableUnit,
  DecimalCalculoUnit;

type
  DecimalCalculoNullable = record
  private
    FValor: DecimalCalculo;
    FInstance: RecordInstance;
  public
    class function Create(const AValor: DecimalCalculo): DecimalCalculoNullable; static;
    class function Nulo: DecimalCalculoNullable; static;
    class function DeCurrencyNullable(const AValor: CurrencyNullable): DecimalCalculoNullable; static;
    function HasValue: Boolean;
    function Value: DecimalCalculo;
  end;

implementation

class function DecimalCalculoNullable.Create(const AValor: DecimalCalculo): DecimalCalculoNullable;
begin
  Result.FValor := AValor;
  Result.FInstance := riNotNull;
end;

class function DecimalCalculoNullable.Nulo: DecimalCalculoNullable;
begin
  Result.FValor := DecimalCalculo.Zero;
  Result.FInstance := riNull;
end;

class function DecimalCalculoNullable.DeCurrencyNullable(
  const AValor: CurrencyNullable): DecimalCalculoNullable;
begin
  if AValor.HasValue then
    Result := DecimalCalculoNullable.Create(DecimalCalculo.DeCurrency(AValor.Value))
  else
    Result := DecimalCalculoNullable.Nulo;
end;

function DecimalCalculoNullable.HasValue: Boolean;
begin
  Result := FInstance = riNotNull;
end;

function DecimalCalculoNullable.Value: DecimalCalculo;
begin
  if not HasValue then
    raise EDecimalCalculo.Create('DecimalCalculoNullable sem valor');
  Result := FValor;
end;

end.
