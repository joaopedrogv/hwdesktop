unit Test_ParametersBuilderBcd;

interface

uses
  DUnitX.TestFramework,
  Data.FmtBcd,
  BcdNullableUnit,
  BcdServiceUnit,
  BcdTestSupportUnit,
  ParameterValueUnit,
  CurrencyNullableUnit;

type
  [TestFixture]
  TTestParametersBuilderBcd = class
  public
    [Test]
    procedure DeveCriarParametroBcdPorNome;

    [Test]
    procedure DeveCriarParametroNuloPorNomeQuandoAusente;

    [Test]
    procedure DeveTratarZeroPresenteComoBcd;

    [Test]
    procedure DeveAdicionarBcdPosicionalPresenteEAusente;

    [Test]
    procedure DevePreservarOrdemDeParametrosMistos;

    [Test]
    procedure DeveManterParametrosCurrencyNullable;

    [Test]
    procedure DeveManterOrdinaisDeParameterType;
  end;

implementation

procedure TTestParametersBuilderBcd.DeveCriarParametroBcdPorNome;
var
  Parametros: ParametersValues;
begin
  Parametros := ParametersBuilder.Create(1)
    .ByName('  ALIQUOTA  ', BcdNullableDe('1.23456'))
    .Build();

  Assert.AreEqual(1, Length(Parametros));
  Assert.AreEqual(Ord(ptBcd), Ord(Parametros[0].ParamType));
  Assert.AreEqual('ALIQUOTA', Parametros[0].Name);
  Assert.AreEqual(0, BcdService.Compare(BcdDe('1.23456'), Parametros[0].AsBcd));
  Assert.IsTrue(BcdScale(Parametros[0].AsBcd) = 5);
end;

procedure TTestParametersBuilderBcd.DeveCriarParametroNuloPorNomeQuandoAusente;
var
  Parametros: ParametersValues;
begin
  Parametros := ParametersBuilder.Create(1)
    .ByName('ALIQUOTA', BcdNullable.NullInstance())
    .Build();

  Assert.AreEqual(1, Length(Parametros));
  Assert.AreEqual(Ord(ptNull), Ord(Parametros[0].ParamType));
  Assert.AreEqual('ALIQUOTA', Parametros[0].Name);
end;

procedure TTestParametersBuilderBcd.DeveTratarZeroPresenteComoBcd;
var
  Parametros: ParametersValues;
begin
  Parametros := ParametersBuilder.Create(1)
    .ByName('ALIQUOTA', BcdNullableDe('0'))
    .Build();

  Assert.AreEqual(Ord(ptBcd), Ord(Parametros[0].ParamType));
  Assert.AreEqual(0, BcdService.Compare(BcdDe('0'), Parametros[0].AsBcd));
end;

procedure TTestParametersBuilderBcd.DeveAdicionarBcdPosicionalPresenteEAusente;
var
  Parametros: ParametersValues;
begin
  Parametros := ParametersBuilder.Create(2)
    .Add(BcdNullableDe('1.23456'))
    .Add(BcdNullable.NullInstance())
    .Build();

  Assert.AreEqual(2, Length(Parametros));
  Assert.AreEqual(Ord(ptBcd), Ord(Parametros[0].ParamType));
  Assert.AreEqual(0, BcdService.Compare(BcdDe('1.23456'), Parametros[0].AsBcd));
  Assert.AreEqual(Ord(ptNull), Ord(Parametros[1].ParamType));
end;

procedure TTestParametersBuilderBcd.DevePreservarOrdemDeParametrosMistos;
var
  Parametros: ParametersValues;
begin
  Parametros := ParametersBuilder.Create(3)
    .Add(BcdNullableDe('1.23456'))
    .Add(BcdNullable.NullInstance())
    .Add(7)
    .Build();

  Assert.AreEqual(3, Length(Parametros));
  Assert.AreEqual(Ord(ptBcd), Ord(Parametros[0].ParamType));
  Assert.AreEqual(0, BcdService.Compare(BcdDe('1.23456'), Parametros[0].AsBcd));
  Assert.AreEqual(Ord(ptNull), Ord(Parametros[1].ParamType));
  Assert.AreEqual(Ord(ptInteger), Ord(Parametros[2].ParamType));
  Assert.AreEqual(7, Parametros[2].AsInteger);
end;

procedure TTestParametersBuilderBcd.DeveManterParametrosCurrencyNullable;
var
  Parametros: ParametersValues;
begin
  Parametros := ParametersBuilder.Create(2)
    .ByName('VALOR', CurrencyNullable.Create(1.25))
    .ByName('AUSENTE', CurrencyNullable.NullInstance())
    .Build();

  Assert.AreEqual(2, Length(Parametros));
  Assert.AreEqual(Ord(ptCurrency), Ord(Parametros[0].ParamType));
  Assert.AreEqual(1.25, Double(Parametros[0].AsCurrency), 0.0001);
  Assert.AreEqual(Ord(ptNull), Ord(Parametros[1].ParamType));
end;

procedure TTestParametersBuilderBcd.DeveManterOrdinaisDeParameterType;
begin
  Assert.AreEqual(0, Ord(ptNull));
  Assert.AreEqual(1, Ord(ptInteger));
  Assert.AreEqual(2, Ord(ptInt64));
  Assert.AreEqual(3, Ord(ptCurrency));
  Assert.AreEqual(4, Ord(ptDouble));
  Assert.AreEqual(5, Ord(ptString));
  Assert.AreEqual(6, Ord(ptDate));
  Assert.AreEqual(7, Ord(ptDateTime));
  Assert.AreEqual(8, Ord(ptMemo));
  Assert.AreEqual(9, Ord(ptMemoUTF8));
  Assert.AreEqual(10, Ord(ptBcd));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestParametersBuilderBcd);

end.
