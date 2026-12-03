unit Test_DecimalCalculoNullable;

interface

uses
  DUnitX.TestFramework,
  CurrencyNullableUnit,
  DecimalCalculoUnit,
  DecimalCalculoNullableUnit;

type
  [TestFixture]
  TTestDecimalCalculoNullable = class
  private
    procedure AssertMoedaConvertida(const AEsperado: string;
      const AMoeda: CurrencyNullable);
  public
    [Test]
    procedure DeveDistinguirAusenteDeZero;

    [Test]
    procedure DeveLevantarExcecaoAoAcessarValorAusente;

    [Test]
    procedure DeveConverterCurrencyNullableZeroComoValorInformado;

    [Test]
    procedure DeveTratarZeroDeCreateOrNullComoAusente;

    [Test]
    procedure DeveConverterCurrencyNullableAusenteComoNulo;

    [Test]
    procedure DevePreservarValorNegativo;

    [Test]
    procedure DevePreservarAliquotaDeQuatroCasasNoLimite;

    [Test]
    procedure DevePreservarAliquotaDeTrintaEQuatroCasas;

    [Test]
    procedure DevePreservarAliquotaDeTrintaECincoCasas;
  end;

implementation

procedure TTestDecimalCalculoNullable.AssertMoedaConvertida(
  const AEsperado: string; const AMoeda: CurrencyNullable);
var
  Convertido: DecimalCalculoNullable;
  Valor: DecimalCalculo;
begin
  Convertido := DecimalCalculoNullable.DeCurrencyNullable(AMoeda);
  Assert.IsTrue(Convertido.HasValue);
  Valor := Convertido.Value;
  Assert.AreEqual(AEsperado, Valor.ParaTexto(4));
end;

procedure TTestDecimalCalculoNullable.DeveDistinguirAusenteDeZero;
var
  Ausente, ZeroInformado: DecimalCalculoNullable;
  Valor: DecimalCalculo;
begin
  Ausente := DecimalCalculoNullable.Nulo;
  ZeroInformado := DecimalCalculoNullable.Create(DecimalCalculo.Zero);

  Assert.IsFalse(Ausente.HasValue);
  Assert.IsTrue(ZeroInformado.HasValue);
  Valor := ZeroInformado.Value;
  Assert.IsTrue(Valor.EhZero);
end;

procedure TTestDecimalCalculoNullable.DeveLevantarExcecaoAoAcessarValorAusente;
var
  Ausente: DecimalCalculoNullable;
  Valor: DecimalCalculo;
  Levantou: Boolean;
begin
  Ausente := DecimalCalculoNullable.Nulo;
  Levantou := False;
  try
    Valor := Ausente.Value;
  except
    on E: EDecimalCalculo do
      Levantou := True;
  end;

  Assert.IsTrue(Levantou);
end;

procedure TTestDecimalCalculoNullable.DeveConverterCurrencyNullableZeroComoValorInformado;
var
  Convertido: DecimalCalculoNullable;
  Valor: DecimalCalculo;
begin
  Convertido := DecimalCalculoNullable.DeCurrencyNullable(
    CurrencyNullable.Create(0));

  Assert.IsTrue(Convertido.HasValue);
  Valor := Convertido.Value;
  Assert.IsTrue(Valor.EhZero);
end;

procedure TTestDecimalCalculoNullable.DeveTratarZeroDeCreateOrNullComoAusente;
var
  Convertido: DecimalCalculoNullable;
begin
  Convertido := DecimalCalculoNullable.DeCurrencyNullable(
    CurrencyNullable.CreateOrNull(0));

  Assert.IsFalse(Convertido.HasValue);
end;

procedure TTestDecimalCalculoNullable.DeveConverterCurrencyNullableAusenteComoNulo;
var
  Convertido: DecimalCalculoNullable;
begin
  Convertido := DecimalCalculoNullable.DeCurrencyNullable(
    CurrencyNullable.NullInstance);

  Assert.IsFalse(Convertido.HasValue);
end;

procedure TTestDecimalCalculoNullable.DevePreservarValorNegativo;
begin
  AssertMoedaConvertida('-0.0001', CurrencyNullable.Create(-0.0001));
end;

procedure TTestDecimalCalculoNullable.DevePreservarAliquotaDeQuatroCasasNoLimite;
begin
  AssertMoedaConvertida('0.0000', CurrencyNullable.Create(0));
  AssertMoedaConvertida('999.9999', CurrencyNullable.Create(999.9999));
  AssertMoedaConvertida('1000.0000', CurrencyNullable.Create(1000.0000));
end;

procedure TTestDecimalCalculoNullable.DevePreservarAliquotaDeTrintaEQuatroCasas;
var
  Convertido: DecimalCalculoNullable;
  Valor: DecimalCalculo;
  Escala: Integer;
begin
  Convertido := DecimalCalculoNullable.Create(DecimalCalculo.DeTexto(
    '1.1234567890123456789012345678901234'));

  Assert.IsTrue(Convertido.HasValue);
  Valor := Convertido.Value;
  Escala := Valor.Escala;
  Assert.AreEqual(34, Escala);
  Assert.AreEqual('1.1234567890123456789012345678901234',
    Valor.ParaTexto(34));
end;

procedure TTestDecimalCalculoNullable.DevePreservarAliquotaDeTrintaECincoCasas;
var
  Convertido: DecimalCalculoNullable;
  Valor: DecimalCalculo;
  Escala: Integer;
begin
  Convertido := DecimalCalculoNullable.Create(DecimalCalculo.DeTexto(
    '1.12345678901234567890123456789012345'));

  Assert.IsTrue(Convertido.HasValue);
  Valor := Convertido.Value;
  Escala := Valor.Escala;
  Assert.AreEqual(35, Escala);
  Assert.AreEqual('1.12345678901234567890123456789012345',
    Valor.ParaTexto(35));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestDecimalCalculoNullable);

end.
