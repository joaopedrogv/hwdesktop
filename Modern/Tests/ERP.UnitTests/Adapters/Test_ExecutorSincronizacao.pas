unit Test_ExecutorSincronizacao;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  Classes,
  DateUtils,
  SincronizacaoTypesUnit,
  ISincronizacaoUnit,
  ISincronizacaoConfiguracaoProviderUnit,
  ISincronizacaoLockServiceUnit,
  ISincronizacaoEstadoRepositoryUnit,
  IExecutorSincronizacaoUnit,
  IDataBaseConnectionUnit,
  ExecutorSincronizacaoUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit,
  FakeSincronizacaoEstadoRepositoryUnit,
  FakeSincronizacaoLockServiceUnit,
  FakeErrorLoggerUnit;

type
  TFakeConfiguracaoExecutor = class(TInterfacedObject,
    ISincronizacaoConfiguracaoProvider)
  private
    FConfiguracao: TConfiguracaoRotinaSincronizacao;
  public
    constructor Create(const AChave: string;
      const AFrequenciaSucesso, AFrequenciaFalha: Integer);
    procedure ConfigurarChave(const AChave: string);
    function Obter: TConfiguracaoRotinaSincronizacao;
  end;

  TFakeConsumidorSincronizacao = class(TInterfacedObject, ISincronizacao)
  private
    FResultado: TResultadoSincronizacao;
    FExecucoes: Integer;
    FUltimoModo: TModoSincronizacao;
    FUltimoAgora: TDateTime;
    FUltimaChave: string;
    FUltimaEmpresaId: Integer;
    FUltimaLease: SincronizacaoLease;
    FFalhar: Boolean;
    FMensagemFalha: string;
    FTransactionState: TTransactionSpyState;
    FTransacoesAbertasAoExecutar: Integer;
  public
    constructor Create;

    function Executar(const AContexto: IContextoSincronizacao):
      TResultadoSincronizacao;

    property Resultado: TResultadoSincronizacao read FResultado
      write FResultado;
    property Falhar: Boolean read FFalhar write FFalhar;
    property MensagemFalha: string read FMensagemFalha write FMensagemFalha;
    property Execucoes: Integer read FExecucoes;
    property UltimoModo: TModoSincronizacao read FUltimoModo;
    property UltimoAgora: TDateTime read FUltimoAgora;
    property UltimaChave: string read FUltimaChave;
    property UltimaEmpresaId: Integer read FUltimaEmpresaId;
    property UltimaLease: SincronizacaoLease read FUltimaLease;
    property TransactionState: TTransactionSpyState read FTransactionState
      write FTransactionState;
    property TransacoesAbertasAoExecutar: Integer
      read FTransacoesAbertasAoExecutar;
  end;

  [TestFixture]
  TTestExecutorSincronizacao = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FEstado: TFakeSincronizacaoEstadoRepository;
    FEstadoIntf: ISincronizacaoEstadoRepository;
    FLock: TFakeSincronizacaoLockService;
    FLockIntf: ISincronizacaoLockService;
    FConsumidor: TFakeConsumidorSincronizacao;
    FConsumidorIntf: ISincronizacao;
    FProvider: TFakeConfiguracaoExecutor;
    FProviderIntf: ISincronizacaoConfiguracaoProvider;
    FLogger: TFakeErrorLogger;
    FExecutor: IExecutorSincronizacao;

    function Executar(const AModo: TModoSincronizacao):
      TResultadoSincronizacao;
    procedure ConfigurarSucesso(const AInstante: TDateTime);
    procedure ConfigurarHistorico(const AUltimaSincronizacao,
      AUltimaTentativa: TDateTime; const AResultado: string);
    procedure VerificarForaDaCadencia(const AResultado:
      TResultadoSincronizacao);
    procedure AposAdquirirLease(Sender: TObject);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveExecutarQuandoNaoHaHistorico;

    [Test]
    procedure DeveExecutarSincronizadoSemGravarSucesso;

    [Test]
    procedure NaoDeveExecutarAntesDaCadenciaDeSucesso;

    [Test]
    procedure DeveExecutarAposCadenciaDeSucesso;

    [Test]
    procedure NaoDeveExecutarAntesDaCadenciaDeFalha;

    [Test]
    procedure DeveExecutarAposCadenciaDeFalha;

    [Test]
    procedure DeveUsarTentativaFalhaMaisRecenteQueOSucesso;

    [Test]
    procedure DeveDesempatarPelaFalhaQuandoOsInstantesSaoIguais;

    [Test]
    procedure NaoDeveTratarResultadoAusenteComoFalhaNoEmpate;

    [Test]
    procedure DeveIgnorarCadenciaNoModoDireto;

    [Test]
    procedure NaoDeveExecutarQuandoOutraInstanciaPossuiOLease;

    [Test]
    procedure DeveReavaliarCadenciaAposAdquirirOLease;

    [Test]
    procedure DeveRegistrarFalhaUmaVezQuandoConsumidorRetornaFalha;

    [Test]
    procedure DeveConverterExcecaoEmFalhaComUmaUnicaGravacao;

    [Test]
    procedure NaoDevePropagarNemGravarQuandoLeaseFoiPerdido;

    [Test]
    procedure DeveSerNaoFatalQuandoGravacaoDaFalhaFalha;

    [Test]
    procedure DeveSerNaoFatalQuandoLiberacaoDoLeaseFalha;

    [Test]
    procedure DeveUsarChaveEstadoDoProvedor;

    [Test]
    procedure DeveReutilizarExecutorComSegundaChaveEstado;

    [Test]
    procedure DeveExecutarQuandoLeituraDoEstadoFalha;
  end;

implementation

const
  CHAVE_TESTE = 'chave_de_teste_sincronizacao';
  CHAVE_MARCO = 'marco_fiscal_sincronizacao';
  CHAVE_OLAP = 'olap_sincronizacao_teste';
  TOKEN_MARCO = 'token-de-lease-marco-fiscal';
  TOKEN_OLAP = 'token-de-lease-olap';
  FREQUENCIA_SUCESSO_MINUTOS = 60;
  FREQUENCIA_FALHA_MINUTOS = 15;
  LEASE_TTL_MINUTOS = 10;

{ TFakeConfiguracaoExecutor }

constructor TFakeConfiguracaoExecutor.Create(const AChave: string;
  const AFrequenciaSucesso, AFrequenciaFalha: Integer);
begin
  inherited Create;
  FConfiguracao.ChaveEstado := AChave;
  FConfiguracao.EmpresaId := 0;
  FConfiguracao.FrequenciaSucessoMinutos := AFrequenciaSucesso;
  FConfiguracao.FrequenciaFalhaMinutos := AFrequenciaFalha;
  FConfiguracao.LeaseTTLMinutos := LEASE_TTL_MINUTOS;
end;

procedure TFakeConfiguracaoExecutor.ConfigurarChave(const AChave: string);
begin
  FConfiguracao.ChaveEstado := AChave;
end;

function TFakeConfiguracaoExecutor.Obter: TConfiguracaoRotinaSincronizacao;
begin
  Result := FConfiguracao;
end;

{ TFakeConsumidorSincronizacao }

constructor TFakeConsumidorSincronizacao.Create;
begin
  inherited Create;
  FResultado := TResultadoSincronizacao.SemNovidades(0, 0);
  FUltimaLease := SincronizacaoLease.NullInstance;
end;

function TFakeConsumidorSincronizacao.Executar(
  const AContexto: IContextoSincronizacao): TResultadoSincronizacao;
begin
  Inc(FExecucoes);
  FUltimoModo := AContexto.Modo;
  FUltimoAgora := AContexto.Agora;
  FUltimaChave := AContexto.ChaveEstado;
  FUltimaEmpresaId := AContexto.EmpresaId;
  FUltimaLease := AContexto.Lease;

  if Assigned(FTransactionState) then
  begin
    FTransacoesAbertasAoExecutar := FTransactionState.TransacoesAbertas;
    FTransactionState.Registrar('ExecutarConsumidor');
  end;

  if FFalhar then
    raise Exception.Create(FMensagemFalha);

  Result := FResultado;
end;

{ TTestExecutorSincronizacao }

procedure TTestExecutorSincronizacao.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FEstado := TFakeSincronizacaoEstadoRepository.Create;
  FEstadoIntf := FEstado;
  FLock := TFakeSincronizacaoLockService.Create;
  FLockIntf := FLock;
  FConsumidor := TFakeConsumidorSincronizacao.Create;
  FConsumidor.TransactionState := FTransactionState;
  FConsumidorIntf := FConsumidor;
  FProvider := TFakeConfiguracaoExecutor.Create(CHAVE_TESTE,
    FREQUENCIA_SUCESSO_MINUTOS, FREQUENCIA_FALHA_MINUTOS);
  FProviderIntf := FProvider;
  FLogger := TFakeErrorLogger.Create;

  FEstado.ConfigurarDono(CHAVE_TESTE, FLock.Token, IncMinute(Now, 10));

  FExecutor := TExecutorSincronizacao.Create(FConnection, FProviderIntf,
    FEstadoIntf, FLockIntf, FConsumidorIntf, FLogger);
end;

procedure TTestExecutorSincronizacao.TearDown;
begin
  FExecutor := nil;
  FConsumidorIntf := nil;
  FLockIntf := nil;
  FEstadoIntf := nil;
  FProviderIntf := nil;
  FLogger.Free;
  FConnection.Free;
  FTransactionState.Free;
end;

function TTestExecutorSincronizacao.Executar(
  const AModo: TModoSincronizacao): TResultadoSincronizacao;
begin
  Result := FExecutor.Executar(AModo);
end;

procedure TTestExecutorSincronizacao.ConfigurarSucesso(
  const AInstante: TDateTime);
begin
  FEstado.ConfigurarEstado(CHAVE_TESTE, AInstante, AInstante, 'sincronizado');
end;

procedure TTestExecutorSincronizacao.ConfigurarHistorico(
  const AUltimaSincronizacao, AUltimaTentativa: TDateTime;
  const AResultado: string);
begin
  FEstado.ConfigurarEstado(CHAVE_TESTE, AUltimaSincronizacao,
    AUltimaTentativa, AResultado);
end;

procedure TTestExecutorSincronizacao.VerificarForaDaCadencia(
  const AResultado: TResultadoSincronizacao);
begin
  Assert.IsTrue(AResultado.Tipo = trsForaDaCadencia);
  Assert.IsFalse(AResultado.Executou);
  Assert.IsTrue(AResultado.Sucesso);
  Assert.AreEqual(0, FConsumidor.Execucoes);
  Assert.AreEqual(0, FLock.ChavesAdquiridas.Count);
  Assert.AreEqual(0, FLock.Liberacoes);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.AreEqual(0, FEstado.GravacoesFalha);
  Assert.AreEqual(0, FLogger.Mensagens.Count);
  Assert.AreEqual(0, FTransactionState.Ocorrencias('BeginTransaction'));
end;

procedure TTestExecutorSincronizacao.AposAdquirirLease(Sender: TObject);
begin
  ConfigurarSucesso(Now);
end;

procedure TTestExecutorSincronizacao.DeveExecutarQuandoNaoHaHistorico;
var
  Resultado: TResultadoSincronizacao;
begin
  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Sucesso);
  Assert.IsTrue(Resultado.Executou);
  Assert.IsTrue(Resultado.Tipo = trsSemNovidades);
  Assert.AreEqual(1, FConsumidor.Execucoes);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.AreEqual(0, FEstado.GravacoesFalha);
  Assert.AreEqual(1, FLock.Liberacoes);
  Assert.AreEqual(CHAVE_TESTE, FConsumidor.UltimaChave);
  Assert.AreEqual(0, FConsumidor.UltimaEmpresaId);
  Assert.AreEqual(LEASE_TTL_MINUTOS, FLock.UltimoTTLAquisicao);
  Assert.AreEqual(0, FLock.UltimaEmpresaIdAquisicao);
  Assert.AreEqual(0, FLock.EmpresaLiberada);
  Assert.AreEqual(FLock.Token, FLock.LeaseLiberado.Token);
  Assert.IsTrue(FConsumidor.UltimoModo = msProgramado);
  Assert.AreEqual(0, FLogger.Mensagens.Count);
  Assert.AreEqual(2, FTransactionState.Ocorrencias('BeginTransaction'));
  Assert.AreEqual(2, FTransactionState.Ocorrencias('Commit'));
  Assert.AreEqual(0, FTransactionState.Ocorrencias('Rollback'));
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
  Assert.AreEqual(0, FConsumidor.TransacoesAbertasAoExecutar);
  Assert.IsTrue(FTransactionState.IndiceDe('Commit', 0) <
    FTransactionState.IndiceDe('ExecutarConsumidor', 0));
end;

procedure TTestExecutorSincronizacao.DeveExecutarSincronizadoSemGravarSucesso;
var
  Resultado, Esperado: TResultadoSincronizacao;
begin
  Esperado := TResultadoSincronizacao.Sincronizado(2, 9, Now);
  FConsumidor.Resultado := Esperado;

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.IsTrue(Resultado.Executou);
  Assert.AreEqual(2, Resultado.RegistrosAplicados);
  Assert.AreEqual(1, FConsumidor.Execucoes);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.AreEqual(0, FEstado.GravacoesFalha);
  Assert.AreEqual(1, FLock.Liberacoes);
  Assert.AreEqual(0, FLogger.Mensagens.Count);
  Assert.AreEqual(2, FTransactionState.Ocorrencias('BeginTransaction'));
  Assert.AreEqual(2, FTransactionState.Ocorrencias('Commit'));
  Assert.AreEqual(0, FTransactionState.Ocorrencias('Rollback'));
end;

procedure TTestExecutorSincronizacao.NaoDeveExecutarAntesDaCadenciaDeSucesso;
begin
  ConfigurarSucesso(IncMinute(Now, -30));

  VerificarForaDaCadencia(Executar(msProgramado));
end;

procedure TTestExecutorSincronizacao.DeveExecutarAposCadenciaDeSucesso;
var
  Resultado: TResultadoSincronizacao;
begin
  ConfigurarSucesso(IncMinute(Now, -61));

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Executou);
  Assert.IsTrue(Resultado.Tipo = trsSemNovidades);
  Assert.AreEqual(1, FConsumidor.Execucoes);
end;

procedure TTestExecutorSincronizacao.NaoDeveExecutarAntesDaCadenciaDeFalha;
begin
  ConfigurarHistorico(IncMinute(Now, -40), IncMinute(Now, -10), 'falha');

  VerificarForaDaCadencia(Executar(msProgramado));
end;

procedure TTestExecutorSincronizacao.DeveExecutarAposCadenciaDeFalha;
var
  Resultado: TResultadoSincronizacao;
begin
  ConfigurarHistorico(IncMinute(Now, -40), IncMinute(Now, -16), 'falha');

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Executou);
  Assert.AreEqual(1, FConsumidor.Execucoes);
end;

procedure TTestExecutorSincronizacao.DeveUsarTentativaFalhaMaisRecenteQueOSucesso;
var
  Resultado: TResultadoSincronizacao;
begin
  // Sucesso as 10:00 e falha direta as 10:05: a proxima tentativa e liberada
  // 15 minutos depois da falha, e nao 1 hora depois do sucesso.
  ConfigurarHistorico(IncMinute(Now, -21), IncMinute(Now, -16), 'falha');

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Executou);
  Assert.AreEqual(1, FConsumidor.Execucoes);
end;

procedure TTestExecutorSincronizacao.DeveDesempatarPelaFalhaQuandoOsInstantesSaoIguais;
var
  Resultado: TResultadoSincronizacao;
begin
  ConfigurarHistorico(IncMinute(Now, -20), IncMinute(Now, -20), 'falha');

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Executou);
  Assert.AreEqual(1, FConsumidor.Execucoes);
end;

procedure TTestExecutorSincronizacao.NaoDeveTratarResultadoAusenteComoFalhaNoEmpate;
begin
  ConfigurarHistorico(IncMinute(Now, -20), IncMinute(Now, -20), '');

  VerificarForaDaCadencia(Executar(msProgramado));
end;

procedure TTestExecutorSincronizacao.DeveIgnorarCadenciaNoModoDireto;
var
  Resultado: TResultadoSincronizacao;
begin
  ConfigurarSucesso(Now);

  Resultado := Executar(msDireto);

  Assert.IsTrue(Resultado.Executou);
  Assert.IsTrue(Resultado.Tipo = trsSemNovidades);
  Assert.AreEqual(1, FConsumidor.Execucoes);
  Assert.AreEqual(1, FLock.Liberacoes);
  Assert.IsTrue(FConsumidor.UltimoModo = msDireto);
  Assert.AreEqual(2, FTransactionState.Ocorrencias('BeginTransaction'));
end;

procedure TTestExecutorSincronizacao.NaoDeveExecutarQuandoOutraInstanciaPossuiOLease;
var
  Resultado: TResultadoSincronizacao;
begin
  FLock.Disponivel := False;

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Tipo = trsOutraInstancia);
  Assert.IsFalse(Resultado.Executou);
  Assert.AreEqual(0, FConsumidor.Execucoes);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.AreEqual(0, FEstado.GravacoesFalha);
  Assert.AreEqual(0, FLock.Liberacoes);
  Assert.AreEqual(0, FLogger.Mensagens.Count);
  Assert.AreEqual(1, FTransactionState.Ocorrencias('BeginTransaction'));
  Assert.AreEqual(0, FTransactionState.Ocorrencias('Commit'));
  Assert.AreEqual(1, FTransactionState.Ocorrencias('Rollback'));
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
end;

procedure TTestExecutorSincronizacao.DeveReavaliarCadenciaAposAdquirirOLease;
var
  Resultado: TResultadoSincronizacao;
begin
  ConfigurarHistorico(0, 0, '');
  FLock.AoAdquirir := AposAdquirirLease;

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Tipo = trsForaDaCadencia);
  Assert.IsFalse(Resultado.Executou);
  Assert.IsTrue(Pos('Ja sincronizado', Resultado.Mensagem) > 0);
  Assert.AreEqual(0, FConsumidor.Execucoes);
  Assert.AreEqual(1, FLock.ChavesAdquiridas.Count);
  Assert.AreEqual(1, FLock.Liberacoes);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.AreEqual(0, FEstado.GravacoesFalha);
  Assert.AreEqual(2, FTransactionState.Ocorrencias('BeginTransaction'));
  Assert.AreEqual(2, FTransactionState.Ocorrencias('Commit'));
  Assert.AreEqual(0, FTransactionState.Ocorrencias('Rollback'));
end;

procedure TTestExecutorSincronizacao.DeveRegistrarFalhaUmaVezQuandoConsumidorRetornaFalha;
var
  Resultado: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
begin
  FEstado.ConfigurarCursor(CHAVE_TESTE, 7);
  FConsumidor.Resultado := TResultadoSincronizacao.Falha('Falha simulada.');

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual('Falha simulada.', Resultado.Mensagem);
  Assert.AreEqual(1, FConsumidor.Execucoes);
  Assert.AreEqual(1, FEstado.GravacoesFalha);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.AreEqual(1, FLock.Liberacoes);
  Assert.AreEqual(0, FLogger.Mensagens.Count);

  Estado := FEstado.EstadoDe(CHAVE_TESTE);
  Assert.IsTrue(Estado.Cursor = 7);
  Assert.IsTrue(Estado.UltimaTentativa = FConsumidor.UltimoAgora);
  Assert.IsTrue(Estado.UltimaSincronizacao = 0);
  Assert.AreEqual('falha', Estado.Resultado);

  Assert.AreEqual(FConsumidor.UltimaLease.Token, FEstado.UltimaLease.Token);
  Assert.AreEqual(0, FEstado.UltimaEmpresaId);
  Assert.IsTrue(FEstado.UltimaConfirmacao >= FEstado.UltimoAgora);
  Assert.AreEqual(3, FTransactionState.Ocorrencias('BeginTransaction'));
  Assert.AreEqual(3, FTransactionState.Ocorrencias('Commit'));
  Assert.AreEqual(0, FTransactionState.Ocorrencias('Rollback'));
end;

procedure TTestExecutorSincronizacao.DeveConverterExcecaoEmFalhaComUmaUnicaGravacao;
var
  Resultado: TResultadoSincronizacao;
begin
  FConsumidor.Falhar := True;
  FConsumidor.MensagemFalha := 'Excecao simulada.';

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsTrue(Pos('Excecao simulada.', Resultado.Mensagem) > 0);
  Assert.AreEqual(1, FEstado.GravacoesFalha);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.AreEqual(1, FLogger.Mensagens.Count);
  Assert.IsFalse(FLogger.Contem(FLock.Token));
  Assert.AreEqual(1, FLock.Liberacoes);
  Assert.AreEqual(3, FTransactionState.Ocorrencias('BeginTransaction'));
  Assert.AreEqual(3, FTransactionState.Ocorrencias('Commit'));
  Assert.AreEqual(0, FTransactionState.Ocorrencias('Rollback'));
end;

procedure TTestExecutorSincronizacao.NaoDevePropagarNemGravarQuandoLeaseFoiPerdido;
var
  Resultado: TResultadoSincronizacao;
begin
  FEstado.SimularLeasePerdido := True;
  FConsumidor.Resultado := TResultadoSincronizacao.Falha('Falha simulada.');

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FEstado.GravacoesFalha);
  Assert.AreEqual(1, FLock.Liberacoes);
  Assert.AreEqual(0, FLogger.Mensagens.Count);
  Assert.AreEqual(3, FTransactionState.Ocorrencias('BeginTransaction'));
  Assert.AreEqual(2, FTransactionState.Ocorrencias('Commit'));
  Assert.AreEqual(1, FTransactionState.Ocorrencias('Rollback'));
end;

procedure TTestExecutorSincronizacao.DeveSerNaoFatalQuandoGravacaoDaFalhaFalha;
var
  Resultado: TResultadoSincronizacao;
begin
  FEstado.SimularFalhaGravacao := True;
  FConsumidor.Resultado := TResultadoSincronizacao.Falha('Falha simulada.');

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(1, FConsumidor.Execucoes);
  Assert.AreEqual(0, FEstado.GravacoesFalha);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.AreEqual(1, FLock.Liberacoes);
  Assert.AreEqual(1, FLogger.Mensagens.Count);
  Assert.IsTrue(FLogger.Contem('falha ao registrar a tentativa'));
  Assert.AreEqual(3, FTransactionState.Ocorrencias('BeginTransaction'));
  Assert.AreEqual(2, FTransactionState.Ocorrencias('Commit'));
  Assert.AreEqual(1, FTransactionState.Ocorrencias('Rollback'));
end;

procedure TTestExecutorSincronizacao.DeveSerNaoFatalQuandoLiberacaoDoLeaseFalha;
var
  Resultado: TResultadoSincronizacao;
begin
  FLock.FalharLiberacao := True;

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Tipo = trsSemNovidades);
  Assert.IsTrue(Resultado.Sucesso);
  Assert.AreEqual(1, FLock.Liberacoes);
  Assert.AreEqual(1, FLogger.Mensagens.Count);
  Assert.IsTrue(FLogger.Contem('falha ao liberar o lease'));
  Assert.IsFalse(FLogger.Contem(FLock.Token));
  Assert.AreEqual(2, FTransactionState.Ocorrencias('BeginTransaction'));
  Assert.AreEqual(1, FTransactionState.Ocorrencias('Commit'));
  Assert.AreEqual(1, FTransactionState.Ocorrencias('Rollback'));
end;

procedure TTestExecutorSincronizacao.DeveUsarChaveEstadoDoProvedor;
begin
  FEstado.ConfigurarDono(CHAVE_OLAP, FLock.Token, IncMinute(Now, 10));
  FConsumidor.Resultado := TResultadoSincronizacao.Falha('Falha simulada.');

  Executar(msDireto);

  Assert.AreEqual(CHAVE_TESTE, FConsumidor.UltimaChave);
  Assert.AreEqual(CHAVE_TESTE, FEstado.UltimaChave);
  Assert.AreEqual(CHAVE_TESTE, FLock.ChaveLiberada);
  Assert.AreEqual(1, FEstado.GravacoesFalha);

  FProvider.ConfigurarChave(CHAVE_OLAP);

  Executar(msDireto);

  Assert.AreEqual(CHAVE_OLAP, FConsumidor.UltimaChave);
  Assert.AreEqual(CHAVE_OLAP, FEstado.UltimaChave);
  Assert.AreEqual(CHAVE_OLAP, FLock.ChaveLiberada);
  Assert.AreEqual(2, FEstado.GravacoesFalha);
  Assert.AreEqual(2, FLock.ChavesAdquiridas.Count);
  Assert.AreEqual(CHAVE_OLAP, FLock.ChavesAdquiridas[1]);
end;

procedure TTestExecutorSincronizacao.DeveReutilizarExecutorComSegundaChaveEstado;
var
  Historico: TDateTime;
  Resultado: TResultadoSincronizacao;
begin
  // Duas rotinas com historico proprio na mesma instancia de executor: a falha
  // recente gravada na primeira chave nao pode bloquear a segunda.
  Historico := IncMinute(Now, -120);
  FProvider.ConfigurarChave(CHAVE_MARCO);
  FEstado.ConfigurarEstado(CHAVE_MARCO, Historico, Historico, 'sincronizado');
  FEstado.ConfigurarDono(CHAVE_MARCO, TOKEN_MARCO, IncMinute(Now, 10));
  FEstado.ConfigurarEstado(CHAVE_OLAP, Historico, Historico, 'sincronizado');
  FEstado.ConfigurarDono(CHAVE_OLAP, TOKEN_OLAP, IncMinute(Now, 10));
  FConsumidor.Resultado := TResultadoSincronizacao.Falha('Falha simulada.');

  FLock.Token := TOKEN_MARCO;

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(1, FConsumidor.Execucoes);
  Assert.AreEqual(CHAVE_MARCO, FConsumidor.UltimaChave);
  Assert.AreEqual(1, FLock.ChavesAdquiridas.Count);
  Assert.AreEqual(CHAVE_MARCO, FLock.ChavesAdquiridas[0]);
  Assert.AreEqual(CHAVE_MARCO, FLock.ChaveLiberada);
  Assert.AreEqual(1, FLock.Liberacoes);
  Assert.AreEqual(1, FEstado.GravacoesFalha);
  Assert.AreEqual(CHAVE_MARCO, FEstado.UltimaChave);
  Assert.AreEqual('sincronizado', FEstado.EstadoDe(CHAVE_OLAP).Resultado);
  Assert.AreEqual(Historico, FEstado.EstadoDe(CHAVE_OLAP).UltimaTentativa);
  Assert.AreEqual(0, FLogger.Mensagens.Count);

  FProvider.ConfigurarChave(CHAVE_OLAP);
  FLock.Token := TOKEN_OLAP;

  Resultado := Executar(msProgramado);

  // A falha da primeira chave esta dentro da cadencia de 15 min; a segunda chave
  // so executa porque a leitura do estado usa a chave devolvida pelo provedor.
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(2, FConsumidor.Execucoes);
  Assert.AreEqual(CHAVE_OLAP, FConsumidor.UltimaChave);
  Assert.AreEqual(2, FLock.ChavesAdquiridas.Count);
  Assert.AreEqual(CHAVE_OLAP, FLock.ChavesAdquiridas[1]);
  Assert.AreEqual(CHAVE_OLAP, FLock.ChaveLiberada);
  Assert.AreEqual(2, FLock.Liberacoes);
  Assert.AreEqual(2, FEstado.GravacoesFalha);
  Assert.AreEqual(CHAVE_OLAP, FEstado.UltimaChave);
  Assert.IsTrue(FEstado.EstadoDe(CHAVE_OLAP).UltimaTentativa =
    FConsumidor.UltimoAgora);
  Assert.AreEqual(Historico, FEstado.EstadoDe(CHAVE_OLAP).UltimaSincronizacao);
  Assert.AreEqual(0, FLogger.Mensagens.Count);
end;

procedure TTestExecutorSincronizacao.DeveExecutarQuandoLeituraDoEstadoFalha;
var
  Resultado: TResultadoSincronizacao;
begin
  FEstado.FalharLeitura := True;

  Resultado := Executar(msProgramado);

  Assert.IsTrue(Resultado.Executou);
  Assert.IsTrue(Resultado.Tipo = trsSemNovidades);
  Assert.AreEqual(1, FConsumidor.Execucoes);
  Assert.IsTrue(FLogger.Contem('ler o estado'));
  Assert.AreEqual(1, FLock.Liberacoes);
  Assert.AreEqual(2, FTransactionState.Ocorrencias('BeginTransaction'));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestExecutorSincronizacao);

end.
