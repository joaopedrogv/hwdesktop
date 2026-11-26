unit Teste_CalculoCbsIbsService_Diferimento;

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
  DecimalCalculoUnit;

type
  TFakeDiferimentoTratamentos = class(ITratamentosTributariosRepository)
  private
    FTratamento: TratamentoTributarioEtd;
  public
    constructor Create(const ATratamento: TratamentoTributarioEtd); reintroduce;
    function ObterTratamentoTributario(Id: Integer): TratamentoTributarioEtd; override;
  end;

  TFakeDiferimentoClassificacao = class(IClassificacaoTributariaRepository)
  private
    FCalculo: ClassificacaoTributariaCalculoModel;
  public
    constructor Create(const ACalculo: ClassificacaoTributariaCalculoModel); reintroduce;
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

  TFakeDiferimentoAliquotaPadrao = class(IAliquotaPadraoRepository)
  private
    FValorAplicavel: Currency;
  public
    constructor Create(AValorAplicavel: Currency); reintroduce;
    function ObterAliquota(
      TipoTributo: TipoTributoEnum; const CUF, CMun: IntegerNullable; Data: TDate
    ): AliquotaResultadoModel; override;
  end;

  TFakeDiferimentoPercentualReducao = class(IPercentualReducaoRepository)
  public
    function ObterporClassTribETributo(
      ClassificacaoTributariaId: Integer; TipoTributo: TipoTributoEnum; Data: TDate
    ): CurrencyNullable; override;
    function ObterporCClassTribETributo(
      const CClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate
    ): PercentualReducaoEtd; override;
  end;

  TFakeDiferimentoSituacaoTributaria = class(TInterfacedObject, ISituacaoTributariaService)
  public
    function ConsultarSituacaoTributariaPorCodigo(
      const CST: string; IdTributo: TipoTributoEnum; Data: TDate
    ): SituacaoTributariaEtd;
  end;

  // As expressoes de diferimento dos cenarios (0.50, 0.123456 e 1.50, com a variante
  // tributoCalculado*) nao fazem parte da tabela da calculadora; este double resolve
  // apenas elas e delega as demais ao avaliador real.
  TFakeDiferimentoAvaliador = class(TInterfacedObject, IAvaliadorExpressaoAritmeticaService)
  private
    FReal: IAvaliadorExpressaoAritmeticaService;
  public
    constructor Create(const AReal: IAvaliadorExpressaoAritmeticaService); reintroduce;
    function Evaluate(const Expressao: string; const Variaveis: VariaveisAvaliador): DecimalCalculo;
  end;

  /// <summary>
  ///   Diferimento parcial no nivel de servico (C14-02) e imposto seletivo informado sem
  ///   guarda de IS calculado (C14-03), espelho de Teste_CalculoCbsIbsService_Diferimento.java.
  /// </summary>
  [TestFixture]
  TTest_CalculoCbsIbsService_Diferimento = class
  private
    FSitTribService: ISituacaoTributariaService;
    FRealAvaliador: IAvaliadorExpressaoAritmeticaService;
    FAvaliador: IAvaliadorExpressaoAritmeticaService;
    FTratamentosTribRepo: TFakeDiferimentoTratamentos;
    FClassificacoesTribRepo: TFakeDiferimentoClassificacao;
    FAliquotaPadraoRepo: TFakeDiferimentoAliquotaPadrao;
    FPercentualReducaoRepo: TFakeDiferimentoPercentualReducao;
    FService: ICalculoCbsIbsService;

    function CriarTratamento(
      const APercentualDiferimento, AValorDiferimento: string
    ): TratamentoTributarioEtd;
    function CriarItem(const ABaseCalculo: Currency;
      const AImpostoSeletivo: ImpostoSeletivoInput): ItemCalculoInput;
    procedure CriarService(
      AliquotaPadrao: Currency; const APercentualDiferimento, AValorDiferimento: string
    );
    function Calcular(
      const AItem: ItemCalculoInput; ValorImpostoSeletivoCalculado: Currency
    ): ResultadoCbsIbs;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_Diferimento50PorCento_DescontadoUmaVez;

    [Test]
    procedure teste_Diferimento100PorCento_DevidoZero;

    [Test]
    procedure teste_DiferimentoParcial_VDifArredondadoUmaVez;

    [Test]
    procedure teste_DiferimentoPercentualQuatroCasas_PDifPreservado;

    [Test]
    procedure teste_DiferimentoAcimaDoTributo_DevidoZerado;

    [Test]
    procedure teste_ImpostoSeletivoInformado_SemGuarda_SubtraiDaBase;
  end;

implementation

const
  EXPR_PDIF_50 = '0.50';
  EXPR_VDIF_50 = 'tributoCalculado*0.50';
  FRACAO_MEIO = '0.5';
  EXPR_PDIF_4_CASAS = '0.123456';
  EXPR_VDIF_4_CASAS = 'tributoCalculado*0.123456';
  FRACAO_4_CASAS = '0.123456';
  EXPR_PDIF_150 = '1.50';
  EXPR_VDIF_150 = 'tributoCalculado*1.50';
  FRACAO_150 = '1.5';

{ TFakeDiferimentoTratamentos }

constructor TFakeDiferimentoTratamentos.Create(const ATratamento: TratamentoTributarioEtd);
begin
  inherited Create(nil);
  FTratamento := ATratamento;
end;

function TFakeDiferimentoTratamentos.ObterTratamentoTributario(Id: Integer): TratamentoTributarioEtd;
begin
  Result := FTratamento;
end;

{ TFakeDiferimentoClassificacao }

constructor TFakeDiferimentoClassificacao.Create(const ACalculo: ClassificacaoTributariaCalculoModel);
begin
  inherited Create(nil);
  FCalculo := ACalculo;
end;

function TFakeDiferimentoClassificacao.ObterClassificacaoTributaria(
  const CClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate
): ClassificacaoTributariaModel;
begin
  Result := ClassificacaoTributariaModel.NullInstance();
end;

function TFakeDiferimentoClassificacao.ObterClassificacaoCalculo(Id: Integer): ClassificacaoTributariaCalculoModel;
begin
  Result := FCalculo;
end;

function TFakeDiferimentoClassificacao.ObterTodasEAtual(
  const CClassTribAtual: string; TipoTributo: TipoTributoEnum
): ClassificacoesTributariasEtd;
begin
  Result := nil;
end;

function TFakeDiferimentoClassificacao.ObterClassificacaoCbsIbs(
  const CClassTrib: string; Data: TDate
): ClassificacaoTributariaEtd;
begin
  Result := nil;
end;

{ TFakeDiferimentoAliquotaPadrao }

constructor TFakeDiferimentoAliquotaPadrao.Create(AValorAplicavel: Currency);
begin
  inherited Create(nil);
  FValorAplicavel := AValorAplicavel;
end;

function TFakeDiferimentoAliquotaPadrao.ObterAliquota(
  TipoTributo: TipoTributoEnum; const CUF, CMun: IntegerNullable; Data: TDate
): AliquotaResultadoModel;
begin
  Result := AliquotaResultadoModel.Create(
    CurrencyNullable.Create(FValorAplicavel),
    CurrencyNullable.NullInstance(),
    StringNullable.NullInstance()
  );
end;

{ TFakeDiferimentoPercentualReducao }

function TFakeDiferimentoPercentualReducao.ObterporClassTribETributo(
  ClassificacaoTributariaId: Integer; TipoTributo: TipoTributoEnum; Data: TDate
): CurrencyNullable;
begin
  Result := CurrencyNullable.NullInstance();
end;

function TFakeDiferimentoPercentualReducao.ObterporCClassTribETributo(
  const CClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate
): PercentualReducaoEtd;
begin
  Result := PercentualReducaoEtd.NullInstance();
end;

{ TFakeDiferimentoSituacaoTributaria }

function TFakeDiferimentoSituacaoTributaria.ConsultarSituacaoTributariaPorCodigo(
  const CST: string; IdTributo: TipoTributoEnum; Data: TDate
): SituacaoTributariaEtd;
begin
  Result := SituacaoTributariaEtd.Create(1, '510', 'Integral', False, False, True, False, False, False, False,
    EncodeDate(2026, 01, 01), DateNullable.NullInstance()
  );
end;

{ TFakeDiferimentoAvaliador }

constructor TFakeDiferimentoAvaliador.Create(const AReal: IAvaliadorExpressaoAritmeticaService);
begin
  inherited Create;
  FReal := AReal;
end;

function TFakeDiferimentoAvaliador.Evaluate(const Expressao: string;
  const Variaveis: VariaveisAvaliador): DecimalCalculo;
var
  fator: DecimalCalculo;
  expressaoValor: Boolean;
begin
  expressaoValor := (Expressao = EXPR_VDIF_50) or (Expressao = EXPR_VDIF_4_CASAS)
    or (Expressao = EXPR_VDIF_150);

  if (Expressao = EXPR_PDIF_50) or (Expressao = EXPR_VDIF_50) then
    fator := DecimalCalculo.DeTexto(FRACAO_MEIO)
  else if (Expressao = EXPR_PDIF_4_CASAS) or (Expressao = EXPR_VDIF_4_CASAS) then
    fator := DecimalCalculo.DeTexto(FRACAO_4_CASAS)
  else if (Expressao = EXPR_PDIF_150) or (Expressao = EXPR_VDIF_150) then
    fator := DecimalCalculo.DeTexto(FRACAO_150)
  else
    Exit(FReal.Evaluate(Expressao, Variaveis));

  if expressaoValor then
    Result := Variaveis.TributoCalculado.Multiplicar(fator)
  else
    Result := fator;
end;

{ TTest_CalculoCbsIbsService_Diferimento }

procedure TTest_CalculoCbsIbsService_Diferimento.Setup;
begin
  FRealAvaliador := AvaliadorExpressaoAritmeticaService.Create();
  FSitTribService := TFakeDiferimentoSituacaoTributaria.Create();
end;

procedure TTest_CalculoCbsIbsService_Diferimento.TearDown;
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
  FRealAvaliador := nil;
  FSitTribService := nil;
end;

function TTest_CalculoCbsIbsService_Diferimento.CriarTratamento(
  const APercentualDiferimento, AValorDiferimento: string
): TratamentoTributarioEtd;
var
  fimVigencia: DateNullable;
begin
  fimVigencia := DateNullable.NullInstance();
  Result := TratamentoTributarioEtd.Create(
    1,
    'Tratamento de diferimento de CBS/IBS',
    StringNullable.Create('aliquota'),
    StringNullable.Create('aliquota*(1-percentualReducao)*(1-pRedutorCompraGov/100)'),
    'baseCalculoInformada-impostoSeletivoInformado+impostoSeletivoCalculado',
    'baseCalculo*aliquotaEfetiva',
    'tributoCalculado',
    StringNullable.CreateOrNull(APercentualDiferimento),
    StringNullable.CreateOrNull(AValorDiferimento),
    False, False, False, False, False, False,
    0, fimVigencia
  );
end;

function TTest_CalculoCbsIbsService_Diferimento.CriarItem(const ABaseCalculo: Currency;
  const AImpostoSeletivo: ImpostoSeletivoInput): ItemCalculoInput;
begin
  Result := ItemCalculoInput.Create(
    1, '00000000', '510001', '510',
    AImpostoSeletivo,
    TributacaoRegularInput.NullInstance(),
    CurrencyNullable.Create(ABaseCalculo),
    CurrencyNullable.Create(1),
    'UN'
  );
end;

procedure TTest_CalculoCbsIbsService_Diferimento.CriarService(
  AliquotaPadrao: Currency; const APercentualDiferimento, AValorDiferimento: string
);
begin
  FAvaliador := TFakeDiferimentoAvaliador.Create(FRealAvaliador);
  FTratamentosTribRepo := TFakeDiferimentoTratamentos.Create(
    CriarTratamento(APercentualDiferimento, AValorDiferimento));
  FClassificacoesTribRepo := TFakeDiferimentoClassificacao.Create(
    ClassificacaoTributariaCalculoModel.Create(
      1, '510001', 'Padrao',
      False, False, False, False, // monofasia padrao/reten/ret/diferimento
      False // inGrupoReducao
    ));
  FAliquotaPadraoRepo := TFakeDiferimentoAliquotaPadrao.Create(AliquotaPadrao);
  FPercentualReducaoRepo := TFakeDiferimentoPercentualReducao.Create;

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

function TTest_CalculoCbsIbsService_Diferimento.Calcular(
  const AItem: ItemCalculoInput; ValorImpostoSeletivoCalculado: Currency
): ResultadoCbsIbs;
begin
  Result := FService.Calcular(
    tbtCBS, 0, 0, AItem, TratamentoClassificacaoModel.Create(1, 1, False, False),
    ValorImpostoSeletivoCalculado, TratamentoClassificacaoModel.NullInstance(), False,
    EncodeDate(2027, 3, 15), tegUnassigned, 0
  );
end;

procedure TTest_CalculoCbsIbsService_Diferimento.teste_Diferimento50PorCento_DescontadoUmaVez;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // Base 1.000,00 e aliquota de 1%: TC 10,00, pDif 50%, vDif 5,00 e devido 5,00.
  CriarService(1, EXPR_PDIF_50, EXPR_VDIF_50);
  item := CriarItem(1000, ImpostoSeletivoInput.NullInstance());

  resultado := Calcular(item, 0);

  Assert.AreEqual(1000.00, resultado.BaseCalculo.Value, 0.0001, 'base calculada');
  Assert.AreEqual(1.00, resultado.Aliquota, 0.0001, 'aliquota publicada');
  Assert.AreEqual(10.00, resultado.TributoCalculado, 0.0001, 'tributo calculado publicado');
  Assert.AreEqual(50.00, resultado.GrupoDiferimento.PDif, 0.0001, 'pDif publicado em pontos percentuais');
  Assert.AreEqual(5.00, resultado.GrupoDiferimento.VDif, 0.0001, 'vDif publicado');
  Assert.AreEqual(5.00, resultado.TributoDevido, 0.0001, 'devido = TC publicado - vDif');
  Assert.AreEqual(resultado.TributoCalculado,
    resultado.TributoDevido + resultado.GrupoDiferimento.VDif, 0.0001,
    'devido + vDif deve fechar com o tributo calculado publicado');
end;

procedure TTest_CalculoCbsIbsService_Diferimento.teste_Diferimento100PorCento_DevidoZero;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // 1.234,57 x 8,8123% = 108,79401...: TC e vDif 108,79 e devido 0,00.
  CriarService(8.8123, '1.00', 'tributoCalculado*1.00');
  item := CriarItem(1234.57, ImpostoSeletivoInput.NullInstance());

  resultado := Calcular(item, 0);

  Assert.AreEqual(1234.57, resultado.BaseCalculo.Value, 0.0001, 'base calculada');
  Assert.AreEqual(8.8123, resultado.Aliquota, 0.0001, 'aliquota publicada');
  Assert.AreEqual(108.79, resultado.TributoCalculado, 0.0001, 'tributo calculado publicado');
  Assert.AreEqual(100.00, resultado.GrupoDiferimento.PDif, 0.0001, 'pDif publicado em pontos percentuais');
  Assert.AreEqual(108.79, resultado.GrupoDiferimento.VDif, 0.0001, 'vDif publicado');
  Assert.AreEqual(0.00, resultado.TributoDevido, 0.0001, 'diferimento integral zera o devido');
  Assert.AreEqual(resultado.TributoCalculado,
    resultado.TributoDevido + resultado.GrupoDiferimento.VDif, 0.0001,
    'devido + vDif deve fechar com o tributo calculado publicado');
end;

procedure TTest_CalculoCbsIbsService_Diferimento.teste_DiferimentoParcial_VDifArredondadoUmaVez;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // 2,90 x 1% = 0,029 -> TC 0,03; vDif = arred2(0,029 x 50%) = arred2(0,0145) = 0,01
  // (a metade do TC publicado daria 0,015 -> 0,02). Devido = 0,03 - 0,01 = 0,02.
  CriarService(1, EXPR_PDIF_50, EXPR_VDIF_50);
  item := CriarItem(2.90, ImpostoSeletivoInput.NullInstance());

  resultado := Calcular(item, 0);

  Assert.AreEqual(2.90, resultado.BaseCalculo.Value, 0.0001, 'base calculada');
  Assert.AreEqual(0.03, resultado.TributoCalculado, 0.0001, 'tributo calculado publicado');
  Assert.AreEqual(50.00, resultado.GrupoDiferimento.PDif, 0.0001, 'pDif publicado em pontos percentuais');
  Assert.AreEqual(0.01, resultado.GrupoDiferimento.VDif, 0.0001,
    'vDif consome o tributo calculado exato');
  Assert.AreEqual(0.02, resultado.TributoDevido, 0.0001, 'devido consome o TC publicado');
  Assert.AreEqual(resultado.TributoCalculado,
    resultado.TributoDevido + resultado.GrupoDiferimento.VDif, 0.0001,
    'devido + vDif deve fechar com o tributo calculado publicado');
end;

procedure TTest_CalculoCbsIbsService_Diferimento.teste_DiferimentoPercentualQuatroCasas_PDifPreservado;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // Base 1.000,00 e aliquota de 1%: TC 10,00. pDif de 12,3456% publicado com as 4 casas
  // (12,35 provaria a reducao anterior); vDif = arred2(10 x 0,123456) = 1,23 e devido 8,77.
  CriarService(1, EXPR_PDIF_4_CASAS, EXPR_VDIF_4_CASAS);
  item := CriarItem(1000, ImpostoSeletivoInput.NullInstance());

  resultado := Calcular(item, 0);

  Assert.AreEqual(10.00, resultado.TributoCalculado, 0.0001, 'tributo calculado publicado');
  Assert.AreEqual(12.3456, resultado.GrupoDiferimento.PDif, 0.0001,
    'pDif publicado em pontos percentuais com 4 casas');
  Assert.AreEqual(1.23, resultado.GrupoDiferimento.VDif, 0.0001, 'vDif consome o pDif publicado');
  Assert.AreEqual(8.77, resultado.TributoDevido, 0.0001, 'devido = TC publicado - vDif');
end;

procedure TTest_CalculoCbsIbsService_Diferimento.teste_DiferimentoAcimaDoTributo_DevidoZerado;
var
  item: ItemCalculoInput;
  resultado: ResultadoCbsIbs;
begin
  // pDif de 150% sobre TC de 10,00: vDif 15,00 e devido 0,00 pelo piso zero. Como no
  // Java, o piso do devido faz vDif + devido nao fechar com o TC neste cenario.
  CriarService(1, EXPR_PDIF_150, EXPR_VDIF_150);
  item := CriarItem(1000, ImpostoSeletivoInput.NullInstance());

  resultado := Calcular(item, 0);

  Assert.AreEqual(10.00, resultado.TributoCalculado, 0.0001, 'tributo calculado publicado');
  Assert.AreEqual(150.00, resultado.GrupoDiferimento.PDif, 0.0001, 'pDif publicado em pontos percentuais');
  Assert.AreEqual(15.00, resultado.GrupoDiferimento.VDif, 0.0001, 'vDif acima do tributo calculado');
  Assert.AreEqual(0.00, resultado.TributoDevido, 0.0001, 'piso zero do devido');
  Assert.AreEqual(5.00, resultado.GrupoDiferimento.VDif + resultado.TributoDevido
    - resultado.TributoCalculado, 0.0001,
    'vDif + devido difere do TC quando o vDif ultrapassa o tributo calculado');
end;

procedure TTest_CalculoCbsIbsService_Diferimento.teste_ImpostoSeletivoInformado_SemGuarda_SubtraiDaBase;
var
  item: ItemCalculoInput;
  impostoSeletivo: ImpostoSeletivoInput;
  resultado: ResultadoCbsIbs;
begin
  // Grupo IS presente com IS calculado zero e IS informado 12: a base de 200 vira 188
  // (antes da correcao a guarda do IS calculado mantinha 200).
  CriarService(1, '', '');
  impostoSeletivo := ImpostoSeletivoInput.Create(
    '510', '510001',
    CurrencyNullable.Create(200),
    CurrencyNullable.Create(1),
    'UN',
    CurrencyNullable.Create(12)
  );
  item := CriarItem(200, impostoSeletivo);

  resultado := Calcular(item, 0);

  Assert.AreEqual(188.00, resultado.BaseCalculo.Value, 0.0001,
    'IS informado deve ser subtraido da base mesmo com IS calculado zero');
  Assert.AreEqual(1.88, resultado.TributoCalculado, 0.0001, 'TC sobre a base de 188');
  Assert.AreEqual(1.88, resultado.TributoDevido, 0.0001, 'sem diferimento, devido = TC');
  Assert.IsTrue(resultado.GrupoDiferimento.IsNull(), 'sem expressoes de diferimento o grupo e nulo');
end;

initialization
  TDUnitX.RegisterTestFixture(TTest_CalculoCbsIbsService_Diferimento);

end.
