unit Test_ExcluirRegimeSimplesUseCase;

interface

uses
  DUnitX.TestFramework,
  ISessionContextUnit,
  IDataAtualProviderUnit,
  DateAndTimeNullableUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  ExcluirRegimeSimplesUseCaseUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit,
  FakeDataAtualProviderUnit,
  StubSessionContextUnit,
  StubRegimesSimplesRepositoryUnit;

type
  [TestFixture]
  TTestExcluirRegimeSimplesUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FSession: ISessionContext;
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FDataAtualIntf: IDataAtualProvider;
    FUseCase: IExcluirRegimeSimplesUseCase;
    procedure Semear(const AId: string; AEmpresaId: Integer; AInicio: TDate; AFim: TDateTime);
    procedure Executar(const AId: string);
    procedure VerificarDivergenciaAposAConferencia(AAutorizada: RegimeSimplesEtd;
      ANovoInicio: TDate; const ANovoFim: DateNullable; ANovoRegime: RegimeApuracaoSimples);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveExcluirVigenciaFutura;

    [Test]
    procedure DeveRejeitarExclusaoDeVigenciaIniciadaAberta;

    [Test]
    procedure DeveRejeitarExclusaoDeVigenciaIniciadaComFim;

    [Test]
    procedure DeveRejeitarVigenciaInexistente;

    [Test]
    procedure DeveRejeitarVigenciaDeOutraEmpresa;

    [Test]
    procedure DeveDesfazerTransacaoQuandoExclusaoFalha;

    [Test]
    procedure DeveDesfazerQuandoNenhumaLinhaFoiExcluida;

    [Test]
    procedure DeveConfirmarELiberarTransacao;

    [Test]
    procedure DeveRejeitarQuandoDiaViraEntreAvaliacaoEExclusao;

    [Test]
    procedure DeveRejeitarQuandoVigenciaMudouDesdeAConferencia;

    [Test]
    procedure DeveRecusarExclusaoQuandoInicioMudaAposAConferencia;

    [Test]
    procedure DeveRecusarExclusaoQuandoFimMudaAposAConferencia;

    [Test]
    procedure DeveRecusarExclusaoQuandoRegimeMudaAposAConferencia;

    [Test]
    procedure DeveReabrirVigenciaAnteriorAoExcluirUltimaFutura;

    [Test]
    procedure NaoDeveLimparFimQuandoNaoHaPredecessorAdjacente;

    [Test]
    procedure NaoDeveLimparFimQuandoHaVigenciaPosterior;

    [Test]
    procedure DeveDesfazerQuandoLimparFimNaoAtualizaNenhumaLinha;

    [Test]
    procedure DevePropagarFalhaDoCommitELiberarTransacao;
  end;

  TDataAtualQueViraNaTransacao = class(TInterfacedObject, IDataAtualProvider)
  private
    FConnection: TFakeDatabaseConnection;
  public
    constructor Create(AConnection: TFakeDatabaseConnection);
    function Hoje: TDate;
  end;

  TDataAtualQueAlteraVigencia = class(TInterfacedObject, IDataAtualProvider)
  private
    FRepositorio: TRegimesSimplesRepositoryStub;
    FId: string;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
    FRegime: RegimeApuracaoSimples;
  public
    constructor Create(ARepositorio: TRegimesSimplesRepositoryStub; const AId: string;
      AInicioVigencia: TDate; const AFimVigencia: DateNullable; ARegime: RegimeApuracaoSimples);
    function Hoje: TDate;
  end;

implementation

uses
  SysUtils,
  EValidacaoNegocioUnit;

const
  EMPRESA_ID = 3;
  OUTRA_EMPRESA_ID = 4;

{ TTestExcluirRegimeSimplesUseCase }

procedure TTestExcluirRegimeSimplesUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FSession := TSessionContextStub.Create(EMPRESA_ID);
  FSession.SetEmpresa(EMPRESA_ID, 'Alfa', '');
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FDataAtualIntf := TFakeDataAtualProvider.Create(DataDeTeste(2026, 12, 2));
  FUseCase := ExcluirRegimeSimplesUseCase.Create(FConnection, FSession, FRegimesRepo, FDataAtualIntf);
end;

procedure TTestExcluirRegimeSimplesUseCase.TearDown;
begin
  FUseCase := nil;
  FDataAtualIntf := nil;
  FRegimesRepo.Free;
  FSession := nil;
  FConnection.Free;
  FTransactionState.Free;
end;

procedure TTestExcluirRegimeSimplesUseCase.Semear(const AId: string; AEmpresaId: Integer;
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

procedure TTestExcluirRegimeSimplesUseCase.DeveExcluirVigenciaFutura;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2026, 12, 3), SEM_FIM);

  Executar('F1');

  Assert.AreEqual(1, FRegimesRepo.ExcluirChamadas);
  Assert.AreEqual(EMPRESA_ID, FRegimesRepo.UltimaEmpresaExcluida);
  Assert.IsTrue(Trunc(FRegimesRepo.UltimaDataExclusao) = Trunc(DataDeTeste(2026, 12, 2)),
    'o DELETE recebe a data lida dentro da transacao');
  Assert.AreEqual(0, FRegimesRepo.Quantidade);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRejeitarExclusaoDeVigenciaIniciadaAberta;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 12, 2), SEM_FIM);

  Assert.WillRaise(
    procedure
    begin
      Executar('A1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
  Assert.AreEqual(1, FRegimesRepo.Quantidade);
  Assert.IsTrue(FConnection.BeginTransactionCalled);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRejeitarExclusaoDeVigenciaIniciadaComFim;
begin
  Semear('C1', EMPRESA_ID, DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31));

  Assert.WillRaise(
    procedure
    begin
      Executar('C1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
  Assert.AreEqual(1, FRegimesRepo.Quantidade);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRejeitarVigenciaInexistente;
begin
  Assert.WillRaise(
    procedure
    begin
      Executar('INEXISTENTE');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
  Assert.IsTrue(FConnection.BeginTransactionCalled);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRejeitarVigenciaDeOutraEmpresa;
begin
  Semear('X1', OUTRA_EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);

  Assert.WillRaise(
    procedure
    begin
      Executar('X1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
  Assert.AreEqual(1, FRegimesRepo.Quantidade);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveDesfazerTransacaoQuandoExclusaoFalha;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);
  FRegimesRepo.FalharNaExclusao := True;

  Assert.WillRaise(
    procedure
    begin
      Executar('F1');
    end,
    Exception
  );

  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  Assert.AreEqual(0, FRegimesRepo.LimparFimChamadas);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveDesfazerQuandoNenhumaLinhaFoiExcluida;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);
  FRegimesRepo.RetornarFalsoNaExclusao := True;

  Assert.WillRaise(
    procedure
    begin
      Executar('F1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(1, FRegimesRepo.ExcluirChamadas);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.AreEqual(0, FRegimesRepo.LimparFimChamadas);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveConfirmarELiberarTransacao;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);

  Executar('F1');

  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRejeitarQuandoDiaViraEntreAvaliacaoEExclusao;
var
  dataAtual: IDataAtualProvider;
  useCase: IExcluirRegimeSimplesUseCase;
  vigencia: RegimeSimplesEtd;
begin
  Semear('V1', EMPRESA_ID, DataDeTeste(2026, 12, 3), SEM_FIM);
  vigencia := FRegimesRepo.Armazenada('V1');

  dataAtual := TDataAtualQueViraNaTransacao.Create(FConnection);
  useCase := ExcluirRegimeSimplesUseCase.Create(FConnection, FSession, FRegimesRepo, dataAtual);
  try
    Assert.WillRaise(
      procedure
      begin
        useCase.Executar('V1', vigencia.InicioVigencia, vigencia.FimVigencia, vigencia.Regime);
      end,
      EValidacaoNegocio
    );

    Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
    Assert.AreEqual(1, FRegimesRepo.Quantidade);
    Assert.IsTrue(FConnection.BeginTransactionCalled);
    Assert.IsTrue(FTransactionState.RollbackCalled);
    Assert.IsFalse(FTransactionState.CommitCalled);
  finally
    useCase := nil;
    dataAtual := nil;
  end;
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRejeitarQuandoVigenciaMudouDesdeAConferencia;
var
  vigencia: RegimeSimplesEtd;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);
  vigencia := FRegimesRepo.Armazenada('F1');

  Assert.WillRaise(
    procedure
    begin
      FUseCase.Executar('F1', vigencia.InicioVigencia, vigencia.FimVigencia, rasAmbosRegulares);
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
  Assert.AreEqual(1, FRegimesRepo.Quantidade);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.VerificarDivergenciaAposAConferencia(
  AAutorizada: RegimeSimplesEtd; ANovoInicio: TDate; const ANovoFim: DateNullable;
  ANovoRegime: RegimeApuracaoSimples);
var
  dataAtual: IDataAtualProvider;
  useCase: IExcluirRegimeSimplesUseCase;
  mensagem: string;
begin
  dataAtual := TDataAtualQueAlteraVigencia.Create(FRegimesRepo, AAutorizada.Id,
    ANovoInicio, ANovoFim, ANovoRegime);
  useCase := ExcluirRegimeSimplesUseCase.Create(FConnection, FSession, FRegimesRepo, dataAtual);
  try
    mensagem := '';
    try
      useCase.Executar(AAutorizada.Id, AAutorizada.InicioVigencia, AAutorizada.FimVigencia,
        AAutorizada.Regime);
    except
      on E: EValidacaoNegocio do
        mensagem := E.Message;
    end;

    Assert.IsTrue(mensagem <> '', 'a divergencia deve impedir a exclusao');
    Assert.IsTrue(Pos('Consulte o cadastro novamente', mensagem) > 0, mensagem);
    Assert.AreEqual(1, FRegimesRepo.ExcluirChamadas);
    Assert.AreEqual(1, FRegimesRepo.Quantidade);
    Assert.IsTrue(FTransactionState.RollbackCalled);
    Assert.IsFalse(FTransactionState.CommitCalled);
  finally
    useCase := nil;
    dataAtual := nil;
  end;
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRecusarExclusaoQuandoInicioMudaAposAConferencia;
var
  autorizada: RegimeSimplesEtd;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);
  autorizada := FRegimesRepo.ObterPorId('F1', EMPRESA_ID);
  try
    VerificarDivergenciaAposAConferencia(autorizada, DataDeTeste(2027, 2, 1),
      DateNullable.NullInstance(), rasIbsCbsNoDAS);
    Assert.IsTrue(Trunc(FRegimesRepo.Armazenada('F1').InicioVigencia) = Trunc(DataDeTeste(2027, 2, 1)));
  finally
    autorizada.Free;
  end;
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRecusarExclusaoQuandoFimMudaAposAConferencia;
var
  autorizada: RegimeSimplesEtd;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 6, 30));
  autorizada := FRegimesRepo.ObterPorId('F1', EMPRESA_ID);
  try
    VerificarDivergenciaAposAConferencia(autorizada, DataDeTeste(2027, 1, 1),
      DateNullable.Create(DataDeTeste(2027, 7, 31)), rasIbsCbsNoDAS);
    Assert.IsTrue(Trunc(FRegimesRepo.Armazenada('F1').FimVigencia.Value) = Trunc(DataDeTeste(2027, 7, 31)));
  finally
    autorizada.Free;
  end;
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRecusarExclusaoQuandoRegimeMudaAposAConferencia;
var
  autorizada: RegimeSimplesEtd;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);
  autorizada := FRegimesRepo.ObterPorId('F1', EMPRESA_ID);
  try
    VerificarDivergenciaAposAConferencia(autorizada, DataDeTeste(2027, 1, 1),
      DateNullable.NullInstance(), rasAmbosRegulares);
    Assert.IsTrue(FRegimesRepo.Armazenada('F1').Regime = rasAmbosRegulares);
  finally
    autorizada.Free;
  end;
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveReabrirVigenciaAnteriorAoExcluirUltimaFutura;
begin
  Semear('P1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 31));
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 4, 1), SEM_FIM);

  Executar('F1');

  Assert.AreEqual(1, FRegimesRepo.LimparFimChamadas);
  Assert.AreEqual('P1', FRegimesRepo.UltimoIdFimLimpado);
  Assert.IsTrue(FRegimesRepo.Armazenada('P1').FimVigencia.IsNull);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.NaoDeveLimparFimQuandoNaoHaPredecessorAdjacente;
begin
  Semear('P1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 30));
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 4, 1), SEM_FIM);

  Executar('F1');

  Assert.AreEqual(0, FRegimesRepo.LimparFimChamadas);
  Assert.IsTrue(FRegimesRepo.Armazenada('P1').FimVigencia.HasValue);
  Assert.IsTrue(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.NaoDeveLimparFimQuandoHaVigenciaPosterior;
begin
  Semear('P1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 31));
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 4, 1), DataDeTeste(2027, 6, 30));
  Semear('F2', EMPRESA_ID, DataDeTeste(2027, 7, 1), DataDeTeste(2027, 12, 31));

  Executar('F1');

  Assert.AreEqual(0, FRegimesRepo.LimparFimChamadas);
  Assert.IsTrue(FRegimesRepo.Armazenada('P1').FimVigencia.HasValue);
  Assert.IsTrue(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveDesfazerQuandoLimparFimNaoAtualizaNenhumaLinha;
begin
  Semear('P1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 31));
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 4, 1), SEM_FIM);
  FRegimesRepo.RetornarFalsoNoLimparFim := True;

  Assert.WillRaise(
    procedure
    begin
      Executar('F1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(1, FRegimesRepo.LimparFimChamadas);
  Assert.IsTrue(FRegimesRepo.Armazenada('P1').FimVigencia.HasValue);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DevePropagarFalhaDoCommitELiberarTransacao;
var
  mensagem: string;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);
  FTransactionState.FalharNoCommit := True;

  mensagem := '';
  try
    Executar('F1');
  except
    on E: Exception do
      mensagem := E.Message;
  end;

  Assert.AreEqual('Falha simulada no commit', mensagem);
  Assert.AreEqual(1, FTransactionState.CommitChamadas);
  Assert.AreEqual(1, FTransactionState.RollbackChamadas);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
  Assert.AreEqual(1, FRegimesRepo.ExcluirChamadas);
end;

procedure TTestExcluirRegimeSimplesUseCase.Executar(const AId: string);
var
  vigencia: RegimeSimplesEtd;
begin
  vigencia := FRegimesRepo.Armazenada(AId);

  if vigencia = nil then
    FUseCase.Executar(AId, 0, DateNullable.NullInstance(), rasNaoDefinido)
  else
    FUseCase.Executar(AId, vigencia.InicioVigencia, vigencia.FimVigencia, vigencia.Regime);
end;

constructor TDataAtualQueViraNaTransacao.Create(AConnection: TFakeDatabaseConnection);
begin
  inherited Create;
  FConnection := AConnection;
end;

function TDataAtualQueViraNaTransacao.Hoje: TDate;
begin
  if FConnection.BeginTransactionCalled then
    Result := DataDeTeste(2026, 12, 3)
  else
    Result := DataDeTeste(2026, 12, 2);
end;

constructor TDataAtualQueAlteraVigencia.Create(ARepositorio: TRegimesSimplesRepositoryStub;
  const AId: string; AInicioVigencia: TDate; const AFimVigencia: DateNullable;
  ARegime: RegimeApuracaoSimples);
begin
  inherited Create;
  FRepositorio := ARepositorio;
  FId := AId;
  FInicioVigencia := AInicioVigencia;
  FFimVigencia := AFimVigencia;
  FRegime := ARegime;
end;

function TDataAtualQueAlteraVigencia.Hoje: TDate;
begin
  FRepositorio.Alterar(FId, FInicioVigencia, FFimVigencia, FRegime);
  Result := DataDeTeste(2026, 12, 2);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestExcluirRegimeSimplesUseCase);

end.
