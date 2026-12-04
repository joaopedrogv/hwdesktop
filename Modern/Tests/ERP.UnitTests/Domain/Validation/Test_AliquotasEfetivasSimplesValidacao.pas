unit Test_AliquotasEfetivasSimplesValidacao;

interface

uses
  DUnitX.TestFramework,
  FmtBcd,
  BcdNullableUnit,
  BcdTestSupportUnit,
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

    [Test]
    procedure DeveAceitarAliquotasComAteCincoCasas;

    [Test]
    procedure DeveRejeitarAliquotasComMaisDeCincoCasas;

    [Test]
    procedure DeveRejeitarNegativosComOsItensEsperados;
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
      BcdNullableDe('0'), BcdNullable.NullInstance());
    aliquotas.AnexoII := ParAliquotasSimples.Create(
      BcdNullable.NullInstance(), BcdNullableDe('0'));

    Assert.IsTrue(Validar(aliquotas).IsValid());
    Assert.IsTrue(aliquotas.AnexoI.PCBS.HasValue);
    Assert.IsTrue(aliquotas.AnexoI.PCBS.IsEqualTo(BcdNullableDe('0')));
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
  negativo: BcdNullable;
begin
  negativo := BcdNullableDe('-0.00001');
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
    Assert.IsTrue(validacao.Validations[0].Problem = vepHasMin);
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
  valores: array[0..1] of string;
  indice: Integer;
begin
  valores[0] := '1000';
  valores[1] := '1000.00001';

  for indice := Low(valores) to High(valores) do
  begin
    aliquotas := Aliquota('202701');
    try
      aliquotas.AnexoV := ParAliquotasSimples.Create(
        BcdNullable.NullInstance(), BcdNullableDe(valores[indice]));

      validacao := Validar(aliquotas);
      Assert.IsFalse(validacao.IsValid());
      Assert.AreEqual(1, Length(validacao.Validations));
      Assert.AreEqual('AnexoV.PIBS', validacao.Validations[0].FieldName);
      Assert.AreEqual('Anexo V - IBS (%)', validacao.Validations[0].Display);
      Assert.IsTrue(validacao.Validations[0].Problem = vepPrecision);
    finally
      aliquotas.Free();
    end;
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveAceitarLimiteSuperior;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoI := ParAliquotasSimples.Create(
      BcdNullableDe('999.99999'), BcdNullableDe('999.99999'));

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
      BcdNullableDe('0.0001'), BcdNullable.NullInstance());

    Assert.IsTrue(Validar(aliquotas).IsValid());
    Assert.IsTrue(aliquotas.AnexoI.PCBS.HasValue);
    Assert.IsTrue(aliquotas.AnexoI.PCBS.IsEqualTo(BcdNullableDe('0.0001')));
    Assert.IsFalse(aliquotas.AnexoI.PIBS.HasValue);
    Assert.IsFalse(aliquotas.AnexoII.PCBS.HasValue);
    Assert.IsFalse(aliquotas.AnexoVSemRedistribuicao.PIBS.HasValue);

    aliquotas.AnexoI := ParAliquotasSimples.Create(
      BcdNullableDe('1'), BcdNullableDe('2'));
    aliquotas.AnexoII := ParAliquotasSimples.Create(
      BcdNullableDe('3'), BcdNullableDe('4'));
    aliquotas.AnexoIII := ParAliquotasSimples.Create(
      BcdNullableDe('5'), BcdNullableDe('6'));
    aliquotas.AnexoIIISemRedistribuicao := ParAliquotasSimples.Create(
      BcdNullableDe('7'), BcdNullableDe('8'));
    aliquotas.AnexoIV := ParAliquotasSimples.Create(
      BcdNullableDe('9'), BcdNullableDe('10'));
    aliquotas.AnexoIVSemRedistribuicao := ParAliquotasSimples.Create(
      BcdNullableDe('11'), BcdNullableDe('12'));
    aliquotas.AnexoV := ParAliquotasSimples.Create(
      BcdNullableDe('13'), BcdNullableDe('14'));
    aliquotas.AnexoVSemRedistribuicao := ParAliquotasSimples.Create(
      BcdNullableDe('15'), BcdNullableDe('16'));

    Assert.IsTrue(Validar(aliquotas).IsValid());
    Assert.IsTrue(aliquotas.AnexoI.PCBS.IsEqualTo(BcdNullableDe('1')));
    Assert.IsTrue(aliquotas.AnexoI.PIBS.IsEqualTo(BcdNullableDe('2')));
    Assert.IsTrue(aliquotas.AnexoV.PCBS.IsEqualTo(BcdNullableDe('13')));
    Assert.IsTrue(aliquotas.AnexoV.PIBS.IsEqualTo(BcdNullableDe('14')));
    Assert.IsTrue(aliquotas.AnexoVSemRedistribuicao.PCBS.IsEqualTo(BcdNullableDe('15')));
    Assert.IsTrue(aliquotas.AnexoVSemRedistribuicao.PIBS.IsEqualTo(BcdNullableDe('16')));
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
    aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1.25'),
      BcdNullable.NullInstance());
    aliquotas.AnexoIII := ParAliquotasSimples.Create(BcdNullable.NullInstance(),
      BcdNullableDe('2.5'));
    aliquotas.AnexoVSemRedistribuicao := ParAliquotasSimples.Create(BcdNullableDe('3.75'),
      BcdNullable.NullInstance());

    Assert.IsTrue(Validar(aliquotas).IsValid());
  finally
    aliquotas.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveAceitarAliquotasComAteCincoCasas;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  valores: array[0..3] of string;
  indice: Integer;
  valor: BcdNullable;
begin
  valores[0] := '0';
  valores[1] := '0.00001';
  valores[2] := '1.23456';
  valores[3] := '999.99999';

  for indice := Low(valores) to High(valores) do
  begin
    aliquotas := Aliquota('202701');
    try
      aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullableDe(valores[indice]),
        BcdNullable.NullInstance());
      Assert.IsTrue(Validar(aliquotas).IsValid(), valores[indice]);
    finally
      aliquotas.Free();
    end;
  end;

  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullable.NullInstance(),
      BcdNullable.NullInstance());
    Assert.IsTrue(Validar(aliquotas).IsValid());
  finally
    aliquotas.Free();
  end;

  valor := BcdNullable.Create(BcdComEscalaDe('1.23456', 8, 11));
  Assert.IsTrue(BcdScale(valor.Value) = 8);

  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoI := ParAliquotasSimples.Create(valor, BcdNullable.NullInstance());
    Assert.IsTrue(Validar(aliquotas).IsValid());
  finally
    aliquotas.Free();
  end;

  valor := BcdNullableDe('1.23456000');
  Assert.IsTrue(BcdScale(valor.Value) = 9);

  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoI := ParAliquotasSimples.Create(valor, BcdNullable.NullInstance());
    Assert.IsTrue(Validar(aliquotas).IsValid());
  finally
    aliquotas.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveRejeitarAliquotasComMaisDeCincoCasas;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  validacao: ValidationEntityOutput;
  valores: array[0..3] of string;
  indice: Integer;
begin
  valores[0] := '0.123456';
  valores[1] := '1.234567';
  valores[2] := '1.234560001';
  valores[3] := '1.23456001';

  for indice := Low(valores) to High(valores) do
  begin
    aliquotas := Aliquota('202701');
    try
      aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullableDe(valores[indice]),
        BcdNullable.NullInstance());

      validacao := Validar(aliquotas);
      Assert.IsFalse(validacao.IsValid());
      Assert.AreEqual(1, Length(validacao.Validations));
      Assert.AreEqual('AnexoI.PCBS', validacao.Validations[0].FieldName);
      Assert.IsTrue(validacao.Validations[0].Problem = vepPrecision);
    finally
      aliquotas.Free();
    end;
  end;
end;

procedure TTestAliquotasEfetivasSimplesValidacao.DeveRejeitarNegativosComOsItensEsperados;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  validacao: ValidationEntityOutput;
begin
  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('-0.00001'),
      BcdNullable.NullInstance());

    validacao := Validar(aliquotas);
    Assert.IsFalse(validacao.IsValid());
    Assert.AreEqual(1, Length(validacao.Validations));
    Assert.AreEqual('AnexoI.PCBS', validacao.Validations[0].FieldName);
    Assert.IsTrue(validacao.Validations[0].Problem = vepHasMin);
  finally
    aliquotas.Free();
  end;

  aliquotas := Aliquota('202701');
  try
    aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('-1000.5'),
      BcdNullable.NullInstance());

    validacao := Validar(aliquotas);
    Assert.IsFalse(validacao.IsValid());
    Assert.AreEqual(2, Length(validacao.Validations));
    Assert.IsTrue(validacao.Validations[0].Problem = vepHasMin);
    Assert.IsTrue(validacao.Validations[1].Problem = vepPrecision);
  finally
    aliquotas.Free();
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAliquotasEfetivasSimplesValidacao);

end.
