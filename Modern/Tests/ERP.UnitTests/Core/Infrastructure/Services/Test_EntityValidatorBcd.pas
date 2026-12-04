unit Test_EntityValidatorBcd;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  BcdNullableUnit,
  BcdTestSupportUnit,
  CurrencyNullableUnit,
  ValidationEntityOutputUnit,
  IEntityValidatorUnit,
  EntityValidatorFactoryUnit,
  EntityMetadataUnit,
  EValidacaoNegocioUnit;

type
  [TestFixture]
  TTestEntityValidatorBcd = class
  private
    function ValidarMinimo(const AValor: BcdNullable;
      const ALimite: Currency): ValidationEntityOutput;
    function ValidarMaximo(const AValor: BcdNullable;
      const ALimite: Currency): ValidationEntityOutput;
    function ValidarMaiorQue(const AValor: BcdNullable;
      const ALimite: Currency): ValidationEntityOutput;
    function ValidarMaiorOuIgual(const AValor: BcdNullable;
      const ALimite: Currency): ValidationEntityOutput;
    function ValidarPrecisao(const AValor: BcdNullable;
      AMaxIntegerDigits, AMaxDecimalDigits: Integer): ValidationEntityOutput;
    function ValidarPrecisaoCurrency(const AValor: Currency;
      AMaxIntegerDigits, AMaxDecimalDigits: Integer): ValidationEntityOutput;
  public
    [Test]
    procedure DeveAceitarValoresComAteTresInteirosECincoCasas;

    [Test]
    procedure DeveRejeitarExcessoDeCasasDecimais;

    [Test]
    procedure DeveRejeitarQuatroDigitosInteiros;

    [Test]
    procedure DeveAceitarEscalaDeReleituraDeOitoCasas;

    [Test]
    procedure DeveRejeitarCasasSignificativasAcimaDeCinco;

    [Test]
    procedure DeveAceitarSomenteZeroEmPrecisaoZeroZero;

    [Test]
    procedure DeveAplicarPrecisaoDeUmaCasaDecimal;

    [Test]
    procedure DeveAplicarParesGenericosDePrecisao;

    [Test]
    procedure DeveDistinguirZeroPresenteDeValorAusente;

    [Test]
    procedure DeveIgnorarSinalNaPrecisaoEManterMinimo;

    [Test]
    procedure DeveIgnorarRegrasQuandoValorAusente;

    [Test]
    procedure DeveLevantarQuandoPrecisaoNegativa;

    [Test]
    procedure DeveAcumularValidacoesNaOrdemDeChamada;

    [Test]
    procedure DeveLevantarQuandoAtributoNaoExisteNaMetadata;

    [Test]
    procedure DeveResolverDisplayPelaMetadata;

    [Test]
    procedure DeveCompararLimitesBcdSemPerderCasas;

    [Test]
    procedure DeveTratarLimiaresComoInclusivosOuExclusivos;

    [Test]
    procedure DeveManterTextoExatoDeMinimoEMaximo;

    [Test]
    procedure DeveManterQuatroCasasNaMensagemDeComparacaoCurrency;

    [Test]
    procedure DevePropagarDetailDoIsRequired;

    [Test]
    procedure DeveAplicarPrecisaoNoCaminhoCurrency;
  end;

implementation

function TTestEntityValidatorBcd.ValidarMinimo(const AValor: BcdNullable;
  const ALimite: Currency): ValidationEntityOutput;
var
  validator: IEntityValidator;
begin
  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', AValor).HasMinValue(ALimite);
  Result := validator.Result();
end;

function TTestEntityValidatorBcd.ValidarMaximo(const AValor: BcdNullable;
  const ALimite: Currency): ValidationEntityOutput;
var
  validator: IEntityValidator;
begin
  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', AValor).HasMaxValue(ALimite);
  Result := validator.Result();
end;

function TTestEntityValidatorBcd.ValidarMaiorQue(const AValor: BcdNullable;
  const ALimite: Currency): ValidationEntityOutput;
var
  validator: IEntityValidator;
begin
  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', AValor).HasToBeGreaterThan(ALimite);
  Result := validator.Result();
end;

function TTestEntityValidatorBcd.ValidarMaiorOuIgual(const AValor: BcdNullable;
  const ALimite: Currency): ValidationEntityOutput;
var
  validator: IEntityValidator;
begin
  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', AValor).HasToBeGreaterOrEqualsThan(ALimite);
  Result := validator.Result();
end;

function TTestEntityValidatorBcd.ValidarPrecisao(const AValor: BcdNullable;
  AMaxIntegerDigits, AMaxDecimalDigits: Integer): ValidationEntityOutput;
var
  validator: IEntityValidator;
begin
  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', AValor).HasPrecision(AMaxIntegerDigits, AMaxDecimalDigits);
  Result := validator.Result();
end;

function TTestEntityValidatorBcd.ValidarPrecisaoCurrency(const AValor: Currency;
  AMaxIntegerDigits, AMaxDecimalDigits: Integer): ValidationEntityOutput;
var
  validator: IEntityValidator;
begin
  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', AValor).HasPrecision(AMaxIntegerDigits, AMaxDecimalDigits);
  Result := validator.Result();
end;

procedure TTestEntityValidatorBcd.DeveAceitarValoresComAteTresInteirosECincoCasas;
begin
  Assert.IsTrue(ValidarPrecisao(BcdNullableDe('0.00001'), 3, 5).IsValid());
  Assert.IsTrue(ValidarPrecisao(BcdNullableDe('1.23456'), 3, 5).IsValid());
  Assert.IsTrue(ValidarPrecisao(BcdNullableDe('999.99999'), 3, 5).IsValid());
  Assert.IsTrue(ValidarPrecisao(BcdNullableDe('100'), 3, 5).IsValid());
  Assert.IsTrue(ValidarPrecisao(BcdNullableDe('0'), 3, 5).IsValid());
end;

procedure TTestEntityValidatorBcd.DeveRejeitarExcessoDeCasasDecimais;
var
  validacao: ValidationEntityOutput;
  esperado: string;
begin
  validacao := ValidarPrecisao(BcdNullableDe('1.234567'), 3, 5);
  Assert.IsFalse(validacao.IsValid());
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual('Valor', validacao.Validations[0].FieldName);
  Assert.AreEqual(Ord(vepPrecision), Ord(validacao.Validations[0].Problem));

  esperado := 'Valor informado 1.234567 excede o permitido: até 3 dígitos inteiros e 5 casas decimais';
  esperado := StringReplace(esperado, '.', FormatSettings.DecimalSeparator, [rfReplaceAll]);
  Assert.AreEqual(esperado, validacao.Validations[0].Detail);

  validacao := ValidarPrecisao(BcdNullableDe('0.123456'), 3, 5);
  Assert.IsFalse(validacao.IsValid());
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepPrecision), Ord(validacao.Validations[0].Problem));
end;

procedure TTestEntityValidatorBcd.DeveRejeitarQuatroDigitosInteiros;
var
  validacao: ValidationEntityOutput;
begin
  validacao := ValidarPrecisao(BcdNullableDe('1000'), 3, 5);
  Assert.IsFalse(validacao.IsValid());
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepPrecision), Ord(validacao.Validations[0].Problem));

  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('1000.00'), 3, 5).IsValid());
  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('1000.00001'), 3, 5).IsValid());
end;

procedure TTestEntityValidatorBcd.DeveAceitarEscalaDeReleituraDeOitoCasas;
begin
  Assert.IsTrue(ValidarPrecisao(
    BcdNullable.Create(BcdComEscalaDe('1.23456', 8, 11)), 3, 5).IsValid());
  Assert.IsTrue(ValidarPrecisao(
    BcdNullable.Create(BcdDe('1.23456000')), 3, 5).IsValid());
end;

procedure TTestEntityValidatorBcd.DeveRejeitarCasasSignificativasAcimaDeCinco;
begin
  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('1.23456001'), 3, 5).IsValid());
  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('1.234560001'), 3, 5).IsValid());
  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('0.12345678'), 3, 5).IsValid());
  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('0.123456789'), 3, 5).IsValid());
end;

procedure TTestEntityValidatorBcd.DeveAceitarSomenteZeroEmPrecisaoZeroZero;
begin
  Assert.IsTrue(ValidarPrecisao(BcdNullableDe('0'), 0, 0).IsValid());
  Assert.IsTrue(ValidarPrecisao(BcdNullableDe('0.00000000'), 0, 0).IsValid());
  Assert.IsTrue(ValidarPrecisao(BcdNullable.Create(BcdZeroComSinal()), 0, 0).IsValid());
  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('0.1'), 0, 0).IsValid());
  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('1'), 0, 0).IsValid());
end;

procedure TTestEntityValidatorBcd.DeveAplicarPrecisaoDeUmaCasaDecimal;
begin
  Assert.IsTrue(ValidarPrecisao(BcdNullableDe('0.5'), 0, 1).IsValid());
  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('1.5'), 0, 1).IsValid());
end;

procedure TTestEntityValidatorBcd.DeveAplicarParesGenericosDePrecisao;
begin
  Assert.IsTrue(ValidarPrecisao(BcdNullableDe('1.2'), 1, 2).IsValid());
  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('1.234'), 1, 2).IsValid());
  Assert.IsTrue(ValidarPrecisao(BcdNullableDe('12345'), 5, 0).IsValid());
  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('123456'), 5, 0).IsValid());
  Assert.IsFalse(ValidarPrecisao(BcdNullableDe('1.5'), 5, 0).IsValid());
end;

procedure TTestEntityValidatorBcd.DeveDistinguirZeroPresenteDeValorAusente;
var
  validator: IEntityValidator;
  validacao: ValidationEntityOutput;
begin
  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', BcdNullable.Create(BcdDe('0'))).IsRequired();
  Assert.IsTrue(validator.Result().IsValid());

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', 0).IsRequired();
  validacao := validator.Result();
  Assert.IsFalse(validacao.IsValid());
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepRequired), Ord(validacao.Validations[0].Problem));

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', CurrencyNullable.Create(0)).IsRequired().HasMinValue(1);
  validacao := validator.Result();
  Assert.IsFalse(validacao.IsValid());
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepHasMin), Ord(validacao.Validations[0].Problem));
end;

procedure TTestEntityValidatorBcd.DeveIgnorarSinalNaPrecisaoEManterMinimo;
var
  validator: IEntityValidator;
  validacao: ValidationEntityOutput;
begin
  validacao := ValidarPrecisao(BcdNullableDe('-1.23456'), 3, 5);
  Assert.IsTrue(validacao.IsValid());

  validacao := ValidarMinimo(BcdNullableDe('-1.23456'), 0);
  Assert.IsFalse(validacao.IsValid());
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepHasMin), Ord(validacao.Validations[0].Problem));

  validacao := ValidarMinimo(BcdNullableDe('-0.00001'), 0);
  Assert.IsFalse(validacao.IsValid());
  Assert.AreEqual(1, Length(validacao.Validations));

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', BcdNullableDe('-1000.5')).HasMinValue(0).HasPrecision(3, 5);
  validacao := validator.Result();
  Assert.AreEqual(2, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepHasMin), Ord(validacao.Validations[0].Problem));
  Assert.AreEqual(Ord(vepPrecision), Ord(validacao.Validations[1].Problem));
end;

procedure TTestEntityValidatorBcd.DeveIgnorarRegrasQuandoValorAusente;
var
  validator: IEntityValidator;
  validacao: ValidationEntityOutput;
begin
  Assert.IsTrue(ValidarMinimo(BcdNullable.NullInstance(), 0).IsValid());
  Assert.IsTrue(ValidarMaximo(BcdNullable.NullInstance(), 1000).IsValid());
  Assert.IsTrue(ValidarPrecisao(BcdNullable.NullInstance(), 3, 5).IsValid());

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', BcdNullable.NullInstance()).IsRequired();
  validacao := validator.Result();
  Assert.IsFalse(validacao.IsValid());
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepRequired), Ord(validacao.Validations[0].Problem));

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', BcdNullableDe('1')).IsNull();
  validacao := validator.Result();
  Assert.IsFalse(validacao.IsValid());
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepIsNull), Ord(validacao.Validations[0].Problem));
end;

procedure TTestEntityValidatorBcd.DeveLevantarQuandoPrecisaoNegativa;
var
  validator: IEntityValidator;
begin
  Assert.WillRaise(
    procedure
    begin
      validator := EntityValidatorFactory.Builder();
      validator.Field('Valor', BcdNullableDe('1')).HasPrecision(-1, 2);
    end,
    Exception);

  Assert.WillRaise(
    procedure
    begin
      validator := EntityValidatorFactory.Builder();
      validator.Field('Valor', BcdNullableDe('1')).HasPrecision(2, -1);
    end,
    Exception);

  Assert.WillRaise(
    procedure
    begin
      validator := EntityValidatorFactory.Builder();
      validator.Field('Valor', BcdNullable.NullInstance()).HasPrecision(-1, 2);
    end,
    Exception);

  Assert.WillRaise(
    procedure
    begin
      validator := EntityValidatorFactory.Builder();
      validator.Field('Valor', BcdNullable.NullInstance()).HasPrecision(2, -1);
    end,
    Exception);
end;

procedure TTestEntityValidatorBcd.DeveAcumularValidacoesNaOrdemDeChamada;
var
  validator: IEntityValidator;
  validacao: ValidationEntityOutput;
begin
  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', BcdNullableDe('-1000.5'))
    .HasMinValue(0)
    .HasPrecision(3, 5)
    .HasMaxValue(-2000);

  validacao := validator.Result();
  Assert.AreEqual(3, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepHasMin), Ord(validacao.Validations[0].Problem));
  Assert.AreEqual(Ord(vepPrecision), Ord(validacao.Validations[1].Problem));
  Assert.AreEqual(Ord(vepHasMax), Ord(validacao.Validations[2].Problem));
end;

procedure TTestEntityValidatorBcd.DeveLevantarQuandoAtributoNaoExisteNaMetadata;
var
  metadata: EntityMetadata;
begin
  metadata := EntityMetadata.Create('Teste');
  metadata.RegisterAttributeOnly('Valor', 'Valor');

  Assert.WillRaise(
    procedure
    var
      validator: IEntityValidator;
    begin
      validator := EntityValidatorFactory.Builder(metadata);
      validator.Field('Inexistente', BcdNullableDe('1.23456')).HasPrecision(3, 5);
      validator.Result();
    end,
    EValidacaoNegocio);
end;

procedure TTestEntityValidatorBcd.DeveResolverDisplayPelaMetadata;
var
  metadata: EntityMetadata;
  validator: IEntityValidator;
  validacao: ValidationEntityOutput;
begin
  metadata := EntityMetadata.Create('Teste');
  metadata.RegisterAttributeOnly('Valor', 'Aliquota do teste');

  validator := EntityValidatorFactory.Builder(metadata);
  validator.Field('Valor', BcdNullableDe('1.234567')).HasPrecision(3, 5);
  validacao := validator.Result();

  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual('Aliquota do teste', validacao.Validations[0].Display);
end;

procedure TTestEntityValidatorBcd.DeveCompararLimitesBcdSemPerderCasas;
begin
  Assert.IsTrue(ValidarMinimo(BcdNullableDe('0'), 0).IsValid());
  Assert.IsTrue(ValidarMinimo(BcdNullableDe('0.00001'), 0).IsValid());

  Assert.IsFalse(ValidarMaiorQue(BcdNullableDe('0'), 0).IsValid());
  Assert.IsTrue(ValidarMaiorQue(BcdNullableDe('0.00001'), 0).IsValid());

  Assert.IsFalse(ValidarMinimo(BcdNullableDe('0.0001'), 0.1).IsValid());
  Assert.IsTrue(ValidarMinimo(BcdNullableDe('0.1'), 0.1).IsValid());

  Assert.IsFalse(ValidarMaximo(BcdNullableDe('0.1'), 0.0001).IsValid());
  Assert.IsFalse(ValidarMaximo(BcdNullableDe('999.99999'), 999.9999).IsValid());

  Assert.IsTrue(ValidarMinimo(BcdNullable.Create(BcdZeroComSinal()), 0).IsValid());
end;

procedure TTestEntityValidatorBcd.DeveTratarLimiaresComoInclusivosOuExclusivos;
var
  validator: IEntityValidator;
begin
  Assert.IsTrue(ValidarMinimo(BcdNullableDe('1.25'), 1.25).IsValid());
  Assert.IsTrue(ValidarMaximo(BcdNullableDe('1.25'), 1.25).IsValid());
  Assert.IsTrue(ValidarMaiorOuIgual(BcdNullableDe('1.25'), 1.25).IsValid());
  Assert.IsFalse(ValidarMaiorQue(BcdNullableDe('1.25'), 1.25).IsValid());

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', Currency(1.25)).HasMinValue(1.25);
  Assert.IsTrue(validator.Result().IsValid());

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', Currency(1.25)).HasMaxValue(1.25);
  Assert.IsTrue(validator.Result().IsValid());

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', Currency(1.25)).HasToBeGreaterOrEqualsThan(1.25);
  Assert.IsTrue(validator.Result().IsValid());

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', Currency(1.25)).HasToBeGreaterThan(1.25);
  Assert.IsFalse(validator.Result().IsValid());
end;

procedure TTestEntityValidatorBcd.DeveManterTextoExatoDeMinimoEMaximo;
const
  VALOR_GRANDE: Currency = 111111111111.1111;
  LIMITE_MAIOR: Currency = 111111111111.1112;
var
  validator: IEntityValidator;
  validacao: ValidationEntityOutput;
  separador: string;
  esperado: string;
begin
  separador := FormatSettings.DecimalSeparator;

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', VALOR_GRANDE).HasMinValue(LIMITE_MAIOR);
  validacao := validator.Result();
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepHasMin), Ord(validacao.Validations[0].Problem));
  esperado := 'Valor informado 111111111111.111 menor que o mínimo permitido 111111111111.111';
  esperado := StringReplace(esperado, '.', separador, [rfReplaceAll]);
  Assert.AreEqual(esperado, validacao.Validations[0].Detail);

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', LIMITE_MAIOR).HasMaxValue(VALOR_GRANDE);
  validacao := validator.Result();
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepHasMax), Ord(validacao.Validations[0].Problem));
  esperado := 'Valor informado 111111111111.111 maior que o máximo permitido 111111111111.111';
  esperado := StringReplace(esperado, '.', separador, [rfReplaceAll]);
  Assert.AreEqual(esperado, validacao.Validations[0].Detail);
end;

procedure TTestEntityValidatorBcd.DeveManterQuatroCasasNaMensagemDeComparacaoCurrency;
const
  VALOR_GRANDE: Currency = 111111111111.1111;
  LIMITE_MAIOR: Currency = 111111111111.1112;
var
  validator: IEntityValidator;
  validacao: ValidationEntityOutput;
  separador: string;
  esperado: string;
begin
  separador := FormatSettings.DecimalSeparator;

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', VALOR_GRANDE).HasToBeGreaterThan(VALOR_GRANDE);
  validacao := validator.Result();
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepHasMin), Ord(validacao.Validations[0].Problem));
  esperado := StringReplace(DEFAULT_DISPLAY_GREATER_THAN, '[@Value]',
    '111111111111.1111', [rfReplaceAll, rfIgnoreCase]);
  esperado := StringReplace(esperado, '[@MinValue]',
    '111111111111.1111', [rfReplaceAll, rfIgnoreCase]);
  esperado := StringReplace(esperado, '.', separador, [rfReplaceAll]);
  Assert.AreEqual(esperado, validacao.Validations[0].Detail);

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', VALOR_GRANDE).HasToBeGreaterOrEqualsThan(LIMITE_MAIOR);
  validacao := validator.Result();
  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual(Ord(vepHasMin), Ord(validacao.Validations[0].Problem));
  esperado := StringReplace(DEFAULT_DISPLAY_GREATER_OR_EQUALS_THAN, '[@Value]',
    '111111111111.1111', [rfReplaceAll, rfIgnoreCase]);
  esperado := StringReplace(esperado, '[@MinValue]',
    '111111111111.1112', [rfReplaceAll, rfIgnoreCase]);
  esperado := StringReplace(esperado, '.', separador, [rfReplaceAll]);
  Assert.AreEqual(esperado, validacao.Validations[0].Detail);

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', VALOR_GRANDE)
    .HasToBeGreaterThan(VALOR_GRANDE, 'X [@Value] / [@MinValue] / [@value]');
  validacao := validator.Result();
  Assert.AreEqual(1, Length(validacao.Validations));
  esperado := 'X 111111111111.1111 / 111111111111.1111 / 111111111111.1111';
  esperado := StringReplace(esperado, '.', separador, [rfReplaceAll]);
  Assert.AreEqual(esperado, validacao.Validations[0].Detail);

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', VALOR_GRANDE)
    .HasToBeGreaterOrEqualsThan(LIMITE_MAIOR, 'X [@Value] / [@MinValue] / [@value]');
  validacao := validator.Result();
  Assert.AreEqual(1, Length(validacao.Validations));
  esperado := 'X 111111111111.1111 / 111111111111.1112 / 111111111111.1111';
  esperado := StringReplace(esperado, '.', separador, [rfReplaceAll]);
  Assert.AreEqual(esperado, validacao.Validations[0].Detail);
end;

procedure TTestEntityValidatorBcd.DevePropagarDetailDoIsRequired;
var
  validator: IEntityValidator;
  validacao: ValidationEntityOutput;
begin
  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', CurrencyNullable.NullInstance()).IsRequired('Informe o valor');
  validacao := validator.Result();

  Assert.AreEqual(1, Length(validacao.Validations));
  Assert.AreEqual('Valor', validacao.Validations[0].FieldName);
  Assert.AreEqual('Informe o valor', validacao.Validations[0].Detail);
  Assert.AreEqual(Ord(vepRequired), Ord(validacao.Validations[0].Problem));
end;

procedure TTestEntityValidatorBcd.DeveAplicarPrecisaoNoCaminhoCurrency;
var
  maximo, minimo: Currency;
  validator: IEntityValidator;
begin
  Assert.IsTrue(ValidarPrecisaoCurrency(1.23, 1, 2).IsValid());
  Assert.IsFalse(ValidarPrecisaoCurrency(1.234, 1, 2).IsValid());
  Assert.IsFalse(ValidarPrecisaoCurrency(1000, 3, 2).IsValid());

  PInt64(@maximo)^ := High(Int64);
  PInt64(@minimo)^ := Low(Int64);

  Assert.IsTrue(ValidarPrecisaoCurrency(maximo, 15, 4).IsValid());
  Assert.IsTrue(ValidarPrecisaoCurrency(minimo, 15, 4).IsValid());
  Assert.IsFalse(ValidarPrecisaoCurrency(maximo, 14, 4).IsValid());
  Assert.IsFalse(ValidarPrecisaoCurrency(maximo, 15, 3).IsValid());
  Assert.IsFalse(ValidarPrecisaoCurrency(minimo, 14, 4).IsValid());
  Assert.IsFalse(ValidarPrecisaoCurrency(minimo, 15, 3).IsValid());

  validator := EntityValidatorFactory.Builder();
  validator.Field('Valor', CurrencyNullable.NullInstance()).HasPrecision(0, 0);
  Assert.IsTrue(validator.Result().IsValid());
end;

initialization
  TDUnitX.RegisterTestFixture(TTestEntityValidatorBcd);

end.
