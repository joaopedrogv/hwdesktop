unit Test_SalvarRegraFiscalIsUseCase;

interface

uses
  DUnitX.TestFramework,
  RegraFiscalIsEtdUnit,
  CreateEntityUseCaseOutputUnit,
  SalvarRegraFiscalIsUseCaseUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit,
  StubRegrasFiscaisIsRepositoryUnit,
  StubClassificacaoTributariaRepositoryUnit;

type
  [TestFixture]
  TTestSalvarRegraFiscalIsUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FRepo: TRegrasFiscaisIsRepositoryStub;
    FClassificacaoRepo: TClassificacaoTributariaRepositoryStub;
    FUseCase: SalvarRegraFiscalIsUseCase;
    function CriarRegra(const AId: string): RegraFiscalIsEtd;
    function Executar(const ARegra: RegraFiscalIsEtd): CreateEntityUseCaseOutPut;
    function MensagemDoCampo(const ASaida: CreateEntityUseCaseOutPut; const ACampo: string): string;
    function PossuiErroNoCampo(const ASaida: CreateEntityUseCaseOutPut; const ACampo: string): Boolean;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveChamarPostParaRegraNova;

    [Test]
    procedure DeveChamarPutParaRegraExistente;

    [Test]
    procedure DeveSalvarRegraSemEmpresas;

    [Test]
    procedure DeveConsultarCatalogoDoImpostoSeletivoNaDataDeInicio;

    [Test]
    procedure DeveRejeitarClassificacaoNaoEncontrada;

    [Test]
    procedure DeveRejeitarClassificacaoSemInstancia;

    [Test]
    procedure DeveRejeitarDescricaoVazia;

    [Test]
    procedure DeveRejeitarDescricaoCurta;

    [Test]
    procedure DeveRejeitarCClassTribComTamanhoDiferenteDeSeis;

    [Test]
    procedure DeveRejeitarFimVigenciaMenorQueInicio;

    [Test]
    procedure DeveConfirmarTransacaoAoSalvar;

    [Test]
    procedure DeveDesfazerTransacaoQuandoPutFalhar;
  end;

implementation

uses
  SysUtils,
  TipoComunsUnit,
  DateAndTimeNullableUnit,
  StatusRegistroEnumUnit,
  TipoTributoEnumUnit,
  ClassificacaoTributariaModelUnit;

const
  DESCRICAO_VALIDA = 'Regra IS de teste';
  CCLASS_TRIB_VALIDO = '000001';
  MENSAGEM_CLASSIFICACAO_NAO_ENCONTRADA =
    'Classificação tributária não encontrada no catálogo do Imposto Seletivo para a data de início de vigência.';

function TTestSalvarRegraFiscalIsUseCase.CriarRegra(const AId: string): RegraFiscalIsEtd;
var
  EmpresasId: TArrayInteger;
begin
  SetLength(EmpresasId, 0);

  Result := RegraFiscalIsEtd.Create(
    AId,
    DESCRICAO_VALIDA,
    CCLASS_TRIB_VALIDO,
    EncodeDate(2026, 1, 1),
    DateNullable.NullInstance(),
    Now(),
    Now(),
    saAtivo,
    EmpresasId
  );
end;

function TTestSalvarRegraFiscalIsUseCase.Executar(
  const ARegra: RegraFiscalIsEtd): CreateEntityUseCaseOutPut;
begin
  try
    Result := FUseCase.Executar(ARegra);
  finally
    // O stub devolve uma copia; o caso de uso nao assume a posse da entrada.
    ARegra.Free;
  end;
end;

function TTestSalvarRegraFiscalIsUseCase.MensagemDoCampo(
  const ASaida: CreateEntityUseCaseOutPut; const ACampo: string): string;
var
  I: Integer;
begin
  Result := '';

  for I := 0 to High(ASaida.Validation.Validations) do
    if ASaida.Validation.Validations[I].FieldName = ACampo then
      Exit(ASaida.Validation.Validations[I].GetMessage());
end;

function TTestSalvarRegraFiscalIsUseCase.PossuiErroNoCampo(
  const ASaida: CreateEntityUseCaseOutPut; const ACampo: string): Boolean;
var
  I: Integer;
begin
  Result := False;

  for I := 0 to High(ASaida.Validation.Validations) do
    if ASaida.Validation.Validations[I].FieldName = ACampo then
      Exit(True);
end;

{ TTestSalvarRegraFiscalIsUseCase }

procedure TTestSalvarRegraFiscalIsUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FRepo := TRegrasFiscaisIsRepositoryStub.Create;
  FClassificacaoRepo := TClassificacaoTributariaRepositoryStub.Create;
  FClassificacaoRepo.Classificacao := ClassificacaoTributariaModel.Create(
    1, CCLASS_TRIB_VALIDO, 'Nomenclatura IS', '01'
  );
  FUseCase := SalvarRegraFiscalIsUseCase.Create(FConnection, FRepo, FClassificacaoRepo);
end;

procedure TTestSalvarRegraFiscalIsUseCase.TearDown;
begin
  FUseCase.Free;
  FClassificacaoRepo.Free;
  FRepo.Free;
  FConnection.Free;
  FTransactionState.Free;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveChamarPostParaRegraNova;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  Saida := Executar(CriarRegra(''));
  try
    Assert.IsNotNull(Saida.OutputObj);
    Assert.IsTrue(FRepo.PostChamado);
    Assert.IsFalse(FRepo.PutChamado);
    Assert.AreEqual(DESCRICAO_VALIDA, RegraFiscalIsEtd(Saida.OutputObj).Descricao);
    Assert.AreEqual(CCLASS_TRIB_VALIDO, RegraFiscalIsEtd(Saida.OutputObj).CClassTrib);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveChamarPutParaRegraExistente;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  Saida := Executar(CriarRegra('REGRA-EXISTENTE'));
  try
    Assert.IsNotNull(Saida.OutputObj);
    Assert.IsTrue(FRepo.PutChamado);
    Assert.IsFalse(FRepo.PostChamado);
    Assert.AreEqual('REGRA-EXISTENTE', RegraFiscalIsEtd(Saida.OutputObj).Id);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveSalvarRegraSemEmpresas;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  Saida := Executar(CriarRegra(''));
  try
    Assert.IsNotNull(Saida.OutputObj);
    Assert.AreEqual(0, Length(RegraFiscalIsEtd(Saida.OutputObj).EmpresasId));
    Assert.IsTrue(FRepo.PostChamado);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveConsultarCatalogoDoImpostoSeletivoNaDataDeInicio;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  Saida := Executar(CriarRegra(''));
  try
    Assert.IsNotNull(Saida.OutputObj);
    Assert.AreEqual(1, FClassificacaoRepo.Chamadas);
    Assert.AreEqual(CCLASS_TRIB_VALIDO, FClassificacaoRepo.UltimoCClassTrib);
    Assert.IsTrue(FClassificacaoRepo.UltimoTipoTributo = tbtIS);
    Assert.IsTrue(FClassificacaoRepo.UltimaData = EncodeDate(2026, 1, 1));
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveRejeitarClassificacaoNaoEncontrada;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  FClassificacaoRepo.Classificacao := ClassificacaoTributariaModel.NullInstance();

  Saida := Executar(CriarRegra(''));
  try
    Assert.IsNull(Saida.OutputObj);
    Assert.AreEqual(MENSAGEM_CLASSIFICACAO_NAO_ENCONTRADA, MensagemDoCampo(Saida, 'CClassTrib'));
    Assert.IsFalse(FRepo.PostChamado);
    Assert.IsFalse(FRepo.PutChamado);
    Assert.IsFalse(FConnection.BeginTransactionCalled);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveRejeitarClassificacaoSemInstancia;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  FClassificacaoRepo.Classificacao := Default(ClassificacaoTributariaModel);

  Saida := Executar(CriarRegra(''));
  try
    Assert.IsNull(Saida.OutputObj);
    Assert.AreEqual(MENSAGEM_CLASSIFICACAO_NAO_ENCONTRADA, MensagemDoCampo(Saida, 'CClassTrib'));
    Assert.IsFalse(FRepo.PostChamado);
    Assert.IsFalse(FRepo.PutChamado);
    Assert.IsFalse(FConnection.BeginTransactionCalled);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveRejeitarDescricaoVazia;
var
  Regra: RegraFiscalIsEtd;
  Saida: CreateEntityUseCaseOutPut;
begin
  Regra := CriarRegra('');
  Regra.Descricao := '';

  Saida := Executar(Regra);
  try
    Assert.IsNull(Saida.OutputObj);
    Assert.IsTrue(PossuiErroNoCampo(Saida, 'Descricao'));
    Assert.IsFalse(FRepo.PostChamado);
    Assert.IsFalse(FRepo.PutChamado);
    Assert.IsFalse(FConnection.BeginTransactionCalled);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveRejeitarDescricaoCurta;
var
  Regra: RegraFiscalIsEtd;
  Saida: CreateEntityUseCaseOutPut;
begin
  Regra := CriarRegra('');
  Regra.Descricao := 'A';

  Saida := Executar(Regra);
  try
    Assert.IsNull(Saida.OutputObj);
    Assert.IsTrue(PossuiErroNoCampo(Saida, 'Descricao'));
    Assert.IsFalse(FRepo.PostChamado);
    Assert.IsFalse(FRepo.PutChamado);
    Assert.IsFalse(FConnection.BeginTransactionCalled);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveRejeitarCClassTribComTamanhoDiferenteDeSeis;
var
  Regra: RegraFiscalIsEtd;
  Saida: CreateEntityUseCaseOutPut;
begin
  Regra := CriarRegra('');
  Regra.CClassTrib := '00001';

  Saida := Executar(Regra);
  try
    Assert.IsNull(Saida.OutputObj);
    Assert.IsTrue(PossuiErroNoCampo(Saida, 'CClassTrib'));
    Assert.IsFalse(FRepo.PostChamado);
    Assert.IsFalse(FRepo.PutChamado);
    Assert.IsFalse(FConnection.BeginTransactionCalled);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveRejeitarFimVigenciaMenorQueInicio;
var
  Regra: RegraFiscalIsEtd;
  Saida: CreateEntityUseCaseOutPut;
begin
  Regra := CriarRegra('');
  Regra.FimVigencia := DateNullable.Create(EncodeDate(2025, 12, 31));

  Saida := Executar(Regra);
  try
    Assert.IsNull(Saida.OutputObj);
    Assert.IsTrue(PossuiErroNoCampo(Saida, 'FimVigencia'));
    Assert.IsFalse(FRepo.PostChamado);
    Assert.IsFalse(FRepo.PutChamado);
    Assert.IsFalse(FConnection.BeginTransactionCalled);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveConfirmarTransacaoAoSalvar;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  Saida := Executar(CriarRegra(''));
  try
    Assert.IsNotNull(Saida.OutputObj);
    Assert.IsTrue(FConnection.BeginTransactionCalled);
    Assert.AreEqual(1, FTransactionState.Ocorrencias('BeginTransaction'));
    Assert.AreEqual(1, FTransactionState.Ocorrencias('Commit'));
    Assert.AreEqual(1, FTransactionState.Ocorrencias('FreeTransaction'));
    Assert.IsTrue(FTransactionState.IndiceDe('BeginTransaction') < FTransactionState.IndiceDe('Commit'));
    Assert.IsTrue(FTransactionState.IndiceDe('Commit') < FTransactionState.IndiceDe('FreeTransaction'));
    Assert.IsFalse(FTransactionState.RollbackCalled);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarRegraFiscalIsUseCase.DeveDesfazerTransacaoQuandoPutFalhar;
var
  Regra: RegraFiscalIsEtd;
begin
  FRepo.FalharNoPut := True;

  Regra := CriarRegra('REGRA-EXISTENTE');
  try
    Assert.WillRaise(
      procedure
      begin
        FUseCase.Executar(Regra);
      end,
      Exception
    );
  finally
    Regra.Free;
  end;

  // A excecao sobe sem saida confirmada: a transacao desfaz e e liberada.
  Assert.IsTrue(FRepo.PutChamado);
  Assert.IsFalse(FRepo.PostChamado);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSalvarRegraFiscalIsUseCase);

end.
