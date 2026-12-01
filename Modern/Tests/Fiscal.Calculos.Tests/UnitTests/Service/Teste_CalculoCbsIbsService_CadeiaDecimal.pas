unit Teste_CalculoCbsIbsService_CadeiaDecimal;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  CalculoCbsIbsServiceUnit,
  AvaliadorExpressaoAritmeticaServiceUnit,
  IAvaliadorExpressaoAritmeticaServiceUnit,
  ITratamentosTributariosRepositoryUnit,
  TratamentoTributarioEtdUnit,
  IClassificacaoTributariaRepositoryUnit,
  ClassificacaoTributariaCalculoModelUnit,
  ClassificacaoTributariaModelUnit,
  ClassificacaoTributariaEtdUnit,
  IAliquotaPadraoRepositoryUnit,
  AliquotaResultadoModelUnit,
  IPercentualReducaoRepositoryUnit,
  PercentualReducaoEtdUnit,
  TipoTributoEnumUnit,
  ItemCalculoInputUnit,
  ImpostoSeletivoInputUnit,
  TributacaoRegularInputUnit,
  TratamentoClassificacaoModelUnit,
  ResultadoCbsIbsUnit,
  TipoEnteGovernamentalEnumUnit,
  StringNullableUnit,
  CurrencyNullableUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  ISituacaoTributariaServiceUnit,
  SituacaoTributariaEtdUnit,
  AliquotasNominaisInputUnit,
  AliquotasNominaisImpostoSeletivoUnit;

type
  TFakeCadeiaTratamentos = class(ITratamentosTributariosRepository)
  private
    FTratamento: TratamentoTributarioEtd;
  public
    constructor Create(const Tratamento: TratamentoTributarioEtd); reintroduce;
    function ObterTratamentoTributario(Id: Integer): TratamentoTributarioEtd; override;
  end;

  TFakeCadeiaClassificacao = class(IClassificacaoTributariaRepository)
  private
    FCalculo: ClassificacaoTributariaCalculoModel;
  public
    constructor Create(const Calculo: ClassificacaoTributariaCalculoModel); reintroduce;
    function ObterClassificacaoTributaria(
      const CClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate
    ): ClassificacaoTributariaModel; override;
    function ObterClassificacaoCalculo(Id: Integer): ClassificacaoTributariaCalculoModel; override;
    function ObterTodasEAtual(
      const CClassTribAtual: string; TipoTributo: TipoTributoEnum
    ): ClassificacoesTributariasEtd; override;
    function ObterClassificacaoCbsIbs(
      const CClassTrib: string; Data: TDate
    ): ClassificacaoTributariaEtd; override;
  end;

  TFakeCadeiaAliquotaPadrao = class(IAliquotaPadraoRepository)
  private
    FValorAplicavel: Currency;
  public
    constructor Create(ValorAplicavel: Currency); reintroduce;
    function ObterAliquota(
      TipoTributo: TipoTributoEnum; const CUF, CMun: IntegerNullable; Data: TDate
    ): AliquotaResultadoModel; override;
  end;

  TFakeCadeiaPercentualReducao = class(IPercentualReducaoRepository)
  private
    FValor: CurrencyNullable;
  public
    constructor Create(const Valor: CurrencyNullable); reintroduce;
    function ObterporClassTribETributo(
      ClassificacaoTributariaId: Integer; TipoTributo: TipoTributoEnum; Data: TDate
    ): CurrencyNullable; override;
    function ObterporCClassTribETributo(
      const CClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate
    ): PercentualReducaoEtd; override;
  end;

  TFakeCadeiaSituacaoTributaria = class(TInterfacedObject, ISituacaoTributariaService)
  public
    function ConsultarSituacaoTributariaPorCodigo(
      const CST: string; IdTributo: TipoTributoEnum; Data: TDate
    ): SituacaoTributariaEtd;
  end;

  /// <summary>
  ///   Cadeia decimal de CBS/IBS no nivel de servico: base, aliquota e tributo
  ///   calculado/devido seguem em DecimalCalculo ate a publicacao em ResultadoCbsIbs.
  /// </summary>
  [TestFixture]
  TTest_CalculoCbsIbsService_CadeiaDecimal = class
  private
    FSitTribService: ISituacaoTributariaService;
    FAvaliador: IAvaliadorExpressaoAritmeticaService;
    FTratamentosTribRepo: TFakeCadeiaTratamentos;
    FClassificacoesTribRepo: TFakeCadeiaClassificacao;
    FAliquotaPadraoRepo: TFakeCadeiaAliquotaPadrao;
    FPercentualReducaoRepo: TFakeCadeiaPercentualReducao;
    FService: ICalculoCbsIbsService;

    function CriarTratamento(const ExpressaoAliquotaEfetiva: string;
      PossuiPercentualReducao: Boolean): TratamentoTributarioEtd;
    function CriarTratamentoComExpressaoAliquota(const ExpressaoAliquota,
      ExpressaoAliquotaEfetiva: string; PossuiPercentualReducao: Boolean): TratamentoTributarioEtd;
    function CriarItem: ItemCalculoInput;
    function CriarItemComNominalCbs(const Valor: Currency): ItemCalculoInput;
    procedure CriarService(AliquotaPadrao: Currency;
      const ExpressaoAliquotaEfetiva: string; PossuiPercentualReducao: Boolean);
    procedure CriarServiceComExpressaoAliquota(const ExpressaoAliquota: string);
    function CriarTratamentoMonofasico(
      const ExpressaoTributoCalculado, ExpressaoTributoDevido: string): TratamentoTributarioEtd;
    function CriarItemComQuantidade(const Quantidade: CurrencyNullable): ItemCalculoInput;
    procedure CriarServiceMonofasico(
      const ExpressaoTributoCalculado, ExpressaoTributoDevido: string;
      InGrupoMonofasiaReten, InGrupoMonofasiaRet, InGrupoMonofasiaDiferimento: Boolean);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_CBS_Base247_30_TributoCalculadoPublicado;

    [Test]
    procedure teste_IBSUF_Base247_30_TributoCalculadoPublicado;

    [Test]
    procedure teste_AliquotaDecimal_RealimentaAliquotaEfetiva;

    [Test]
    procedure teste_Monofasia_VariacaoEAC5_Formula1;

    [Test]
    procedure teste_QuantidadeAusente_UsaEfetiva1;

    [Test]
    procedure teste_MonofasiaPadraoRet_QuantidadeQuatroCasas;

    [Test]
    procedure teste_MonofasiaDiferimento_PercentualQuatroCasas;

    [Test]
    procedure teste_MonofasiaRetencao_QuantidadeFatorBio;

    [Test]
    procedure teste_NominalPrevaleceSobreExpressaoFixa;

    [Test]
    procedure teste_NominalPreservaCasasPercentuais;
  end;

implementation

{ TFakeCadeiaTratamentos }

constructor TFakeCadeiaTratamentos.Create(const Tratamento: TratamentoTributarioEtd);
begin
  inherited Create(nil);
  FTratamento := Tratamento;
end;

function TFakeCadeiaTratamentos.ObterTratamentoTributario(Id: Integer): TratamentoTributarioEtd;
begin
  Result := FTratamento;
end;

{ TFakeCadeiaClassificacao }

constructor TFakeCadeiaClassificacao.Create(const Calculo: ClassificacaoTributariaCalculoModel);
begin
  inherited Create(nil);
  FCalculo := Calculo;
end;

function TFakeCadeiaClassificacao.ObterClassificacaoTributaria(
  const CClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate
): ClassificacaoTributariaModel;
begin
  Result := ClassificacaoTributariaModel.NullInstance();
end;

function TFakeCadeiaClassificacao.ObterClassificacaoCalculo(Id: Integer): ClassificacaoTributariaCalculoModel;
begin
  Result := FCalculo;
end;

function TFakeCadeiaClassificacao.ObterTodasEAtual(
  const CClassTribAtual: string; TipoTributo: TipoTributoEnum
): ClassificacoesTributariasEtd;
begin
  Result := nil;
end;

function TFakeCadeiaClassificacao.ObterClassificacaoCbsIbs(
  const CClassTrib: string; Data: TDate
): ClassificacaoTributariaEtd;
begin
  Result := nil;
end;

{ TFakeCadeiaAliquotaPadrao }

constructor TFakeCadeiaAliquotaPadrao.Create(ValorAplicavel: Currency);
begin
  inherited Create(nil);
  FValorAplicavel := ValorAplicavel;
end;

function TFakeCadeiaAliquotaPadrao.ObterAliquota(
  TipoTributo: TipoTributoEnum; const CUF, CMun: IntegerNullable; Data: TDate
): AliquotaResultadoModel;
begin
  Result := AliquotaResultadoModel.Create(
    CurrencyNullable.Create(FValorAplicavel),
    CurrencyNullable.NullInstance(),
    StringNullable.NullInstance()
  );
end;

{ TFakeCadeiaPercentualReducao }

constructor TFakeCadeiaPercentualReducao.Create(const Valor: CurrencyNullable);
begin
  inherited Create(nil);
  FValor := Valor;
end;

function TFakeCadeiaPercentualReducao.ObterporClassTribETributo(
  ClassificacaoTributariaId: Integer; TipoTributo: TipoTributoEnum; Data: TDate
): CurrencyNullable;
begin
  Result := FValor;
end;

function TFakeCadeiaPercentualReducao.ObterporCClassTribETributo(
  const CClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate
): PercentualReducaoEtd;
begin
  Result := PercentualReducaoEtd.NullInstance();
end;

{ TTest_CalculoCbsIbsService_CadeiaDecimal }

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.Setup;
begin
  FAvaliador := AvaliadorExpressaoAritmeticaService.Create();
  FSitTribService := TFakeCadeiaSituacaoTributaria.Create();
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.TearDown;
begin
  FService := nil;
  FPercentualReducaoRepo.Free;
  FAliquotaPadraoRepo.Free;
  FClassificacoesTribRepo.Free;
  FTratamentosTribRepo.Free;
  FPercentualReducaoRepo := nil;
  FAliquotaPadraoRepo := nil;
  FClassificacoesTribRepo := nil;
  FTratamentosTribRepo := nil;
  FAvaliador := nil;
  FSitTribService := nil;
end;

function TTest_CalculoCbsIbsService_CadeiaDecimal.CriarTratamento(
  const ExpressaoAliquotaEfetiva: string; PossuiPercentualReducao: Boolean
): TratamentoTributarioEtd;
begin
  Result := CriarTratamentoComExpressaoAliquota(
    'aliquota', ExpressaoAliquotaEfetiva, PossuiPercentualReducao);
end;

function TTest_CalculoCbsIbsService_CadeiaDecimal.CriarTratamentoComExpressaoAliquota(
  const ExpressaoAliquota, ExpressaoAliquotaEfetiva: string;
  PossuiPercentualReducao: Boolean
): TratamentoTributarioEtd;
var
  sn: StringNullable;
  dn: DateNullable;
begin
  sn := StringNullable.NullInstance();
  dn := DateNullable.NullInstance();
  Result := TratamentoTributarioEtd.Create(
    1,
    'Tratamento da cadeia decimal de CBS/IBS',
    StringNullable.Create(ExpressaoAliquota),
    StringNullable.Create(ExpressaoAliquotaEfetiva),
    'baseCalculoInformada',
    'baseCalculo*aliquotaEfetiva',
    'tributoCalculado',
    sn, sn, // percentual diferimento / valor diferimento: em branco
    False, False, PossuiPercentualReducao, False, False, False,
    0, dn
  );
end;

function TTest_CalculoCbsIbsService_CadeiaDecimal.CriarItem: ItemCalculoInput;
begin
  Result := ItemCalculoInput.Create(
    1, '00000000', '000001', '000',
    ImpostoSeletivoInput.NullInstance(),
    TributacaoRegularInput.NullInstance(),
    CurrencyNullable.Create(247.30), // base oficial do CBS/IBS quando o IS publicado e 47,30 sobre 200,00
    CurrencyNullable.Create(1),
    'UN'
  );
end;

function TTest_CalculoCbsIbsService_CadeiaDecimal.CriarItemComNominalCbs(
  const Valor: Currency): ItemCalculoInput;
begin
  Result := CriarItem;
  Result.AliquotasNominais := AliquotasNominaisInput.Create(
    CurrencyNullable.Create(Valor),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotasNominaisImpostoSeletivo.NullInstance());
end;

function TTest_CalculoCbsIbsService_CadeiaDecimal.CriarTratamentoMonofasico(
  const ExpressaoTributoCalculado, ExpressaoTributoDevido: string): TratamentoTributarioEtd;
var
  sn: StringNullable;
  dn: DateNullable;
begin
  sn := StringNullable.NullInstance();
  dn := DateNullable.NullInstance();
  Result := TratamentoTributarioEtd.Create(
    1,
    'Tratamento monofasico da cadeia decimal',
    StringNullable.Create(
      '(1-pBio)*aliquotaAdRemPrincipal+pBio*aliquotaAdRemSecundaria'),
    StringNullable.Create('aliquotaAdRemSecundaria'),
    'quantidade',
    ExpressaoTributoCalculado,
    ExpressaoTributoDevido,
    sn, sn,
    False, False, False, False, False, True,
    0, dn
  );
end;

function TTest_CalculoCbsIbsService_CadeiaDecimal.CriarItemComQuantidade(
  const Quantidade: CurrencyNullable): ItemCalculoInput;
begin
  Result := ItemCalculoInput.Create(
    1, '00000000', '000001', '000',
    ImpostoSeletivoInput.NullInstance(),
    TributacaoRegularInput.NullInstance(),
    CurrencyNullable.Create(0),
    Quantidade,
    'UN'
  );
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.CriarServiceMonofasico(
  const ExpressaoTributoCalculado, ExpressaoTributoDevido: string;
  InGrupoMonofasiaReten, InGrupoMonofasiaRet, InGrupoMonofasiaDiferimento: Boolean);
begin
  FTratamentosTribRepo := TFakeCadeiaTratamentos.Create(
    CriarTratamentoMonofasico(ExpressaoTributoCalculado, ExpressaoTributoDevido));
  FClassificacoesTribRepo := TFakeCadeiaClassificacao.Create(
    ClassificacaoTributariaCalculoModel.Create(
      1, '000001', 'Uniforme setorial',
      True, InGrupoMonofasiaReten, InGrupoMonofasiaRet, InGrupoMonofasiaDiferimento, // monofasia padrao/reten/ret/diferimento
      False));
  FAliquotaPadraoRepo := TFakeCadeiaAliquotaPadrao.Create(0);
  FPercentualReducaoRepo := TFakeCadeiaPercentualReducao.Create(CurrencyNullable.Create(10));

  FService := CalculoCbsIbsService.Create(
    FPercentualReducaoRepo,
    nil,
    FAliquotaPadraoRepo,
    nil,
    nil,
    FTratamentosTribRepo,
    FClassificacoesTribRepo,
    FAvaliador,
    FSitTribService
  );
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.CriarService(AliquotaPadrao: Currency;
  const ExpressaoAliquotaEfetiva: string; PossuiPercentualReducao: Boolean);
begin
  FTratamentosTribRepo := TFakeCadeiaTratamentos.Create(
    CriarTratamento(ExpressaoAliquotaEfetiva, PossuiPercentualReducao));
  FClassificacoesTribRepo := TFakeCadeiaClassificacao.Create(
    ClassificacaoTributariaCalculoModel.Create(
      1, '000001', 'Padrao',
      False, False, False, False, // monofasia padrao/reten/ret/diferimento
      False // inGrupoReducao
    ));
  FAliquotaPadraoRepo := TFakeCadeiaAliquotaPadrao.Create(AliquotaPadrao);
  FPercentualReducaoRepo := TFakeCadeiaPercentualReducao.Create(CurrencyNullable.Create(10));

  FService := CalculoCbsIbsService.Create(
    FPercentualReducaoRepo,
    nil, // aliquota referencia: nao usada em taPadrao
    FAliquotaPadraoRepo,
    nil, // aliquota ad rem produto: nao usada sem monofasia
    nil, // aliquota ad valorem servico: nao usada em taPadrao
    FTratamentosTribRepo,
    FClassificacoesTribRepo,
    FAvaliador,
    FSitTribService
  );
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.CriarServiceComExpressaoAliquota(
  const ExpressaoAliquota: string);
begin
  FTratamentosTribRepo := TFakeCadeiaTratamentos.Create(
    CriarTratamentoComExpressaoAliquota(ExpressaoAliquota, 'aliquota', False));
  FClassificacoesTribRepo := TFakeCadeiaClassificacao.Create(
    ClassificacaoTributariaCalculoModel.Create(
      1, '000001', 'Padrao',
      False, False, False, False,
      False));
  FAliquotaPadraoRepo := TFakeCadeiaAliquotaPadrao.Create(8.4);
  FPercentualReducaoRepo := TFakeCadeiaPercentualReducao.Create(CurrencyNullable.Create(10));

  FService := CalculoCbsIbsService.Create(
    FPercentualReducaoRepo,
    nil,
    FAliquotaPadraoRepo,
    nil,
    nil,
    FTratamentosTribRepo,
    FClassificacoesTribRepo,
    FAvaliador,
    FSitTribService
  );
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.teste_CBS_Base247_30_TributoCalculadoPublicado;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // v0073 (T07 de 2027): base 247,30 e aliquota 8,40%.
  // 247,30 * 0,084 = 20,7732; o I03 arredonda uma vez para 20,77 e esse
  // valor publicado segue para o tributo devido.
  CriarService(8.4, 'aliquota', False);
  item := CriarItem;

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, TratamentoClassificacaoModel.Create(1, 1, False, False),
    0, TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  Assert.AreEqual(247.30, resultado.BaseCalculo.Value, 0.0001);
  Assert.AreEqual(8.4, resultado.Aliquota, 0.0001);
  Assert.AreEqual(20.77, resultado.TributoCalculado, 0.0000001);
  Assert.AreEqual(20.77, resultado.TributoDevido, 0.0000001);
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.teste_IBSUF_Base247_30_TributoCalculadoPublicado;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // v0073 (T07 de 2027): base 247,30 com IBSUF de 0,05% -> 0,12365; o I03
  // publica 0,12 e esse valor segue para o tributo devido.
  CriarService(0.05, 'aliquota', False);
  item := CriarItem;

  resultado := FService.Calcular(
    tbtIBSUF, 0, 0, item, TratamentoClassificacaoModel.Create(1, 1, False, False),
    0, TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  Assert.AreEqual(247.30, resultado.BaseCalculo.Value, 0.0001);
  Assert.AreEqual(0.05, resultado.Aliquota, 0.0001);
  Assert.AreEqual(0.12, resultado.TributoCalculado, 0.0000001);
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.teste_AliquotaDecimal_RealimentaAliquotaEfetiva;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // A aliquota calculada volta ao avaliador como DecimalCalculo (SetAliquota):
  // 0,084 * (1 - 0,10) = 0,0756 e a aliquota efetiva que multiplica 247,30.
  // 247,30 * 0,0756 = 18,69588; publicado a 2 casas = 18,70.
  CriarService(8.4, 'aliquota*(1-percentualReducao)', True);
  item := CriarItem;

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, TratamentoClassificacaoModel.Create(1, 1, False, False),
    0, TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  Assert.AreEqual(247.30, resultado.BaseCalculo.Value, 0.0001);
  Assert.AreEqual(18.70, resultado.TributoCalculado, 0.0000001);
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.teste_Monofasia_VariacaoEAC5_Formula1;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // V0012 (TRTR 26): tributoCalculado usa variacaoPontoPercentual = 5
  // (v0073, VARIACAO_EAC), pBio = 0,30 e aliquotaAdRemSecundaria = 0,1922.
  // A expressao resulta 0,0050843764... e o I03 publica 0,01.
  CriarServiceMonofasico(
    '(variacaoPontoPercentual/100)*quantidade*(pBio/(1-pBio))*aliquotaAdRemSecundaria',
    'quantidade*aliquota', False, False, False);
  item := CriarItemComQuantidade(CurrencyNullable.Create(1.2345));

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, TratamentoClassificacaoModel.Create(1, 1, False, False),
    0, TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  Assert.AreEqual(1.2345, resultado.BaseCalculo.Value, 0.0001);
  Assert.AreEqual(0.01, resultado.TributoCalculado, 0.000000000001);
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.teste_QuantidadeAusente_UsaEfetiva1;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  CriarService(8.4, 'aliquota', False);
  item := CriarItemComQuantidade(CurrencyNullable.NullInstance());

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, TratamentoClassificacaoModel.Create(1, 1, False, False),
    0, TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  Assert.AreEqual(1.0, resultado.Quantidade, 0.0001,
    'quantidade ausente deve assumir 1 no calculo');
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.teste_MonofasiaPadraoRet_QuantidadeQuatroCasas;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // Monofasia padrao com retencao (v0073, obterGrupoMonofasia): quantidade 1,2345
  // pela variacao de 5 pontos gera 1,2345 * 5 / 100 = 0,061725, publicado a 4
  // casas como 0,0617. O grupo retido mantem a quantidade integral; a aliquota
  // ad rem vem de resultadoAliquota: (1-pBio)*0,7925+pBio*0,1922 = 0,61241,
  // publicada a 4 casas como 0,6124.
  CriarServiceMonofasico(
    '(variacaoPontoPercentual/100)*quantidade*(pBio/(1-pBio))*aliquotaAdRemSecundaria',
    'quantidade*aliquota', False, True, False);
  item := CriarItemComQuantidade(CurrencyNullable.Create(1.2345));

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, TratamentoClassificacaoModel.Create(1, 1, False, False),
    0, TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  Assert.IsFalse(resultado.GrupoMonofasia.IsNull(), 'grupo de monofasia presente');
  Assert.AreEqual(0.01, resultado.TributoCalculado, 0.000000000001);
  Assert.AreEqual(0.0617, resultado.GrupoMonofasia.TributoMonofasico.Quantidade, 0.0000001,
    'quantidade monofasica publicada com 4 casas');
  Assert.AreEqual(0.1922, resultado.GrupoMonofasia.TributoMonofasico.AliquotaAdRem, 0.0000001,
    'aliquota ad rem secundaria publicada com 4 casas');
  Assert.AreEqual(0.01, resultado.GrupoMonofasia.TributoMonofasico.Valor, 0.0000001,
    'valor monofasico igual ao tributo calculado publicado');
  Assert.IsTrue(resultado.GrupoMonofasia.TributoSujeitoRetencao.IsNull(),
    'sem retencao o grupo sujeito a retencao permanece nulo');
  Assert.AreEqual(1.2345, resultado.GrupoMonofasia.TributoRetido.Quantidade, 0.0000001,
    'quantidade retida preserva as 4 casas da entrada');
  Assert.AreEqual(0.6124, resultado.GrupoMonofasia.TributoRetido.AliquotaAdRem, 0.0000001,
    'aliquota ad rem igual a resultadoAliquota publicada');
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.teste_MonofasiaDiferimento_PercentualQuatroCasas;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // Diferimento monofasico (v0073, obterGrupoMonofasia): 3 * 0,7925 = 2,3775
  // publica TC 2,38 e o tributo devido 0,1922 publica 0,19. pDif =
  // (2,38 - 0,19) / 2,38 = 92,01680672...%, publicado a 4 casas como 92,0168;
  // valorDiferimento = TC - TD = 2,19.
  CriarServiceMonofasico(
    'quantidade*aliquotaAdRemPrincipal', 'aliquotaAdRemSecundaria', False, False, True);
  item := CriarItemComQuantidade(CurrencyNullable.Create(3));

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, TratamentoClassificacaoModel.Create(1, 1, False, False),
    0, TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  Assert.AreEqual(2.38, resultado.TributoCalculado, 0.0000001, 'tributo calculado publicado');
  Assert.AreEqual(0.19, resultado.TributoDevido, 0.0000001, 'tributo devido publicado');
  Assert.IsFalse(resultado.GrupoMonofasia.TributoDiferido.IsNull(), 'grupo diferido presente');
  Assert.AreEqual(2.19, resultado.GrupoMonofasia.TributoDiferido.ValorDiferimento, 0.0000001,
    'valor diferido igual a TC - TD');
  Assert.AreEqual(92.0168, resultado.GrupoMonofasia.TributoDiferido.PercentualDiferimento, 0.0000001,
    'percentual de diferimento publicado com 4 casas');
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.teste_MonofasiaRetencao_QuantidadeFatorBio;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // Retencao monofasica (v0073, obterGrupoMonofasia): 1,2345 * 30/70 =
  // 0,52907142..., publicada a 4 casas como 0,5291; a aliquota ad rem e a
  // efetiva publicada (0,1922) e o valor retido e o tributo devido.
  CriarServiceMonofasico(
    '(variacaoPontoPercentual/100)*quantidade*(pBio/(1-pBio))*aliquotaAdRemSecundaria',
    'quantidade*aliquotaAdRemPrincipal', True, False, False);
  item := CriarItemComQuantidade(CurrencyNullable.Create(1.2345));

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, TratamentoClassificacaoModel.Create(1, 1, False, False),
    0, TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  Assert.AreEqual(0.98, resultado.TributoDevido, 0.0000001, 'tributo devido publicado');
  Assert.IsFalse(resultado.GrupoMonofasia.TributoSujeitoRetencao.IsNull(),
    'grupo sujeito a retencao presente');
  Assert.AreEqual(0.5291, resultado.GrupoMonofasia.TributoSujeitoRetencao.Quantidade, 0.0000001,
    'quantidade sujeita a retencao pelo fator 30/70, publicada com 4 casas');
  Assert.AreEqual(0.1922, resultado.GrupoMonofasia.TributoSujeitoRetencao.AliquotaAdRem, 0.0000001,
    'aliquota ad rem efetiva publicada');
  Assert.AreEqual(0.98, resultado.GrupoMonofasia.TributoSujeitoRetencao.Valor, 0.0000001,
    'valor sujeito a retencao igual ao tributo devido');
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.teste_NominalPrevaleceSobreExpressaoFixa;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // I16: a nominal do item (8,40%) prevalece sobre a expressao fixa "0" do
  // tratamento, como no Java (aliquotaInformadaAplicada).
  CriarServiceComExpressaoAliquota('0');
  item := CriarItemComNominalCbs(8.4);

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, TratamentoClassificacaoModel.Create(1, 1, False, False),
    0, TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  Assert.AreEqual(8.4, resultado.Aliquota, 0.0001, 'nominal deve prevalecer sobre "0"');
  Assert.AreEqual(20.77, resultado.TributoCalculado, 0.0000001);
end;

procedure TTest_CalculoCbsIbsService_CadeiaDecimal.teste_NominalPreservaCasasPercentuais;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // I16: nominal com 3 casas percentuais (3,285%) nao pode passar por Currency
  // como fracao (0,0329); a fracao exata e 0,03285.
  CriarServiceComExpressaoAliquota('0');
  item := CriarItemComNominalCbs(3.285);

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, TratamentoClassificacaoModel.Create(1, 1, False, False),
    0, TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  Assert.AreEqual(3.285, resultado.Aliquota, 0.000001,
    'aliquota nominal deve manter as casas percentuais');
end;

{ TFakeCadeiaSituacaoTributaria }

function TFakeCadeiaSituacaoTributaria.ConsultarSituacaoTributariaPorCodigo(
  const CST: string; IdTributo: TipoTributoEnum; Data: TDate
): SituacaoTributariaEtd;
begin
  Result := SituacaoTributariaEtd.Create(1, '000', 'Integral', False, False, True, False, False, False, False,
    EncodeDate(2026, 01, 01), DateNullable.NullInstance()
  );
end;

initialization
  TDUnitX.RegisterTestFixture(TTest_CalculoCbsIbsService_CadeiaDecimal);

end.