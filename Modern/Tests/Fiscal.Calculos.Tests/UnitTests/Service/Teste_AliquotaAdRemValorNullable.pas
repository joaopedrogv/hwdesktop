unit Teste_AliquotaAdRemValorNullable;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  CurrencyNullableUnit,
  TipoTributoEnumUnit,
  AliquotaAdRemEtdUnit,
  AliquotaAdValoremEtdUnit;

type
  [TestFixture]
  TTeste_AliquotaAdRemValorNullable = class
  public
    [Test]
    procedure teste_AdRemComValor_PreservaValor;

    [Test]
    procedure teste_AdRemNulo_PreservaAusencia;

    [Test]
    procedure teste_AdRemClone_PreservaNulo;

    [Test]
    procedure teste_AdValoremComValor_PreservaValor;

    [Test]
    procedure teste_AdValoremNulo_PreservaAusencia;

    [Test]
    procedure teste_ValorZero_NaoEAusente;
  end;

implementation

const
  VALOR_AD_REM = 2.5;
  VALOR_AD_VALOREM = 1.75;

procedure TTeste_AliquotaAdRemValorNullable.teste_AdRemComValor_PreservaValor;
var
  Aliquota: AliquotaAdRemEtd;
begin
  Aliquota := AliquotaAdRemEtd.Create(
    1,
    CurrencyNullable.Create(VALOR_AD_REM),
    1,
    tbtIS,
    0,
    DateNullable.NullInstance()
  );
  try
    Assert.IsFalse(Aliquota.Valor.IsNull);
    Assert.AreEqual(VALOR_AD_REM, Aliquota.Valor.Value, 0.0001);
  finally
    Aliquota.Free;
  end;
end;

procedure TTeste_AliquotaAdRemValorNullable.teste_AdRemNulo_PreservaAusencia;
var
  Aliquota: AliquotaAdRemEtd;
begin
  Aliquota := AliquotaAdRemEtd.Create(
    2,
    CurrencyNullable.NullInstance(),
    1,
    tbtIS,
    0,
    DateNullable.NullInstance()
  );
  try
    Assert.IsTrue(Aliquota.Valor.IsNull);
  finally
    Aliquota.Free;
  end;
end;

procedure TTeste_AliquotaAdRemValorNullable.teste_AdRemClone_PreservaNulo;
var
  Aliquota: AliquotaAdRemEtd;
  Clonada: AliquotaAdRemEtd;
begin
  Aliquota := AliquotaAdRemEtd.Create(
    3,
    CurrencyNullable.NullInstance(),
    1,
    tbtIS,
    0,
    DateNullable.NullInstance()
  );
  try
    Clonada := AliquotaAdRemEtd(Aliquota.Clone());
    try
      Assert.IsTrue(Clonada.Valor.IsNull);
    finally
      Clonada.Free;
    end;
  finally
    Aliquota.Free;
  end;
end;

procedure TTeste_AliquotaAdRemValorNullable.teste_AdValoremComValor_PreservaValor;
var
  Aliquota: AliquotaAdValoremEtd;
begin
  Aliquota := AliquotaAdValoremEtd.CreateEtd(
    1,
    CurrencyNullable.Create(VALOR_AD_VALOREM),
    tbtIS,
    IntegerNullable.NullInstance(),
    0,
    DateNullable.NullInstance()
  );

  Assert.IsFalse(Aliquota.IsNull);
  Assert.IsFalse(Aliquota.Valor.IsNull);
  Assert.AreEqual(VALOR_AD_VALOREM, Aliquota.Valor.Value, 0.0001);
end;

procedure TTeste_AliquotaAdRemValorNullable.teste_AdValoremNulo_PreservaAusencia;
var
  Aliquota: AliquotaAdValoremEtd;
begin
  Aliquota := AliquotaAdValoremEtd.CreateEtd(
    2,
    CurrencyNullable.NullInstance(),
    tbtIS,
    IntegerNullable.NullInstance(),
    0,
    DateNullable.NullInstance()
  );

  Assert.IsFalse(Aliquota.IsNull);
  Assert.IsTrue(Aliquota.Valor.IsNull);
end;

procedure TTeste_AliquotaAdRemValorNullable.teste_ValorZero_NaoEAusente;
var
  Valor: CurrencyNullable;
begin
  Valor := CurrencyNullable.Create(0);

  Assert.IsFalse(Valor.IsNull);
  Assert.IsTrue(Valor.HasValue);
  Assert.AreEqual(0, Valor.Value, 0.0001);
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_AliquotaAdRemValorNullable);

end.
