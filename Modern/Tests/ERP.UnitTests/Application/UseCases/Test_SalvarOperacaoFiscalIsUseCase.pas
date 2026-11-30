unit Test_SalvarOperacaoFiscalIsUseCase;

interface

uses
  DUnitX.TestFramework,
  OperacaoFiscalIsEtdUnit,
  OperacaoFiscalIbsCbsCondicaoEtdUnit,
  CreateEntityUseCaseOutputUnit,
  SalvarOperacaoFiscalIsUseCaseUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit,
  StubOperacoesFiscaisIsRepositoryUnit,
  StubRegrasFiscaisIsRepositoryUnit,
  StubGruposFiscaisRepositoryUnit;

type
  [TestFixture]
  TTestSalvarOperacaoFiscalIsUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FOperacoesRepo: TOperacoesFiscaisIsRepositoryStub;
    FRegrasRepo: TRegrasFiscaisIsRepositoryStub;
    FGruposRepo: TGruposFiscaisRepositoryStub;
    FUseCase: SalvarOperacaoFiscalIsUseCase;
    function CriarOperacao(const AId: string): OperacaoFiscalIsEtd;
    function Executar(const AOperacao: OperacaoFiscalIsEtd): CreateEntityUseCaseOutPut;
    procedure ConfigurarGrupo(ATipoTributo: Integer);
    procedure AssertRejeitadaSemGravar(const ASaida: CreateEntityUseCaseOutPut;
      const ACampo: string);
    function MensagemDoCampo(const ASaida: CreateEntityUseCaseOutPut; const ACampo: string): string;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveSalvarOperacaoComGrupoDoImpostoSeletivo;

    [Test]
    procedure DeveSalvarOperacaoPadraoSemConsultarGrupo;

    [Test]
    procedure DeveChamarPutParaOperacaoExistente;

    [Test]
    procedure DeveRejeitarRegraQueNaoExisteNoCadastroDeIs;

    [Test]
    procedure DeveRejeitarGrupoDeOutroTributo;

    [Test]
    procedure DeveRejeitarGrupoInexistente;

    [Test]
    procedure DeveRejeitarOperacaoSemEmpresa;

    [Test]
    procedure DeveRejeitarOperacaoInternaVazia;

    [Test]
    procedure DeveRejeitarFimVigenciaMenorQueInicio;

    [Test]
    procedure DeveManterCondicoesNormalizadasIncluindoUniversal;

    [Test]
    procedure DeveRejeitarValorDeCondicaoForaDoDominio;

    [Test]
    procedure DeveRejeitarAtributoDeCondicaoDuplicado;

    [Test]
    procedure DeveRegistrarAtributosNoMetadata;

    [Test]
    procedure DeveConfirmarTransacaoAoSalvar;

    [Test]
    procedure DeveDesfazerTransacaoQuandoPostFalhar;

    [Test]
    procedure DeveDesfazerTransacaoQuandoPutFalhar;
  end;

implementation

uses
  SysUtils,
  TipoComunsUnit,
  StringNullableUnit,
  DateAndTimeNullableUnit,
  StatusRegistroEnumUnit,
  TipoTributoFiscalEnumUnit,
  EntityMetadataUnit,
  RegraFiscalIsEtdUnit,
  GrupoFiscalEtdUnit,
  OperacaoFiscalIsMetadataUnit;

const
  OPERACAO_INTERNA_ID = 'OP-TESTE';
  REGRA_FISCAL_ID = 'REGRA-IS';
  GRUPO_FISCAL_ID = 'GRUPO-TESTE';
  MENSAGEM_REGRA = 'Regra Fiscal não encontrada no cadastro do Imposto Seletivo.';
  MENSAGEM_GRUPO = 'Grupo Fiscal não pertence ao tributo Imposto Seletivo.';
  MENSAGEM_EMPRESA = 'Selecione ao menos uma empresa.';

function Condicao(const AAtributo: OperacaoFiscalIbsCbsCondicaoAtributo;
  const AValores: array of Integer): OperacaoFiscalIbsCbsCondicaoEtd;
var
  Valores: TArrayInteger;
  I: Integer;
begin
  SetLength(Valores, Length(AValores));
  for I := 0 to High(AValores) do
    Valores[I] := AValores[I];

  Result := OperacaoFiscalIbsCbsCondicaoEtd.Create(AAtributo, Valores);
end;

function Condicoes(const AItens: array of OperacaoFiscalIbsCbsCondicaoEtd):
  OperacaoFiscalIbsCbsCondicaoEtdArray;
var
  I: Integer;
begin
  SetLength(Result, Length(AItens));
  for I := 0 to High(AItens) do
    Result[I] := AItens[I];
end;

function CriarRegraExistente: RegraFiscalIsEtd;
var
  EmpresasId: TArrayInteger;
begin
  SetLength(EmpresasId, 0);

  Result := RegraFiscalIsEtd.Create(
    REGRA_FISCAL_ID, 'Regra IS', '000001', EncodeDate(2026, 1, 1),
    DateNullable.NullInstance(), Now(), Now(), saAtivo, EmpresasId
  );
end;

{ TTestSalvarOperacaoFiscalIsUseCase }

procedure TTestSalvarOperacaoFiscalIsUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FOperacoesRepo := TOperacoesFiscaisIsRepositoryStub.Create;
  FRegrasRepo := TRegrasFiscaisIsRepositoryStub.Create;
  FGruposRepo := TGruposFiscaisRepositoryStub.Create;

  FRegrasRepo.GetByIdRetorno := CriarRegraExistente;
  ConfigurarGrupo(Ord(tfIS));

  FUseCase := SalvarOperacaoFiscalIsUseCase.Create(
    FConnection, FOperacoesRepo, FRegrasRepo, FGruposRepo);
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.TearDown;
begin
  FUseCase.Free;
  FGruposRepo.Free;
  FRegrasRepo.Free;
  FOperacoesRepo.Free;
  FConnection.Free;
  FTransactionState.Free;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.ConfigurarGrupo(ATipoTributo: Integer);
var
  EmpresasId: TArrayInteger;
begin
  SetLength(EmpresasId, 0);

  FGruposRepo.GetByIdRetorno.Free;
  FGruposRepo.GetByIdRetorno := GrupoFiscalEtd.Create(
    GRUPO_FISCAL_ID, 1, 'Grupo de teste', TipoTributoFiscalEnum(ATipoTributo),
    Now(), Now(), saAtivo, False, StringNullable.NullInstance(), EmpresasId
  );
end;

function TTestSalvarOperacaoFiscalIsUseCase.CriarOperacao(
  const AId: string): OperacaoFiscalIsEtd;
var
  EmpresasId: TArrayInteger;
begin
  SetLength(EmpresasId, 1);
  EmpresasId[0] := 1;

  Result := OperacaoFiscalIsEtd.Create(
    AId,
    OPERACAO_INTERNA_ID,
    REGRA_FISCAL_ID,
    StringNullable.Create(GRUPO_FISCAL_ID),
    EncodeDate(2026, 1, 1),
    DateNullable.NullInstance(),
    Now(),
    Now(),
    saAtivo,
    EmpresasId
  );
end;

function TTestSalvarOperacaoFiscalIsUseCase.Executar(
  const AOperacao: OperacaoFiscalIsEtd): CreateEntityUseCaseOutPut;
begin
  try
    Result := FUseCase.Executar(AOperacao);
  finally
    // O stub devolve uma copia; o caso de uso nao assume a posse da entrada.
    AOperacao.Free;
  end;
end;

function TTestSalvarOperacaoFiscalIsUseCase.MensagemDoCampo(
  const ASaida: CreateEntityUseCaseOutPut; const ACampo: string): string;
var
  I: Integer;
begin
  Result := '';

  for I := 0 to High(ASaida.Validation.Validations) do
    if ASaida.Validation.Validations[I].FieldName = ACampo then
      Exit(ASaida.Validation.Validations[I].GetMessage());
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.AssertRejeitadaSemGravar(
  const ASaida: CreateEntityUseCaseOutPut; const ACampo: string);
var
  I: Integer;
  Encontrado: Boolean;
begin
  Assert.IsNull(ASaida.OutputObj);

  Encontrado := False;
  for I := 0 to High(ASaida.Validation.Validations) do
    if ASaida.Validation.Validations[I].FieldName = ACampo then
      Encontrado := True;

  Assert.IsTrue(Encontrado, 'Esperava erro no campo ' + ACampo);
  Assert.IsFalse(FOperacoesRepo.PostChamado);
  Assert.IsFalse(FOperacoesRepo.PutChamado);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveSalvarOperacaoComGrupoDoImpostoSeletivo;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  Saida := Executar(CriarOperacao(''));
  try
    Assert.IsNotNull(Saida.OutputObj);
    Assert.IsTrue(FOperacoesRepo.PostChamado);
    Assert.IsFalse(FOperacoesRepo.PutChamado);
    Assert.AreEqual(REGRA_FISCAL_ID, FRegrasRepo.UltimoGetById);
    Assert.AreEqual(GRUPO_FISCAL_ID, FGruposRepo.UltimoGetById);
    Assert.AreEqual(GRUPO_FISCAL_ID,
      OperacaoFiscalIsEtd(Saida.OutputObj).GrupoFiscalId.Value);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveSalvarOperacaoPadraoSemConsultarGrupo;
var
  Operacao: OperacaoFiscalIsEtd;
  Saida: CreateEntityUseCaseOutPut;
begin
  Operacao := CriarOperacao('');
  Operacao.GrupoFiscalId := StringNullable.NullInstance();

  Saida := Executar(Operacao);
  try
    Assert.IsNotNull(Saida.OutputObj);
    Assert.IsTrue(FOperacoesRepo.PostChamado);
    Assert.AreEqual('', FGruposRepo.UltimoGetById);
    Assert.IsTrue(OperacaoFiscalIsEtd(Saida.OutputObj).GrupoFiscalId.IsNull);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveChamarPutParaOperacaoExistente;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  Saida := Executar(CriarOperacao('OPERACAO-EXISTENTE'));
  try
    Assert.IsNotNull(Saida.OutputObj);
    Assert.IsTrue(FOperacoesRepo.PutChamado);
    Assert.IsFalse(FOperacoesRepo.PostChamado);
    Assert.AreEqual('OPERACAO-EXISTENTE', OperacaoFiscalIsEtd(Saida.OutputObj).Id);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveRejeitarRegraQueNaoExisteNoCadastroDeIs;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  FRegrasRepo.GetByIdRetorno.Free;
  FRegrasRepo.GetByIdRetorno := nil;

  Saida := Executar(CriarOperacao(''));
  try
    AssertRejeitadaSemGravar(Saida, 'RegraFiscalId');
    Assert.AreEqual(MENSAGEM_REGRA, MensagemDoCampo(Saida, 'RegraFiscalId'));
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveRejeitarGrupoDeOutroTributo;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  ConfigurarGrupo(Ord(tfIBSCBS));

  Saida := Executar(CriarOperacao(''));
  try
    AssertRejeitadaSemGravar(Saida, 'GrupoFiscalId');
    Assert.AreEqual(MENSAGEM_GRUPO, MensagemDoCampo(Saida, 'GrupoFiscalId'));
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveRejeitarGrupoInexistente;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  FGruposRepo.GetByIdRetorno.Free;
  FGruposRepo.GetByIdRetorno := nil;

  Saida := Executar(CriarOperacao(''));
  try
    AssertRejeitadaSemGravar(Saida, 'GrupoFiscalId');
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveRejeitarOperacaoSemEmpresa;
var
  Operacao: OperacaoFiscalIsEtd;
  EmpresasId: TArrayInteger;
  Saida: CreateEntityUseCaseOutPut;
begin
  SetLength(EmpresasId, 0);
  Operacao := CriarOperacao('');
  Operacao.EmpresasId := EmpresasId;

  Saida := Executar(Operacao);
  try
    AssertRejeitadaSemGravar(Saida, 'EmpresasId');
    Assert.AreEqual(MENSAGEM_EMPRESA, MensagemDoCampo(Saida, 'EmpresasId'));
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveRejeitarOperacaoInternaVazia;
var
  Operacao: OperacaoFiscalIsEtd;
  Saida: CreateEntityUseCaseOutPut;
begin
  Operacao := CriarOperacao('');
  Operacao.OperacaoInternaId := '';

  Saida := Executar(Operacao);
  try
    AssertRejeitadaSemGravar(Saida, 'OperacaoInternaId');
    Assert.IsFalse(FRegrasRepo.GetByIdChamado);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveRejeitarFimVigenciaMenorQueInicio;
var
  Operacao: OperacaoFiscalIsEtd;
  Saida: CreateEntityUseCaseOutPut;
begin
  Operacao := CriarOperacao('');
  Operacao.FimVigencia := DateNullable.Create(EncodeDate(2025, 12, 31));

  Saida := Executar(Operacao);
  try
    AssertRejeitadaSemGravar(Saida, 'FimVigencia');
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveManterCondicoesNormalizadasIncluindoUniversal;
var
  Operacao: OperacaoFiscalIsEtd;
  Resultado: OperacaoFiscalIsEtd;
  Saida: CreateEntityUseCaseOutPut;
begin
  Operacao := CriarOperacao('');
  Operacao.Condicoes := Condicoes([
    Condicao(ocaTipoEmissao, [2, 1, 1]),
    Condicao(ocaNaturezaEmissao, [2])
  ]);

  Saida := Executar(Operacao);
  try
    Assert.IsNotNull(Saida.OutputObj);

    Resultado := OperacaoFiscalIsEtd(Saida.OutputObj);

    Assert.AreEqual(2, Length(Resultado.Condicoes));
    Assert.IsTrue(Resultado.Condicoes[0].Atributo = ocaTipoEmissao);
    Assert.AreEqual(2, Length(Resultado.Condicoes[0].Valores));
    Assert.AreEqual(1, Resultado.Condicoes[0].Valores[0]);
    Assert.AreEqual(2, Resultado.Condicoes[0].Valores[1]);
    Assert.IsTrue(OperacaoFiscalIbsCbsCondicoes.EhUniversal(Resultado.Condicoes[0]));
    Assert.IsTrue(Resultado.Condicoes[1].Atributo = ocaNaturezaEmissao);
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveRejeitarValorDeCondicaoForaDoDominio;
var
  Operacao: OperacaoFiscalIsEtd;
  Saida: CreateEntityUseCaseOutPut;
begin
  Operacao := CriarOperacao('');
  Operacao.Condicoes := Condicoes([Condicao(ocaTipoEmissao, [7])]);

  Saida := Executar(Operacao);
  try
    AssertRejeitadaSemGravar(Saida, 'Condicoes');
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveRejeitarAtributoDeCondicaoDuplicado;
var
  Operacao: OperacaoFiscalIsEtd;
  Saida: CreateEntityUseCaseOutPut;
begin
  Operacao := CriarOperacao('');
  Operacao.Condicoes := Condicoes([
    Condicao(ocaTipoEmissao, [1]),
    Condicao(ocaTipoEmissao, [2])
  ]);

  Saida := Executar(Operacao);
  try
    AssertRejeitadaSemGravar(Saida, 'Condicoes');
  finally
    Saida.Free;
  end;
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveRegistrarAtributosNoMetadata;
var
  Metadata: EntityMetadata;
  Nome: string;
begin
  Metadata := TOperacaoFiscalIsMetadata.GetMetadata();

  Assert.IsTrue(Metadata.TryGetDisplayAttribute('Condicoes', Nome));
  Assert.IsTrue(Metadata.TryGetDisplayAttribute('EmpresasId', Nome));
  Assert.IsTrue(Metadata.TryGetDisplayAttribute('GrupoFiscalId', Nome));
  Assert.IsTrue(Metadata.TryGetDisplayColumn('GRUPO_FISCAL_ID', Nome));
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveConfirmarTransacaoAoSalvar;
var
  Saida: CreateEntityUseCaseOutPut;
begin
  Saida := Executar(CriarOperacao(''));
  try
    Assert.IsNotNull(Saida.OutputObj);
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

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveDesfazerTransacaoQuandoPostFalhar;
var
  Operacao: OperacaoFiscalIsEtd;
begin
  FOperacoesRepo.FalharNoPost := True;

  Operacao := CriarOperacao('');
  try
    Assert.WillRaise(
      procedure
      begin
        FUseCase.Executar(Operacao);
      end,
      Exception
    );
  finally
    Operacao.Free;
  end;

  Assert.IsTrue(FOperacoesRepo.PostChamado);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
end;

procedure TTestSalvarOperacaoFiscalIsUseCase.DeveDesfazerTransacaoQuandoPutFalhar;
var
  Operacao: OperacaoFiscalIsEtd;
begin
  FOperacoesRepo.FalharNoPut := True;

  Operacao := CriarOperacao('OPERACAO-EXISTENTE');
  try
    Assert.WillRaise(
      procedure
      begin
        FUseCase.Executar(Operacao);
      end,
      Exception
    );
  finally
    Operacao.Free;
  end;

  Assert.IsTrue(FOperacoesRepo.PutChamado);
  Assert.IsFalse(FOperacoesRepo.PostChamado);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSalvarOperacaoFiscalIsUseCase);

end.
