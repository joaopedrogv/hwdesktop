unit DestinoValorSimplesNullableUnit;

// Java: sem classe correspondente; destino de valor anulável (enumeração nula no regime sem cálculo)

interface

uses
  TipoComunsUnit,
  DestinoValorSimplesEnumUnit;

type
  DestinoValorSimplesNullable = record
  private
    FValor: DestinoValorSimplesEnum;
    FInstance: RecordInstance;
  public
    class function Create(AValor: DestinoValorSimplesEnum): DestinoValorSimplesNullable; static;
    class function Nulo: DestinoValorSimplesNullable; static;
    function HasValue: Boolean;
    // Falha técnica se nulo (Java: switch sem tratamento de nulo lança exceção)
    function Value: DestinoValorSimplesEnum;
  end;

implementation

uses
  SysUtils;

class function DestinoValorSimplesNullable.Create(
  AValor: DestinoValorSimplesEnum): DestinoValorSimplesNullable;
begin
  Result.FValor := AValor;
  Result.FInstance := riNotNull;
end;

class function DestinoValorSimplesNullable.Nulo: DestinoValorSimplesNullable;
begin
  Result.FValor := dvsZero;
  Result.FInstance := riNull;
end;

function DestinoValorSimplesNullable.HasValue: Boolean;
begin
  Result := FInstance = riNotNull;
end;

function DestinoValorSimplesNullable.Value: DestinoValorSimplesEnum;
begin
  if not HasValue then
    raise Exception.Create('Destino do valor do Simples Nacional ausente no regime de apuração.');
  Result := FValor;
end;

end.