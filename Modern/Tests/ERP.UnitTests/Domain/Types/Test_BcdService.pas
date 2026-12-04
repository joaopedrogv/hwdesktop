unit Test_BcdService;

interface

uses
  DUnitX.TestFramework,
  FmtBcd,
  BcdServiceUnit,
  BcdTestSupportUnit;

type
  [TestFixture]
  TTestBcdService = class
  private
    procedure AssertComparacao(const AEsquerda, ADireita: TBcd; AEsperado: Integer);
    procedure AssertContagem(const AValor: TBcd; AInteiros, ADecimais: Integer);
    procedure AssertBcdInvalido(const AValor: TBcd);
  public
    [Test]
    procedure DeveCompararRepresentacoesBrutasDiferentes;

    [Test]
    procedure DeveCompararValoresNegativos;

    [Test]
    procedure DeveCompararZeroComSinal;

    [Test]
    procedure DeveCompararComLimitesDeCurrency;

    [Test]
    procedure DeveCompararMagnitudeMaximaSemEstouro;

    [Test]
    procedure DeveValidarBcd;

    [Test]
    procedure DeveRejeitarBcdInvalidoEmTodasAsOperacoes;

    [Test]
    procedure DeveContarDigitosDaTabela;

    [Test]
    procedure DeveConverterCurrencyExatamente;

    [Test]
    procedure DeveContarDigitosNosExtremosDeCurrency;

    [Test]
    procedure DevePreservarEscalasNaturais;
  end;

implementation

uses
  SysUtils;

procedure TTestBcdService.AssertComparacao(const AEsquerda, ADireita: TBcd;
  AEsperado: Integer);
begin
  Assert.AreEqual(AEsperado, BcdService.Compare(AEsquerda, ADireita));
  Assert.AreEqual(-AEsperado, BcdService.Compare(ADireita, AEsquerda));
end;

procedure TTestBcdService.AssertContagem(const AValor: TBcd;
  AInteiros, ADecimais: Integer);
var
  inteiros, decimais: Integer;
begin
  BcdService.CountDigits(AValor, inteiros, decimais);
  Assert.AreEqual(AInteiros, inteiros);
  Assert.AreEqual(ADecimais, decimais);
end;

procedure TTestBcdService.AssertBcdInvalido(const AValor: TBcd);
var
  valor: TBcd;
begin
  valor := AValor;
  Assert.IsFalse(BcdService.IsValid(valor));

  Assert.WillRaise(
    procedure
    begin
      BcdService.Compare(valor, BcdDe('0'));
    end,
    Exception
  );

  Assert.WillRaise(
    procedure
    var
      inteiros, decimais: Integer;
    begin
      BcdService.CountDigits(valor, inteiros, decimais);
    end,
    Exception
  );
end;

procedure TTestBcdService.DeveCompararRepresentacoesBrutasDiferentes;
begin
  AssertComparacao(BcdDe('0.0001'), BcdDe('0.1'), -1);
  AssertComparacao(BcdDe('0.05'), BcdDe('0.5'), -1);
  AssertComparacao(BcdDe('1.23456'), BcdComEscalaDe('1.23456', 8, 11), 0);
  AssertComparacao(BcdDe('1.23456'), BcdDe('1.23456000'), 0);
  AssertComparacao(BcdComEscalaDe('1.23456', 8, 11), BcdDe('1.23456000'), 0);
  AssertComparacao(BcdDe('0'), BcdDe('0.00000000'), 0);
  AssertComparacao(BcdDe('1000'), BcdDe('1000.00'), 0);
  AssertComparacao(BcdDe('100'), BcdDe('1000'), -1);
  AssertComparacao(BcdDe('1.23456'), BcdDe('1.23457'), -1);
  AssertComparacao(BcdDe('1.23456'), BcdDe('1.2346'), -1);
  AssertComparacao(BcdDe('999.99999'), BcdDe('1000'), -1);
  AssertComparacao(BcdDe('999.9999'), BcdDe('999.99999'), -1);
end;

procedure TTestBcdService.DeveCompararValoresNegativos;
begin
  AssertComparacao(BcdDe('-1'), BcdDe('1'), -1);
  AssertComparacao(BcdDe('-0.00001'), BcdDe('0'), -1);
  AssertComparacao(BcdDe('-0.1'), BcdDe('-0.0001'), -1);
  AssertComparacao(BcdDe('-2'), BcdDe('-10'), 1);
end;

procedure TTestBcdService.DeveCompararZeroComSinal;
var
  zeroComSinal: TBcd;
begin
  zeroComSinal := BcdZeroComSinal();

  Assert.IsTrue(BcdService.IsValid(zeroComSinal));
  AssertComparacao(zeroComSinal, BcdDe('0'), 0);
  AssertComparacao(zeroComSinal, BcdDe('0.00001'), -1);
  AssertComparacao(zeroComSinal, BcdDe('-0.00001'), 1);
end;

procedure TTestBcdService.DeveCompararComLimitesDeCurrency;
begin
  AssertComparacao(BcdDe('0.1'), BcdService.FromCurrency(0.1), 0);
  AssertComparacao(BcdDe('0.0001'), BcdService.FromCurrency(0.0001), 0);
  AssertComparacao(BcdDe('0.0001'), BcdService.FromCurrency(0.1), -1);
  AssertComparacao(BcdDe('999.9999'), BcdService.FromCurrency(999.9999), 0);
end;

procedure TTestBcdService.DeveCompararMagnitudeMaximaSemEstouro;
var
  noves, novesNegativos: TBcd;
  moeda: Currency;
begin
  noves := BcdDe(StringOfChar('9', 64));

  AssertComparacao(noves, noves, 0);
  AssertComparacao(noves, BcdService.FromCurrency(-1), 1);
  AssertComparacao(noves, BcdService.FromCurrency(1), 1);

  novesNegativos := BcdDe('-' + StringOfChar('9', 64));
  PInt64(@moeda)^ := Low(Int64);
  AssertComparacao(novesNegativos, BcdService.FromCurrency(moeda), -1);

  AssertComparacao(BcdDe('0.' + StringOfChar('9', 63)), BcdDe('1'), -1);
end;

procedure TTestBcdService.DeveValidarBcd;
begin
  Assert.IsTrue(BcdService.IsValid(BcdDe('0')));
  Assert.IsTrue(BcdService.IsValid(BcdZeroComSinal()));
  Assert.IsTrue(BcdService.IsValid(BcdDe(StringOfChar('9', 64))));
end;

procedure TTestBcdService.DeveRejeitarBcdInvalidoEmTodasAsOperacoes;
var
  valor: TBcd;
begin
  AssertBcdInvalido(NullBcd);

  valor := BcdDe('1');
  valor.Precision := 65;
  AssertBcdInvalido(valor);

  valor := BcdDe('1');
  valor.SignSpecialPlaces := (valor.SignSpecialPlaces and $80) or 10;
  valor.Precision := 2;
  AssertBcdInvalido(valor);

  valor := BcdDe('1');
  valor.SignSpecialPlaces := valor.SignSpecialPlaces or $40;
  AssertBcdInvalido(valor);

  valor := BcdDe('1');
  valor.Fraction[0] := (valor.Fraction[0] and $0F) or $A0;
  AssertBcdInvalido(valor);
end;

procedure TTestBcdService.DeveContarDigitosDaTabela;
begin
  AssertContagem(BcdDe('0'), 0, 0);
  AssertContagem(BcdDe('0.00000000'), 0, 0);
  AssertContagem(BcdZeroComSinal(), 0, 0);
  AssertContagem(BcdDe('0.5'), 0, 1);
  AssertContagem(BcdDe('0.50000000'), 0, 1);
  AssertContagem(BcdDe('0.00001'), 0, 5);
  AssertContagem(BcdDe('1.23456'), 1, 5);
  AssertContagem(BcdComEscalaDe('1.23456', 8, 11), 1, 5);
  AssertContagem(BcdDe('1.23456000'), 1, 5);
  AssertContagem(BcdDe('1.23456001'), 1, 8);
  AssertContagem(BcdDe('1.234560001'), 1, 9);
  AssertContagem(BcdDe('0.123456'), 0, 6);
  AssertContagem(BcdDe('999.99999'), 3, 5);
  AssertContagem(BcdDe('1000'), 4, 0);
  AssertContagem(BcdDe('1000.00'), 4, 0);
  AssertContagem(BcdDe('100'), 3, 0);
  AssertContagem(BcdDe('-1.23456'), 1, 5);
  AssertContagem(BcdDe('-0.00001'), 0, 5);
end;

procedure TTestBcdService.DeveConverterCurrencyExatamente;
var
  valor: Currency;
begin
  valor := 0;
  AssertComparacao(BcdService.FromCurrency(valor), BcdDe('0'), 0);

  valor := 0.1;
  AssertComparacao(BcdService.FromCurrency(valor), BcdDe('0.1'), 0);

  valor := -0.1;
  AssertComparacao(BcdService.FromCurrency(valor), BcdDe('-0.1'), 0);

  valor := 1234.5678;
  AssertComparacao(BcdService.FromCurrency(valor), BcdDe('1234.5678'), 0);

  valor := 0.0001;
  AssertComparacao(BcdService.FromCurrency(valor), BcdDe('0.0001'), 0);

  PInt64(@valor)^ := High(Int64);
  AssertComparacao(BcdService.FromCurrency(valor), BcdDe('922337203685477.5807'), 0);

  PInt64(@valor)^ := Low(Int64);
  AssertComparacao(BcdService.FromCurrency(valor), BcdDe('-922337203685477.5808'), 0);
end;

procedure TTestBcdService.DeveContarDigitosNosExtremosDeCurrency;
var
  valor: Currency;
begin
  PInt64(@valor)^ := High(Int64);
  AssertContagem(BcdService.FromCurrency(valor), 15, 4);

  PInt64(@valor)^ := Low(Int64);
  AssertContagem(BcdService.FromCurrency(valor), 15, 4);
end;

procedure TTestBcdService.DevePreservarEscalasNaturais;
var
  valor: TBcd;
begin
  valor := BcdDe('1.23456');
  Assert.IsTrue(BcdScale(valor) = 5);
  AssertContagem(valor, 1, 5);

  valor := BcdDe('1.23456000');
  Assert.IsTrue(BcdScale(valor) = 9);
  AssertContagem(valor, 1, 5);

  valor := BcdComEscalaDe('1.23456', 8, 11);
  Assert.IsTrue(BcdScale(valor) = 8);
  Assert.IsTrue(valor.Precision = 11);
  AssertContagem(valor, 1, 5);

  AssertContagem(BcdDe('0.12345678'), 0, 8);
  AssertContagem(BcdComEscalaDe('0.12345678', 8, 10), 0, 8);
  AssertContagem(BcdDe('999.99999999'), 3, 8);
  AssertContagem(BcdComEscalaDe('999.99999999', 8, 11), 3, 8);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestBcdService);

end.
