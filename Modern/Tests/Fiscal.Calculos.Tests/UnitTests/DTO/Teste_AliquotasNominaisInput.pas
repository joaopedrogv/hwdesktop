unit Teste_AliquotasNominaisInput;

interface

uses
  DUnitX.TestFramework,
  CurrencyNullableUnit,
  AliquotasNominaisInputUnit,
  AliquotasNominaisImpostoSeletivoUnit,
  ROCItemDomainUnit;

type
  [TestFixture]
  TTeste_AliquotasNominaisInput = class
  public
    [Test]
    procedure teste_NullInstance_EhNuloESemValores;

    [Test]
    procedure teste_GrupoCriadoSemCampos_NaoEhNuloESemValores;

    [Test]
    procedure teste_GrupoComCbs_HasAnyValue;

    [Test]
    procedure teste_GrupoCompleto_HasAnyValue;

    [Test]
    procedure teste_GrupoComImpostoSeletivo_HasAnyValue;

    [Test]
    procedure teste_ImpostoSeletivoNullInstance_SemValores;

    [Test]
    procedure teste_ImpostoSeletivoParcial_HasAnyValue;

    [Test]
    procedure teste_CalculoSimulado_FalsoQuandoAusente;

    [Test]
    procedure teste_CalculoSimulado_VerdadeiroQuandoPresente;
  end;

implementation

{ TTeste_AliquotasNominaisInput }

procedure TTeste_AliquotasNominaisInput.teste_NullInstance_EhNuloESemValores;
var
  aliquotas: AliquotasNominaisInput;
begin
  aliquotas := AliquotasNominaisInput.NullInstance();

  Assert.IsTrue(aliquotas.IsNull(), 'NullInstance deve ser nulo');
  Assert.IsFalse(aliquotas.HasAnyValue(), 'NullInstance nao possui valores');
  Assert.IsTrue(aliquotas.Cbs.IsNull, 'cbs deve ser nulo');
  Assert.IsTrue(aliquotas.IbsEstadual.IsNull, 'ibsEstadual deve ser nulo');
  Assert.IsTrue(aliquotas.IbsMunicipal.IsNull, 'ibsMunicipal deve ser nulo');
  Assert.IsTrue(aliquotas.ImpostoSeletivo.IsNull(), 'impostoSeletivo deve ser nulo');
end;

procedure TTeste_AliquotasNominaisInput.teste_GrupoCriadoSemCampos_NaoEhNuloESemValores;
var
  aliquotas: AliquotasNominaisInput;
begin
  // O grupo presente mas vazio nao conta como informado (Java: informouAliquotasNominais).
  aliquotas := AliquotasNominaisInput.Create(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotasNominaisImpostoSeletivo.NullInstance());

  Assert.IsFalse(aliquotas.IsNull(), 'grupo criado nao deve ser nulo');
  Assert.IsFalse(aliquotas.HasAnyValue(), 'grupo vazio nao possui valores');
end;

procedure TTeste_AliquotasNominaisInput.teste_GrupoComCbs_HasAnyValue;
var
  aliquotas: AliquotasNominaisInput;
begin
  aliquotas := AliquotasNominaisInput.Create(
    CurrencyNullable.Create(8.4),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotasNominaisImpostoSeletivo.NullInstance());

  Assert.IsFalse(aliquotas.IsNull());
  Assert.IsTrue(aliquotas.HasAnyValue(), 'cbs informada deve caracterizar nominal');
  Assert.AreEqual(Currency(8.4), aliquotas.Cbs.Value);
end;

procedure TTeste_AliquotasNominaisInput.teste_GrupoCompleto_HasAnyValue;
var
  aliquotas: AliquotasNominaisInput;
begin
  aliquotas := AliquotasNominaisInput.Create(
    CurrencyNullable.Create(8.4),
    CurrencyNullable.Create(0.05),
    CurrencyNullable.Create(0.05),
    AliquotasNominaisImpostoSeletivo.NullInstance());

  Assert.IsTrue(aliquotas.HasAnyValue());
  Assert.IsFalse(aliquotas.Cbs.IsNull);
  Assert.IsFalse(aliquotas.IbsEstadual.IsNull);
  Assert.IsFalse(aliquotas.IbsMunicipal.IsNull);
end;

procedure TTeste_AliquotasNominaisInput.teste_GrupoComImpostoSeletivo_HasAnyValue;
var
  aliquotas: AliquotasNominaisInput;
  impostoSeletivo: AliquotasNominaisImpostoSeletivo;
begin
  impostoSeletivo := AliquotasNominaisImpostoSeletivo.Create(
    CurrencyNullable.NullInstance(), CurrencyNullable.Create(21.3));

  aliquotas := AliquotasNominaisInput.Create(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    impostoSeletivo);

  Assert.IsTrue(aliquotas.HasAnyValue(), 'adRem nominal deve caracterizar nominal');
  Assert.IsFalse(aliquotas.ImpostoSeletivo.IsNull());
  Assert.AreEqual(Currency(21.3), aliquotas.ImpostoSeletivo.AdRem.Value);
end;

procedure TTeste_AliquotasNominaisInput.teste_ImpostoSeletivoNullInstance_SemValores;
var
  impostoSeletivo: AliquotasNominaisImpostoSeletivo;
begin
  impostoSeletivo := AliquotasNominaisImpostoSeletivo.NullInstance();

  Assert.IsTrue(impostoSeletivo.IsNull());
  Assert.IsFalse(impostoSeletivo.HasAnyValue());
end;

procedure TTeste_AliquotasNominaisInput.teste_ImpostoSeletivoParcial_HasAnyValue;
var
  impostoSeletivo: AliquotasNominaisImpostoSeletivo;
begin
  impostoSeletivo := AliquotasNominaisImpostoSeletivo.Create(
    CurrencyNullable.Create(13), CurrencyNullable.NullInstance());

  Assert.IsFalse(impostoSeletivo.IsNull());
  Assert.IsTrue(impostoSeletivo.HasAnyValue());
  Assert.AreEqual(Currency(13), impostoSeletivo.AdValorem.Value);
  Assert.IsTrue(impostoSeletivo.AdRem.IsNull);
end;

procedure TTeste_AliquotasNominaisInput.teste_CalculoSimulado_FalsoQuandoAusente;
var
  item: ROCItemDomain;
begin
  item := ROCItemDomain.Create(1, nil);
  try
    Assert.IsFalse(item.CalculoSimulado, 'sem nominal, calculoSimulado deve ser falso');
  finally
    item.Free();
  end;
end;

procedure TTeste_AliquotasNominaisInput.teste_CalculoSimulado_VerdadeiroQuandoPresente;
var
  item: ROCItemDomain;
begin
  item := ROCItemDomain.Create(1, nil, True);
  try
    Assert.IsTrue(item.CalculoSimulado, 'com nominal, calculoSimulado deve ser verdadeiro');
  finally
    item.Free();
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_AliquotasNominaisInput);

end.
