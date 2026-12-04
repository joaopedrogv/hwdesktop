unit BcdTestSupportUnit;

interface

uses
  FmtBcd, BcdNullableUnit;

function BcdDe(const ATexto: string): TBcd;
function BcdNullableDe(const ATexto: string): BcdNullable;
function BcdComEscalaDe(const ATexto: string; AEscalaBruta, APrecisaoBruta: Integer): TBcd;
function BcdZeroComSinal(): TBcd;

implementation

uses
  SysUtils, DUnitX.TestFramework;

function BcdDe(const ATexto: string): TBcd;
var
  formato: TFormatSettings;
begin
  formato := TFormatSettings.Create();
  formato.DecimalSeparator := '.';
  Result := StrToBcd(ATexto, formato);
end;

function BcdNullableDe(const ATexto: string): BcdNullable;
begin
  Result := BcdNullable.Create(BcdDe(ATexto));
end;

function BcdComEscalaDe(const ATexto: string; AEscalaBruta, APrecisaoBruta: Integer): TBcd;
var
  valor: TBcd;
begin
  valor := BcdDe(ATexto);
  if not NormalizeBcd(valor, Result, APrecisaoBruta, AEscalaBruta) then
    Assert.Fail('Não foi possível normalizar o BCD para a precisão e a escala pedidas.');
  if (Result.Precision <> APrecisaoBruta) or (BcdScale(Result) <> AEscalaBruta) then
    Assert.Fail('O BCD normalizado não tem a precisão e a escala pedidas.');
end;

function BcdZeroComSinal(): TBcd;
begin
  Result := BcdDe('0.00');
  Result.SignSpecialPlaces := Result.SignSpecialPlaces or $80;
  Assert.IsTrue((Result.SignSpecialPlaces and $80) <> 0);
end;

end.
