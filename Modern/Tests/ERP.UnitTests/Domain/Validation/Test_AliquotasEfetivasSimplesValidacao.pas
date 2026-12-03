unit Test_AliquotasEfetivasSimplesValidacao;

interface

uses
  DUnitX.TestFramework,
  CurrencyNullableUnit,
  ValidationEntityOutputUnit,
  IEntityValidatorUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit,
  StubAliquotasEfetivasSimplesRepositoryUnit,
  AliquotasEfetivasSimplesValidacaoFactoryUnit;

type
  [TestFixture]
  TTestAliquotasEfetivasSimplesValidacao = class
  private
    function Aliquota(const APeriodo: string): AliquotasEfetivasSimplesEtd;
    function Validar(const AAliquotas: AliquotasEfetivasSimplesEtd): ValidationEntityOutput;
  public
    [Test]
    procedure DeveAceitarLinhaVaziaComPeriodoValido;

    [Test]
    procedure DeveAceitarPeriodoNosLimites;

    [Test]
    procedure DeveRejeitarPeriodoInvalido;

    [Test]
    procedure DeveAceitarZeroEAusente;

    [Test]
    procedure DeveRejeitarValorNegativoEmCadaCampo;

    [Test]
    procedure DeveRejeitarValorMaiorOuIgualAMil;

    [Test]
    procedure DeveAceitarLimiteSuperior;

    [Test]
    procedure DeveManterOs16ValoresIndependentes;

    [Test]
    procedure DeveAceitarSubconjuntoDeAnexos;
  end;

implementation

const
  PERIODOS_INVALIDOS: array[0..5] of string = ('', '20271', '202713', '199912', '300001', '2027AB');

function TTestAliquotasEfetivasSimplesValidacao.Aliquota(
  const APeriodo: string): AliquotasEfetivasSimplesEtd;
begin
  Result := NovaAliquotaDeTeste('', 1, APeriodo);
end;

function TTestAliquotasEfetivasSimplesValidacao.Validar(
  const AAliquotas: AliquotasEfetivasSimplesEtd): ValidationEntityOutput;
var
  validator: IEntityValidator;
begin
  validator := AliquotasEfetivasSimplesValidacaoFactory.Build(AAliquotas);
  Result := validator.Result();
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveAceitarLinhaVaziaComPeriodoValido;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  aliquotas := Aliquota('202701');
  try
    Assert.IsTrue(Validar(aliquotas).IsValid());
  finally
    aliquotas.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveAceitarPeriodoNosLimites;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  aliquotas := Aliquota('200001');
  try
    Assert.IsTrue(Validar(aliquotas).IsValid());
  finally
    aliquotas.Free();
  end;

  aliquotas := Aliquota('299912');
  try
    Assert.IsTrue(Validar(aliquotas).IsValid());
  finally
    aliquotas.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveRejeitarPeriodoInvalido;
var
  indice: Integer;
  aliquotas: AliquotasEfetivasSimplesEtd;
  validacao: ValidationEntityOutput;
begin
  for indice := Low(PERIODOS_INVALIDOS) to High(PERIODOS_INVALIDOS) do
  begin
    aliquotas := Aliquota(PERIODOS_INVALIDOS[indice]);
    try
      validacao := Validar(aliquotas);
      Assert.IsFalse(validacao.IsValid(), 'deveria rejeitar o período: ' + PERIODOS_INVALIDOS[indice]);
      Assert.AreEqual(1, Length(validacao.Validations));
      Assert.AreEqual('Periodo', validacao.Validations[0].FieldName);
      Assert.AreEqual('Período', validacao.Validations[0].Display);
    finally
      aliquotas.Free();
    end;
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveAceitarZeroEAusente;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoI := ParAliquotasSimples.Create(
      CurrencyNullable.Create(0), CurrencyNullable.NullInstance());
    aliquotas.AnexoII := ParAliquotasSimples.Create(
      CurrencyNullable.NullInstance(), CurrencyNullable.Create(0));

    Assert.IsTrue(Validar(aliquotas).IsValid());
    Assert.IsTrue(aliquotas.AnexoI.PCBS.HasValue);
    Assert.IsTrue(aliquotas.AnexoI.PCBS.Value = 0);
    Assert.IsFalse(aliquotas.AnexoI.PIBS.HasValue);
    Assert.IsFalse(aliquotas.AnexoII.PCBS.HasValue);
    Assert.IsTrue(aliquotas.AnexoII.PIBS.HasValue);
  finally
    aliquotas.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveRejeitarValorNegativoEmCadaCampo;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  validacao: ValidationEntityOutput;
  negativo: CurrencyNullable;
begin
  negativo := CurrencyNullable.Create(-0.0001);
  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoI := ParAliquotasSimples.Create(negativo, negativo);
    aliquotas.AnexoII := ParAliquotasSimples.Create(negativo, negativo);
    aliquotas.AnexoIII := ParAliquotasSimples.Create(negativo, negativo);
    aliquotas.AnexoIIISemRedistribuicao := ParAliquotasSimples.Create(negativo, negativo);
    aliquotas.AnexoIV := ParAliquotasSimples.Create(negativo, negativo);
    aliquotas.AnexoIVSemRedistribuicao := ParAliquotasSimples.Create(negativo, negativo);
    aliquotas.AnexoV := ParAliquotasSimples.Create(negativo, negativo);
    aliquotas.AnexoVSemRedistribuicao := ParAliquotasSimples.Create(negativo, negativo);

    validacao := Validar(aliquotas);
    Assert.IsFalse(validacao.IsValid());
    Assert.AreEqual(16, Length(validacao.Validations));
    Assert.AreEqual('Anexo III - CBS (%)', validacao.Validations[4].Display);
    Assert.AreEqual('Anexo V sem redistribuição do ISS - IBS (%)', validacao.Validations[15].Display);
  finally
    aliquotas.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveRejeitarValorMaiorOuIgualAMil;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  validacao: ValidationEntityOutput;
begin
  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoV := ParAliquotasSimples.Create(
      CurrencyNullable.NullInstance(), CurrencyNullable.Create(1000));

    validacao := Validar(aliquotas);
    Assert.IsFalse(validacao.IsValid());
    Assert.AreEqual(1, Length(validacao.Validations));
    Assert.AreEqual('AnexoV.PIBS', validacao.Validations[0].FieldName);
    Assert.AreEqual('Anexo V - IBS (%)', validacao.Validations[0].Display);
  finally
    aliquotas.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveAceitarLimiteSuperior;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoI := ParAliquotasSimples.Create(
      CurrencyNullable.Create(999.9999), CurrencyNullable.Create(999.9999));

    Assert.IsTrue(Validar(aliquotas).IsValid());
  finally
    aliquotas.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveManterOs16ValoresIndependentes;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoI := ParAliquotasSimples.Create(
      CurrencyNullable.Create(0.0001), CurrencyNullable.NullInstance());

    Assert.IsTrue(Validar(aliquotas).IsValid());
    Assert.IsTrue(aliquotas.AnexoI.PCBS.HasValue);
    Assert.IsTrue(aliquotas.AnexoI.PCBS.Value = 0.0001);
    Assert.IsFalse(aliquotas.AnexoI.PIBS.HasValue);
    Assert.IsFalse(aliquotas.AnexoII.PCBS.HasValue);
    Assert.IsFalse(aliquotas.AnexoVSemRedistribuicao.PIBS.HasValue);

    aliquotas.AnexoI := ParAliquotasSimples.Create(
      CurrencyNullable.Create(1), CurrencyNullable.Create(2));
    aliquotas.AnexoII := ParAliquotasSimples.Create(
      CurrencyNullable.Create(3), CurrencyNullable.Create(4));
    aliquotas.AnexoIII := ParAliquotasSimples.Create(
      CurrencyNullable.Create(5), CurrencyNullable.Create(6));
    aliquotas.AnexoIIISemRedistribuicao := ParAliquotasSimples.Create(
      CurrencyNullable.Create(7), CurrencyNullable.Create(8));
    aliquotas.AnexoIV := ParAliquotasSimples.Create(
      CurrencyNullable.Create(9), CurrencyNullable.Create(10));
    aliquotas.AnexoIVSemRedistribuicao := ParAliquotasSimples.Create(
      CurrencyNullable.Create(11), CurrencyNullable.Create(12));
    aliquotas.AnexoV := ParAliquotasSimples.Create(
      CurrencyNullable.Create(13), CurrencyNullable.Create(14));
    aliquotas.AnexoVSemRedistribuicao := ParAliquotasSimples.Create(
      CurrencyNullable.Create(15), CurrencyNullable.Create(16));

    Assert.IsTrue(Validar(aliquotas).IsValid());
    Assert.IsTrue(aliquotas.AnexoI.PCBS.Value = 1);
    Assert.IsTrue(aliquotas.AnexoI.PIBS.Value = 2);
    Assert.IsTrue(aliquotas.AnexoV.PCBS.Value = 13);
    Assert.IsTrue(aliquotas.AnexoV.PIBS.Value = 14);
    Assert.IsTrue(aliquotas.AnexoVSemRedistribuicao.PCBS.Value = 15);
    Assert.IsTrue(aliquotas.AnexoVSemRedistribuicao.PIBS.Value = 16);
  finally
    aliquotas.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveAceitarSubconjuntoDeAnexos;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoI := ParAliquotasSimples.Create(CurrencyNullable.Create(1.25),
      CurrencyNullable.NullInstance());
    aliquotas.AnexoIII := ParAliquotasSimples.Create(CurrencyNullable.NullInstance(),
      CurrencyNullable.Create(2.5));
    aliquotas.AnexoVSemRedistribuicao := ParAliquotasSimples.Create(CurrencyNullable.Create(3.75),
      CurrencyNullable.NullInstance());

    Assert.IsTrue(Validar(aliquotas).IsValid());
  finally
    aliquotas.Free();
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAliquotasEfetivasSimplesValidacao);

end.
