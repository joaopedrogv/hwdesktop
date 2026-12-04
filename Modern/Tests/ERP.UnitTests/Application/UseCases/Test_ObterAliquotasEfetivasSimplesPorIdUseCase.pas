unit Test_ObterAliquotasEfetivasSimplesPorIdUseCase;

interface

uses
  DUnitX.TestFramework,
  ISessionContextUnit,
  BcdNullableUnit,
  BcdTestSupportUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit,
  ObterAliquotasEfetivasSimplesPorIdUseCaseUnit,
  StubSessionContextUnit,
  StubAliquotasEfetivasSimplesRepositoryUnit;

type
  [TestFixture]
  TTestObterAliquotasEfetivasSimplesPorIdUseCase = class
  private
    FSession: ISessionContext;
    FAliquotasRepo: TAliquotasEfetivasSimplesRepositoryStub;
    FUseCase: IObterAliquotasEfetivasSimplesPorIdUseCase;
    procedure Semear(const AId: string; AEmpresaId: Integer; const APeriodo: string);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveDevolverLinhaDaEmpresa;

    [Test]
    procedure DevePreservarZeroEAusente;

    [Test]
    procedure DeveDevolverNuloQuandoNaoExiste;

    [Test]
    procedure DeveDevolverNuloParaLinhaDeOutraEmpresa;

    [Test]
    procedure DeveLerAliquotasComCincoCasas;
  end;

implementation

const
  EMPRESA_ID = 3;
  OUTRA_EMPRESA_ID = 4;

{ TTestObterAliquotasEfetivasSimplesPorIdUseCase }

procedure TTestObterAliquotasEfetivasSimplesPorIdUseCase.Setup;
begin
  FSession := TSessionContextStub.Create(EMPRESA_ID);
  FAliquotasRepo := TAliquotasEfetivasSimplesRepositoryStub.Create;
  FUseCase := ObterAliquotasEfetivasSimplesPorIdUseCase.Create(FSession, FAliquotasRepo);
end;

procedure TTestObterAliquotasEfetivasSimplesPorIdUseCase.TearDown;
begin
  FUseCase := nil;
  FAliquotasRepo.Free;
  FSession := nil;
end;

procedure TTestObterAliquotasEfetivasSimplesPorIdUseCase.Semear(const AId: string;
  AEmpresaId: Integer; const APeriodo: string);
var
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  aliquotas := NovaAliquotaDeTeste(AId, AEmpresaId, APeriodo);
  try
    FAliquotasRepo.Semear(aliquotas);
  finally
    aliquotas.Free();
  end;
end;

procedure TTestObterAliquotasEfetivasSimplesPorIdUseCase.DeveDevolverLinhaDaEmpresa;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  lida: AliquotasEfetivasSimplesEtd;
begin
  Semear('L1', EMPRESA_ID, '202701');
  aliquotas := FAliquotasRepo.Armazenada('L1');
  aliquotas.AnexoIII := ParAliquotasSimples.Create(BcdNullableDe('1.25'),
    BcdNullableDe('2.5'));

  lida := FUseCase.Executar('L1');
  try
    Assert.IsTrue(lida <> nil);
    Assert.AreEqual('L1', lida.Id);
    Assert.AreEqual(EMPRESA_ID, lida.CodEmpresa);
    Assert.AreEqual('202701', lida.Periodo);
    Assert.IsTrue(lida.AnexoIII.PCBS.IsEqualTo(BcdNullableDe('1.25')));
    Assert.IsTrue(lida.AnexoIII.PIBS.IsEqualTo(BcdNullableDe('2.5')));
  finally
    lida.Free();
  end;
end;

procedure TTestObterAliquotasEfetivasSimplesPorIdUseCase.DevePreservarZeroEAusente;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  lida: AliquotasEfetivasSimplesEtd;
begin
  Semear('L1', EMPRESA_ID, '202701');
  aliquotas := FAliquotasRepo.Armazenada('L1');
  aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('0'),
    BcdNullable.NullInstance());

  lida := FUseCase.Executar('L1');
  try
    Assert.IsTrue(lida.AnexoI.PCBS.HasValue);
    Assert.IsTrue(lida.AnexoI.PCBS.IsEqualTo(BcdNullableDe('0')));
    Assert.IsFalse(lida.AnexoI.PIBS.HasValue);
  finally
    lida.Free();
  end;
end;

procedure TTestObterAliquotasEfetivasSimplesPorIdUseCase.DeveDevolverNuloQuandoNaoExiste;
begin
  Assert.IsTrue(FUseCase.Executar('INEXISTENTE') = nil);
end;

procedure TTestObterAliquotasEfetivasSimplesPorIdUseCase.DeveDevolverNuloParaLinhaDeOutraEmpresa;
begin
  Semear('X1', OUTRA_EMPRESA_ID, '202701');

  Assert.IsTrue(FUseCase.Executar('X1') = nil);
end;

procedure TTestObterAliquotasEfetivasSimplesPorIdUseCase.DeveLerAliquotasComCincoCasas;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  lida: AliquotasEfetivasSimplesEtd;
begin
  Semear('L1', EMPRESA_ID, '202701');
  aliquotas := FAliquotasRepo.Armazenada('L1');
  aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1.23456'),
    BcdNullableDe('0.00001'));
  aliquotas.AnexoV := ParAliquotasSimples.Create(BcdNullableDe('999.99999'),
    BcdNullable.NullInstance());

  lida := FUseCase.Executar('L1');
  try
    Assert.IsTrue(lida <> nil);
    Assert.IsTrue(lida.AnexoI.PCBS.IsEqualTo(BcdNullableDe('1.23456')));
    Assert.IsTrue(lida.AnexoI.PIBS.IsEqualTo(BcdNullableDe('0.00001')));
    Assert.IsTrue(lida.AnexoV.PCBS.IsEqualTo(BcdNullableDe('999.99999')));
    Assert.IsFalse(lida.AnexoV.PIBS.HasValue);
  finally
    lida.Free();
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestObterAliquotasEfetivasSimplesPorIdUseCase);

end.
