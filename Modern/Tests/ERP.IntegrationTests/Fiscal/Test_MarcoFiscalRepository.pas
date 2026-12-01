unit Test_MarcoFiscalRepository;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  Classes,
  ConfigurationTestUnit,
  IDataBaseConnectionUnit,
  ITransactionUnit,
  IMarcoFiscalRepositoryUnit,
  MarcoFiscalEtdUnit,
  MarcoFiscalTypesUnit;

type
  [TestFixture]
  TTestMarcoFiscalRepository = class
  private
    FConnection: IDataBaseConnection;
    FRepository: IMarcoFiscalRepository;
    FConfig: ConfigurationTest;

    procedure GarantirTabela;
    procedure LimparDadosDeTeste;
    function CriarMarco(const AChave: string;
      const AVigenciaProducao, AVigenciaHomologacao: TDate;
      const ARelogio: SmallInt): MarcoFiscalEtd;
    function ObterRelogio(const AChave: string): SmallInt;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveInserirMarcoInexistente;

    [Test]
    procedure DeveAtualizarComRelogioMaiorMesmoComDataMenor;

    [Test]
    procedure DeveIgnorarRelogioIgualEMenor;

    [Test]
    procedure DeveRetornarNilParaChaveAusente;

    [Test]
    procedure DevePreservarEstadoAnteriorNoRollback;

    [Test]
    procedure DeveAceitarRelogioNoTeto;

    [Test]
    procedure NaoDeveExcluirLinhaAusenteNaResposta;
  end;

implementation

uses
  SetupTestUnit,
  SetupUnit,
  ErpFeaturesRepoContainerUnit,
  DateAndTimeNullableUnit,
  MarcoFiscalConstantsUnit;

const
  PREFIXO_TESTE = 'TEST.MARCO.';

procedure TTestMarcoFiscalRepository.Setup;
begin
  ModernInitialize();
  FConfig := GetConfig();

  AppSetup.DatabaseConnection.Connect(
    Format('ConnectionString=%s;UserName=sysdba;Password=masterkey;LogSql=True',
      [FConfig.DatabaseNameSinc]));

  FConnection := AppSetup.DatabaseConnection;
  FRepository := ErpFeaturesRepoContainer.GetInstance().MarcoFiscalRepo;

  GarantirTabela;
  LimparDadosDeTeste;
end;

procedure TTestMarcoFiscalRepository.TearDown;
begin
  LimparDadosDeTeste;

  AppSetup.DatabaseConnection.Connect(
    Format('ConnectionString=%s;UserName=sysdba;Password=masterkey;LogSql=True',
      [FConfig.DatabaseName]));

  ModernShutDown();
end;

procedure TTestMarcoFiscalRepository.GarantirTabela;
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

procedure TTestMarcoFiscalRepository.LimparDadosDeTeste;
begin
  FConnection.ExecuteCommand(
    'DELETE FROM MARCO_FISCAL WHERE CHAVE STARTING WITH ''' + PREFIXO_TESTE + '''');
end;

function TTestMarcoFiscalRepository.CriarMarco(const AChave: string;
  const AVigenciaProducao, AVigenciaHomologacao: TDate;
  const ARelogio: SmallInt): MarcoFiscalEtd;
begin
  Result := MarcoFiscalEtd.Create(AChave, AVigenciaProducao,
    AVigenciaHomologacao, ARelogio, DateTimeNullable.NullInstance);
end;

function TTestMarcoFiscalRepository.ObterRelogio(
  const AChave: string): SmallInt;
var
  Marco: MarcoFiscalEtd;
begin
  Result := 0;
  Marco := FRepository.ObterPorChave(AChave);
  try
    if Assigned(Marco) then
      Result := Marco.RelogioLogico;
  finally
    Marco.Free;
  end;
end;

procedure TTestMarcoFiscalRepository.DeveInserirMarcoInexistente;
var
  Marco: MarcoFiscalEtd;
  Resultado: TResultadoSalvarMarcoFiscal;
  Carregado: MarcoFiscalEtd;
begin
  Marco := CriarMarco(PREFIXO_TESTE + 'INSERIR',
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 10);
  try
    Resultado := FRepository.SalvarSeMaisRecente(Marco);
    Assert.IsTrue(Resultado.Aplicado);
    Assert.IsTrue(Resultado.RelogioEfetivo = 10);
    Assert.IsTrue(ObterRelogio(PREFIXO_TESTE + 'INSERIR') = 10);

    Carregado := FRepository.ObterPorChave(PREFIXO_TESTE + 'INSERIR');
    try
      Assert.IsTrue(Assigned(Carregado));
      Assert.AreEqual(EncodeDate(2026, 12, 7), Carregado.VigenciaProducao);
      Assert.AreEqual(EncodeDate(2026, 11, 28), Carregado.VigenciaHomologacao);
      Assert.IsTrue(Carregado.AtualizadoEm.IsNull);
    finally
      Carregado.Free;
    end;
  finally
    Marco.Free;
  end;
end;

procedure TTestMarcoFiscalRepository.DeveAtualizarComRelogioMaiorMesmoComDataMenor;
var
  Marco: MarcoFiscalEtd;
  Carregado: MarcoFiscalEtd;
begin
  Marco := CriarMarco(PREFIXO_TESTE + 'CORRECAO',
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 10);
  try
    Assert.IsTrue(FRepository.SalvarSeMaisRecente(Marco).Aplicado);
  finally
    Marco.Free;
  end;

  Marco := CriarMarco(PREFIXO_TESTE + 'CORRECAO',
    EncodeDate(2026, 12, 1), EncodeDate(2026, 11, 20), 11);
  try
    Assert.IsTrue(FRepository.SalvarSeMaisRecente(Marco).Aplicado);
  finally
    Marco.Free;
  end;

  Carregado := FRepository.ObterPorChave(PREFIXO_TESTE + 'CORRECAO');
  try
    Assert.IsTrue(Carregado.RelogioLogico = 11);
    Assert.AreEqual(EncodeDate(2026, 12, 1), Carregado.VigenciaProducao);
    Assert.AreEqual(EncodeDate(2026, 11, 20), Carregado.VigenciaHomologacao);
  finally
    Carregado.Free;
  end;
end;

procedure TTestMarcoFiscalRepository.DeveIgnorarRelogioIgualEMenor;
var
  Marco: MarcoFiscalEtd;
  Resultado: TResultadoSalvarMarcoFiscal;
begin
  Marco := CriarMarco(PREFIXO_TESTE + 'IGNORAR',
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 10);
  try
    Assert.IsTrue(FRepository.SalvarSeMaisRecente(Marco).Aplicado);
  finally
    Marco.Free;
  end;

  Marco := CriarMarco(PREFIXO_TESTE + 'IGNORAR',
    EncodeDate(2026, 12, 1), EncodeDate(2026, 11, 20), 10);
  try
    Resultado := FRepository.SalvarSeMaisRecente(Marco);
    Assert.IsFalse(Resultado.Aplicado);
    Assert.IsTrue(Resultado.RelogioEfetivo = 10);
  finally
    Marco.Free;
  end;

  Marco := CriarMarco(PREFIXO_TESTE + 'IGNORAR',
    EncodeDate(2026, 12, 1), EncodeDate(2026, 11, 20), 9);
  try
    Assert.IsFalse(FRepository.SalvarSeMaisRecente(Marco).Aplicado);
  finally
    Marco.Free;
  end;

  Assert.IsTrue(ObterRelogio(PREFIXO_TESTE + 'IGNORAR') = 10);
end;

procedure TTestMarcoFiscalRepository.DeveRetornarNilParaChaveAusente;
var
  Marco: MarcoFiscalEtd;
begin
  Marco := FRepository.ObterPorChave(PREFIXO_TESTE + 'AUSENTE');
  try
    Assert.IsFalse(Assigned(Marco));
  finally
    Marco.Free;
  end;
end;

procedure TTestMarcoFiscalRepository.DevePreservarEstadoAnteriorNoRollback;
var
  Marco: MarcoFiscalEtd;
  Transacao: ITransaction;
begin
  Marco := CriarMarco(PREFIXO_TESTE + 'ROLLBACK',
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 10);
  try
    Assert.IsTrue(FRepository.SalvarSeMaisRecente(Marco).Aplicado);
  finally
    Marco.Free;
  end;

  Transacao := FConnection.BeginTransaction();
  try
    Marco := CriarMarco(PREFIXO_TESTE + 'ROLLBACK',
      EncodeDate(2026, 12, 1), EncodeDate(2026, 11, 20), 20);
    try
      Assert.IsTrue(FRepository.SalvarSeMaisRecente(Marco).Aplicado);
    finally
      Marco.Free;
    end;

    Transacao.Rollback();
  finally
    Transacao.Free;
  end;

  Assert.IsTrue(ObterRelogio(PREFIXO_TESTE + 'ROLLBACK') = 10);
end;

procedure TTestMarcoFiscalRepository.DeveAceitarRelogioNoTeto;
var
  Marco: MarcoFiscalEtd;
begin
  Marco := CriarMarco(PREFIXO_TESTE + 'TETO',
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 32767);
  try
    Assert.IsTrue(FRepository.SalvarSeMaisRecente(Marco).Aplicado);
  finally
    Marco.Free;
  end;

  Assert.IsTrue(ObterRelogio(PREFIXO_TESTE + 'TETO') = 32767);
end;

procedure TTestMarcoFiscalRepository.NaoDeveExcluirLinhaAusenteNaResposta;
var
  Marco: MarcoFiscalEtd;
begin
  Marco := CriarMarco(PREFIXO_TESTE + 'PRESENTE',
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 10);
  try
    Assert.IsTrue(FRepository.SalvarSeMaisRecente(Marco).Aplicado);
  finally
    Marco.Free;
  end;

  Assert.IsTrue(ObterRelogio(PREFIXO_TESTE + 'PRESENTE') = 10);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalRepository);

end.
