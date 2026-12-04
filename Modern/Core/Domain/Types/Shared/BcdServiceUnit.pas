unit BcdServiceUnit;

interface

uses
  FmtBcd;

type
  BcdService = class
  public
    class function IsValid(const AValue: TBcd): Boolean; static;
    class function Compare(const ALeft, ARight: TBcd): Integer; static;
    class procedure CountDigits(const AValue: TBcd;
      out AIntegerDigits, ADecimalDigits: Integer); static;
    class function FromCurrency(const AValue: Currency): TBcd; static;
  end;

implementation

uses
  SysUtils;

const
  BCD_SIGN_BIT = $80;
  BCD_SPECIAL_BIT = $40;
  BCD_SCALE_MASK = $3F;

// Dígito I: nibble alto de Fraction[I div 2] se par, baixo se ímpar; expoente = Precision - Scale - 1 - I.
function BcdDigitAt(const AValue: TBcd; AIndex: Integer): Integer;
begin
  if (AIndex < 0) or (AIndex >= AValue.Precision) then
    Result := 0
  else if (AIndex and 1) = 0 then
    Result := AValue.Fraction[AIndex div 2] shr 4
  else
    Result := AValue.Fraction[AIndex div 2] and $0F;
end;

function BcdDigitAtExponent(const AValue: TBcd; AExponent: Integer): Integer;
begin
  Result := BcdDigitAt(AValue,
    AValue.Precision - (AValue.SignSpecialPlaces and BCD_SCALE_MASK) - 1 - AExponent);
end;

function BcdEffectiveSign(const AValue: TBcd): Integer;
var
  index: Integer;
begin
  Result := 0;
  for index := 0 to AValue.Precision - 1 do
    if BcdDigitAt(AValue, index) <> 0 then
    begin
      if (AValue.SignSpecialPlaces and BCD_SIGN_BIT) <> 0 then
        Result := -1
      else
        Result := 1;
      Exit;
    end;
end;

class function BcdService.IsValid(const AValue: TBcd): Boolean;
var
  index: Integer;
begin
  Result := False;

  if (AValue.Precision < 1) or (AValue.Precision > 64) then
    Exit;

  if (AValue.SignSpecialPlaces and BCD_SCALE_MASK) > AValue.Precision then
    Exit;

  if (AValue.SignSpecialPlaces and BCD_SPECIAL_BIT) <> 0 then
    Exit;

  for index := 0 to AValue.Precision - 1 do
    if BcdDigitAt(AValue, index) > 9 then
      Exit;

  Result := True;
end;

class function BcdService.Compare(const ALeft, ARight: TBcd): Integer;
var
  leftSign, rightSign: Integer;
  leftIntegerExponent, rightIntegerExponent, maxIntegerExponent: Integer;
  leftScale, rightScale, maxScale, exponent: Integer;
  leftDigit, rightDigit: Integer;
begin
  if not (IsValid(ALeft) and IsValid(ARight)) then
    raise Exception.Create('Invalid BCD value');

  leftSign := BcdEffectiveSign(ALeft);
  rightSign := BcdEffectiveSign(ARight);

  if leftSign <> rightSign then
  begin
    if leftSign < rightSign then
      Result := -1
    else
      Result := 1;
    Exit;
  end;

  leftScale := ALeft.SignSpecialPlaces and BCD_SCALE_MASK;
  rightScale := ARight.SignSpecialPlaces and BCD_SCALE_MASK;

  leftIntegerExponent := ALeft.Precision - leftScale - 1;
  rightIntegerExponent := ARight.Precision - rightScale - 1;
  if leftIntegerExponent > rightIntegerExponent then
    maxIntegerExponent := leftIntegerExponent
  else
    maxIntegerExponent := rightIntegerExponent;

  if leftScale > rightScale then
    maxScale := leftScale
  else
    maxScale := rightScale;

  Result := 0;
  for exponent := maxIntegerExponent downto -maxScale do
  begin
    leftDigit := BcdDigitAtExponent(ALeft, exponent);
    rightDigit := BcdDigitAtExponent(ARight, exponent);

    if leftDigit <> rightDigit then
    begin
      if leftDigit < rightDigit then
        Result := -1
      else
        Result := 1;
      Break;
    end;
  end;

  if (Result <> 0) and (leftSign < 0) then
    Result := -Result;
end;

class procedure BcdService.CountDigits(const AValue: TBcd;
  out AIntegerDigits, ADecimalDigits: Integer);
var
  index, mostSignificant, leastSignificant, exponent, scale: Integer;
begin
  if not IsValid(AValue) then
    raise Exception.Create('Invalid BCD value');

  AIntegerDigits := 0;
  ADecimalDigits := 0;

  mostSignificant := -1;
  leastSignificant := -1;
  for index := 0 to AValue.Precision - 1 do
    if BcdDigitAt(AValue, index) <> 0 then
    begin
      if mostSignificant = -1 then
        mostSignificant := index;
      leastSignificant := index;
    end;

  if mostSignificant = -1 then
    Exit;

  scale := AValue.SignSpecialPlaces and BCD_SCALE_MASK;

  exponent := AValue.Precision - scale - 1 - mostSignificant;
  if exponent >= 0 then
    AIntegerDigits := exponent + 1;

  exponent := AValue.Precision - scale - 1 - leastSignificant;
  if exponent < 0 then
    ADecimalDigits := -exponent;
end;

class function BcdService.FromCurrency(const AValue: Currency): TBcd;
var
  scaled: Int64;
  index, position, digit: Integer;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.Precision := 20;
  Result.SignSpecialPlaces := 4;

  scaled := PInt64(@AValue)^;

  // Currency é um Int64 com escala fixa 10000 nos dois compiladores.
  for index := 0 to 19 do
  begin
    digit := scaled mod 10;
    if digit < 0 then
      digit := -digit;

    position := 19 - index;
    if (position and 1) = 0 then
      Result.Fraction[position div 2] := Result.Fraction[position div 2] or Byte(digit shl 4)
    else
      Result.Fraction[position div 2] := Result.Fraction[position div 2] or Byte(digit);

    scaled := scaled div 10;
  end;

  if AValue < 0 then
    Result.SignSpecialPlaces := Result.SignSpecialPlaces or BCD_SIGN_BIT;
end;

end.
