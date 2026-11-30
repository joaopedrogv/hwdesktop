unit Test_SincronizarMarcosFiscaisTransacao;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  ConfigurationTestUnit,
  IDataBaseConnectionUnit,
  IConfiguracoesRepositoryUnit,
  IMarcoFiscalApiReaderUnit,
  IMarcoFiscalRepositoryUnit,
  ISincronizacaoEstadoRepositoryUnit,
  ISincronizacaoLockServiceUnit,
  ISincronizacaoUnit,
  ITokenDecryptorUnit,
  SincronizacaoTypesUnit,
  MarcoFiscalEtdUnit,
  MarcoFiscalTypesUnit;

type
  TIntegracaoContexto = class(TInterfacedObject, IContextoSincronizacao)
  private
    FModo: TModoSincronizacao;
    FAgora: TDateTime;
    FChaveEstado: string;
    FEmpresaId: Integer;
    FLease: SincronizacaoLease;
  public
    constructor Create(const AChaveEstado: string; const AEmpresaId: Integer;
      const AAgora: TDateTime; const ALease: SincronizacaoLease);

    function GetModo: TModoSincronizacao;
    function GetAgora: TDateTime;
    function GetChaveEstado: string;
    function GetEmpresaId: Integer;
    function GetLease: SincronizacaoLease;
  end;

  TIntegracaoApiReader = class(TInterfacedObject, IMarcoFiscalApiReader)
  private
    FLinhas: MarcosFiscaisEtd;
  public
    constructor Create;
    destructor Destroy; override;

    procedure AdicionarMarco(const AChave: string;
      const AVigenciaProducao, AVigenciaHomologacao: TDate;
      const ARelogioLogico: SmallInt);
    procedure Configurar(const ABaseUrl, AToken, ADatabase: string);
    function ObterMarcosFiscais(
      const AUltimoRelogioLogico: RelogioLogico): MarcosFiscaisEtd;
  end;

  TIntegracaoTokenDecryptor = class(TInterfacedObject, ITokenDecryptor)
  public
    function Decrypt(const AEncryptedToken: string): string;
  end;

  [TestFixture]
  TTestSincronizarMarcosFiscaisTransacao = class
  private
    FConnection: IDataBaseConnection;
    FRepository: IMarcoFiscalRepository;
    FConfigRepo: IConfiguracoesRepository;
    FConfig: ConfigurationTest;
    FUseCase: ISincronizacao;
    FContexto: IContextoSincronizacao;
    FApiReader: TIntegracaoApiReader;
    FApiReaderIntf: IMarcoFiscalApiReader;
    FLockIntf: ISincronizacaoLockService;
    FEstadoIntf: ISincronizacaoEstadoRepository;
    FDecryptor: ITokenDecryptor;
    FAgora: TDateTime;
    FLease: SincronizacaoLease;

    procedure GarantirTabela;
    procedure GarantirTabelaSincronizacao;
    procedure GarantirConfiguracaoApi;
    procedure GravarConfiguracao(const AChave, AValor: string);
    procedure LimparDadosDeTeste;
    function MesmoInstante(const A, B: TDateTime): Boolean;
    function AdquirirLease: SincronizacaoLease;
    procedure LiberarLease(const ALease: SincronizacaoLease);
    function GravarEstadoSucesso(const ALease: SincronizacaoLease;
      const ACursor: SmallInt; const AAgora, AConfirmacao: TDateTime;
      const AResultado: string): Boolean;
    function RegistrarFalha(const ALease: SincronizacaoLease;
      const ATentativa, AConfirmacao: TDateTime;
      const AResultado: string): Boolean;
    function CriarUseCase: ISincronizacao;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveGravarMarcosECursorComEstadoNoMesmoInstante;

    [Test]
    procedure DeveGravarSucessoVazioPreservandoCursor;

    [Test]
    procedure DevePreservarLinhaLocalComRelogioMaiorEAvancarCursorRecebido;

    [Test]
    procedure DeveReverterSemEscreverQuandoLeasePerdido;

    [Test]
    procedure DeveRegistrarFalhaSeDonoPreservandoCursor;
  end;

implementation

uses
  DateUtils,
  SetupTestUnit,
  SetupUnit,
  ErpFeaturesRepoContainerUnit,
  ITransactionUnit,
  ConfiguracaoEtdUnit,
  StatusRegistroEnumUnit,
  StringNullableUnit,
  DoubleNullableUnit,
  DateAndTimeNullableUnit,
  ParameterValueUnit,
  SincronizacaoRotinaRepositoryUnit,
  SincronizarMarcosFiscaisUseCaseUnit,
  MarcoFiscalConstantsUnit,
  ConfiguracaoRtcUnit;

const
  CHAVE_TESTE = 'TESTE.SYNC.NOVA';
  TOKEN_TESTE = 'token-criptografado-de-teste';
  TENTATIVA_FALHA = 'falha';
  TOKEN_ALHEIO = 'token-alheio-de-teste';

{ TIntegracaoContexto }

constructor TIntegracaoContexto.Create(const AChaveEstado: string;
  const AEmpresaId: Integer; const AAgora: TDateTime;
  const ALease: SincronizacaoLease);
begin
  inherited Create;
  FModo := msProgramado;
  FChaveEstado := AChaveEstado;
  FEmpresaId := AEmpresaId;
  FAgora := AAgora;
  FLease := ALease;
end;

function TIntegracaoContexto.GetModo: TModoSincronizacao;
begin
  Result := FModo;
end;

function TIntegracaoContexto.GetAgora: TDateTime;
begin
  Result := FAgora;
end;

function TIntegracaoContexto.GetChaveEstado: string;
begin
  Result := FChaveEstado;
end;

function TIntegracaoContexto.GetEmpresaId: Integer;
begin
  Result := FEmpresaId;
end;

function TIntegracaoContexto.GetLease: SincronizacaoLease;
begin
  Result := FLease;
end;

{ TIntegracaoApiReader }

constructor TIntegracaoApiReader.Create;
begin
  inherited Create;
  FLinhas := MarcosFiscaisEtd.Create;
end;

destructor TIntegracaoApiReader.Destroy;
begin
  FLinhas.Free;
  inherited;
end;

procedure TIntegracaoApiReader.AdicionarMarco(const AChave: string;
  const AVigenciaProducao, AVigenciaHomologacao: TDate;
  const ARelogioLogico: SmallInt);
begin
  FLinhas.Add(MarcoFiscalEtd.Create(AChave, AVigenciaProducao,
    AVigenciaHomologacao, ARelogioLogico, DateTimeNullable.NullInstance));
end;

procedure TIntegracaoApiReader.Configurar(
  const ABaseUrl, AToken, ADatabase: string);
begin
end;

function TIntegracaoApiReader.ObterMarcosFiscais(
  const AUltimoRelogioLogico: RelogioLogico): MarcosFiscaisEtd;
var
  I: Integer;
begin
  Result := MarcosFiscaisEtd.Create;

  for I := 0 to FLinhas.Count - 1 do
    Result.Add(TObject(MarcoFiscalEtd(FLinhas.Items[I]).Clone));
end;

{ TIntegracaoTokenDecryptor }

function TIntegracaoTokenDecryptor.Decrypt(
  const AEncryptedToken: string): string;
begin
  Result := AEncryptedToken;
end;

{ TTestSincronizarMarcosFiscaisTransacao }

procedure TTestSincronizarMarcosFiscaisTransacao.Setup;
var
  Sync: SincronizacaoRotinaRepository;
begin
  ModernInitialize();
  FConfig := GetConfig();

  AppSetup.DatabaseConnection.Connect(
    Format('ConnectionString=%s;UserName=sysdba;Password=masterkey;LogSql=True',
      [FConfig.DatabaseNameSinc]));

  FConnection := AppSetup.DatabaseConnection;
  FRepository := ErpFeaturesRepoContainer.GetInstance().MarcoFiscalRepo;
  FConfigRepo := ErpFeaturesRepoContainer.GetInstance().ConfiguracoesRepo;

  Sync := SincronizacaoRotinaRepository.Create(FConnection);
  FLockIntf := Sync;
  FEstadoIntf := Sync;

  FAgora := Now;
  FLease := SincronizacaoLease.NullInstance;

  FApiReader := TIntegracaoApiReader.Create;
  FApiReaderIntf := FApiReader;
  FDecryptor := TIntegracaoTokenDecryptor.Create;

  GarantirTabela;
  GarantirTabelaSincronizacao;
  GarantirConfiguracaoApi;
  LimparDadosDeTeste;
end;

procedure TTestSincronizarMarcosFiscaisTransacao.TearDown;
begin
  FUseCase := nil;
  FContexto := nil;

  LiberarLease(FLease);
  FLease := SincronizacaoLease.NullInstance;

  FEstadoIntf := nil;
  FLockIntf := nil;
  FApiReaderIntf := nil;
  FDecryptor := nil;

  LimparDadosDeTeste;

  AppSetup.DatabaseConnection.Connect(
    Format('ConnectionString=%s;UserName=sysdba;Password=masterkey;LogSql=True',
      [FConfig.DatabaseName]));

  ModernShutDown();
end;

procedure TTestSincronizarMarcosFiscaisTransacao.GarantirTabela;
begin
  if FConnection.ExecuteScalar(
    'SELECT COUNT(*) FROM RDB$RELATIONS WHERE RDB$RELATION_NAME = ''MARCO_FISCAL''').AsInteger = 0 then
  begin
    FConnection.ExecuteCommand(
      'CREATE TABLE MARCO_FISCAL (' +
      '  CHAVE VARCHAR(100) NOT NULL, ' +
      '  VIGENCIA_PRODUCAO TIMESTAMP NOT NULL, ' +
      '  VIGENCIA_HOMOLOGACAO TIMESTAMP NOT NULL, ' +
      '  REL_LOGICO SMALLINT NOT NULL, ' +
      '  ATUALIZADO_EM TIMESTAMP, ' +
      '  CONSTRAINT PK_MARCO_FISCAL PRIMARY KEY (CHAVE), ' +
      '  CONSTRAINT CK_MARCO_FISCAL_REL_LOGICO CHECK (REL_LOGICO >= 0))');

    FConnection.ExecuteCommand(
      'CREATE INDEX IDX_MARCO_FISCAL_REL_LOGICO ON MARCO_FISCAL (REL_LOGICO)');
  end;
end;

procedure TTestSincronizarMarcosFiscaisTransacao.GarantirTabelaSincronizacao;
begin
  if FConnection.ExecuteScalar(
    'SELECT COUNT(*) FROM RDB$RELATIONS WHERE RDB$RELATION_NAME = ''SINCRONIZACAO_ROTINA''').AsInteger = 0 then
  begin
    FConnection.ExecuteCommand(
      'CREATE TABLE SINCRONIZACAO_ROTINA (' +
      '  CHAVE VARCHAR(64) NOT NULL, ' +
      '  COD_EMPRESA INTEGER NOT NULL, ' +
      '  CURSOR_API SMALLINT DEFAULT 0 NOT NULL, ' +
      '  TOKEN VARCHAR(36), ' +
      '  LEASE_EXPIRA_EM TIMESTAMP, ' +
      '  ULTIMA_SINCRONIZACAO TIMESTAMP, ' +
      '  ULTIMA_TENTATIVA TIMESTAMP, ' +
      '  RESULTADO VARCHAR(255), ' +
      '  ATUALIZADO_EM TIMESTAMP NOT NULL, ' +
      '  CONSTRAINT PK_SINCRONIZACAO_ROTINA PRIMARY KEY (CHAVE, COD_EMPRESA), ' +
      '  CONSTRAINT CK_SINCRONIZACAO_ROTINA_CURSOR CHECK (CURSOR_API BETWEEN 0 AND 32767))');
  end;
end;

procedure TTestSincronizarMarcosFiscaisTransacao.GarantirConfiguracaoApi;
begin
  GravarConfiguracao(RTC_API_URL_KEY, 'https://data.exemplo.test');
  GravarConfiguracao(RTC_API_TOKEN_KEY, TOKEN_TESTE);
end;

procedure TTestSincronizarMarcosFiscaisTransacao.GravarConfiguracao(
  const AChave, AValor: string);
var
  Config: ConfiguracaoEtd;
  Existente: ConfiguracaoEtd;
begin
  Existente := FConfigRepo.GetByKey(AChave, MARCO_FISCAL_EMPRESA_ID);
  try
    Config := ConfiguracaoEtd.Create(AChave, MARCO_FISCAL_EMPRESA_ID, AChave,
      'string', StringNullable.Create(AValor), DoubleNullable.NullInstance(),
      nil, DateTimeNullable.NullInstance(), '', saAtivo);
    try
      if Assigned(Existente) then
        FConfigRepo.Put(Config)
      else
        FConfigRepo.Post(Config);
    finally
      Config.Free;
    end;
  finally
    Existente.Free;
  end;
end;

procedure TTestSincronizarMarcosFiscaisTransacao.LimparDadosDeTeste;
begin
  FConnection.ExecuteCommand(
    'DELETE FROM MARCO_FISCAL WHERE CHAVE = :CHAVE',
    ParametersBuilder.Create(1)
      .ByName('CHAVE', CHAVE_TESTE)
      .Build());

  FConnection.ExecuteCommand(
    'DELETE FROM SINCRONIZACAO_ROTINA WHERE CHAVE = :CHAVE AND COD_EMPRESA = :EMPRESA',
    ParametersBuilder.Create(2)
      .ByName('CHAVE', MARCO_FISCAL_SINCRONIZACAO_KEY)
      .ByName('EMPRESA', MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID)
      .Build());
end;

function TTestSincronizarMarcosFiscaisTransacao.MesmoInstante(
  const A, B: TDateTime): Boolean;
begin
  Result := Abs(A - B) < (1 / SecsPerDay);
end;

function TTestSincronizarMarcosFiscaisTransacao.AdquirirLease: SincronizacaoLease;
var
  Transacao: ITransaction;
begin
  Transacao := FConnection.BeginTransaction;
  try
    try
      Assert.IsTrue(FLockIntf.TryAcquire(MARCO_FISCAL_SINCRONIZACAO_KEY,
        MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID, FAgora,
        MARCO_FISCAL_SYNC_LEASE_MINUTES, Result),
        'Nao foi possivel adquirir o lease de teste.');
      Transacao.Commit;
    except
      Transacao.Rollback;
      raise;
    end;
  finally
    Transacao.FreeTransaction;
  end;
end;

procedure TTestSincronizarMarcosFiscaisTransacao.LiberarLease(
  const ALease: SincronizacaoLease);
var
  Transacao: ITransaction;
begin
  if ALease.IsNull then
    Exit;

  Transacao := FConnection.BeginTransaction;
  try
    try
      FLockIntf.Release(MARCO_FISCAL_SINCRONIZACAO_KEY,
        MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID, ALease, Now);
      Transacao.Commit;
    except
      Transacao.Rollback;
      raise;
    end;
  finally
    Transacao.FreeTransaction;
  end;
end;

function TTestSincronizarMarcosFiscaisTransacao.GravarEstadoSucesso(
  const ALease: SincronizacaoLease; const ACursor: SmallInt;
  const AAgora, AConfirmacao: TDateTime;
  const AResultado: string): Boolean;
var
  Transacao: ITransaction;
begin
  Transacao := FConnection.BeginTransaction;
  try
    try
      Result := FEstadoIntf.GravarSucesso(MARCO_FISCAL_SINCRONIZACAO_KEY,
        MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID, ALease, ACursor, AAgora,
        AConfirmacao, AResultado);

      if Result then
        Transacao.Commit
      else
        Transacao.Rollback;
    except
      Transacao.Rollback;
      raise;
    end;
  finally
    Transacao.FreeTransaction;
  end;
end;

function TTestSincronizarMarcosFiscaisTransacao.RegistrarFalha(
  const ALease: SincronizacaoLease; const ATentativa, AConfirmacao: TDateTime;
  const AResultado: string): Boolean;
var
  Transacao: ITransaction;
begin
  Transacao := FConnection.BeginTransaction;
  try
    try
      Result := FEstadoIntf.GravarFalhaSeDono(MARCO_FISCAL_SINCRONIZACAO_KEY,
        MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID, ALease, ATentativa,
        AConfirmacao, AResultado);

      if Result then
        Transacao.Commit
      else
        Transacao.Rollback;
    except
      Transacao.Rollback;
      raise;
    end;
  finally
    Transacao.FreeTransaction;
  end;
end;

function TTestSincronizarMarcosFiscaisTransacao.CriarUseCase: ISincronizacao;
begin
  Result := SincronizarMarcosFiscaisUseCase.Create(
    FConnection, FConfigRepo, FApiReaderIntf, FRepository, FEstadoIntf,
    FDecryptor, nil);
end;

procedure TTestSincronizarMarcosFiscaisTransacao.DeveGravarMarcosECursorComEstadoNoMesmoInstante;
var
  Resultado: TResultadoSincronizacao;
  Estado: TSincronizacaoEstado;
  Marco: MarcoFiscalEtd;
begin
  FLease := AdquirirLease;
  FContexto := TIntegracaoContexto.Create(MARCO_FISCAL_SINCRONIZACAO_KEY,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID, FAgora, FLease);
  FUseCase := CriarUseCase;

  FApiReader.AdicionarMarco(CHAVE_TESTE,
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 42);

  Resultado := FUseCase.Executar(FContexto);

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(1, Resultado.RegistrosAplicados);

  Estado := FEstadoIntf.ObterEstado(MARCO_FISCAL_SINCRONIZACAO_KEY,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID);

  Assert.IsTrue(Estado.Cursor = 42);
  Assert.AreEqual('sincronizado', Estado.Resultado);
  Assert.IsTrue(MesmoInstante(Estado.UltimaSincronizacao, FAgora));
  Assert.IsTrue(MesmoInstante(Estado.UltimaTentativa, FAgora));
  Assert.IsTrue(MesmoInstante(Estado.UltimaSincronizacao,
    Estado.UltimaTentativa));

  Marco := FRepository.ObterPorChave(CHAVE_TESTE);
  try
    Assert.IsTrue(Assigned(Marco));
    Assert.IsTrue(Marco.RelogioLogico = 42);
  finally
    Marco.Free;
  end;
end;

procedure TTestSincronizarMarcosFiscaisTransacao.DeveGravarSucessoVazioPreservandoCursor;
var
  Resultado: TResultadoSincronizacao;
  Estado: TSincronizacaoEstado;
begin
  FLease := AdquirirLease;
  Assert.IsTrue(GravarEstadoSucesso(FLease, 10, FAgora, Now, 'sincronizado'));

  FContexto := TIntegracaoContexto.Create(MARCO_FISCAL_SINCRONIZACAO_KEY,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID, FAgora, FLease);
  FUseCase := CriarUseCase;

  Resultado := FUseCase.Executar(FContexto);

  Assert.IsTrue(Resultado.Tipo = trsSemNovidades);

  Estado := FEstadoIntf.ObterEstado(MARCO_FISCAL_SINCRONIZACAO_KEY,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID);

  Assert.IsTrue(Estado.Cursor = 10);
  Assert.AreEqual('sem_novidades', Estado.Resultado);
  Assert.IsTrue(MesmoInstante(Estado.UltimaSincronizacao, FAgora));
  Assert.IsTrue(MesmoInstante(Estado.UltimaTentativa, FAgora));
end;

procedure TTestSincronizarMarcosFiscaisTransacao.DevePreservarLinhaLocalComRelogioMaiorEAvancarCursorRecebido;
var
  Resultado: TResultadoSincronizacao;
  Estado: TSincronizacaoEstado;
  Marco: MarcoFiscalEtd;
begin
  FLease := AdquirirLease;

  FConnection.ExecuteCommand(
    'INSERT INTO MARCO_FISCAL (CHAVE, VIGENCIA_PRODUCAO, VIGENCIA_HOMOLOGACAO, REL_LOGICO) ' +
    'VALUES (:CHAVE, :PRODUCAO, :HOMOLOGACAO, :REL_LOGICO)',
    ParametersBuilder.Create(4)
      .ByName('CHAVE', CHAVE_TESTE)
      .ByName('PRODUCAO', TDateTime(EncodeDate(2026, 12, 7)))
      .ByName('HOMOLOGACAO', TDateTime(EncodeDate(2026, 11, 28)))
      .ByName('REL_LOGICO', Integer(100))
      .Build());

  FContexto := TIntegracaoContexto.Create(MARCO_FISCAL_SINCRONIZACAO_KEY,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID, FAgora, FLease);
  FUseCase := CriarUseCase;

  FApiReader.AdicionarMarco(CHAVE_TESTE,
    EncodeDate(2026, 12, 1), EncodeDate(2026, 11, 20), 50);

  Resultado := FUseCase.Executar(FContexto);

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(0, Resultado.RegistrosAplicados);

  Estado := FEstadoIntf.ObterEstado(MARCO_FISCAL_SINCRONIZACAO_KEY,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID);
  Assert.IsTrue(Estado.Cursor = 50);

  Marco := FRepository.ObterPorChave(CHAVE_TESTE);
  try
    Assert.IsTrue(Marco.RelogioLogico = 100);
    Assert.AreEqual(EncodeDate(2026, 12, 7), Marco.VigenciaProducao);
  finally
    Marco.Free;
  end;
end;

procedure TTestSincronizarMarcosFiscaisTransacao.DeveReverterSemEscreverQuandoLeasePerdido;
var
  Resultado: TResultadoSincronizacao;
  Estado: TSincronizacaoEstado;
  Marco: MarcoFiscalEtd;
begin
  FLease := AdquirirLease;
  LiberarLease(FLease);

  FContexto := TIntegracaoContexto.Create(MARCO_FISCAL_SINCRONIZACAO_KEY,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID, FAgora, FLease);
  FUseCase := CriarUseCase;

  FApiReader.AdicionarMarco(CHAVE_TESTE,
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 42);

  Resultado := FUseCase.Executar(FContexto);

  Assert.IsTrue(Resultado.Tipo = trsFalha);

  Estado := FEstadoIntf.ObterEstado(MARCO_FISCAL_SINCRONIZACAO_KEY,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID);
  Assert.IsTrue(Estado.Cursor = 0);
  Assert.AreEqual('', Estado.Resultado);

  Marco := FRepository.ObterPorChave(CHAVE_TESTE);
  try
    Assert.IsFalse(Assigned(Marco));
  finally
    Marco.Free;
  end;
end;

procedure TTestSincronizarMarcosFiscaisTransacao.DeveRegistrarFalhaSeDonoPreservandoCursor;
var
  Estado: TSincronizacaoEstado;
  OutraLease: SincronizacaoLease;
  UltimaSincronizacao: TDateTime;
begin
  UltimaSincronizacao := IncHour(FAgora, -1);
  FLease := AdquirirLease;
  Assert.IsTrue(GravarEstadoSucesso(FLease, 10, UltimaSincronizacao, Now,
    'sincronizado'));

  Assert.IsTrue(RegistrarFalha(FLease, FAgora, Now, TENTATIVA_FALHA));

  Estado := FEstadoIntf.ObterEstado(MARCO_FISCAL_SINCRONIZACAO_KEY,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID);

  Assert.IsTrue(Estado.Cursor = 10);
  Assert.IsTrue(MesmoInstante(Estado.UltimaSincronizacao,
    UltimaSincronizacao));
  Assert.IsTrue(MesmoInstante(Estado.UltimaTentativa, FAgora));
  Assert.AreEqual(TENTATIVA_FALHA, Estado.Resultado);

  OutraLease := SincronizacaoLease.Create(TOKEN_ALHEIO, IncMinute(Now, 10));
  Assert.IsFalse(RegistrarFalha(OutraLease, IncMinute(FAgora, 30), Now,
    'outra_falha'));

  Estado := FEstadoIntf.ObterEstado(MARCO_FISCAL_SINCRONIZACAO_KEY,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID);

  Assert.IsTrue(Estado.Cursor = 10);
  Assert.IsTrue(MesmoInstante(Estado.UltimaSincronizacao,
    UltimaSincronizacao));
  Assert.IsTrue(MesmoInstante(Estado.UltimaTentativa, FAgora));
  Assert.AreEqual(TENTATIVA_FALHA, Estado.Resultado);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSincronizarMarcosFiscaisTransacao);

end.
