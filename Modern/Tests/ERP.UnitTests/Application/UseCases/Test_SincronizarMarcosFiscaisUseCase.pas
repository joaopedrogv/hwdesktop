unit Test_SincronizarMarcosFiscaisUseCase;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  MarcoFiscalEtdUnit,
  IDataBaseConnectionUnit,
  IConfiguracoesRepositoryUnit,
  IMarcoFiscalApiReaderUnit,
  ISincronizacaoEstadoRepositoryUnit,
  ISincronizacaoUnit,
  ITokenDecryptorUnit,
  SincronizacaoTypesUnit,
  SincronizarMarcosFiscaisUseCaseUnit,
  MarcoFiscalConstantsUnit,
  FakeDatabaseConnectionUnit,
  FakeTransactionUnit,
  FakeConfiguracoesRepositoryUnit,
  FakeTokenDecryptorUnit,
  FakeMarcoFiscalApiReaderUnit,
  FakeMarcoFiscalRepositoryUnit,
  FakeSincronizacaoEstadoRepositoryUnit,
  FakeContextoSincronizacaoUnit,
  FakeErrorLoggerUnit;

type
  [TestFixture]
  TTestSincronizarMarcosFiscaisUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FConfigRepo: TFakeConfiguracoesRepository;
    FReader: TFakeMarcoFiscalApiReader;
    FReaderIntf: IMarcoFiscalApiReader;
    FRepository: TFakeMarcoFiscalRepository;
    FEstado: TFakeSincronizacaoEstadoRepository;
    FEstadoIntf: ISincronizacaoEstadoRepository;
    FDecryptor: ITokenDecryptor;
    FLogger: TFakeErrorLogger;
    FContexto: IContextoSincronizacao;
    FContextoFake: TFakeContextoSincronizacao;
    FUseCase: ISincronizacao;

    procedure ConfigurarContexto(
      const AChave: string = MARCO_FISCAL_SINCRONIZACAO_KEY;
      const AEmpresaId: Integer = 0);
    function Executar: TResultadoSincronizacao;
    procedure AdicionarLinha(const AChave: string;
      const ARelogio: SmallInt;
      const AVigenciaProducao: TDate = 0;
      const AVigenciaHomologacao: TDate = 0);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveGravarSucessoSemNovidadesNaMesmaTransacao;

    [Test]
    procedure DeveAplicarLinhaNovaEAvancarCursor;

    [Test]
    procedure DeveAvancarCursorPeloRelogioRecebidoDeLinhaIgnorada;

    [Test]
    procedure NaoDeveRecuarCursor;

    [Test]
    procedure DeveIgnorarLinhaComRelogioIgual;

    [Test]
    procedure DeveAplicarDataMenorQuandoRelogioMaior;

    [Test]
    procedure DeveFazerRollbackQuandoLeaseFoiPerdido;

    [Test]
    procedure DeveFalharSemChamarApiQuandoCursorInvalido;

    [Test]
    procedure DeveFalharSemEscreverQuandoApiFalha;

    [Test]
    procedure DeveFalharSemChamarApiQuandoConfiguracaoAusente;

    [Test]
    procedure DeveFazerRollbackQuandoGravacaoFalha;

    [Test]
    procedure DeveRejeitarLinhaComRelogioZero;

    [Test]
    procedure DeveRejeitarLinhaSemAsDuasDatas;

    [Test]
    procedure DeveRejeitarChaveVazia;

    [Test]
    procedure DeveRejeitarChaveDuplicada;

    [Test]
    procedure DeveRejeitarChaveAcimaDoLimite;

    [Test]
    procedure DeveUsarChaveDoContexto;

    [Test]
    procedure DeveSerIdempotenteAoReaplicarOMesmoLote;

    [Test]
    procedure DeveAceitarEPreservarCursorNoTeto;

    [Test]
    procedure NaoDeveExcluirLinhaLocalAusenteDoLote;

    [Test]
    procedure DeveRegistrarErroSemExporToken;

    [Test]
    procedure NaoDeveGravarFalhaNoCasoDeUso;
  end;

implementation

uses
  DateUtils,
  ConfiguracaoRtcUnit;

const
  URL_TESTE = 'https://data.exemplo.test';
  TOKEN_CRIPTOGRAFADO = 'token-criptografado-de-teste';

procedure TTestSincronizarMarcosFiscaisUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FConfigRepo := TFakeConfiguracoesRepository.Create;
  FConfigRepo.ConfigurarString(RTC_API_URL_KEY, URL_TESTE);
  FConfigRepo.ConfigurarString(RTC_API_TOKEN_KEY, TOKEN_CRIPTOGRAFADO);

  FReader := TFakeMarcoFiscalApiReader.Create;
  FReaderIntf := FReader;
  FRepository := TFakeMarcoFiscalRepository.Create;
  FEstado := TFakeSincronizacaoEstadoRepository.Create;
  FEstadoIntf := FEstado;
  FDecryptor := TFakeTokenDecryptor.Create;
  FLogger := TFakeErrorLogger.Create;

  ConfigurarContexto;

  FUseCase := SincronizarMarcosFiscaisUseCase.Create(
    FConnection, FConfigRepo, FReaderIntf, FRepository, FEstadoIntf,
    FDecryptor, FLogger);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.TearDown;
begin
  FUseCase := nil;
  FContexto := nil;
  FContextoFake := nil;
  FDecryptor := nil;
  FEstadoIntf := nil;
  FReaderIntf := nil;
  FLogger.Free;
  FRepository.Free;
  FConfigRepo.Free;
  FConnection.Free;
  FTransactionState.Free;
end;

procedure TTestSincronizarMarcosFiscaisUseCase.ConfigurarContexto(
  const AChave: string; const AEmpresaId: Integer);
var
  Lease: SincronizacaoLease;
begin
  Lease := SincronizacaoLease.Create('token-contexto-' + AChave,
    IncMinute(Now, 10));
  FEstado.ConfigurarDono(AChave, Lease.Token, Lease.ExpiraEm, AEmpresaId);

  FContextoFake := TFakeContextoSincronizacao.Create(
    msProgramado,
    EncodeDate(2026, 11, 28) + EncodeTime(10, 0, 0, 0),
    AChave,
    AEmpresaId,
    Lease
  );
  FContexto := FContextoFake;
end;

function TTestSincronizarMarcosFiscaisUseCase.Executar: TResultadoSincronizacao;
begin
  Result := FUseCase.Executar(FContexto);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.AdicionarLinha(
  const AChave: string; const ARelogio: SmallInt;
  const AVigenciaProducao, AVigenciaHomologacao: TDate);
var
  Producao, Homologacao: TDate;
begin
  Producao := AVigenciaProducao;
  Homologacao := AVigenciaHomologacao;

  if Producao = 0 then
    Producao := EncodeDate(2026, 12, 7);
  if Homologacao = 0 then
    Homologacao := EncodeDate(2026, 11, 28);

  FReader.AdicionarMarco(AChave, Producao, Homologacao, ARelogio);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveGravarSucessoSemNovidadesNaMesmaTransacao;
var
  Resultado: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
begin
  Resultado := Executar;

  Assert.IsTrue(Resultado.Sucesso);
  Assert.IsTrue(Resultado.Executou);
  Assert.IsTrue(Resultado.Tipo = trsSemNovidades);
  Assert.AreEqual(0, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 0);

  Assert.AreEqual(1, FEstado.GravacoesSucesso);
  Assert.AreEqual(0, FRepository.ChamadasSalvar);
  Assert.AreEqual(FContexto.Lease.Token, FEstado.UltimaLease.Token);
  Assert.AreEqual(0, FEstado.UltimaEmpresaId);
  Assert.IsTrue(FEstado.UltimoCursor = 0);
  Assert.IsTrue(FEstado.UltimoAgora = FContexto.Agora);
  Assert.IsTrue(FEstado.UltimaConfirmacao >= FEstado.UltimoAgora);
  Assert.AreEqual('sem_novidades', FEstado.UltimoResultado);

  Estado := FEstado.EstadoDe(MARCO_FISCAL_SINCRONIZACAO_KEY);
  Assert.IsTrue(Estado.Cursor = 0);
  Assert.IsTrue(Estado.UltimaTentativa = FContexto.Agora);
  Assert.IsTrue(Estado.UltimaSincronizacao = FContexto.Agora);
  Assert.IsTrue(Resultado.UltimaSincronizacao = FContexto.Agora);
  Assert.AreEqual('sem_novidades', Estado.Resultado);

  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
  Assert.AreEqual(1, FReader.Chamadas);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveAplicarLinhaNovaEAvancarCursor;
var
  Resultado: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
begin
  AdicionarLinha('NFSE.NT009.CINDOP', 42);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(1, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 42);
  Assert.AreEqual(1, FRepository.ChamadasSalvar);
  Assert.AreEqual(1, FEstado.GravacoesSucesso);
  Assert.AreEqual(FContexto.Lease.Token, FEstado.UltimaLease.Token);
  Assert.IsTrue(FEstado.UltimoCursor = 42);
  Assert.IsTrue(FEstado.UltimoAgora = FContexto.Agora);
  Assert.IsTrue(FTransactionState.CommitCalled);

  Estado := FEstado.EstadoDe(MARCO_FISCAL_SINCRONIZACAO_KEY);
  Assert.IsTrue(Estado.Cursor = 42);
  Assert.AreEqual('sincronizado', Estado.Resultado);
  Assert.IsTrue(Estado.UltimaTentativa = Estado.UltimaSincronizacao);
  Assert.IsTrue(Estado.UltimaSincronizacao = FContexto.Agora);

  Assert.AreEqual(1, FReader.Chamadas);
  Assert.IsTrue(FReader.CursorRecebido = 0);
  Assert.AreEqual('token-criptografado-de-teste', FReader.Token);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveAvancarCursorPeloRelogioRecebidoDeLinhaIgnorada;
var
  Resultado: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
  Marco: MarcoFiscalEtd;
begin
  FRepository.ConfigurarMarco('NFSE.NT009.CINDOP',
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 100);

  AdicionarLinha('NFSE.NT009.CINDOP', 50);
  AdicionarLinha('OUTRA.CAPACIDADE', 70);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(1, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 70);
  Assert.AreEqual(2, FRepository.ChamadasSalvar);

  Estado := FEstado.EstadoDe(MARCO_FISCAL_SINCRONIZACAO_KEY);
  Assert.IsTrue(Estado.Cursor = 70);

  Marco := FRepository.ObterPorChave('NFSE.NT009.CINDOP');
  try
    Assert.IsTrue(Marco.RelogioLogico = 100);
  finally
    Marco.Free;
  end;
end;

procedure TTestSincronizarMarcosFiscaisUseCase.NaoDeveRecuarCursor;
var
  Resultado: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
begin
  FEstado.ConfigurarCursor(MARCO_FISCAL_SINCRONIZACAO_KEY, 80);
  AdicionarLinha('OUTRA.CAPACIDADE', 50);

  Resultado := Executar;

  Assert.AreEqual(1, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 80);

  Estado := FEstado.EstadoDe(MARCO_FISCAL_SINCRONIZACAO_KEY);
  Assert.IsTrue(Estado.Cursor = 80);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveIgnorarLinhaComRelogioIgual;
var
  Resultado: TResultadoSincronizacao;
begin
  FRepository.ConfigurarMarco('NFSE.NT009.CINDOP',
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 42);
  AdicionarLinha('NFSE.NT009.CINDOP', 42);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(0, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 42);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveAplicarDataMenorQuandoRelogioMaior;
var
  Resultado: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
  Marco: MarcoFiscalEtd;
begin
  FRepository.ConfigurarMarco('NFSE.NT009.CINDOP',
    EncodeDate(2027, 1, 1), EncodeDate(2026, 12, 7), 100);

  AdicionarLinha('NFSE.NT009.CINDOP', 110,
    EncodeDate(2026, 1, 1), EncodeDate(2025, 12, 1));

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(1, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 110);

  Estado := FEstado.EstadoDe(MARCO_FISCAL_SINCRONIZACAO_KEY);
  Assert.IsTrue(Estado.Cursor = 110);

  Marco := FRepository.ObterPorChave('NFSE.NT009.CINDOP');
  try
    Assert.AreEqual(EncodeDate(2026, 1, 1), Marco.VigenciaProducao);
    Assert.IsTrue(Marco.RelogioLogico = 110);
  finally
    Marco.Free;
  end;
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveFazerRollbackQuandoLeaseFoiPerdido;
var
  Resultado: TResultadoSincronizacao;
begin
  FEstado.SimularLeasePerdido := True;
  AdicionarLinha('NFSE.NT009.CINDOP', 42);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  // Os marcos sao escritos antes da confirmacao condicional; o rollback os
  // descarta junto com o cursor.
  Assert.AreEqual(1, FRepository.ChamadasSalvar);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FLogger.Contem('Lease da sincronizacao perdido'));
  Assert.IsTrue(FLogger.Contem('falha na sincronizacao'));
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveFalharSemChamarApiQuandoCursorInvalido;
var
  Resultado: TResultadoSincronizacao;
begin
  FEstado.ConfigurarCursor(MARCO_FISCAL_SINCRONIZACAO_KEY, -1);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FReader.Chamadas);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
  Assert.IsTrue(FLogger.Contem('falha na sincronizacao'));
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveFalharSemEscreverQuandoApiFalha;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.FalharLeitura := True;
  FReader.MensagemFalha := 'API indisponivel';

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FRepository.ChamadasSalvar);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
  Assert.IsTrue(FLogger.Contem('API indisponivel'));
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveFalharSemChamarApiQuandoConfiguracaoAusente;
var
  Resultado: TResultadoSincronizacao;
  ConfigRepo: TFakeConfiguracoesRepository;
  UseCase: ISincronizacao;
begin
  ConfigRepo := TFakeConfiguracoesRepository.Create;
  try
    UseCase := SincronizarMarcosFiscaisUseCase.Create(
      FConnection, ConfigRepo, FReaderIntf, FRepository, FEstadoIntf,
      FDecryptor, FLogger);

    Resultado := UseCase.Executar(FContexto);
    UseCase := nil;

    Assert.IsTrue(Resultado.Tipo = trsFalha);
    Assert.AreEqual(0, FReader.Chamadas);
    Assert.AreEqual(0, FEstado.GravacoesSucesso);
  finally
    ConfigRepo.Free;
  end;
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveFazerRollbackQuandoGravacaoFalha;
var
  Resultado: TResultadoSincronizacao;
begin
  AdicionarLinha('NFSE.NT009.CINDOP', 42);
  FRepository.FalharGravacao := True;

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FLogger.Contem('falha na sincronizacao'));
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveRejeitarLinhaComRelogioZero;
var
  Resultado: TResultadoSincronizacao;
begin
  AdicionarLinha('NFSE.NT009.CINDOP', 0);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FRepository.ChamadasSalvar);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveRejeitarLinhaSemAsDuasDatas;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarMarco('NFSE.NT009.CINDOP', 0, EncodeDate(2026, 11, 28), 42);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FRepository.ChamadasSalvar);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveRejeitarChaveVazia;
var
  Resultado: TResultadoSincronizacao;
begin
  AdicionarLinha('   ', 42);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FRepository.ChamadasSalvar);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveRejeitarChaveDuplicada;
var
  Resultado: TResultadoSincronizacao;
begin
  AdicionarLinha('NFSE.NT009.CINDOP', 42);
  AdicionarLinha('NFSE.NT009.CINDOP', 43);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FRepository.ChamadasSalvar);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveRejeitarChaveAcimaDoLimite;
var
  Resultado: TResultadoSincronizacao;
begin
  AdicionarLinha(StringOfChar('A', 101), 42);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FRepository.ChamadasSalvar);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveUsarChaveDoContexto;
const
  CHAVE_OLAP = 'olap_sincronizacao_teste';
  EMPRESA_OLAP = 7;
var
  Resultado: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
begin
  ConfigurarContexto(CHAVE_OLAP, EMPRESA_OLAP);
  FEstado.ConfigurarCursor(CHAVE_OLAP, 5, EMPRESA_OLAP);
  AdicionarLinha('CAPACIDADE.OLAP', 10);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(CHAVE_OLAP, FEstado.UltimaChave);
  Assert.AreEqual(EMPRESA_OLAP, FEstado.UltimaEmpresaId);
  Assert.AreEqual(FContexto.Lease.Token, FEstado.UltimaLease.Token);

  Estado := FEstado.EstadoDe(CHAVE_OLAP, EMPRESA_OLAP);
  Assert.IsTrue(Estado.Cursor = 10);

  Assert.IsTrue(FEstado.EstadoDe(CHAVE_OLAP).Cursor = 0);
  Assert.IsTrue(FEstado.EstadoDe(MARCO_FISCAL_SINCRONIZACAO_KEY).Cursor = 0);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveSerIdempotenteAoReaplicarOMesmoLote;
var
  Primeira, Segunda: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
  Marco: MarcoFiscalEtd;
begin
  AdicionarLinha('NFSE.NT009.CINDOP', 42);

  Primeira := Executar;
  Segunda := Executar;

  Assert.IsTrue(Primeira.Tipo = trsSincronizado);
  Assert.AreEqual(1, Primeira.RegistrosAplicados);
  Assert.IsTrue(Primeira.RelogioLogico = 42);

  Assert.IsTrue(Segunda.Tipo = trsSincronizado);
  Assert.AreEqual(0, Segunda.RegistrosAplicados);
  Assert.IsTrue(Segunda.RelogioLogico = 42);

  Assert.AreEqual(2, FRepository.ChamadasSalvar);
  Assert.AreEqual(2, FEstado.GravacoesSucesso);
  Assert.AreEqual(2, FReader.Chamadas);

  Estado := FEstado.EstadoDe(MARCO_FISCAL_SINCRONIZACAO_KEY);
  Assert.IsTrue(Estado.Cursor = 42);

  Marco := FRepository.ObterPorChave('NFSE.NT009.CINDOP');
  try
    Assert.IsTrue(Assigned(Marco));
    Assert.IsTrue(Marco.RelogioLogico = 42);
  finally
    Marco.Free;
  end;
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveAceitarEPreservarCursorNoTeto;
var
  Resultado: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
  Reader: TFakeMarcoFiscalApiReader;
  ReaderIntf: IMarcoFiscalApiReader;
  UseCase: ISincronizacao;
begin
  AdicionarLinha('NFSE.NT009.CINDOP', 32767);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(1, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 32767);

  Estado := FEstado.EstadoDe(MARCO_FISCAL_SINCRONIZACAO_KEY);
  Assert.IsTrue(Estado.Cursor = 32767);

  Reader := TFakeMarcoFiscalApiReader.Create;
  ReaderIntf := Reader;
  Reader.AdicionarMarco('OUTRA.CAPACIDADE', EncodeDate(2026, 12, 7),
    EncodeDate(2026, 11, 28), 100);

  UseCase := SincronizarMarcosFiscaisUseCase.Create(
    FConnection, FConfigRepo, ReaderIntf, FRepository, FEstadoIntf,
    FDecryptor, FLogger);

  Resultado := UseCase.Executar(FContexto);
  UseCase := nil;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(1, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 32767);

  Estado := FEstado.EstadoDe(MARCO_FISCAL_SINCRONIZACAO_KEY);
  Assert.IsTrue(Estado.Cursor = 32767);
end;

procedure TTestSincronizarMarcosFiscaisUseCase.NaoDeveExcluirLinhaLocalAusenteDoLote;
var
  Resultado: TResultadoSincronizacao;
  Reader, ReaderVazio: TFakeMarcoFiscalApiReader;
  ReaderIntf, ReaderVazioIntf: IMarcoFiscalApiReader;
  UseCase, UseCaseVazio: ISincronizacao;
  Marco: MarcoFiscalEtd;
  ChamadasSalvar: Integer;
begin
  AdicionarLinha('NFSE.NT009.CINDOP', 10);

  Resultado := Executar;
  Assert.AreEqual(1, Resultado.RegistrosAplicados);

  Reader := TFakeMarcoFiscalApiReader.Create;
  ReaderIntf := Reader;
  Reader.AdicionarMarco('OUTRA.CAPACIDADE', EncodeDate(2026, 12, 7),
    EncodeDate(2026, 11, 28), 20);

  UseCase := SincronizarMarcosFiscaisUseCase.Create(
    FConnection, FConfigRepo, ReaderIntf, FRepository, FEstadoIntf,
    FDecryptor, FLogger);

  Resultado := UseCase.Executar(FContexto);
  UseCase := nil;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(1, Resultado.RegistrosAplicados);

  Marco := FRepository.ObterPorChave('NFSE.NT009.CINDOP');
  try
    Assert.IsTrue(Assigned(Marco));
    Assert.IsTrue(Marco.RelogioLogico = 10);
  finally
    Marco.Free;
  end;

  ChamadasSalvar := FRepository.ChamadasSalvar;

  ReaderVazio := TFakeMarcoFiscalApiReader.Create;
  ReaderVazioIntf := ReaderVazio;

  UseCaseVazio := SincronizarMarcosFiscaisUseCase.Create(
    FConnection, FConfigRepo, ReaderVazioIntf, FRepository, FEstadoIntf,
    FDecryptor, FLogger);

  Resultado := UseCaseVazio.Executar(FContexto);
  UseCaseVazio := nil;

  Assert.IsTrue(Resultado.Tipo = trsSemNovidades);
  Assert.AreEqual(0, Resultado.RegistrosAplicados);
  Assert.AreEqual(ChamadasSalvar, FRepository.ChamadasSalvar);

  Marco := FRepository.ObterPorChave('NFSE.NT009.CINDOP');
  try
    Assert.IsTrue(Assigned(Marco));
    Assert.IsTrue(Marco.RelogioLogico = 10);
  finally
    Marco.Free;
  end;
end;

procedure TTestSincronizarMarcosFiscaisUseCase.DeveRegistrarErroSemExporToken;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.FalharLeitura := True;
  FReader.MensagemFalha := 'API indisponivel';

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(TOKEN_CRIPTOGRAFADO, FReader.Token);
  Assert.IsTrue(FLogger.Contem('marco fiscal'));
  Assert.IsFalse(FLogger.Contem(TOKEN_CRIPTOGRAFADO));
  Assert.IsFalse(FLogger.Contem(FContexto.Lease.Token));
end;

procedure TTestSincronizarMarcosFiscaisUseCase.NaoDeveGravarFalhaNoCasoDeUso;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.FalharLeitura := True;
  FReader.MensagemFalha := 'API indisponivel';

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FEstado.GravacoesFalha);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSincronizarMarcosFiscaisUseCase);

end.
