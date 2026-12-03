unit Test_ObterRegimeSimplesPorIdUseCase;

interface

uses
  DUnitX.TestFramework,
  ISessionContextUnit,
  IDataAtualProviderUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  RegimeSimplesModelUnit,
  ObterRegimeSimplesPorIdUseCaseUnit,
  FakeDataAtualProviderUnit,
  StubSessionContextUnit,
  StubRegimesSimplesRepositoryUnit;

type
  [TestFixture]
  TTestObterRegimeSimplesPorIdUseCase = class
  private
    FSession: ISessionContext;
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FDataAtualIntf: IDataAtualProvider;
    FUseCase: IObterRegimeSimplesPorIdUseCase;
    procedure Semear(const AId: string; AEmpresaId: Integer; AInicio: TDate; AFim: TDateTime);
    function EstadoDe(const AId: string): EstadoVigenciaSimples;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveClassificarFuturaQuandoInicioEPosteriorAHoje;

    [Test]
    procedure DeveClassificarIniciadaAbertaQuandoInicioEHoje;

    [Test]
    procedure DeveClassificarIniciadaAbertaQuandoInicioEAnteriorAHoje;

    [Test]
    procedure DeveClassificarIniciadaComFimQuandoHaFim;

    [Test]
    procedure DeveDevolverNuloQuandoVigenciaNaoExiste;

    [Test]
    procedure DeveDevolverNuloParaVigenciaDeOutraEmpresa;
  end;

implementation

const
  EMPRESA_ID = 3;
  OUTRA_EMPRESA_ID = 4;

{ TTestObterRegimeSimplesPorIdUseCase }

procedure TTestObterRegimeSimplesPorIdUseCase.Setup;
begin
  FSession := TSessionContextStub.Create(EMPRESA_ID);
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FDataAtualIntf := TFakeDataAtualProvider.Create(DataDeTeste(2026, 12, 2));
  FUseCase := ObterRegimeSimplesPorIdUseCase.Create(FSession, FRegimesRepo, FDataAtualIntf);
end;

procedure TTestObterRegimeSimplesPorIdUseCase.TearDown;
begin
  FUseCase := nil;
  FDataAtualIntf := nil;
  FRegimesRepo.Free;
  FSession := nil;
end;

procedure TTestObterRegimeSimplesPorIdUseCase.Semear(const AId: string; AEmpresaId: Integer;
  AInicio: TDate; AFim: TDateTime);
var
  vigencia: RegimeSimplesEtd;
begin
  vigencia := NovaVigenciaDeTeste(AId, AEmpresaId, AInicio, AFim, rasIbsCbsNoDAS);
  try
    FRegimesRepo.Semear(vigencia);
  finally
    vigencia.Free;
  end;
end;

function TTestObterRegimeSimplesPorIdUseCase.EstadoDe(const AId: string): EstadoVigenciaSimples;
var
  model: RegimeSimplesModel;
begin
  model := FUseCase.Executar(AId);
  try
    Assert.IsTrue(model <> nil);
    Assert.AreEqual(AId, model.Vigencia.Id);
    Result := model.Estado;
  finally
    model.Free;
  end;
end;

procedure TTestObterRegimeSimplesPorIdUseCase.DeveClassificarFuturaQuandoInicioEPosteriorAHoje;
begin
  Semear('V1', EMPRESA_ID, DataDeTeste(2026, 12, 3), SEM_FIM);

  Assert.IsTrue(EstadoDe('V1') = evsFutura);
end;

procedure TTestObterRegimeSimplesPorIdUseCase.DeveClassificarIniciadaAbertaQuandoInicioEHoje;
begin
  Semear('V1', EMPRESA_ID, DataDeTeste(2026, 12, 2), SEM_FIM);

  Assert.IsTrue(EstadoDe('V1') = evsIniciadaAberta);
end;

procedure TTestObterRegimeSimplesPorIdUseCase.DeveClassificarIniciadaAbertaQuandoInicioEAnteriorAHoje;
begin
  Semear('V1', EMPRESA_ID, DataDeTeste(2026, 12, 1), SEM_FIM);

  Assert.IsTrue(EstadoDe('V1') = evsIniciadaAberta);
end;

procedure TTestObterRegimeSimplesPorIdUseCase.DeveClassificarIniciadaComFimQuandoHaFim;
begin
  Semear('V1', EMPRESA_ID, DataDeTeste(2026, 12, 1), DataDeTeste(2027, 1, 31));

  Assert.IsTrue(EstadoDe('V1') = evsIniciadaComFim);
end;

procedure TTestObterRegimeSimplesPorIdUseCase.DeveDevolverNuloQuandoVigenciaNaoExiste;
begin
  Assert.IsTrue(FUseCase.Executar('INEXISTENTE') = nil);
end;

procedure TTestObterRegimeSimplesPorIdUseCase.DeveDevolverNuloParaVigenciaDeOutraEmpresa;
begin
  Semear('X1', OUTRA_EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);

  Assert.IsTrue(FUseCase.Executar('X1') = nil);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestObterRegimeSimplesPorIdUseCase);

end.
