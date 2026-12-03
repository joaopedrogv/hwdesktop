unit Test_ExcluirAliquotasEfetivasSimplesUseCase;

interface

uses
  DUnitX.TestFramework,
  ISessionContextUnit,
  AliquotasEfetivasSimplesEtdUnit,
  ExcluirAliquotasEfetivasSimplesUseCaseUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit,
  StubSessionContextUnit,
  StubAliquotasEfetivasSimplesRepositoryUnit;

type
  [TestFixture]
  TTestExcluirAliquotasEfetivasSimplesUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FSession: ISessionContext;
    FAliquotasRepo: TAliquotasEfetivasSimplesRepositoryStub;
    FUseCase: IExcluirAliquotasEfetivasSimplesUseCase;
    procedure Semear(const AId: string; AEmpresaId: Integer; const APeriodo: string);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveExcluirLinha;

    [Test]
    procedure DeveRejeitarLinhaInexistente;

    [Test]
    procedure DeveRejeitarLinhaDeOutraEmpresa;

    [Test]
    procedure DeveDesfazerTransacaoQuandoExclusaoFalha;

    [Test]
    procedure DeveDesfazerQuandoNenhumaLinhaFoiExcluida;

    [Test]
    procedure DeveConfirmarELiberarTransacao;

    [Test]
    procedure DevePropagarFalhaDoCommitELiberarTransacao;
  end;

implementation

uses
  SysUtils,
  EValidacaoNegocioUnit;

const
  EMPRESA_ID = 3;
  OUTRA_EMPRESA_ID = 4;

{ TTestExcluirAliquotasEfetivasSimplesUseCase }

procedure TTestExcluirAliquotasEfetivasSimplesUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FSession := TSessionContextStub.Create(EMPRESA_ID);
  FSession.SetEmpresa(EMPRESA_ID, 'Alfa', '');
  FAliquotasRepo := TAliquotasEfetivasSimplesRepositoryStub.Create;
  FUseCase := ExcluirAliquotasEfetivasSimplesUseCase.Create(FConnection, FSession, FAliquotasRepo);
end;

procedure TTestExcluirAliquotasEfetivasSimplesUseCase.TearDown;
begin
  FUseCase := nil;
  FAliquotasRepo.Free;
  FSession := nil;
  FConnection.Free;
  FTransactionState.Free;
end;

procedure TTestExcluirAliquotasEfetivasSimplesUseCase.Semear(const AId: string;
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

procedure TTestExcluirAliquotasEfetivasSimplesUseCase.DeveExcluirLinha;
begin
  Semear('L1', EMPRESA_ID, '202701');

  FUseCase.Executar('L1');

  Assert.AreEqual(1, FAliquotasRepo.ExcluirChamadas);
  Assert.AreEqual('L1', FAliquotasRepo.UltimoIdExcluido);
  Assert.AreEqual(EMPRESA_ID, FAliquotasRepo.UltimaEmpresaExcluida);
  Assert.AreEqual(0, FAliquotasRepo.Quantidade);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestExcluirAliquotasEfetivasSimplesUseCase.DeveRejeitarLinhaInexistente;
begin
  Assert.WillRaise(
    procedure
    begin
      FUseCase.Executar('INEXISTENTE');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FAliquotasRepo.ExcluirChamadas);
  Assert.IsTrue(FConnection.BeginTransactionCalled);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestExcluirAliquotasEfetivasSimplesUseCase.DeveRejeitarLinhaDeOutraEmpresa;
begin
  Semear('X1', OUTRA_EMPRESA_ID, '202701');

  Assert.WillRaise(
    procedure
    begin
      FUseCase.Executar('X1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FAliquotasRepo.ExcluirChamadas);
  Assert.AreEqual(1, FAliquotasRepo.Quantidade);
end;

procedure TTestExcluirAliquotasEfetivasSimplesUseCase.DeveDesfazerTransacaoQuandoExclusaoFalha;
begin
  Semear('L1', EMPRESA_ID, '202701');
  FAliquotasRepo.FalharNaExclusao := True;

  Assert.WillRaise(
    procedure
    begin
      FUseCase.Executar('L1');
    end,
    Exception
  );

  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
end;

procedure TTestExcluirAliquotasEfetivasSimplesUseCase.DeveDesfazerQuandoNenhumaLinhaFoiExcluida;
begin
  Semear('L1', EMPRESA_ID, '202701');
  FAliquotasRepo.RetornarFalsoNaExclusao := True;

  Assert.WillRaise(
    procedure
    begin
      FUseCase.Executar('L1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(1, FAliquotasRepo.ExcluirChamadas);
  Assert.AreEqual(1, FAliquotasRepo.Quantidade);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestExcluirAliquotasEfetivasSimplesUseCase.DeveConfirmarELiberarTransacao;
begin
  Semear('L1', EMPRESA_ID, '202701');

  FUseCase.Executar('L1');

  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
end;

procedure TTestExcluirAliquotasEfetivasSimplesUseCase.DevePropagarFalhaDoCommitELiberarTransacao;
var
  mensagem: string;
begin
  Semear('L1', EMPRESA_ID, '202701');
  FTransactionState.FalharNoCommit := True;

  mensagem := '';
  try
    FUseCase.Executar('L1');
  except
    on E: Exception do
      mensagem := E.Message;
  end;

  Assert.AreEqual('Falha simulada no commit', mensagem);
  Assert.AreEqual(1, FTransactionState.CommitChamadas);
  Assert.AreEqual(1, FTransactionState.RollbackChamadas);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
  Assert.AreEqual(1, FAliquotasRepo.ExcluirChamadas);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestExcluirAliquotasEfetivasSimplesUseCase);

end.
