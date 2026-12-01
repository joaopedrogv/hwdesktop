unit Teste_CalculoCbsIbsService_CompraGovernamental;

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
  DateAndTimeNullableUnit, ISituacaoTributariaServiceUnit, SituacaoTributariaEtdUnit;

type
  TFakeTratamentosTributariosRepository = class(ITratamentosTributariosRepository)
  private
    FTratamento: TratamentoTributarioEtd;
  public
    constructor Create(const Tratamento: TratamentoTributarioEtd); reintroduce;
    function ObterTratamentoTributario(Id: Integer): TratamentoTributarioEtd; override;
  end;

  TFakeClassificacaoTributariaRepository = class(IClassificacaoTributariaRepository)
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

  TFakeAliquotaPadraoRepository = class(IAliquotaPadraoRepository)
  private
    FValorAplicavel: Currency;
  public
    constructor Create(ValorAplicavel: Currency); reintroduce;
    function ObterAliquota(
      TipoTributo: TipoTributoEnum; const CUF, CMun: IntegerNullable; Data: TDate
    ): AliquotaResultadoModel; override;
  end;

  TFakePercentualReducaoRepository = class(IPercentualReducaoRepository)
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

  TFakeSituacaoTributariaService = class(TInterfacedObject, ISituacaoTributariaService)
  public
    function ConsultarSituacaoTributariaPorCodigo(const CST: string; IdTributo: TipoTributoEnum; Data: TDate): SituacaoTributariaEtd;
  end;

  [TestFixture]
  TTest_CalculoCbsIbsService_CompraGovernamental = class
  private
    FSitTribService: ISituacaoTributariaService;
    FAvaliador: IAvaliadorExpressaoAritmeticaService;
    FTratamentosTribRepo: TFakeTratamentosTributariosRepository;
    FClassificacoesTribRepo: TFakeClassificacaoTributariaRepository;
    FAliquotaPadraoRepo: TFakeAliquotaPadraoRepository;
    FPercentualReducaoRepo: TFakePercentualReducaoRepository;
    FService: ICalculoCbsIbsService;

    function CriarTratamento(const APossuiPercentualReducao: Boolean = True): TratamentoTributarioEtd;
    function CriarCalculo(): ClassificacaoTributariaCalculoModel;
    function CriarItem(const TemTributacaoRegular: Boolean): ItemCalculoInput;
    procedure CriarService(const APossuiPercentualReducao: Boolean = True);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_CBS_ComCompraGov_PopulaPAliqCBSVTribCBS;

    [Test]
    procedure teste_IBSUF_ComCompraGov_PopulaPAliqIBSUFVTribIBSUF;

    [Test]
    procedure teste_IBSMun_ComCompraGov_PopulaPAliqIBSMunVTribIBSMun;

    [Test]
    procedure teste_SemTpEnteGov_CompraGovernamentalNula;

    [Test]
    procedure teste_TributacaoRegular_ComCompraGov_NaoSuprimeGrupoReducao;

    [Test]
    procedure teste_TributacaoRegular_SemCompraGov_PublicaGrupoReducao;

    [Test]
    procedure teste_PRedutorCompraGov_AplicadoNaAliquotaEfetiva;

    [Test]
    procedure teste_InGrupoReducao_SemPercentualReducao_GrupoReducaoNulo;
  end;

  [TestFixture]
  TTest_CalculoTributoService_CompraGovDiferimento = class
  public
    [Test]
    procedure teste_t5CompraDaUniao_PrincipalETribCompraGov;
    [Test]
    procedure teste_CompraGovComDiferimento_RecompoeVDifEDevido;
    [Test]
    procedure teste_CompraGovComDiferimentoAcimaDoBruto_DevidoPisoZero;
    [Test]
    procedure teste_MemoriaCalculo_NoGrupoIBSCBSComTresTributos;
  end;

implementation

uses
  CalculoTributoServiceUnit,
  MemoriaCalculoServiceUnit,
  TransferenciaCBSServiceUnit,
  TratamentoOperacaoModelUnit,
  OperacaoTributacaoModelUnit,
  TributosModelUnit,
  IBSCBSModelUnit,
  GrupoIBSCBSModelUnit,
  CBSModelUnit,
  IBSUFModelUnit,
  IBSMunModelUnit,
  DiferimentoModelUnit,
  TributacaoCompraGovernamentalModelUnit,
  ResultadoTributacaoRegularUnit,
  ResultadoGrupoMonofasiaUnit,
  ImpostoSeletivoModelUnit,
  AliquotaImpostoSeletivoModelUnit,
  MemoriaCalculoModelUnit,
  ReducaoAliquotaModelUnit;

type
  TFakeCalculoCbsIbsCompraGov = class(TInterfacedObject, ICalculoCbsIbsService)
  private
    FCbs, FIbsUf, FIbsMun: ResultadoCbsIbs;
  public
    constructor Create(const ACbs, AIbsUf, AIbsMun: ResultadoCbsIbs);
    function Calcular(
      TipoTributo: TipoTributoEnum;
      CodigoUF: Integer;
      CodigoMun: Integer;
      const Item: ItemCalculoInput;
      const Tratamento: TratamentoClassificacaoModel;
      const ValorImpostoSeletivoCalculado: Currency;
      const TratamentoTribRegular: TratamentoClassificacaoModel;
      TemTributacaoRegular: Boolean;
      Data: TDate;
      TpEnteGov: TipoEnteGovernamental;
      PRedutorCompraGov: Currency
    ): ResultadoCbsIbs;
  end;

  TFakeMemoriaCalculoCompraGov = class(TInterfacedObject, IMemoriaCalculoService)
  public
    function GerarMemoriaCalculoCbsIbs(
      TratamentoClassificacao: TratamentoClassificacaoModel;
      Tributo: ResultadoCbsIbs;
      BaseCalculoInformada: CurrencyNullable;
      Quantidade: Currency;
      Unidade: string;
      Data: TDate
    ): string;
    function GerarMemoriaCalculoImpostoSeletivo(
      TratamentoClassificacao: TratamentoClassificacaoModel;
      Tributo: ImpostoSeletivoModel;
      Quantidade: Currency;
      Unidade: string;
      Data: TDate
    ): string;
  end;

  TFakeTransferenciaCBSCompraGov = class(TInterfacedObject, ITransferenciaCBSService)
  public
    function GetPercentualTransferencia(Data: TDate): Currency;
  end;

{ TFakeTratamentosTributariosRepository }

constructor TFakeTratamentosTributariosRepository.Create(const Tratamento: TratamentoTributarioEtd);
begin
  inherited Create(nil);
  FTratamento := Tratamento;
end;

function TFakeTratamentosTributariosRepository.ObterTratamentoTributario(Id: Integer): TratamentoTributarioEtd;
begin
  Result := FTratamento;
end;

{ TFakeClassificacaoTributariaRepository }

constructor TFakeClassificacaoTributariaRepository.Create(const Calculo: ClassificacaoTributariaCalculoModel);
begin
  inherited Create(nil);
  FCalculo := Calculo;
end;

function TFakeClassificacaoTributariaRepository.ObterClassificacaoTributaria(
  const CClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate
): ClassificacaoTributariaModel;
begin
  Result := ClassificacaoTributariaModel.NullInstance();
end;

function TFakeClassificacaoTributariaRepository.ObterClassificacaoCalculo(Id: Integer): ClassificacaoTributariaCalculoModel;
begin
  Result := FCalculo;
end;

function TFakeClassificacaoTributariaRepository.ObterTodasEAtual(
  const CClassTribAtual: string; TipoTributo: TipoTributoEnum
): ClassificacoesTributariasEtd;
begin
  Result := nil;
end;

function TFakeClassificacaoTributariaRepository.ObterClassificacaoCbsIbs(
  const CClassTrib: string; Data: TDate
): ClassificacaoTributariaEtd;
begin
  Result := nil;
end;

{ TFakeAliquotaPadraoRepository }

constructor TFakeAliquotaPadraoRepository.Create(ValorAplicavel: Currency);
begin
  inherited Create(nil);
  FValorAplicavel := ValorAplicavel;
end;

function TFakeAliquotaPadraoRepository.ObterAliquota(
  TipoTributo: TipoTributoEnum; const CUF, CMun: IntegerNullable; Data: TDate
): AliquotaResultadoModel;
begin
  // Aliquota padrao de referencia; valor aplicavel = referencia quando nao ha padrao.
  Result := AliquotaResultadoModel.Create(
    CurrencyNullable.Create(FValorAplicavel),
    CurrencyNullable.NullInstance(),
    StringNullable.NullInstance()
  );
end;

{ TFakePercentualReducaoRepository }

constructor TFakePercentualReducaoRepository.Create(const Valor: CurrencyNullable);
begin
  inherited Create(nil);
  FValor := Valor;
end;

function TFakePercentualReducaoRepository.ObterporClassTribETributo(
  ClassificacaoTributariaId: Integer; TipoTributo: TipoTributoEnum; Data: TDate
): CurrencyNullable;
begin
  Result := FValor;
end;

function TFakePercentualReducaoRepository.ObterporCClassTribETributo(
  const CClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate
): PercentualReducaoEtd;
begin
  Result := PercentualReducaoEtd.NullInstance();
end;

{ TTest_CalculoCbsIbsService_CompraGovernamental }

procedure TTest_CalculoCbsIbsService_CompraGovernamental.Setup;
begin
  FAvaliador := AvaliadorExpressaoAritmeticaService.Create();
  FSitTribService := TFakeSituacaoTributariaService.Create();
end;

procedure TTest_CalculoCbsIbsService_CompraGovernamental.TearDown;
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
end;

function TTest_CalculoCbsIbsService_CompraGovernamental.CriarTratamento(const APossuiPercentualReducao: Boolean): TratamentoTributarioEtd;
var
  sn: StringNullable;
  dn: DateNullable;
begin
  // Expressao de aliquota efetiva com redutor de compra governamental,
  // conforme expressao real do banco v0039.
  sn := StringNullable.NullInstance();
  dn := DateNullable.NullInstance();
  Result := TratamentoTributarioEtd.Create(
    1,
    'Tratamento compra governamental',
    StringNullable.Create('aliquota'),
    StringNullable.Create('aliquota*(1-percentualReducao)*(1-pRedutorCompraGov/100)'),
    'baseCalculoInformada',
    'baseCalculo*aliquotaEfetiva',
    'tributoCalculado',
    sn, sn, // percentual diferimento / valor diferimento: em branco
    False, False, APossuiPercentualReducao, False, False, False,
    0, dn
  );
end;

function TTest_CalculoCbsIbsService_CompraGovernamental.CriarCalculo: ClassificacaoTributariaCalculoModel;
begin
  Result := ClassificacaoTributariaCalculoModel.Create(
    1, '000001', 'Padrao',
    False, False, False, False, // monofasia padrao/reten/ret/diferimento
    True // inGrupoReducao
  );
end;

function TTest_CalculoCbsIbsService_CompraGovernamental.CriarItem(const TemTributacaoRegular: Boolean): ItemCalculoInput;
var
  tributacaoRegular: TributacaoRegularInput;
begin
  if TemTributacaoRegular then
    tributacaoRegular := TributacaoRegularInput.Create('500', '000001')
  else
    tributacaoRegular := TributacaoRegularInput.NullInstance();

  Result := ItemCalculoInput.Create(
    1, '00000000', '000001', '000',
    ImpostoSeletivoInput.NullInstance(),
    tributacaoRegular,
    CurrencyNullable.Create(1000), // base calculo
    CurrencyNullable.Create(1),    // quantidade
    'UN'
  );
end;

procedure TTest_CalculoCbsIbsService_CompraGovernamental.CriarService(const APossuiPercentualReducao: Boolean);
begin
  FTratamentosTribRepo := TFakeTratamentosTributariosRepository.Create(CriarTratamento(APossuiPercentualReducao));
  FClassificacoesTribRepo := TFakeClassificacaoTributariaRepository.Create(CriarCalculo());
  FAliquotaPadraoRepo := TFakeAliquotaPadraoRepository.Create(25); // 25% -> 0.25 apos dividirPorCem
  FPercentualReducaoRepo := TFakePercentualReducaoRepository.Create(CurrencyNullable.Create(10)); // 10% -> 0.1

  // Repositorios nao utilizados no caminho de aliquota padrao (taPadrao):
  // aliquotaReferencia, aliquotaAdRemProduto e aliquotaAdValoremServico ficam nil.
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

procedure TTest_CalculoCbsIbsService_CompraGovernamental.teste_CBS_ComCompraGov_PopulaPAliqCBSVTribCBS;
var
  item: ItemCalculoInput;
  tratamento: TratamentoClassificacaoModel;
  resultado: ResultadoCbsIbs;
begin
  item := CriarItem(False);
  tratamento := TratamentoClassificacaoModel.Create(1, 1, False, False);
  CriarService();

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, tratamento, 0,
    TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUniao, 50
  );

  // Aliquota efetiva = 0.25 * (1-0.1) * (1-50/100) = 0.1125.
  // Aliquota de compra gov = 0.1125 * 100 (movePointRight(2)) = 11.25; valor = 1000 * 0.1125 = 112.5.
  Assert.IsTrue(resultado.PossuiCompraGov(), 'CBS com compra gov deve possuir grupo de compra governamental');
  Assert.AreEqual(11.25, resultado.CompraGovernamental.PAliqCBS, 0.0001, 'pAliqCBS deve ser a aliquota efetiva deslocada 2 casas');
  Assert.AreEqual(112.5, resultado.CompraGovernamental.VTribCBS, 0.0001, 'vTribCBS deve ser o tributo devido');
  Assert.AreEqual(0, resultado.CompraGovernamental.PAliqIBSUF, 0.0001, 'pAliqIBSUF deve ser zero para CBS');
  Assert.AreEqual(0, resultado.CompraGovernamental.VTribIBSUF, 0.0001);
  Assert.AreEqual(0, resultado.CompraGovernamental.PAliqIBSMun, 0.0001);
  Assert.AreEqual(0, resultado.CompraGovernamental.VTribIBSMun, 0.0001);
end;

procedure TTest_CalculoCbsIbsService_CompraGovernamental.teste_IBSUF_ComCompraGov_PopulaPAliqIBSUFVTribIBSUF;
var
  item: ItemCalculoInput;
  tratamento: TratamentoClassificacaoModel;
  resultado: ResultadoCbsIbs;
begin
  item := CriarItem(False);
  tratamento := TratamentoClassificacaoModel.Create(1, 1, False, False);
  CriarService();

  resultado := FService.Calcular(
    tbtIBSUF, 0, 0, item, tratamento, 0,
    TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegEstado, 50
  );

  Assert.IsTrue(resultado.PossuiCompraGov());
  Assert.AreEqual(11.25, resultado.CompraGovernamental.PAliqIBSUF, 0.0001, 'pAliqIBSUF deve ser a aliquota efetiva deslocada 2 casas');
  Assert.AreEqual(112.5, resultado.CompraGovernamental.VTribIBSUF, 0.0001);
  Assert.AreEqual(0, resultado.CompraGovernamental.PAliqCBS, 0.0001, 'pAliqCBS deve ser zero para IBS UF');
  Assert.AreEqual(0, resultado.CompraGovernamental.VTribCBS, 0.0001);
  Assert.AreEqual(0, resultado.CompraGovernamental.PAliqIBSMun, 0.0001);
  Assert.AreEqual(0, resultado.CompraGovernamental.VTribIBSMun, 0.0001);
end;

procedure TTest_CalculoCbsIbsService_CompraGovernamental.teste_IBSMun_ComCompraGov_PopulaPAliqIBSMunVTribIBSMun;
var
  item: ItemCalculoInput;
  tratamento: TratamentoClassificacaoModel;
  resultado: ResultadoCbsIbs;
begin
  item := CriarItem(False);
  tratamento := TratamentoClassificacaoModel.Create(1, 1, False, False);
  CriarService();

  resultado := FService.Calcular(
    tbtIBSMun, 0, 0, item, tratamento, 0,
    TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegMunicipio, 50
  );

  Assert.IsTrue(resultado.PossuiCompraGov());
  Assert.AreEqual(11.25, resultado.CompraGovernamental.PAliqIBSMun, 0.0001, 'pAliqIBSMun deve ser a aliquota efetiva deslocada 2 casas');
  Assert.AreEqual(112.5, resultado.CompraGovernamental.VTribIBSMun, 0.0001);
  Assert.AreEqual(0, resultado.CompraGovernamental.PAliqCBS, 0.0001);
  Assert.AreEqual(0, resultado.CompraGovernamental.VTribCBS, 0.0001);
  Assert.AreEqual(0, resultado.CompraGovernamental.PAliqIBSUF, 0.0001, 'pAliqIBSUF deve ser zero para IBS Mun');
  Assert.AreEqual(0, resultado.CompraGovernamental.VTribIBSUF, 0.0001);
end;

procedure TTest_CalculoCbsIbsService_CompraGovernamental.teste_SemTpEnteGov_CompraGovernamentalNula;
var
  item: ItemCalculoInput;
  tratamento: TratamentoClassificacaoModel;
  resultado: ResultadoCbsIbs;
begin
  item := CriarItem(False);
  tratamento := TratamentoClassificacaoModel.Create(1, 1, False, False);
  CriarService();

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, tratamento, 0,
    TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  Assert.IsFalse(resultado.PossuiCompraGov(), 'Sem tpEnteGov, o grupo de compra governamental deve ser nulo');
end;

procedure TTest_CalculoCbsIbsService_CompraGovernamental.teste_TributacaoRegular_ComCompraGov_NaoSuprimeGrupoReducao;
var
  item: ItemCalculoInput;
  tratamento: TratamentoClassificacaoModel;
  resultado: ResultadoCbsIbs;
begin
  item := CriarItem(True);
  tratamento := TratamentoClassificacaoModel.Create(1, 1, False, False);
  CriarService();

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, tratamento, 0,
    TratamentoClassificacaoModel.NullInstance(), True,
    EncodeDate(2027, 1, 1), tegUniao, 50
  );

  // Com tributacao regular + compra gov, o grupo de reducao NAO deve ser suprimido
  // (comportamento v0039), a desoneracao e gerada e os tributos devidos zerados.
  Assert.IsFalse(resultado.GrupoReducao.IsNull(), 'Grupo de reducao nao deve ser suprimido com tributacao regular + compra gov');
  Assert.AreEqual(11.25, resultado.GrupoReducao.PAliqEfet, 0.0001, 'pAliqEfet deve refletir a aliquota efetiva com redutor');
  Assert.AreEqual(10, resultado.GrupoReducao.PRedAliq, 0.0001, 'pRedAliq deve refletir o percentual de reducao');
  Assert.IsFalse(resultado.TributacaoRegular.IsNull(), 'Tributacao regular (desoneracao) deve ser gerada');
  Assert.AreEqual(0, resultado.TributoDevido, 0.0001, 'Tributo devido deve ser zerado sob tributacao regular');
  Assert.IsTrue(resultado.PossuiCompraGov());
end;

procedure TTest_CalculoCbsIbsService_CompraGovernamental.teste_TributacaoRegular_SemCompraGov_PublicaGrupoReducao;
var
  item: ItemCalculoInput;
  tratamento: TratamentoClassificacaoModel;
  resultado: ResultadoCbsIbs;
begin
  item := CriarItem(True);
  tratamento := TratamentoClassificacaoModel.Create(1, 1, False, False);
  CriarService();

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, tratamento, 0,
    TratamentoClassificacaoModel.NullInstance(), True,
    EncodeDate(2027, 1, 1), tegUnassigned, 0
  );

  // DIFERENCA DELIBERADA EM RELACAO AO JAVA v0073: o Java devolve grupoReducao
  // nulo em tributacao regular sem ente governamental, mas o WS da NFe rejeita a
  // nota sem o gRed ("Nao informado o grupo de reducao de aliquota Estadual").
  // O ERP mantem o workaround da v0029 e publica o grupo. Nao inverter sem antes
  // validar o WS.
  Assert.IsFalse(resultado.GrupoReducao.IsNull(),
    'o WS exige o gRed em tributacao regular sem compra governamental');
  Assert.AreEqual(10, resultado.GrupoReducao.PRedAliq, 0.0001,
    'pRedAliq deve refletir o percentual de reducao');
  Assert.AreEqual(22.5, resultado.GrupoReducao.PAliqEfet, 0.0001,
    'pAliqEfet deve refletir a aliquota efetiva sem o pRedutor de compra gov');
end;

procedure TTest_CalculoCbsIbsService_CompraGovernamental.teste_PRedutorCompraGov_AplicadoNaAliquotaEfetiva;
var
  item: ItemCalculoInput;
  tratamento: TratamentoClassificacaoModel;
  semRedutor: ResultadoCbsIbs;
  comRedutor: ResultadoCbsIbs;
begin
  item := CriarItem(False);
  tratamento := TratamentoClassificacaoModel.Create(1, 1, False, False);
  CriarService();

  // pRedutor = 0: aliquota efetiva = 0.25 * 0.9 = 0.225 -> pAliqCBS = 22.5
  semRedutor := FService.Calcular(
    tbtCBS, 0, 0, item, tratamento, 0,
    TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUniao, 0
  );

  // pRedutor = 50: aliquota efetiva = 0.25 * 0.9 * 0.5 = 0.1125 -> pAliqCBS = 11.25
  comRedutor := FService.Calcular(
    tbtCBS, 0, 0, item, tratamento, 0,
    TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUniao, 50
  );

  Assert.AreEqual(22.5, semRedutor.CompraGovernamental.PAliqCBS, 0.0001, 'Sem redutor, aliquota efetiva deve ser 0.225 -> 22.5');
  Assert.AreEqual(11.25, comRedutor.CompraGovernamental.PAliqCBS, 0.0001, 'Com redutor de 50%, aliquota efetiva deve ser 0.1125 -> 11.25');
end;

procedure TTest_CalculoCbsIbsService_CompraGovernamental.teste_InGrupoReducao_SemPercentualReducao_GrupoReducaoNulo;
var
  item: ItemCalculoInput;
  tratamento: TratamentoClassificacaoModel;
  resultado: ResultadoCbsIbs;
begin
  item := CriarItem(False);
  tratamento := TratamentoClassificacaoModel.Create(1, 1, False, False);
  CriarService(False);

  resultado := FService.Calcular(
    tbtCBS, 0, 0, item, tratamento, 0,
    TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 1, 1), tegUniao, 0
  );

  Assert.IsTrue(
    resultado.GrupoReducao.IsNull(),
    'Grupo de reducao deve ser nulo quando o tratamento nao possui percentual de reducao'
  );
end;

{ Implementacoes do teste de CalculoTributoService }

constructor TFakeCalculoCbsIbsCompraGov.Create(const ACbs, AIbsUf, AIbsMun: ResultadoCbsIbs);
begin
  inherited Create;
  FCbs := ACbs;
  FIbsUf := AIbsUf;
  FIbsMun := AIbsMun;
end;

function TFakeCalculoCbsIbsCompraGov.Calcular(
  TipoTributo: TipoTributoEnum;
  CodigoUF: Integer;
  CodigoMun: Integer;
  const Item: ItemCalculoInput;
  const Tratamento: TratamentoClassificacaoModel;
  const ValorImpostoSeletivoCalculado: Currency;
  const TratamentoTribRegular: TratamentoClassificacaoModel;
  TemTributacaoRegular: Boolean;
  Data: TDate;
  TpEnteGov: TipoEnteGovernamental;
  PRedutorCompraGov: Currency
): ResultadoCbsIbs;
begin
  case TipoTributo of
    tbtCBS: Result := FCbs;
    tbtIBSUF: Result := FIbsUf;
    tbtIBSMun: Result := FIbsMun;
  else
    Result := ResultadoCbsIbs.NullInstance();
  end;
end;

function TFakeMemoriaCalculoCompraGov.GerarMemoriaCalculoCbsIbs(
  TratamentoClassificacao: TratamentoClassificacaoModel;
  Tributo: ResultadoCbsIbs;
  BaseCalculoInformada: CurrencyNullable;
  Quantidade: Currency;
  Unidade: string;
  Data: TDate
): string;
begin
  Result := 'memoria';
end;

function TFakeMemoriaCalculoCompraGov.GerarMemoriaCalculoImpostoSeletivo(
  TratamentoClassificacao: TratamentoClassificacaoModel;
  Tributo: ImpostoSeletivoModel;
  Quantidade: Currency;
  Unidade: string;
  Data: TDate
): string;
begin
  Result := '';
end;

function TFakeTransferenciaCBSCompraGov.GetPercentualTransferencia(Data: TDate): Currency;
begin
  Result := 0;
end;

function ResultadoCompraGov(
  Aliquota, BaseCalculo, TributoCalculado,
  PAliqIBSUF, VTribIBSUF, PAliqIBSMun, VTribIBSMun, PAliqCBS, VTribCBS: Currency;
  const Diferimento: DiferimentoModel
): ResultadoCbsIbs;
begin
  Result := ResultadoCbsIbs.Create(
    Aliquota,
    CurrencyNullable.Create(BaseCalculo),
    1,
    TributoCalculado,
    TributoCalculado,
    ReducaoAliquotaModel.NullInstance(),
    ResultadoTributacaoRegular.NullInstance(),
    TributacaoCompraGovernamentalModel.Create(
      PAliqIBSUF, VTribIBSUF, PAliqIBSMun, VTribIBSMun, PAliqCBS, VTribCBS
    ),
    Diferimento,
    ResultadoGrupoMonofasia.NullInstance()
  );
end;

function ExecutarCompraGov(
  const ACbs, AIbsUf, AIbsMun: ResultadoCbsIbs
): TributosModel;
var
  calculoCbsIbs: ICalculoCbsIbsService;
  memoriaCalculo: IMemoriaCalculoService;
  transferencia: ITransferenciaCBSService;
  service: CalculoTributoService;
  item: ItemCalculoInput;
  tratamento: TratamentoClassificacaoModel;
  operacao: OperacaoTributacaoModel;
begin
  calculoCbsIbs := TFakeCalculoCbsIbsCompraGov.Create(ACbs, AIbsUf, AIbsMun);
  memoriaCalculo := TFakeMemoriaCalculoCompraGov.Create();
  transferencia := TFakeTransferenciaCBSCompraGov.Create();
  service := CalculoTributoService.Create(calculoCbsIbs, nil, memoriaCalculo, transferencia);
  try
    item := ItemCalculoInput.Create(
      1, '00000000', '000001', '000',
      ImpostoSeletivoInput.NullInstance(),
      TributacaoRegularInput.NullInstance(),
      CurrencyNullable.Create(12),
      CurrencyNullable.Create(1),
      'UN'
    );
    tratamento := TratamentoClassificacaoModel.Create(1, 1, False, False);
    operacao := OperacaoTributacaoModel.Create(
      EncodeDate(2027, 1, 1),
      0, 0,
      '00000000', '',
      item,
      TratamentoOperacaoModel.Create(
        tratamento,
        TratamentoClassificacaoModel.NullInstance(),
        TratamentoClassificacaoModel.NullInstance(),
        AliquotaImpostoSeletivoModel.NullInstance(),
        False
      ),
      tegUniao,
      0
    );
    Result := service.Calcular(operacao);
  finally
    service.Free;
  end;
end;

procedure TTest_CalculoTributoService_CompraGovDiferimento.teste_t5CompraDaUniao_PrincipalETribCompraGov;
var
  cbs, ibsUf, ibsMun: ResultadoCbsIbs;
  tributos: TributosModel;
  grupo: GrupoIBSCBSModel;
  compraGov: TributacaoCompraGovernamentalModel;
begin
  // T5 oficial (Teste_CasosFixosArredondamento.java#t5CompraDaUniao): base 12,00,
  // detalhe CBS 8,80/1,06 + IBS UF 0,05/0,01 + IBS Mun 0,05/0,01.
  cbs := ResultadoCompraGov(8.80, 12, 1.06, 0, 0, 0, 0, 8.80, 1.06, DiferimentoModel.NullInstance());
  ibsUf := ResultadoCompraGov(0.05, 12, 0.01, 0.05, 0.01, 0, 0, 0, 0, DiferimentoModel.NullInstance());
  ibsMun := ResultadoCompraGov(0.05, 12, 0.01, 0, 0, 0.05, 0.01, 0, 0, DiferimentoModel.NullInstance());

  tributos := ExecutarCompraGov(cbs, ibsUf, ibsMun);
  try
    grupo := tributos.IBSCBS.GIBSCBS;
    Assert.IsNotNull(grupo);
    Assert.AreEqual(12.00, grupo.ValorBaseCalculoIBSCBS, 0.0001, 'vBC');
    Assert.AreEqual(8.80, grupo.GCBS.PCBS, 0.0001, 'gCBS/pCBS');
    Assert.AreEqual(8.90, grupo.GCBS.GRed.PAliqEfet, 0.0001, 'gCBS/gRed/pAliqEfet');
    Assert.AreEqual(1.07, grupo.GCBS.VCBS, 0.0001, 'gCBS/vCBS');
    Assert.AreEqual(0.05, grupo.GIBSUF.PIBSUF, 0.0001, 'gIBSUF/pIBSUF');
    Assert.AreEqual(0.00, grupo.GIBSUF.GRed.PAliqEfet, 0.0001, 'gIBSUF/gRed/pAliqEfet');
    Assert.AreEqual(0.00, grupo.GIBSUF.VIBSUF, 0.0001, 'gIBSUF/vIBSUF');
    Assert.AreEqual(0.05, grupo.GIBSMun.PIBSMun, 0.0001, 'gIBSMun/pIBSMun');
    Assert.AreEqual(0.00, grupo.GIBSMun.GRed.PAliqEfet, 0.0001, 'gIBSMun/gRed/pAliqEfet');
    Assert.AreEqual(0.00, grupo.GIBSMun.VIBSMun, 0.0001, 'gIBSMun/vIBSMun');
    Assert.AreEqual(0.00, grupo.VIBS, 0.0001, 'vIBS');

    compraGov := grupo.GTribCompraGov;
    Assert.IsFalse(compraGov.IsNull(), 'gTribCompraGov deve estar presente');
    Assert.AreEqual(8.80, compraGov.PAliqCBS, 0.0001, 'gTribCompraGov/pAliqCBS');
    Assert.AreEqual(1.06, compraGov.VTribCBS, 0.0001, 'gTribCompraGov/vTribCBS');
    Assert.AreEqual(0.05, compraGov.PAliqIBSUF, 0.0001, 'gTribCompraGov/pAliqIBSUF');
    Assert.AreEqual(0.01, compraGov.VTribIBSUF, 0.0001, 'gTribCompraGov/vTribIBSUF');
    Assert.AreEqual(0.05, compraGov.PAliqIBSMun, 0.0001, 'gTribCompraGov/pAliqIBSMun');
    Assert.AreEqual(0.01, compraGov.VTribIBSMun, 0.0001, 'gTribCompraGov/vTribIBSMun');
  finally
    tributos.Free;
  end;
end;

procedure TTest_CalculoTributoService_CompraGovDiferimento.teste_MemoriaCalculo_NoGrupoIBSCBSComTresTributos;
var
  cbs, ibsUf, ibsMun: ResultadoCbsIbs;
  tributos: TributosModel;
  memoria: MemoriaCalculoModel;
begin
  cbs := ResultadoCompraGov(8.80, 12, 1.06, 0, 0, 0, 0, 8.80, 1.06, DiferimentoModel.NullInstance());
  ibsUf := ResultadoCompraGov(0.05, 12, 0.01, 0.05, 0.01, 0, 0, 0, 0, DiferimentoModel.NullInstance());
  ibsMun := ResultadoCompraGov(0.05, 12, 0.01, 0, 0, 0.05, 0.01, 0, 0, DiferimentoModel.NullInstance());

  tributos := ExecutarCompraGov(cbs, ibsUf, ibsMun);
  try
    memoria := tributos.IBSCBS.MemoriaCalculo;
    Assert.IsFalse(memoria.IsNull(), 'memoriaCalculo pertence ao IBSCBS');
    Assert.AreEqual('memoria', memoria.Cbs.Value, 'memoria da CBS');
    Assert.AreEqual('memoria', memoria.IbsUF.Value, 'memoria do IBS estadual');
    Assert.AreEqual('memoria', memoria.IbsMun.Value, 'memoria do IBS municipal');
  finally
    tributos.Free;
  end;
end;

procedure TTest_CalculoTributoService_CompraGovDiferimento.teste_CompraGovComDiferimento_RecompoeVDifEDevido;
var
  cbs, ibsUf, ibsMun: ResultadoCbsIbs;
  tributos: TributosModel;
  grupo: GrupoIBSCBSModel;
begin
  // Base 249,30 e aliquota redistribuida 1,08% (Uniao); pDif 33,33%.
  // Java: bruto = arred2(249,30 * 0,0108) = 2,69;
  //       vDif  = arred2(249,30 * 0,0108 * 0,3333) = arred2(0,897391...) = 0,90;
  //       devido = 2,69 - 0,90 = 1,79.
  cbs := ResultadoCompraGov(
    1.08, 249.30, 2.69, 0, 0, 0, 0, 1.08, 2.69, DiferimentoModel.Create(33.33, 0.80)
  );
  ibsUf := ResultadoCompraGov(0, 249.30, 0, 0, 0, 0, 0, 0, 0, DiferimentoModel.NullInstance());
  ibsMun := ResultadoCompraGov(0, 249.30, 0, 0, 0, 0, 0, 0, 0, DiferimentoModel.NullInstance());

  tributos := ExecutarCompraGov(cbs, ibsUf, ibsMun);
  try
    grupo := tributos.IBSCBS.GIBSCBS;
    Assert.IsNotNull(grupo);
    Assert.AreEqual(249.30, grupo.ValorBaseCalculoIBSCBS, 0.0001, 'vBC');
    Assert.AreEqual(1.08, grupo.GCBS.GRed.PAliqEfet, 0.0001, 'gCBS/gRed/pAliqEfet');
    Assert.AreEqual(33.33, grupo.GCBS.GDif.PDif, 0.0001, 'gCBS/gDif/pDif');
    Assert.AreEqual(0.90, grupo.GCBS.GDif.VDif, 0.0001, 'gCBS/gDif/vDif');
    Assert.AreEqual(1.79, grupo.GCBS.VCBS, 0.0001, 'gCBS/vCBS = bruto - vDif');
  finally
    tributos.Free;
  end;
end;

procedure TTest_CalculoTributoService_CompraGovDiferimento.teste_CompraGovComDiferimentoAcimaDoBruto_DevidoPisoZero;
var
  cbs, ibsUf, ibsMun: ResultadoCbsIbs;
  tributos: TributosModel;
  grupo: GrupoIBSCBSModel;
begin
  // Cenario defensivo do Java (:344): pDif 150% gera vDif maior que o bruto;
  // o devido e limitado a zero. vDif = arred2(2,69244 * 1,5) = 4,04.
  cbs := ResultadoCompraGov(
    1.08, 249.30, 2.69, 0, 0, 0, 0, 1.08, 2.69, DiferimentoModel.Create(150, 0)
  );
  ibsUf := ResultadoCompraGov(0, 249.30, 0, 0, 0, 0, 0, 0, 0, DiferimentoModel.NullInstance());
  ibsMun := ResultadoCompraGov(0, 249.30, 0, 0, 0, 0, 0, 0, 0, DiferimentoModel.NullInstance());

  tributos := ExecutarCompraGov(cbs, ibsUf, ibsMun);
  try
    grupo := tributos.IBSCBS.GIBSCBS;
    Assert.IsNotNull(grupo);
    Assert.AreEqual(4.04, grupo.GCBS.GDif.VDif, 0.0001, 'gCBS/gDif/vDif');
    Assert.AreEqual(0.00, grupo.GCBS.VCBS, 0.0001, 'devido com piso zero');
  finally
    tributos.Free;
  end;
end;

{ TFakeSituacaoTributariaService }

function TFakeSituacaoTributariaService.ConsultarSituacaoTributariaPorCodigo(const CST: string;
  IdTributo: TipoTributoEnum; Data: TDate): SituacaoTributariaEtd;
begin
  Result := SituacaoTributariaEtd.Create(1, '000', 'Integral', False, False, True, False, False, False, False,
    EncodeDate(2026, 01, 01), DateNullable.NullInstance()
  );
end;

Initialization
  TDUnitX.RegisterTestFixture(TTest_CalculoCbsIbsService_CompraGovernamental);
  TDUnitX.RegisterTestFixture(TTest_CalculoTributoService_CompraGovDiferimento);

end.
