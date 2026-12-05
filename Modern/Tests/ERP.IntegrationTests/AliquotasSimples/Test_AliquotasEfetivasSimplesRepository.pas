unit Test_AliquotasEfetivasSimplesRepository;

interface

uses
  DUnitX.TestFramework,
  Classes,
  ConfigurationTestUnit,
  IDataBaseConnectionUnit,
  BooleanNullableUnit,
  BcdNullableUnit,
  BcdTestSupportUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit,
  AliquotasEfetivasSimplesRepositoryUnit;

type
  [TestFixture]
  TTestAliquotasEfetivasSimplesRepository = class
  private
    FConnection: IDataBaseConnection;
    FConfig: ConfigurationTest;
    FRepo: AliquotasEfetivasSimplesRepository;
    FCriados: TStringList;
    FEmpresaId: Integer;
    FOutraEmpresaId: Integer;
    procedure CarregarEmpresas;
    procedure VerificarTabela;
    function NovaLinha(AEmpresaId: Integer; const APeriodo: string): AliquotasEfetivasSimplesEtd;
    function Inserir(const ABase: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
    function Atualizar(const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
    function ViolacaoAoInserir(const ABase: AliquotasEfetivasSimplesEtd; out ACodigo: Integer;
      out AMensagem: string): Boolean;
    function EhViolacaoDeUnicidade(ACodigo: Integer): Boolean;
    procedure LimparCriados;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveInserirELerLinha;

    [Test]
    procedure DeveGravarELerZeroAusenteEQuatroCasas;

    [Test]
    procedure DeveGravarELerCincoCasasNosDezesseisCampos;

    [Test]
    procedure DeveAtualizarELerCincoCasas;

    [Test]
    procedure DeveGravarELerLimitesDaColuna;

    [Test]
    procedure DeveLerFatorRTriEstado;

    [Test]
    procedure DeveRestringirLeituraAEmpresa;

    [Test]
    procedure DeveAtualizarLinhaSemAlterarPeriodo;

    [Test]
    procedure DeveExcluirComIsolamentoPorEmpresa;

    [Test]
    procedure DeveRejeitarPeriodoDuplicadoNaEmpresa;

    [Test]
    procedure DeveRejeitarValorNegativoNoCheck;
  end;

implementation

uses
  SysUtils,
  IBX.IB,
  ParameterValueUnit,
  ITransactionUnit,
  SetupTestUnit,
  SetupUnit;

const
  PERIODO_A = '209901';
  PERIODO_B = '209902';
  PERIODO_C = '209903';
  VIOLACAO_UNICA = 335544349;
  VIOLACAO_UNICA_NA_TRANSACAO = 335544665;
  VIOLACAO_CHECK = 335544558;

{ TTestAliquotasEfetivasSimplesRepository }

procedure TTestAliquotasEfetivasSimplesRepository.Setup;
begin
  ModernInitialize();

  FConfig := GetConfig();

  // A escrita ocorre apenas no banco de teste; nunca no banco operacional
  // conectado por ModernInitialize.
  AppSetup.DatabaseConnection.Connect(
    Format('ConnectionString=%s;UserName=sysdba;Password=masterkey;LogSql=True',
      [FConfig.DatabaseNameSinc]));

  FConnection := AppSetup.DatabaseConnection;
  FRepo := AliquotasEfetivasSimplesRepository.Create(FConnection);
  FCriados := TStringList.Create;

  VerificarTabela;
  CarregarEmpresas;
end;

procedure TTestAliquotasEfetivasSimplesRepository.TearDown;
begin
  LimparCriados;
  FCriados.Free;
  FRepo.Free;

  AppSetup.DatabaseConnection.Connect(
    Format('ConnectionString=%s;UserName=sysdba;Password=masterkey;LogSql=True',
      [FConfig.DatabaseName]));

  ModernShutDown();
end;

procedure TTestAliquotasEfetivasSimplesRepository.VerificarTabela;
begin
  try
    FConnection.ExecuteScalar('SELECT COUNT(*) FROM ALIQ_EFETIVAS_SIMPLES');
  except
    on E: Exception do
      raise Exception.Create(
        'Pre-requisito ausente no banco de teste: a tabela ALIQ_EFETIVAS_SIMPLES ' +
        'nao esta disponivel. Aplique a migracao cadastro-fiscal-simples-nacional ' +
        '(002-aliquotas-efetivas-simples) antes de executar a integracao. Detalhe: ' + E.Message);
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.CarregarEmpresas;
begin
  FEmpresaId := FConnection.ExecuteScalar(
    'SELECT FIRST 1 COD_EMPRESA FROM EMPRESA').AsInteger;
  FOutraEmpresaId := FConnection.ExecuteScalar(
    'SELECT FIRST 1 COD_EMPRESA FROM EMPRESA WHERE COD_EMPRESA <> :COD_EMPRESA',
    ParametersBuilder.Create(1)
      .ByName('COD_EMPRESA', FEmpresaId)
      .Build()).AsInteger;

  if (FEmpresaId <= 0) or (FOutraEmpresaId <= 0) then
    raise Exception.Create(
      'Pre-requisitos ausentes no banco de teste: empresa e segunda empresa ' +
      '(EMPRESA). Os testes de integracao nao podem ser considerados executados.');

  if FConnection.ExecuteScalar(
    'SELECT COUNT(*) FROM ALIQ_EFETIVAS_SIMPLES ' +
    ' WHERE (COD_EMPRESA = :EMPRESA OR COD_EMPRESA = :OUTRA_EMPRESA) ' +
    '   AND PERIODO >= :PERIODO_INI AND PERIODO <= :PERIODO_FIM',
    ParametersBuilder.Create(4)
      .ByName('EMPRESA', FEmpresaId)
      .ByName('OUTRA_EMPRESA', FOutraEmpresaId)
      .ByName('PERIODO_INI', '209901')
      .ByName('PERIODO_FIM', '209912')
      .Build()).AsInteger > 0 then
    raise Exception.Create(
      'Pre-requisito ausente no banco de teste: as duas empresas usadas pelos ' +
      'testes ja possuem linhas de aliquotas nos periodos reservados (2099xx).');
end;

function TTestAliquotasEfetivasSimplesRepository.NovaLinha(AEmpresaId: Integer;
  const APeriodo: string): AliquotasEfetivasSimplesEtd;
begin
  Result := AliquotasEfetivasSimplesEtd.Create('', AEmpresaId, APeriodo,
    BooleanNullable.NullInstance(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    0, 0);
end;

function TTestAliquotasEfetivasSimplesRepository.Inserir(
  const ABase: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
var
  transacao: ITransaction;
begin
  transacao := FConnection.BeginTransaction();
  try
    try
      Result := FRepo.Inserir(ABase);
      transacao.Commit();
    except
      transacao.Rollback();
      raise;
    end;
  finally
    transacao.Free();
  end;

  FCriados.Add(Result.Id);
end;

function TTestAliquotasEfetivasSimplesRepository.Atualizar(
  const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
var
  transacao: ITransaction;
begin
  transacao := FConnection.BeginTransaction();
  try
    try
      Result := FRepo.Atualizar(AAliquotas);
      transacao.Commit();
    except
      transacao.Rollback();
      raise;
    end;
  finally
    transacao.Free();
  end;
end;

function TTestAliquotasEfetivasSimplesRepository.ViolacaoAoInserir(
  const ABase: AliquotasEfetivasSimplesEtd; out ACodigo: Integer;
  out AMensagem: string): Boolean;
var
  criada: AliquotasEfetivasSimplesEtd;
begin
  Result := False;
  ACodigo := 0;
  AMensagem := '';

  try
    criada := Inserir(ABase);
    criada.Free();
  except
    on E: EIBInterBaseError do
    begin
      ACodigo := E.IBErrorCode;
      AMensagem := E.Message;
      Result := True;
    end;
  end;
end;

function TTestAliquotasEfetivasSimplesRepository.EhViolacaoDeUnicidade(
  ACodigo: Integer): Boolean;
begin
  Result := (ACodigo = VIOLACAO_UNICA) or (ACodigo = VIOLACAO_UNICA_NA_TRANSACAO);
end;

procedure TTestAliquotasEfetivasSimplesRepository.LimparCriados;
var
  transacao: ITransaction;
  indice: Integer;
begin
  if FCriados.Count = 0 then
    Exit;

  transacao := FConnection.BeginTransaction();
  try
    try
      for indice := 0 to FCriados.Count - 1 do
        FConnection.ExecuteCommand(
          'DELETE FROM ALIQ_EFETIVAS_SIMPLES WHERE ID = :ID',
          ParametersBuilder.Create(1)
            .ByName('ID', FCriados[indice])
            .Build());

      transacao.Commit();
    except
      transacao.Rollback();
      raise;
    end;
  finally
    transacao.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.DeveInserirELerLinha;
var
  base: AliquotasEfetivasSimplesEtd;
  criada: AliquotasEfetivasSimplesEtd;
  lida: AliquotasEfetivasSimplesEtd;
begin
  base := NovaLinha(FEmpresaId, PERIODO_A);
  try
    base.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1.5'),
      BcdNullableDe('2.5'));
    criada := Inserir(base);
  finally
    base.Free();
  end;

  try
    Assert.AreEqual(36, Length(criada.Id), 'o identificador deve ser um UUID de 36 caracteres');
    lida := FRepo.ObterPorId(criada.Id, FEmpresaId);
    try
      Assert.IsNotNull(lida);
      Assert.AreEqual(FEmpresaId, lida.CodEmpresa);
      Assert.AreEqual(PERIODO_A, lida.Periodo);
      Assert.IsTrue(lida.AnexoI.PCBS.IsEqualTo(BcdNullableDe('1.5')));
      Assert.IsTrue(lida.AnexoI.PIBS.IsEqualTo(BcdNullableDe('2.5')));
      Assert.IsTrue(lida.DataCadastro > 0, 'DATA_CADASTRO preenchida pelo banco');
    finally
      lida.Free();
    end;
  finally
    criada.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.DeveGravarELerZeroAusenteEQuatroCasas;
var
  base: AliquotasEfetivasSimplesEtd;
  criada: AliquotasEfetivasSimplesEtd;
  lida: AliquotasEfetivasSimplesEtd;
begin
  base := NovaLinha(FEmpresaId, PERIODO_B);
  try
    base.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('0'),
      BcdNullable.NullInstance());
    base.AnexoII := ParAliquotasSimples.Create(BcdNullableDe('0.0001'),
      BcdNullableDe('999.9999'));
    criada := Inserir(base);
  finally
    base.Free();
  end;

  try
    lida := FRepo.ObterPorPeriodo(FEmpresaId, PERIODO_B);
    try
      Assert.IsNotNull(lida);
      Assert.IsTrue(lida.AnexoI.PCBS.HasValue, 'zero deve voltar presente');
      Assert.IsTrue(lida.AnexoI.PCBS.IsEqualTo(BcdNullableDe('0')));
      Assert.IsFalse(lida.AnexoI.PIBS.HasValue, 'ausente deve voltar nulo');
      Assert.IsTrue(lida.AnexoII.PCBS.IsEqualTo(BcdNullableDe('0.0001')));
      Assert.IsTrue(lida.AnexoII.PIBS.IsEqualTo(BcdNullableDe('999.9999')));
    finally
      lida.Free();
    end;
  finally
    criada.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.DeveGravarELerCincoCasasNosDezesseisCampos;
var
  base: AliquotasEfetivasSimplesEtd;
  criada: AliquotasEfetivasSimplesEtd;
  lida: AliquotasEfetivasSimplesEtd;
begin
  base := NovaLinha(FEmpresaId, PERIODO_A);
  try
    base.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1.23456'),
      BcdNullableDe('2.34567'));
    base.AnexoII := ParAliquotasSimples.Create(BcdNullableDe('3.45678'),
      BcdNullableDe('4.56789'));
    base.AnexoIII := ParAliquotasSimples.Create(BcdNullableDe('5.67891'),
      BcdNullableDe('6.78912'));
    base.AnexoIIISemRedistribuicao := ParAliquotasSimples.Create(BcdNullableDe('7.89123'),
      BcdNullableDe('8.91234'));
    base.AnexoIV := ParAliquotasSimples.Create(BcdNullableDe('9.12345'),
      BcdNullableDe('10.23456'));
    base.AnexoIVSemRedistribuicao := ParAliquotasSimples.Create(BcdNullableDe('11.34567'),
      BcdNullableDe('12.45678'));
    base.AnexoV := ParAliquotasSimples.Create(BcdNullableDe('13.56789'),
      BcdNullableDe('14.67891'));
    base.AnexoVSemRedistribuicao := ParAliquotasSimples.Create(BcdNullableDe('15.78912'),
      BcdNullableDe('16.89123'));
    criada := Inserir(base);
  finally
    base.Free();
  end;

  try
    lida := FRepo.ObterPorId(criada.Id, FEmpresaId);
    try
      Assert.IsNotNull(lida);
      Assert.IsTrue(lida.AnexoI.PCBS.IsEqualTo(BcdNullableDe('1.23456')));
      Assert.IsTrue(lida.AnexoI.PIBS.IsEqualTo(BcdNullableDe('2.34567')));
      Assert.IsTrue(lida.AnexoII.PCBS.IsEqualTo(BcdNullableDe('3.45678')));
      Assert.IsTrue(lida.AnexoII.PIBS.IsEqualTo(BcdNullableDe('4.56789')));
      Assert.IsTrue(lida.AnexoIII.PCBS.IsEqualTo(BcdNullableDe('5.67891')));
      Assert.IsTrue(lida.AnexoIII.PIBS.IsEqualTo(BcdNullableDe('6.78912')));
      Assert.IsTrue(lida.AnexoIIISemRedistribuicao.PCBS.IsEqualTo(BcdNullableDe('7.89123')));
      Assert.IsTrue(lida.AnexoIIISemRedistribuicao.PIBS.IsEqualTo(BcdNullableDe('8.91234')));
      Assert.IsTrue(lida.AnexoIV.PCBS.IsEqualTo(BcdNullableDe('9.12345')));
      Assert.IsTrue(lida.AnexoIV.PIBS.IsEqualTo(BcdNullableDe('10.23456')));
      Assert.IsTrue(lida.AnexoIVSemRedistribuicao.PCBS.IsEqualTo(BcdNullableDe('11.34567')));
      Assert.IsTrue(lida.AnexoIVSemRedistribuicao.PIBS.IsEqualTo(BcdNullableDe('12.45678')));
      Assert.IsTrue(lida.AnexoV.PCBS.IsEqualTo(BcdNullableDe('13.56789')));
      Assert.IsTrue(lida.AnexoV.PIBS.IsEqualTo(BcdNullableDe('14.67891')));
      Assert.IsTrue(lida.AnexoVSemRedistribuicao.PCBS.IsEqualTo(BcdNullableDe('15.78912')));
      Assert.IsTrue(lida.AnexoVSemRedistribuicao.PIBS.IsEqualTo(BcdNullableDe('16.89123')));
    finally
      lida.Free();
    end;
  finally
    criada.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.DeveAtualizarELerCincoCasas;
var
  base: AliquotasEfetivasSimplesEtd;
  criada: AliquotasEfetivasSimplesEtd;
  atualizada: AliquotasEfetivasSimplesEtd;
  lida: AliquotasEfetivasSimplesEtd;
begin
  base := NovaLinha(FEmpresaId, PERIODO_A);
  try
    base.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1.5'),
      BcdNullableDe('2.5'));
    base.AnexoII := ParAliquotasSimples.Create(BcdNullableDe('0.0001'),
      BcdNullableDe('999.9999'));
    base.FatorR := BooleanNullable.Create(True);
    criada := Inserir(base);
  finally
    base.Free();
  end;

  try
    criada.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1.23456'),
      BcdNullableDe('2.34567'));

    atualizada := Atualizar(criada);
    try
      Assert.IsTrue(atualizada.AnexoI.PCBS.IsEqualTo(BcdNullableDe('1.23456')));
      Assert.IsTrue(atualizada.AnexoI.PIBS.IsEqualTo(BcdNullableDe('2.34567')));
      Assert.IsTrue(atualizada.AnexoII.PCBS.IsEqualTo(BcdNullableDe('0.0001')));
      Assert.IsTrue(atualizada.AnexoII.PIBS.IsEqualTo(BcdNullableDe('999.9999')));
      Assert.IsFalse(atualizada.FatorR.IsNull);
      Assert.IsTrue(atualizada.FatorR.Value);
    finally
      atualizada.Free();
    end;

    lida := FRepo.ObterPorId(criada.Id, FEmpresaId);
    try
      Assert.IsNotNull(lida);
      Assert.IsTrue(lida.AnexoI.PCBS.IsEqualTo(BcdNullableDe('1.23456')));
      Assert.IsTrue(lida.AnexoI.PIBS.IsEqualTo(BcdNullableDe('2.34567')));
      Assert.IsTrue(lida.AnexoII.PCBS.IsEqualTo(BcdNullableDe('0.0001')));
      Assert.IsTrue(lida.AnexoII.PIBS.IsEqualTo(BcdNullableDe('999.9999')));
    finally
      lida.Free();
    end;
  finally
    criada.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.DeveGravarELerLimitesDaColuna;
var
  base: AliquotasEfetivasSimplesEtd;
  criada: AliquotasEfetivasSimplesEtd;
  lida: AliquotasEfetivasSimplesEtd;
begin
  base := NovaLinha(FEmpresaId, PERIODO_A);
  try
    base.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('0.00001'),
      BcdNullableDe('999.99999'));
    base.AnexoII := ParAliquotasSimples.Create(BcdNullableDe('0'),
      BcdNullable.NullInstance());
    base.AnexoIII := ParAliquotasSimples.Create(BcdNullableDe('0.12345678'),
      BcdNullable.NullInstance());
    criada := Inserir(base);
  finally
    base.Free();
  end;

  try
    lida := FRepo.ObterPorId(criada.Id, FEmpresaId);
    try
      Assert.IsNotNull(lida);
      Assert.IsTrue(lida.AnexoI.PCBS.IsEqualTo(BcdNullableDe('0.00001')));
      Assert.IsTrue(lida.AnexoI.PIBS.IsEqualTo(BcdNullableDe('999.99999')));
      Assert.IsTrue(lida.AnexoII.PCBS.HasValue, 'zero deve voltar presente');
      Assert.IsTrue(lida.AnexoII.PCBS.IsEqualTo(BcdNullableDe('0')));
      Assert.IsTrue(lida.AnexoII.PIBS.IsNull, 'ausente deve voltar nulo');
      Assert.IsTrue(lida.AnexoIII.PCBS.IsEqualTo(BcdNullableDe('0.12345678')),
        'mede a fidelidade de persistencia de oito casas decimais pelo repositorio; ' +
        'nao e caso de negocio (o dominio aceita 5 casas)');
    finally
      lida.Free();
    end;
  finally
    criada.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.DeveLerFatorRTriEstado;
var
  base: AliquotasEfetivasSimplesEtd;
  criada: AliquotasEfetivasSimplesEtd;
  lida: AliquotasEfetivasSimplesEtd;
begin
  base := NovaLinha(FEmpresaId, PERIODO_A);
  try
    base.FatorR := BooleanNullable.NullInstance();
    criada := Inserir(base);
  finally
    base.Free();
  end;
  criada.Free();

  base := NovaLinha(FEmpresaId, PERIODO_B);
  try
    base.FatorR := BooleanNullable.Create(True);
    criada := Inserir(base);
  finally
    base.Free();
  end;
  criada.Free();

  base := NovaLinha(FEmpresaId, PERIODO_C);
  try
    base.FatorR := BooleanNullable.Create(False);
    criada := Inserir(base);
  finally
    base.Free();
  end;
  criada.Free();

  lida := FRepo.ObterPorPeriodo(FEmpresaId, PERIODO_A);
  try
    Assert.IsTrue(lida.FatorR.IsNull);
  finally
    lida.Free();
  end;

  lida := FRepo.ObterPorPeriodo(FEmpresaId, PERIODO_B);
  try
    Assert.IsTrue(lida.FatorR.Value);
  finally
    lida.Free();
  end;

  lida := FRepo.ObterPorPeriodo(FEmpresaId, PERIODO_C);
  try
    Assert.IsFalse(lida.FatorR.IsNull);
    Assert.IsFalse(lida.FatorR.Value);
  finally
    lida.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.DeveRestringirLeituraAEmpresa;
var
  base: AliquotasEfetivasSimplesEtd;
  criada: AliquotasEfetivasSimplesEtd;
  propria: AliquotasEfetivasSimplesEtd;
begin
  base := NovaLinha(FEmpresaId, PERIODO_A);
  try
    criada := Inserir(base);
  finally
    base.Free();
  end;

  try
    Assert.IsNull(FRepo.ObterPorId(criada.Id, FOutraEmpresaId));
    Assert.IsNull(FRepo.ObterPorPeriodo(FOutraEmpresaId, PERIODO_A));
    propria := FRepo.ObterPorPeriodo(FEmpresaId, PERIODO_A);
    try
      Assert.IsNotNull(propria);
    finally
      propria.Free();
    end;
  finally
    criada.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.DeveAtualizarLinhaSemAlterarPeriodo;
var
  base: AliquotasEfetivasSimplesEtd;
  criada: AliquotasEfetivasSimplesEtd;
  atualizada: AliquotasEfetivasSimplesEtd;
  lida: AliquotasEfetivasSimplesEtd;
begin
  base := NovaLinha(FEmpresaId, PERIODO_A);
  try
    base.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1'),
      BcdNullable.NullInstance());
    criada := Inserir(base);
  finally
    base.Free();
  end;

  try
    criada.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('3.5'),
      BcdNullableDe('4.5'));
    criada.FatorR := BooleanNullable.Create(False);
    criada.Periodo := PERIODO_B;

    atualizada := Atualizar(criada);
    try
      Assert.AreEqual(PERIODO_A, atualizada.Periodo, 'o periodo nao pode ser alterado');
      Assert.IsTrue(atualizada.AnexoI.PCBS.IsEqualTo(BcdNullableDe('3.5')));
      Assert.IsTrue(atualizada.AnexoI.PIBS.IsEqualTo(BcdNullableDe('4.5')));
      Assert.IsFalse(atualizada.FatorR.IsNull);
      Assert.IsFalse(atualizada.FatorR.Value);
    finally
      atualizada.Free();
    end;

    lida := FRepo.ObterPorId(criada.Id, FEmpresaId);
    try
      Assert.AreEqual(PERIODO_A, lida.Periodo);
      Assert.IsTrue(lida.AnexoI.PCBS.IsEqualTo(BcdNullableDe('3.5')));
    finally
      lida.Free();
    end;
  finally
    criada.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.DeveExcluirComIsolamentoPorEmpresa;
var
  base: AliquotasEfetivasSimplesEtd;
  criada: AliquotasEfetivasSimplesEtd;
  existente: AliquotasEfetivasSimplesEtd;
  transacao: ITransaction;
begin
  base := NovaLinha(FEmpresaId, PERIODO_A);
  try
    criada := Inserir(base);
  finally
    base.Free();
  end;

  try
    transacao := FConnection.BeginTransaction();
    try
      try
        Assert.IsFalse(FRepo.Excluir(criada.Id, FOutraEmpresaId), 'outra empresa nao exclui a linha');
        transacao.Commit();
      except
        transacao.Rollback();
        raise;
      end;
    finally
      transacao.Free();
    end;

    existente := FRepo.ObterPorId(criada.Id, FEmpresaId);
    try
      Assert.IsNotNull(existente, 'linha preservada');
    finally
      existente.Free();
    end;

    transacao := FConnection.BeginTransaction();
    try
      try
        Assert.IsTrue(FRepo.Excluir(criada.Id, FEmpresaId), 'exclusao da propria empresa');
        Assert.IsFalse(FRepo.Excluir(criada.Id, FEmpresaId), 'linha ja excluida');
        transacao.Commit();
      except
        transacao.Rollback();
        raise;
      end;
    finally
      transacao.Free();
    end;

    Assert.IsNull(FRepo.ObterPorId(criada.Id, FEmpresaId));
  finally
    criada.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.DeveRejeitarPeriodoDuplicadoNaEmpresa;
var
  base: AliquotasEfetivasSimplesEtd;
  criada: AliquotasEfetivasSimplesEtd;
  codigo: Integer;
  mensagem: string;
begin
  base := NovaLinha(FEmpresaId, PERIODO_A);
  try
    criada := Inserir(base);
  finally
    base.Free();
  end;

  try
    base := NovaLinha(FEmpresaId, PERIODO_A);
    try
      Assert.IsTrue(ViolacaoAoInserir(base, codigo, mensagem),
        'UNQ_ALIQ_EFET_SIMPLES_EMP_PER deve rejeitar o mesmo periodo');
      Assert.IsTrue(EhViolacaoDeUnicidade(codigo),
        'codigo nativo de unicidade esperado; recebido ' + IntToStr(codigo) + ': ' + mensagem);
      Assert.IsTrue(Pos('UNQ_ALIQ_EFET_SIMPLES_EMP_PER', mensagem) > 0,
        'a violacao deve citar UNQ_ALIQ_EFET_SIMPLES_EMP_PER: ' + mensagem);
    finally
      base.Free();
    end;
  finally
    criada.Free();
  end;
end;

procedure TTestAliquotasEfetivasSimplesRepository.DeveRejeitarValorNegativoNoCheck;
var
  base: AliquotasEfetivasSimplesEtd;
  codigo: Integer;
  mensagem: string;
begin
  base := NovaLinha(FEmpresaId, PERIODO_A);
  try
    base.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('-0.0001'),
      BcdNullable.NullInstance());

    Assert.IsTrue(ViolacaoAoInserir(base, codigo, mensagem),
      'CK_ALIQ_EFET_SIMPLES_FAIXA deve rejeitar valor negativo');
    Assert.AreEqual(VIOLACAO_CHECK, codigo, 'codigo nativo do CHECK; mensagem: ' + mensagem);
    Assert.IsTrue(Pos('CK_ALIQ_EFET_SIMPLES_FAIXA', mensagem) > 0,
      'a violacao deve citar CK_ALIQ_EFET_SIMPLES_FAIXA: ' + mensagem);
  finally
    base.Free();
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAliquotasEfetivasSimplesRepository);

end.
