unit Test_BcdNullable;

interface

uses
  DUnitX.TestFramework,
  FmtBcd,
  BcdServiceUnit,
  BcdNullableUnit,
  BcdTestSupportUnit;

type
  [TestFixture]
  TTestBcdNullable = class
  private
    procedure AssertInvalidoEmCreate(const AValor: TBcd);
    procedure AssertInvalidoEmSetValue(const AValor: TBcd);
    procedure AssertNaoIgual(const AEsquerda, ADireita: BcdNullable);
  public
    [Test]
    procedure DeveTratarRegistroNaoInicializadoComoAusente;

    [Test]
    procedure DeveCriarValoresAusentesEPresentes;

    [Test]
    procedure DeveDiferenciarZeroDeAusente;

    [Test]
    procedure DeveAlterarEstadoComSetValueESetNull;

    [Test]
    procedure DeveRecusarBcdInvalidoEmCreate;

    [Test]
    procedure DeveRecusarBcdInvalidoEmSetValuePreservandoEstado;

    [Test]
    procedure DeveAceitarZeroComSinal;

    [Test]
    procedure DeveCompararIgualdadeNumerica;

    [Test]
    procedure DevePreservarEscalasNaturais;
  end;

implementation

uses
  SysUtils;

procedure TTestBcdNullable.AssertInvalidoEmCreate(const AValor: TBcd);
var
  valor: TBcd;
begin
  valor := AValor;

  Assert.WillRaise(
    procedure
    begin
      BcdNullable.Create(valor);
    end,
    Exception
  );

  Assert.IsTrue(BcdNullable.Create(valor, True).IsNull);
end;

procedure TTestBcdNullable.AssertInvalidoEmSetValue(const AValor: TBcd);
var
  valor: TBcd;
  alvo: BcdNullable;
begin
  valor := AValor;
  alvo := BcdNullableDe('1.23456');

  Assert.WillRaise(
    procedure
    begin
      alvo.SetValue(valor);
    end,
    Exception
  );

  Assert.IsTrue(alvo.HasValue);
  Assert.IsTrue(alvo.IsEqualTo(BcdNullableDe('1.23456')));
end;

procedure TTestBcdNullable.AssertNaoIgual(const AEsquerda, ADireita: BcdNullable);
begin
  Assert.IsFalse(AEsquerda.IsEqualTo(ADireita));
  Assert.IsFalse(ADireita.IsEqualTo(AEsquerda));
end;

procedure TTestBcdNullable.DeveTratarRegistroNaoInicializadoComoAusente;
var
  valor: BcdNullable;
begin
  FillChar(valor, SizeOf(valor), 0);

  Assert.IsTrue(valor.IsNull);
  Assert.IsFalse(valor.HasValue);
  Assert.IsTrue(BcdService.Compare(valor.Value, BcdDe('0')) = 0);
end;

procedure TTestBcdNullable.DeveCriarValoresAusentesEPresentes;
var
  presente, ausente, ausentePorFlag: BcdNullable;
begin
  presente := BcdNullable.Create(BcdDe('1.23456'));
  Assert.IsFalse(presente.IsNull);
  Assert.IsTrue(presente.HasValue);
  Assert.IsTrue(BcdService.Compare(presente.Value, BcdDe('1.23456')) = 0);

  ausente := BcdNullable.NullInstance();
  Assert.IsTrue(ausente.IsNull);
  Assert.IsFalse(ausente.HasValue);

  ausentePorFlag := BcdNullable.Create(BcdDe('1.23456'), True);
  Assert.IsTrue(ausentePorFlag.IsNull);
  Assert.IsFalse(ausentePorFlag.HasValue);
end;

procedure TTestBcdNullable.DeveDiferenciarZeroDeAusente;
var
  zero, ausente: BcdNullable;
begin
  zero := BcdNullable.Create(BcdDe('0'));
  ausente := BcdNullable.NullInstance();

  Assert.IsFalse(zero.IsNull);
  Assert.IsTrue(zero.HasValue);
  Assert.IsFalse(zero.IsEqualTo(ausente));
  Assert.IsFalse(ausente.IsEqualTo(zero));
  Assert.IsTrue(BcdService.Compare(zero.Value, BcdDe('0')) = 0);
end;

procedure TTestBcdNullable.DeveAlterarEstadoComSetValueESetNull;
var
  valor: BcdNullable;
begin
  valor := BcdNullable.NullInstance();

  valor.SetValue(BcdDe('1.23456'));
  Assert.IsTrue(valor.HasValue);
  Assert.IsTrue(BcdService.Compare(valor.Value, BcdDe('1.23456')) = 0);

  valor.SetNull();
  Assert.IsTrue(valor.IsNull);
  Assert.IsFalse(valor.HasValue);
  Assert.IsTrue(BcdService.Compare(valor.Value, BcdDe('0')) = 0);
end;

procedure TTestBcdNullable.DeveRecusarBcdInvalidoEmCreate;
var
  valor: TBcd;
begin
  AssertInvalidoEmCreate(NullBcd);

  valor := BcdDe('1');
  valor.Precision := 65;
  AssertInvalidoEmCreate(valor);

  valor := BcdDe('1');
  valor.SignSpecialPlaces := (valor.SignSpecialPlaces and $80) or 10;
  valor.Precision := 2;
  AssertInvalidoEmCreate(valor);

  valor := BcdDe('1');
  valor.SignSpecialPlaces := valor.SignSpecialPlaces or $40;
  AssertInvalidoEmCreate(valor);

  valor := BcdDe('1');
  valor.Fraction[0] := (valor.Fraction[0] and $0F) or $A0;
  AssertInvalidoEmCreate(valor);
end;

procedure TTestBcdNullable.DeveRecusarBcdInvalidoEmSetValuePreservandoEstado;
var
  valor: TBcd;
begin
  AssertInvalidoEmSetValue(NullBcd);

  valor := BcdDe('1');
  valor.Precision := 65;
  AssertInvalidoEmSetValue(valor);

  valor := BcdDe('1');
  valor.SignSpecialPlaces := (valor.SignSpecialPlaces and $80) or 10;
  valor.Precision := 2;
  AssertInvalidoEmSetValue(valor);

  valor := BcdDe('1');
  valor.SignSpecialPlaces := valor.SignSpecialPlaces or $40;
  AssertInvalidoEmSetValue(valor);

  valor := BcdDe('1');
  valor.Fraction[0] := (valor.Fraction[0] and $0F) or $A0;
  AssertInvalidoEmSetValue(valor);
end;

procedure TTestBcdNullable.DeveAceitarZeroComSinal;
var
  zeroComSinal, zero: BcdNullable;
begin
  zeroComSinal := BcdNullable.Create(BcdZeroComSinal());
  zero := BcdNullableDe('0');

  Assert.IsFalse(zeroComSinal.IsNull);
  Assert.IsTrue(zeroComSinal.HasValue);
  Assert.IsTrue(zeroComSinal.IsEqualTo(zero));
end;

procedure TTestBcdNullable.DeveCompararIgualdadeNumerica;
var
  nulo, valor: BcdNullable;
begin
  nulo := BcdNullable.NullInstance();
  valor := BcdNullableDe('1.23456');

  Assert.IsTrue(nulo.IsEqualTo(BcdNullable.NullInstance()));
  AssertNaoIgual(nulo, valor);

  Assert.IsTrue(BcdNullableDe('1.23456').IsEqualTo(BcdNullableDe('1.23456000')));
  Assert.IsTrue(BcdNullable.Create(BcdComEscalaDe('1.23456', 8, 11)).IsEqualTo(
    BcdNullableDe('1.23456')));
  Assert.IsTrue(BcdNullable.Create(BcdComEscalaDe('1.23456', 8, 11)).IsEqualTo(
    BcdNullableDe('1.23456000')));
  Assert.IsTrue(BcdNullableDe('0').IsEqualTo(BcdNullableDe('0.00000000')));
  Assert.IsTrue(BcdNullableDe('1000').IsEqualTo(BcdNullableDe('1000.00')));

  AssertNaoIgual(BcdNullableDe('1.23456'), BcdNullableDe('1.23457'));
  AssertNaoIgual(BcdNullableDe('1.23456'), BcdNullableDe('1.2346'));
  AssertNaoIgual(BcdNullableDe('-0.00001'), BcdNullableDe('0'));
  AssertNaoIgual(BcdNullableDe('0.0001'), BcdNullableDe('0.1'));
  AssertNaoIgual(BcdNullableDe('0.05'), BcdNullableDe('0.5'));

  Assert.IsTrue(BcdNullableDe(StringOfChar('9', 64)).IsEqualTo(
    BcdNullableDe(StringOfChar('9', 64))));
  AssertNaoIgual(BcdNullableDe(StringOfChar('9', 64)), BcdNullableDe('-1'));
end;

procedure TTestBcdNullable.DevePreservarEscalasNaturais;
var
  inteiros, decimais: Integer;
begin
  Assert.IsTrue(BcdScale(BcdDe('1.23456')) = 5);
  Assert.IsTrue(BcdScale(BcdDe('1.23456000')) = 9);
  Assert.IsTrue(BcdScale(BcdComEscalaDe('1.23456', 8, 11)) = 8);

  BcdService.CountDigits(BcdDe('0.12345678'), inteiros, decimais);
  Assert.AreEqual(0, inteiros);
  Assert.AreEqual(8, decimais);

  BcdService.CountDigits(BcdDe('999.99999999'), inteiros, decimais);
  Assert.AreEqual(3, inteiros);
  Assert.AreEqual(8, decimais);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestBcdNullable);

end.
