unit Test_ResolverRegraFiscalIsService;

interface

uses
  DUnitX.TestFramework,
  TipoComunsUnit,
  DFeTypesUnit,
  OperacaoFiscalIbsCbsCondicaoEtdUnit,
  OperacaoFiscalIsEtdUnit,
  RegraFiscalIsEtdUnit,
  ResolverRegraFiscalIsTypesUnit,
  IResolverRegraFiscalIsServiceUnit,
  StubOperacoesFiscaisIsRepositoryUnit,
  StubRegrasFiscaisIsRepositoryUnit;

type
  [TestFixture]
  TTestResolverRegraFiscalIsService = class
  private
    FOperacoesRepo: TOperacoesFiscaisIsRepositoryStub;
    FRegrasRepo: TRegrasFiscaisIsRepositoryStub;
    FService: IResolverRegraFiscalIsService;

    function CriarRegra(const Id, CClassTrib: string): RegraFiscalIsEtd;
    function CriarCandidato(const Id, RegraFiscalId, GrupoFiscalId: string;
      const Condicoes: array of OperacaoFiscalIbsCbsCondicaoEtd): OperacaoFiscalIsEtd;
    procedure AdicionarCandidato(const Id, RegraFiscalId, GrupoFiscalId: string;
      const Condicoes: array of OperacaoFiscalIbsCbsCondicaoEtd);
    procedure AdicionarRegraSimples(const Id, CClassTrib: string);

    function Executar(const TipoEmissao: TipoEmissaoOcorrencia;
      const Natureza: NaturezaEmissaoOcorrencia;
      TipoOrgaoPublico: TipoEnteGovEnum;
      const GrupoFiscalId: string = ''): ResolverRegraFiscalIsResult;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveRetornarNenhumaRegraSemCandidatos;

    [Test]
    procedure DevePreferirEscopoEspecifico;

    [Test]
    procedure DeveUsarPadraoQuandoEspecificoNaoAplicavel;

    [Test]
    procedure DeveEscolherHipoteseMaisRestritiva;

    [Test]
    procedure DeveDetectarConflitoEntreHipotesesIncomparaveis;

    [Test]
    procedure DeveRetornarPendenciaQuandoFatoDesconhecidoAlteraResposta;

    [Test]
    procedure DeveRetornarConfiguracaoInvalidaNoEscopoEspecifico;

    [Test]
    procedure DeveRetornarConfiguracaoInvalidaQuandoRegraAusente;

    [Test]
    procedure DeveIgnorarOperacaoInativaNaSelecao;

    [Test]
    procedure DeveIgnorarCandidatosDeOutroTributo;

    [Test]
    procedure DeveTratarMesmoCClassTribComoRedundante;

    [Test]
    procedure DeveAnalisarConfiguracao;

    [Test]
    procedure DeveRejeitarEntradaSomenteAnaliseNaDeterminacao;
  end;

implementation

uses
  SysUtils,
  StringNullableUnit,
  DateAndTimeNullableUnit,
  StatusRegistroEnumUnit,
  ResolverRegraFiscalIsServiceUnit,
  OperacaoFiscalIbsCbsEtdUnit,
  RegraFiscalIbsCbsEtdUnit,
  CurrencyNullableUnit,
  IntegerNullableUnit,
  StubOperacoesFiscaisIbsCbsRepositoryUnit,
  StubRegrasFiscaisIbsCbsRepositoryUnit;

const
  OP_INTERNA_ID = 'OP-1';
  EMPRESA_ID = 1;

function CriarCondicao(const Atributo: OperacaoFiscalIbsCbsCondicaoAtributo;
  const Valores: array of Integer): OperacaoFiscalIbsCbsCondicaoEtd;
var
  lista: TArrayInteger;
  i: Integer;
begin
  SetLength(lista, Length(Valores));
  for i := 0 to High(Valores) do
    lista[i] := Valores[i];
  Result := OperacaoFiscalIbsCbsCondicaoEtd.Create(Atributo, lista);
end;

function MensagensContem(const Analise: ResolverRegraFiscalIsAnalise;
  const Trecho: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to High(Analise.Mensagens) do
    if Pos(LowerCase(Trecho), LowerCase(Analise.Mensagens[i])) > 0 then
    begin
      Result := True;
      Exit;
    end;
end;

function ApontamentosContemTipo(const Analise: ResolverRegraFiscalIsAnalise;
  Tipo: ResolverRegraFiscalIsApontamentoTipo): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to High(Analise.Apontamentos) do
    if Analise.Apontamentos[i].Tipo = Tipo then
    begin
      Result := True;
      Exit;
    end;
end;

{ TTestResolverRegraFiscalIsService }

procedure TTestResolverRegraFiscalIsService.Setup;
begin
  FOperacoesRepo := TOperacoesFiscaisIsRepositoryStub.Create;
  FRegrasRepo := TRegrasFiscaisIsRepositoryStub.Create;
  FService := ResolverRegraFiscalIsService.Create(FOperacoesRepo, FRegrasRepo);
end;

procedure TTestResolverRegraFiscalIsService.TearDown;
begin
  // Liberar a interface antes dos repositorios que ela referencia.
  FService := nil;
  FOperacoesRepo.Free;
  FRegrasRepo.Free;
end;

function TTestResolverRegraFiscalIsService.CriarRegra(
  const Id, CClassTrib: string): RegraFiscalIsEtd;
var
  EmpresasId: TArrayInteger;
begin
  SetLength(EmpresasId, 0);

  Result := RegraFiscalIsEtd.Create(
    Id,
    'Regra ' + Id,
    CClassTrib,
    EncodeDate(2024, 1, 1),
    DateNullable.NullInstance(),
    EncodeDate(2024, 1, 1),
    EncodeDate(2024, 1, 1),
    saAtivo,
    EmpresasId);
end;

function TTestResolverRegraFiscalIsService.CriarCandidato(
  const Id, RegraFiscalId, GrupoFiscalId: string;
  const Condicoes: array of OperacaoFiscalIbsCbsCondicaoEtd): OperacaoFiscalIsEtd;
var
  grupo: StringNullable;
  lista: OperacaoFiscalIbsCbsCondicaoEtdArray;
  i: Integer;
begin
  if Trim(GrupoFiscalId) = '' then
    grupo := StringNullable.NullInstance()
  else
    grupo := StringNullable.Create(GrupoFiscalId);

  Result := OperacaoFiscalIsEtd.Create(
    Id,
    OP_INTERNA_ID,
    RegraFiscalId,
    grupo,
    EncodeDate(2024, 1, 1),
    DateNullable.NullInstance(),
    EncodeDate(2024, 1, 1),
    EncodeDate(2024, 1, 1),
    saAtivo,
    nil);

  // A descricao de operacao interna padrao do fixture reproduz o rotulo
  // utilizado nas mensagens reais, sem depender do GUID do vinculo.
  Result.OperacaoInternaDescricao := Id;

  SetLength(lista, Length(Condicoes));
  for i := 0 to High(Condicoes) do
    lista[i] := Condicoes[i];
  Result.Condicoes := lista;
end;

procedure TTestResolverRegraFiscalIsService.AdicionarCandidato(
  const Id, RegraFiscalId, GrupoFiscalId: string;
  const Condicoes: array of OperacaoFiscalIbsCbsCondicaoEtd);
begin
  FOperacoesRepo.AdicionarCandidato(
    CriarCandidato(Id, RegraFiscalId, GrupoFiscalId, Condicoes));
end;

procedure TTestResolverRegraFiscalIsService.AdicionarRegraSimples(
  const Id, CClassTrib: string);
begin
  FRegrasRepo.AdicionarRegra(CriarRegra(Id, CClassTrib));
end;

function TTestResolverRegraFiscalIsService.Executar(
  const TipoEmissao: TipoEmissaoOcorrencia;
  const Natureza: NaturezaEmissaoOcorrencia;
  TipoOrgaoPublico: TipoEnteGovEnum;
  const GrupoFiscalId: string): ResolverRegraFiscalIsResult;
begin
  Result := FService.Executar(ResolverRegraFiscalIsInput.Create(
    OP_INTERNA_ID, GrupoFiscalId, EMPRESA_ID, EncodeDate(2026, 1, 1),
    TipoEmissao, Natureza, TipoOrgaoPublico));
end;

procedure TTestResolverRegraFiscalIsService.DeveRetornarNenhumaRegraSemCandidatos;
var
  resultado: ResolverRegraFiscalIsResult;
begin
  resultado := Executar(
    TipoEmissaoOcorrencia.Conhecido(tecPropria),
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvNenhum);
  try
    Assert.IsTrue(resultado.Status = rrIsNenhumaRegra);
    Assert.IsTrue(resultado.RegraFiscal = nil);
    Assert.AreEqual(0, Length(resultado.AtributosPendentes));
  finally
    resultado.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DevePreferirEscopoEspecifico;
var
  resultado: ResolverRegraFiscalIsResult;
begin
  AdicionarRegraSimples('R1', '000001');
  AdicionarRegraSimples('R2', '000002');
  AdicionarCandidato('ESPECIFICO', 'R1', 'G1', []);
  AdicionarCandidato('PADRAO', 'R2', '', []);

  resultado := Executar(
    TipoEmissaoOcorrencia.Conhecido(tecPropria),
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvNenhum);
  try
    Assert.IsTrue(resultado.Status = rrIsDeterminado);
    Assert.IsTrue(Assigned(resultado.RegraFiscal));
    Assert.AreEqual('R1', resultado.RegraFiscal.Id,
      'o vinculo especifico prevalece; R2 pertence ao padrao');
    Assert.AreEqual('000001', resultado.RegraFiscal.CClassTrib);
  finally
    resultado.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DeveUsarPadraoQuandoEspecificoNaoAplicavel;
var
  resultado: ResolverRegraFiscalIsResult;
begin
  AdicionarRegraSimples('R1', '000001');
  AdicionarRegraSimples('R2', '000002');
  AdicionarCandidato('ESPECIFICO', 'R1', 'G1',
    [CriarCondicao(ocaTipoEmissao, [2])]);
  AdicionarCandidato('PADRAO', 'R2', '', []);

  resultado := Executar(
    TipoEmissaoOcorrencia.Conhecido(tecPropria),
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvNenhum);
  try
    Assert.IsTrue(resultado.Status = rrIsDeterminado);
    Assert.IsTrue(Assigned(resultado.RegraFiscal));
    Assert.AreEqual('R2', resultado.RegraFiscal.Id,
      'o especifico nao aplicavel deve ser descartado e o padrao R2 usado');
  finally
    resultado.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DeveEscolherHipoteseMaisRestritiva;
var
  resultado: ResolverRegraFiscalIsResult;
begin
  AdicionarRegraSimples('R1', '000001');
  AdicionarRegraSimples('R2', '000002');
  AdicionarCandidato('BASE', 'R1', '', []);
  AdicionarCandidato('EXCECAO', 'R2', '',
    [CriarCondicao(ocaTipoOrgaoPublico, [1])]);

  resultado := Executar(
    TipoEmissaoOcorrencia.Conhecido(tecPropria),
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvUniao);
  try
    Assert.IsTrue(resultado.Status = rrIsDeterminado);
    Assert.AreEqual('R2', resultado.RegraFiscal.Id,
      'a hipotese mais restritiva deve prevalecer');
  finally
    resultado.Free;
  end;

  resultado := Executar(
    TipoEmissaoOcorrencia.Conhecido(tecPropria),
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvNenhum);
  try
    Assert.IsTrue(resultado.Status = rrIsDeterminado);
    Assert.AreEqual('R1', resultado.RegraFiscal.Id,
      'sem correspondencia da excecao, a base deve prevalecer');
  finally
    resultado.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DeveDetectarConflitoEntreHipotesesIncomparaveis;
var
  resultado: ResolverRegraFiscalIsResult;
begin
  AdicionarRegraSimples('R1', '000001');
  AdicionarRegraSimples('R2', '000002');
  AdicionarRegraSimples('R3', '000003');
  AdicionarCandidato('C1', 'R1', 'G1',
    [CriarCondicao(ocaTipoEmissao, [1])]);
  AdicionarCandidato('C2', 'R2', 'G1',
    [CriarCondicao(ocaNaturezaEmissao, [2])]);
  AdicionarCandidato('PADRAO', 'R3', '', []);

  resultado := Executar(
    TipoEmissaoOcorrencia.Conhecido(tecPropria),
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvNenhum, 'G1');
  try
    Assert.IsTrue(resultado.Status = rrIsConflito);
    Assert.IsTrue(resultado.RegraFiscal = nil);
    Assert.IsTrue(Pos('conflito', LowerCase(resultado.Mensagem)) > 0);
    Assert.IsTrue(Pos('R3', resultado.Mensagem) = 0,
      'o padrao aplicavel nao substitui o conflito do especifico');
  finally
    resultado.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DeveRetornarPendenciaQuandoFatoDesconhecidoAlteraResposta;
var
  resultado: ResolverRegraFiscalIsResult;
  pendentes: OperacaoFiscalIbsCbsCondicaoAtributoArray;
begin
  AdicionarRegraSimples('R1', '000001');
  AdicionarRegraSimples('R2', '000002');
  AdicionarRegraSimples('R3', '000003');
  AdicionarCandidato('BASE', 'R1', 'G1', []);
  AdicionarCandidato('EXCECAO', 'R2', 'G1',
    [CriarCondicao(ocaTipoEmissao, [1])]);
  AdicionarCandidato('PADRAO', 'R3', '', []);

  resultado := Executar(
    TipoEmissaoOcorrencia.Desconhecido,
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvNenhum, 'G1');
  try
    Assert.IsTrue(resultado.Status = rrIsInformacaoPendente,
      'a pendencia do especifico nao cai no padrao aplicavel');
    Assert.IsTrue(resultado.RegraFiscal = nil);
    pendentes := resultado.AtributosPendentes;
    Assert.AreEqual(1, Length(pendentes));
    Assert.IsTrue(pendentes[0] = ocaTipoEmissao);
  finally
    resultado.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DeveRetornarConfiguracaoInvalidaNoEscopoEspecifico;
var
  resultado: ResolverRegraFiscalIsResult;
begin
  AdicionarRegraSimples('R1', '000001');
  AdicionarRegraSimples('R2', '000002');
  AdicionarCandidato('VALIDO', 'R1', 'G1', []);
  AdicionarCandidato('INVALIDO', 'R1', 'G1',
    [CriarCondicao(ocaTipoEmissao, [])]);
  AdicionarCandidato('PADRAO', 'R2', '', []);

  resultado := Executar(
    TipoEmissaoOcorrencia.Conhecido(tecPropria),
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvNenhum, 'G1');
  try
    Assert.IsTrue(resultado.Status = rrIsConfiguracaoInvalida,
      'candidato invalido no escopo especifico sempre e relevante');
    Assert.IsTrue(Pos('INVALIDO', resultado.Mensagem) > 0);
  finally
    resultado.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DeveRetornarConfiguracaoInvalidaQuandoRegraAusente;
var
  resultado: ResolverRegraFiscalIsResult;
begin
  AdicionarCandidato('C1', 'R-AUSENTE', '', []);

  resultado := Executar(
    TipoEmissaoOcorrencia.Conhecido(tecPropria),
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvNenhum);
  try
    Assert.IsTrue(resultado.Status = rrIsConfiguracaoInvalida);
    Assert.IsTrue(Pos('nao encontrada', resultado.Mensagem) > 0);
  finally
    resultado.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DeveIgnorarOperacaoInativaNaSelecao;
var
  resultado: ResolverRegraFiscalIsResult;
  inativa: OperacaoFiscalIsEtd;
begin
  AdicionarRegraSimples('R1', '000001');
  AdicionarRegraSimples('R2', '000002');

  // O filtro de ATIVO pertence ao repositorio; o stub reproduz esse contrato
  // para que a lixeira nunca chegue como candidata ao servico.
  inativa := CriarCandidato('NA_LIXEIRA', 'R1', 'G1', []);
  inativa.Ativo := saLixeira;
  FOperacoesRepo.AdicionarCandidato(inativa);
  AdicionarCandidato('PADRAO', 'R2', '', []);

  resultado := Executar(
    TipoEmissaoOcorrencia.Conhecido(tecPropria),
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvNenhum);
  try
    Assert.IsTrue(resultado.Status = rrIsDeterminado);
    Assert.AreEqual('R2', resultado.RegraFiscal.Id,
      'a operacao na lixeira nao pode determinar o IS');
  finally
    resultado.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DeveIgnorarCandidatosDeOutroTributo;
var
  resultado: ResolverRegraFiscalIsResult;
  operacoesIbsCbs: TOperacoesFiscaisIbsCbsRepositoryStub;
  regrasIbsCbs: TRegrasFiscaisIbsCbsRepositoryStub;
begin
  operacoesIbsCbs := TOperacoesFiscaisIbsCbsRepositoryStub.Create;
  regrasIbsCbs := TRegrasFiscaisIbsCbsRepositoryStub.Create;
  try
    regrasIbsCbs.AdicionarRegra(RegraFiscalIbsCbsEtd.Create(
      'R-IBS', 'Regra IBS', '000001',
      CurrencyNullable.Create(0), CurrencyNullable.Create(0), CurrencyNullable.Create(0),
      IntegerNullable.Create(0), EncodeDate(2024, 1, 1), DateNullable.NullInstance(),
      EncodeDate(2024, 1, 1), EncodeDate(2024, 1, 1), saAtivo,
      StringNullable.NullInstance(), StringNullable.NullInstance(), nil));

    operacoesIbsCbs.AdicionarCandidato(OperacaoFiscalIbsCbsEtd.Create(
      'C-IBS', OP_INTERNA_ID, 'R-IBS', StringNullable.NullInstance(),
      EncodeDate(2024, 1, 1), DateNullable.NullInstance(),
      EncodeDate(2024, 1, 1), EncodeDate(2024, 1, 1), saAtivo, nil));

    resultado := Executar(
      TipoEmissaoOcorrencia.Conhecido(tecPropria),
      NaturezaEmissaoOcorrencia.Conhecido(necSaida),
      tgvNenhum);
    try
      Assert.IsTrue(resultado.Status = rrIsNenhumaRegra,
        'o resolvedor IS nao considera candidatos IBS/CBS');
      Assert.IsTrue(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
      Assert.IsFalse(operacoesIbsCbs.GetByOpInternaGrupoFiscalChamado,
        'a porta do outro tributo nao deve ser consultada');
    finally
      resultado.Free;
    end;
  finally
    regrasIbsCbs.Free;
    operacoesIbsCbs.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DeveTratarMesmoCClassTribComoRedundante;
var
  resultado: ResolverRegraFiscalIsResult;
begin
  // Regras distintas com o mesmo cClassTrib produzem a mesma resposta efetiva.
  AdicionarRegraSimples('R1', '000001');
  AdicionarRegraSimples('R2', '000001');
  AdicionarCandidato('C1', 'R1', '',
    [CriarCondicao(ocaTipoEmissao, [1])]);
  AdicionarCandidato('C2', 'R2', '',
    [CriarCondicao(ocaNaturezaEmissao, [2])]);

  resultado := Executar(
    TipoEmissaoOcorrencia.Conhecido(tecPropria),
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvNenhum);
  try
    Assert.IsTrue(resultado.Status = rrIsDeterminado,
      'mesmo cClassTrib e redundancia, nao conflito');
    Assert.IsTrue(Assigned(resultado.RegraFiscal));
    Assert.IsTrue(resultado.Redundante);
  finally
    resultado.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DeveAnalisarConfiguracao;
var
  analise: ResolverRegraFiscalIsAnalise;
begin
  AdicionarRegraSimples('R1', '000001');
  AdicionarRegraSimples('R2', '000001');
  AdicionarRegraSimples('R3', '000003');

  AdicionarCandidato('UNIVERSAL', 'R1', 'G1',
    [CriarCondicao(ocaTipoEmissao, [1, 2])]);
  AdicionarCandidato('REDUNDANTE', 'R2', 'G1',
    [CriarCondicao(ocaTipoOrgaoPublico, [1])]);
  AdicionarCandidato('CRUZAMENTO', 'R3', 'G1',
    [CriarCondicao(ocaTipoEmissao, [1])]);
  AdicionarCandidato('INVALIDO', 'R1', '',
    [CriarCondicao(ocaTipoEmissao, [])]);
  AdicionarCandidato('SEM_REGRA', 'R-AUSENTE', '', []);

  analise := FService.Analisar(ResolverRegraFiscalIsInput.CreateParaAnalise(
    OP_INTERNA_ID, '', EMPRESA_ID, EncodeDate(2026, 1, 1)));
  try
    Assert.IsTrue(MensagensContem(analise, 'aceita todas as opções'),
      'condicao universal deve ser sinalizada');
    Assert.IsTrue(MensagensContem(analise, 'mesmo resultado tributário'),
      'possivel duplicidade deve ser sinalizada');
    Assert.IsTrue(MensagensContem(analise, 'resultados tributários diferentes'),
      'cruzamento potencial deve ser sinalizado');
    Assert.IsTrue(MensagensContem(analise, 'não reconhece'),
      'configuracao invalida deve ser reportada');
    Assert.IsTrue(MensagensContem(analise, 'não foi encontrada'),
      'referencia de regra ausente deve ser reportada');
    Assert.IsFalse(MensagensContem(analise, 'R-AUSENTE'),
      'a mensagem nao deve expor o identificador da regra ausente');

    Assert.IsTrue(ApontamentosContemTipo(analise, ratIsObservacaoOpcoes));
    Assert.IsTrue(ApontamentosContemTipo(analise, ratIsDuplicidade));
    Assert.IsTrue(ApontamentosContemTipo(analise, ratIsConflito));
    Assert.IsTrue(ApontamentosContemTipo(analise, ratIsRegraAusente));
    Assert.IsTrue(ApontamentosContemTipo(analise, ratIsValorInvalido));
    Assert.AreEqual(Length(analise.Mensagens), Length(analise.Apontamentos),
      'cada apontamento deve espelhar uma mensagem da analise');
  finally
    analise.Free;
  end;
end;

procedure TTestResolverRegraFiscalIsService.DeveRejeitarEntradaSomenteAnaliseNaDeterminacao;
var
  entradaAnalise: ResolverRegraFiscalIsInput;
  entradaDeterminacao: ResolverRegraFiscalIsInput;
  rejeitada: Boolean;
begin
  AdicionarRegraSimples('R1', '000001');
  AdicionarCandidato('BASE', 'R1', '', []);

  entradaDeterminacao := ResolverRegraFiscalIsInput.Create(
    OP_INTERNA_ID, '', EMPRESA_ID, EncodeDate(2026, 1, 1),
    TipoEmissaoOcorrencia.Conhecido(tecPropria),
    NaturezaEmissaoOcorrencia.Conhecido(necSaida),
    tgvNenhum);
  Assert.IsFalse(entradaDeterminacao.SomenteAnalise,
    'a entrada de determinacao nao carrega o marcador de analise');

  entradaAnalise := ResolverRegraFiscalIsInput.CreateParaAnalise(
    OP_INTERNA_ID, '', EMPRESA_ID, EncodeDate(2026, 1, 1));
  Assert.IsTrue(entradaAnalise.SomenteAnalise,
    'CreateParaAnalise deve marcar a entrada como restrita a analise');

  rejeitada := False;
  try
    FService.Executar(entradaAnalise).Free;
  except
    on E: Exception do
      rejeitada := Pos('analise', LowerCase(E.Message)) > 0;
  end;

  Assert.IsTrue(rejeitada,
    'Executar deve rejeitar explicitamente a entrada criada para analise');
end;

initialization
  TDUnitX.RegisterTestFixture(TTestResolverRegraFiscalIsService);

end.
