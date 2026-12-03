unit Test_AvaliarSalvarRegimeSimplesUseCase;

interface

uses
  DUnitX.TestFramework,
  Contnrs,
  ISessionContextUnit,
  IDataAtualProviderUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  AvaliacaoSalvarRegimeModelUnit,
  AvaliarSalvarRegimeSimplesUseCaseUnit,
  FakeDataAtualProviderUnit,
  StubSessionContextUnit,
  StubRegimesSimplesRepositoryUnit;

type
  [TestFixture]
  TTestAvaliarSalvarRegimeSimplesUseCase = class
  private
    FSession: ISessionContext;
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FDataAtualIntf: IDataAtualProvider;
    FUseCase: IAvaliarSalvarRegimeSimplesUseCase;
    FRascunhos: TObjectList;
    function Rascunho(const AId: string; AInicio: TDate; AFim: TDateTime;
      ARegime: RegimeApuracaoSimples = rasIbsCbsNoDAS): RegimeSimplesEtd;
    procedure Semear(const AId: string; AEmpresaId: Integer; AInicio: TDate; AFim: TDateTime);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveInformarImpactoEAvisoAoRegistrarSobreVigenciaIniciada;

    [Test]
    procedure DeveRejeitarAlteracaoDeVigenciaIniciadaAberta;

    [Test]
    procedure DeveInformarNenhumImpactoParaVigenciaFutura;

    [Test]
    procedure DeveDevolverValidacaoParaRascunhoInvalidoSemImpacto;

    [Test]
    procedure DeveDevolverValidacaoQuandoSobrepoeOutraVigencia;

    [Test]
    procedure NaoDeveEscreverNemUsarListagemDeGravacao;

    [Test]
    procedure DeveConsiderarSomenteVigenciasDaEmpresaDaSessao;
  end;

implementation

uses
  SysUtils;

const
  EMPRESA_ID = 3;
  OUTRA_EMPRESA_ID = 4;

{ TTestAvaliarSalvarRegimeSimplesUseCase }

procedure TTestAvaliarSalvarRegimeSimplesUseCase.Setup;
begin
  FSession := TSessionContextStub.Create(EMPRESA_ID);
  FSession.SetEmpresa(EMPRESA_ID, 'Alfa', '');
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FDataAtualIntf := TFakeDataAtualProvider.Create(DataDeTeste(2026, 12, 2));
  FUseCase := AvaliarSalvarRegimeSimplesUseCase.Create(FSession, FRegimesRepo, FDataAtualIntf);
  FRascunhos := TObjectList.Create(True);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.TearDown;
begin
  FRascunhos.Free;
  FUseCase := nil;
  FDataAtualIntf := nil;
  FRegimesRepo.Free;
  FSession := nil;
end;

function TTestAvaliarSalvarRegimeSimplesUseCase.Rascunho(const AId: string; AInicio: TDate;
  AFim: TDateTime; ARegime: RegimeApuracaoSimples): RegimeSimplesEtd;
begin
  Result := NovaVigenciaDeTeste(AId, EMPRESA_ID, AInicio, AFim, ARegime);
  FRascunhos.Add(Result);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.Semear(const AId: string; AEmpresaId: Integer;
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

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveInformarImpactoEAvisoAoRegistrarSobreVigenciaIniciada;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  avaliacao := FUseCase.Executar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM));

  Assert.IsTrue(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrEncerraVigenciaIniciada);
  Assert.IsTrue(Pos('31/12/2026', avaliacao.Aviso) > 0);
  Assert.IsTrue(Pos('Alfa', avaliacao.Aviso) > 0);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveRejeitarAlteracaoDeVigenciaIniciadaAberta;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  avaliacao := FUseCase.Executar(Rascunho('A1', DataDeTeste(2026, 1, 1), SEM_FIM));

  Assert.IsFalse(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrNenhum);
  Assert.AreEqual('', avaliacao.Aviso);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveInformarNenhumImpactoParaVigenciaFutura;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);

  avaliacao := FUseCase.Executar(Rascunho('F1', DataDeTeste(2027, 3, 1), SEM_FIM));

  Assert.IsTrue(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrNenhum);
  Assert.AreEqual('', avaliacao.Aviso);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveDevolverValidacaoParaRascunhoInvalidoSemImpacto;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  avaliacao := FUseCase.Executar(Rascunho('', 0, SEM_FIM));

  Assert.IsFalse(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrNenhum);
  Assert.AreEqual('', avaliacao.Aviso);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveDevolverValidacaoQuandoSobrepoeOutraVigencia;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('E1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31));

  avaliacao := FUseCase.Executar(Rascunho('', DataDeTeste(2027, 6, 1), SEM_FIM));

  Assert.IsFalse(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrNenhum);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.NaoDeveEscreverNemUsarListagemDeGravacao;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  FUseCase.Executar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM));

  Assert.AreEqual(1, FRegimesRepo.ListarChamadas);
  Assert.AreEqual(0, FRegimesRepo.ListarParaGravacaoChamadas);
  Assert.AreEqual(0, FRegimesRepo.InserirChamadas);
  Assert.AreEqual(0, FRegimesRepo.AtualizarChamadas);
  Assert.AreEqual(0, FRegimesRepo.DefinirFimChamadas);
  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveConsiderarSomenteVigenciasDaEmpresaDaSessao;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('X1', OUTRA_EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  avaliacao := FUseCase.Executar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM));

  Assert.IsTrue(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrNenhum);
  Assert.AreEqual(EMPRESA_ID, FRegimesRepo.UltimaEmpresaListada);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAvaliarSalvarRegimeSimplesUseCase);

end.
