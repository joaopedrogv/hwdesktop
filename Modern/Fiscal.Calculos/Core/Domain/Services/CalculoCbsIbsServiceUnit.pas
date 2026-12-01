unit CalculoCbsIbsServiceUnit;

interface

uses
  TipoTributoEnumUnit, TipoComunsUnit, DoubleNullableUnit, DecimalCalculoUnit, ItemCalculoInputUnit,
  TratamentoClassificacaoModelUnit,
  ResultadoCbsIbsUnit, IPercentualReducaoRepositoryUnit, IAliquotaReferenciaRepositoryUnit, CurrencyNullableUnit,
  IAliquotaPadraoRepositoryUnit, IAliquotaAdRemProdutoRepositoryUnit, ReducaoAliquotaModelUnit, DiferimentoModelUnit,
  ResultadoTributacaoRegularUnit, ResultadoGrupoMonofasiaUnit, ITratamentosTributariosRepositoryUnit,
  IClassificacaoTributariaRepositoryUnit, ClassificacaoTributariaCalculoModelUnit,
  IAliquotaAdValoremServicoRepositoryUnit, IAvaliadorExpressaoAritmeticaServiceUnit,
  TipoEnteGovernamentalEnumUnit, TributacaoCompraGovernamentalModelUnit, ISituacaoTributariaServiceUnit;

type
  /// <summary>
  ///   Responsavel por distribuir as chamadas de calculo do CBS e IBS
  /// </summary>
  ICalculoCbsIbsService = interface
    ['{4C2D9DCF-2CAC-488F-849C-BDD839D7B4C3}']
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

  CalculoCbsIbsService = class(TInterfacedObject, ICalculoCbsIbsService)
  private
    FPercentualReducaoRepo: IPercentualReducaoRepository;
    FAliquotaReferenciaRepo: IAliquotaReferenciaRepository;
    FAliquotaPadraoRepo: IAliquotaPadraoRepository;
    FAliquotaAdRemProdutoRepo: IAliquotaAdRemProdutoRepository;
    FAliquotaAdValoremServicoRepo: IAliquotaAdValoremServicoRepository;
    FTratamentosTribRepo: ITratamentosTributariosRepository;
    FClassificacoesTribRepo: IClassificacaoTributariaRepository;
    FAvaliador: IAvaliadorExpressaoAritmeticaService;
    FSituacaoTributariaService: ISituacaoTributariaService;

    function BuscarAliquotaPadrao(
      TipoTributo: TipoTributoEnum;
      CodigoUf: Integer;
      CodigoMunicipio: Integer;
      Data: TDate
    ): Double;

    function BuscarPercentualReducao(
      ClassificacaoTributariaId: Integer; TipoTributo: TipoTributoEnum; Data: TDate
    ): CurrencyNullable;
    function BuscarAliquotaReferencia(TipoTributo: TipoTributoEnum; Data: TDate): Double;
    function BuscarAliquotaUniformeSetorial(
      const CodioNBS: string; TipoTributo: TipoTributoEnum; ClassificacaoTributariaId: Integer; Data: TDate
    ): Double;
    function BuscarAliquotaFixa(
      TipoTributo: TipoTributoEnum; ClassificacaoTributariaId: Integer; Data: TDate
    ): Double;

    function ObterGrupoReducao(
      AliquotaEfetiva, PercentualReducao: CurrencyNullable; AliquotaDivididaPorCem: Boolean
    ): ReducaoAliquotaModel;

    function ObterGrupoCompraGov(
      TpEnteGov: TipoEnteGovernamental;
      TipoTributo: TipoTributoEnum;
      Aliquota, Valor: Currency
    ): TributacaoCompraGovernamentalModel;

    function ObterGrupoDesoneracao(
      const Cst, cClassTrib: string;
      BaseCalculo, Aliquota: Currency;
      PercentualReducao: CurrencyNullable;
      AliquotaDivididaPorCem, PossuiPercentualReducao: Boolean
    ): ResultadoTributacaoRegular;

    function ObterGrupoDiferimento(ValorDiferimento, PercentualDiferimento: CurrencyNullable): DiferimentoModel;

    function ObterGrupoMonofasia(
      const ClassificacaoTrib: ClassificacaoTributariaCalculoModel;
      Quantidade: Currency; const Aliquota, AliquotaEfetiva: DecimalCalculo;
      TributoCalculado, TributoDevido: Currency; VariacaoPontoPercentual: CurrencyNullable
    ): ResultadoGrupoMonofasia;

    function ObterFatorBioCombustivel(): DecimalCalculo;

    function ObterAliquotaNominal(TipoTributo: TipoTributoEnum; const Item: ItemCalculoInput): CurrencyNullable;
    class function ExpressaoUsaAliquota(const Expressao: string): Boolean; static;
    class function PercentualNominalParaFracaoDecimal(const Percentual: Currency): DecimalCalculo; static;
    class function PercentualNominalParaFracao(const Percentual: Currency): Double; static;
  public
    constructor Create(
      PercentualReducaoRepo: IPercentualReducaoRepository;
      AliquotaReferenciaRepo: IAliquotaReferenciaRepository;
      AliquotaPadraoRepo: IAliquotaPadraoRepository;
      AliquotaAdRemProdutoRepo: IAliquotaAdRemProdutoRepository;
      AliquotaAdValoremServicoRepo: IAliquotaAdValoremServicoRepository;
      TratamentosTribRepo: ITratamentosTributariosRepository;
      ClassificacoesTribRepo: IClassificacaoTributariaRepository;
      Avaliador: IAvaliadorExpressaoAritmeticaService;
      SituacaoTributariaServ: ISituacaoTributariaService
    );

    function Calcular(
      TipoTributo: TipoTributoEnum;
      CodigoUF: Integer;
      CodigoMun: Integer;
      const Item: ItemCalculoInput;
      const Tratamento: TratamentoClassificacaoModel;
      const ValorImpostoSeletivoCalculado: Currency;
      const TratamentoTribRegular: TratamentoClassificacaoModel; // Tratamento regular; usado no recalculo que gera o gRed exigido pelo WS
      TemTributacaoRegular: Boolean;
      Data: TDate;
      TpEnteGov: TipoEnteGovernamental;
      PRedutorCompraGov: Currency
    ): ResultadoCbsIbs;
  end;

implementation

uses
  SysUtils, StrUtils, Math,
  TratamentoTributarioEtdUnit, DateTimeServiceUnit, NumberServiceUnit, ArredondamentoCalculoUnit,
  ResultadoGrupoEtapaMonofasiaUnit, ResultadoGrupoDiferimentoMonofasiaUnit, TratamentoClassificacaoEtdUnit,
  ClassificacaoTributariaEtdUnit, SituacaoTributariaEtdUnit, StringNullableUnit, AliquotaResultadoModelUnit,
  IntegerNullableUnit;

type
  TipoAliquotaEnum = (taPadrao, taUniformeNacional, taUniformeSetorial, taFixa, taSemAliquota, taAliquotaCombinada);

const
  CONST_PBIO                     = 30;
  CONST_PDIF                     = 100;
  CONST_VARIACAO_EAC             = 5;
  CONST_ALIQUOTA_EAC             = 0.1922;
  CONST_ALIQUOTA_GASOLINA_TIPO_A = 0.7925;

function PublicarAliquota(const AFracao: DecimalCalculo): DecimalCalculo;
var
  percentual: DecimalCalculo;
begin
  percentual := ArredondamentoCalculo.FracaoParaPercentual(AFracao);
  percentual := ArredondamentoCalculo.AliquotaPublicada(percentual);
  Result := ArredondamentoCalculo.PercentualParaFracao(percentual);
end;

// O Java publicaria null sem expressao de aliquota; o grupo monofasico publica zero.
function FracaoDaAliquota(const AAliquota: CurrencyNullable): DecimalCalculo;
begin
  if AAliquota.IsNull then
    Result := DecimalCalculo.Zero
  else
    Result := ArredondamentoCalculo.PercentualParaFracao(
      DecimalCalculo.DeCurrency(AAliquota.Value));
end;

{ CalculoCbsIbsService }

constructor CalculoCbsIbsService.Create(
  PercentualReducaoRepo: IPercentualReducaoRepository;
  AliquotaReferenciaRepo: IAliquotaReferenciaRepository;
  AliquotaPadraoRepo: IAliquotaPadraoRepository;
  AliquotaAdRemProdutoRepo: IAliquotaAdRemProdutoRepository;
  AliquotaAdValoremServicoRepo: IAliquotaAdValoremServicoRepository;
  TratamentosTribRepo: ITratamentosTributariosRepository;
  ClassificacoesTribRepo: IClassificacaoTributariaRepository;
  Avaliador: IAvaliadorExpressaoAritmeticaService;
  SituacaoTributariaServ: ISituacaoTributariaService
);
begin
  FPercentualReducaoRepo        := PercentualReducaoRepo;
  FAliquotaReferenciaRepo       := AliquotaReferenciaRepo;
  FAliquotaPadraoRepo           := AliquotaPadraoRepo;
  FAliquotaAdRemProdutoRepo     := AliquotaAdRemProdutoRepo;
  FAliquotaAdValoremServicoRepo := AliquotaAdValoremServicoRepo;
  FTratamentosTribRepo          := TratamentosTribRepo;
  FClassificacoesTribRepo       := ClassificacoesTribRepo;
  FAvaliador                    := Avaliador;
  FSituacaoTributariaService    := SituacaoTributariaServ;
end;

function CalculoCbsIbsService.ObterFatorBioCombustivel: DecimalCalculo;
var
  fator: DecimalCalculo;
begin
  fator := DecimalCalculo.DeInteiro(CONST_PBIO);
  Result := fator.Dividir(DecimalCalculo.DeInteiro(100 - CONST_PBIO));
end;

function CalculoCbsIbsService.ObterGrupoDesoneracao(
  const Cst, cClassTrib: string;
  BaseCalculo, Aliquota: Currency;
  PercentualReducao: CurrencyNullable;
  AliquotaDivididaPorCem, PossuiPercentualReducao: Boolean
): ResultadoTributacaoRegular;
var
  aliquotaEfetiva, tributoDevido, aliquotaPublicada, redutor, um: DecimalCalculo;
  aliquotaCurrency, tributoCurrency: Currency;
begin
  aliquotaEfetiva := DecimalCalculo.DeCurrency(Aliquota);
  aliquotaEfetiva := ArredondamentoCalculo.PercentualParaFracao(aliquotaEfetiva);

  if PossuiPercentualReducao and not PercentualReducao.IsNull then
  begin
    redutor := DecimalCalculo.DeCurrency(PercentualReducao.Value);
    redutor := ArredondamentoCalculo.PercentualParaFracao(redutor);
    um := DecimalCalculo.DeInteiro(1);
    redutor := um.Subtrair(redutor);
    aliquotaEfetiva := aliquotaEfetiva.Multiplicar(redutor);
  end;

  if AliquotaDivididaPorCem then
    aliquotaEfetiva := PublicarAliquota(aliquotaEfetiva);

  tributoDevido := DecimalCalculo.DeCurrency(BaseCalculo);
  tributoDevido := tributoDevido.Multiplicar(aliquotaEfetiva);
  tributoDevido := ArredondamentoCalculo.ValorFiscal(tributoDevido);

  if AliquotaDivididaPorCem then
    aliquotaPublicada := ArredondamentoCalculo.FracaoParaPercentual(aliquotaEfetiva)
  else
    aliquotaPublicada := aliquotaEfetiva;

  aliquotaCurrency := aliquotaPublicada.ParaCurrency;
  tributoCurrency := tributoDevido.ParaCurrency;
  Result := ResultadoTributacaoRegular.Create(
    Cst, cClassTrib, BaseCalculo, aliquotaCurrency, tributoCurrency
  );
end;

function CalculoCbsIbsService.ObterGrupoDiferimento(ValorDiferimento,
  PercentualDiferimento: CurrencyNullable): DiferimentoModel;
var
  percentual, valor: DecimalCalculo;
begin
  if ValorDiferimento.IsNull or PercentualDiferimento.IsNull then
    Result := DiferimentoModel.NullInstance()

  else
  begin
    percentual := DecimalCalculo.DeCurrency(PercentualDiferimento.Value);
    percentual := ArredondamentoCalculo.AliquotaPublicada(percentual);
    valor := DecimalCalculo.DeCurrency(ValorDiferimento.Value);
    valor := ArredondamentoCalculo.ValorFiscal(valor);
    Result := DiferimentoModel.Create(percentual.ParaCurrency, valor.ParaCurrency);
  end;
end;

function CalculoCbsIbsService.ObterGrupoMonofasia(
  const ClassificacaoTrib: ClassificacaoTributariaCalculoModel;
  Quantidade: Currency; const Aliquota, AliquotaEfetiva: DecimalCalculo;
  TributoCalculado, TributoDevido: Currency; VariacaoPontoPercentual: CurrencyNullable
): ResultadoGrupoMonofasia;
var
  grupoGMonoPadrao, grupoGMonoReten, grupoGMonoRet: ResultadoGrupoEtapaMonofasia;
  grupoGMonoDiferimento: ResultadoGrupoDiferimentoMonofasia;
  quantidadePadrao, quantidadeReten, quantidadeRet, aliquotaAdRem,
  valorDiferimento, percentualDiferimento: DecimalCalculo;
begin
  if ClassificacaoTrib.InGrupoMonofasiaPadrao then
  begin
    quantidadePadrao := DecimalCalculo.DeCurrency(Quantidade);
    if ClassificacaoTrib.InGrupoMonofasiaRet then
    begin
      quantidadePadrao := quantidadePadrao.Multiplicar(
        DecimalCalculo.DeCurrency(VariacaoPontoPercentual.Value));
      quantidadePadrao := ArredondamentoCalculo.PercentualParaFracao(quantidadePadrao);
      aliquotaAdRem := AliquotaEfetiva;
    end
    else
      aliquotaAdRem := Aliquota;

    quantidadePadrao := ArredondamentoCalculo.Aliquota(quantidadePadrao, 4);
    aliquotaAdRem := ArredondamentoCalculo.AliquotaPublicada(aliquotaAdRem);
    grupoGMonoPadrao := ResultadoGrupoEtapaMonofasia.Create(
      quantidadePadrao.ParaCurrency,
      aliquotaAdRem.ParaCurrency,
      TributoCalculado
    );
  end
  else
    grupoGMonoPadrao := ResultadoGrupoEtapaMonofasia.NullInstance();

  if ClassificacaoTrib.InGrupoMonofasiaReten then
  begin
    quantidadeReten := DecimalCalculo.DeCurrency(Quantidade);
    quantidadeReten := quantidadeReten.Multiplicar(ObterFatorBioCombustivel());
    quantidadeReten := ArredondamentoCalculo.Aliquota(quantidadeReten, 4);
    aliquotaAdRem := AliquotaEfetiva;
    aliquotaAdRem := ArredondamentoCalculo.AliquotaPublicada(aliquotaAdRem);
    grupoGMonoReten := ResultadoGrupoEtapaMonofasia.Create(
      quantidadeReten.ParaCurrency,
      aliquotaAdRem.ParaCurrency,
      TributoDevido
    );
  end
  else
    grupoGMonoReten := ResultadoGrupoEtapaMonofasia.NullInstance();

  if ClassificacaoTrib.InGrupoMonofasiaRet then
  begin
    quantidadeRet := DecimalCalculo.DeCurrency(Quantidade);
    quantidadeRet := ArredondamentoCalculo.Aliquota(quantidadeRet, 4);
    aliquotaAdRem := Aliquota;
    aliquotaAdRem := ArredondamentoCalculo.AliquotaPublicada(aliquotaAdRem);
    grupoGMonoRet := ResultadoGrupoEtapaMonofasia.Create(
      quantidadeRet.ParaCurrency,
      aliquotaAdRem.ParaCurrency,
      TributoDevido
    );
  end
  else
    grupoGMonoRet := ResultadoGrupoEtapaMonofasia.NullInstance();

  if ClassificacaoTrib.InGrupoMonofasiaDiferimento then
  begin
    valorDiferimento := DecimalCalculo.DeCurrency(TributoCalculado);
    valorDiferimento := valorDiferimento.Subtrair(DecimalCalculo.DeCurrency(TributoDevido));
    percentualDiferimento := ArredondamentoCalculo.FracaoParaPercentual(
      valorDiferimento.Dividir(DecimalCalculo.DeCurrency(TributoCalculado)));
    percentualDiferimento := ArredondamentoCalculo.AliquotaPublicada(percentualDiferimento);
    grupoGMonoDiferimento := ResultadoGrupoDiferimentoMonofasia.Create(
      valorDiferimento.ParaCurrency,
      percentualDiferimento.ParaCurrency
    );
  end
  else
    grupoGMonoDiferimento := ResultadoGrupoDiferimentoMonofasia.NullInstance();

  if not ClassificacaoTrib.InGrupoMonofasiaPadrao
    and not ClassificacaoTrib.InGrupoMonofasiaReten
    and not ClassificacaoTrib.InGrupoMonofasiaRet
    and not ClassificacaoTrib.InGrupoMonofasiaDiferimento
  then
    Result := ResultadoGrupoMonofasia.NullInstance()

  else
    Result := ResultadoGrupoMonofasia.Create( grupoGMonoPadrao, grupoGMonoReten, grupoGMonoRet, grupoGMonoDiferimento );
end;

function CalculoCbsIbsService.ObterGrupoReducao(
  AliquotaEfetiva, PercentualReducao: CurrencyNullable; AliquotaDivididaPorCem: Boolean
): ReducaoAliquotaModel;
var
  pAliqEfet, pRedAliq: Currency;
  valorDecimal: DecimalCalculo;
begin
  if AliquotaEfetiva.IsNull or PercentualReducao.IsNull then
    Result := ReducaoAliquotaModel.NullInstance()

  else
  begin
    if AliquotaDivididaPorCem then
      pAliqEfet := AliquotaEfetiva.Value
    else
    begin
      valorDecimal := DecimalCalculo.DeCurrency(AliquotaEfetiva.Value);
      valorDecimal := ArredondamentoCalculo.PercentualParaFracao(valorDecimal);
      pAliqEfet := valorDecimal.ParaCurrency;
    end;

    pRedAliq := PercentualReducao.Value;

    Result := ReducaoAliquotaModel.Create(pRedAliq, pAliqEfet);
  end;
end;

function CalculoCbsIbsService.BuscarAliquotaPadrao(
  TipoTributo: TipoTributoEnum; CodigoUf, CodigoMunicipio: Integer; Data: TDate
): Double;
var
  aliquota: AliquotaResultadoModel;
  cMun, cUF: IntegerNullable;
  aliquotaDecimal: DecimalCalculo;
begin
  cMun := IntegerNullable.CreateOrNull(CodigoMunicipio);
  cUF := IntegerNullable.CreateOrNull(CodigoUf);

  aliquota := FAliquotaPadraoRepo.ObterAliquota( TipoTributo, cUF, cMun, Data );

  if aliquota = nil then
    raise Exception.CreateFmt(
      'Alíquota de referencia ou padrão não encontrada para o tributo com id %d, UF %s, município %s e data %s',
      [Ord(TipoTributo), cUF.ToText(), cMun.ToText(), DateToStr(Data) ]
    );

  try
    aliquotaDecimal := ArredondamentoCalculo.PercentualParaFracao(DecimalCalculo.DeCurrency(aliquota.ValorAplicavel));
    Result := aliquotaDecimal.ParaDouble;
  finally
    aliquota.Free();
  end;
end;

function CalculoCbsIbsService.BuscarAliquotaReferencia(TipoTributo: TipoTributoEnum; Data: TDate): Double;
var
  aliquota: CurrencyNullable;
  aliquotaDecimal: DecimalCalculo;
begin
  aliquota := FAliquotaReferenciaRepo.ObterPorTipoTributo( TipoTributo, Data );
  if aliquota.IsNull then
    raise Exception.CreateFmt(
      'Alíquota de referência não encontrada para o tributo com id %s e data %s',
      [Ord(TipoTributo), DateToStr(Data) ]
    );

  aliquotaDecimal := ArredondamentoCalculo.PercentualParaFracao(DecimalCalculo.DeCurrency(aliquota.Value));
  Result := aliquotaDecimal.ParaDouble;
end;

function CalculoCbsIbsService.BuscarAliquotaUniformeSetorial(
  const CodioNBS: string; TipoTributo: TipoTributoEnum; ClassificacaoTributariaId: Integer; Data: TDate
): Double;
var
  aliquotaUniformeSetorial: CurrencyNullable;
  aliquotaDecimal: DecimalCalculo;
begin
  aliquotaUniformeSetorial := FAliquotaAdValoremServicoRepo.ObterAliquotaAdValorem(
    CodioNBS, TipoTributo, ClassificacaoTributariaId, Data
  );
  if aliquotaUniformeSetorial.IsNull then
  begin
    aliquotaUniformeSetorial := FAliquotaAdValoremServicoRepo.ObterAliquotaAdValoremPorClassificacaoTributaria(
      TipoTributo, ClassificacaoTributariaId, Data
    );
    if aliquotaUniformeSetorial.IsNull then
      raise Exception.CreateFmt('Alíquota uniforme setorial não encontrada em %s', [ DateService.ParseLocal(Data) ]);
  end;
  aliquotaDecimal := ArredondamentoCalculo.PercentualParaFracao(DecimalCalculo.DeCurrency(aliquotaUniformeSetorial.Value));
  Result := aliquotaDecimal.ParaDouble;
end;

function CalculoCbsIbsService.BuscarPercentualReducao(ClassificacaoTributariaId: Integer; TipoTributo: TipoTributoEnum;
  Data: TDate): CurrencyNullable;
begin
  Result := FPercentualReducaoRepo.ObterporClassTribETributo( ClassificacaoTributariaId, TipoTributo, Data );

  if Result.IsNull then
    raise Exception.CreateFmt('Percentual de redução não encontrado para classificação tributária com id %d e data %s',
      [ ClassificacaoTributariaId, DateService.Parse(Data) ]);
end;

function CalculoCbsIbsService.BuscarAliquotaFixa(
  TipoTributo: TipoTributoEnum; ClassificacaoTributariaId: Integer; Data: TDate
): Double;
var
  aliquotaFixa: CurrencyNullable;
  aliquotaDecimal: DecimalCalculo;
begin
  aliquotaFixa := FAliquotaAdValoremServicoRepo.ObterAliquotaAdValoremPorClassificacaoTributaria(
    TipoTributo, ClassificacaoTributariaId, Data
  );
  if aliquotaFixa.IsNull then
    raise Exception.CreateFmt('Alíquota fixa não encontrada em %s', [ DateService.ParseLocal(Data) ]);

  aliquotaDecimal := ArredondamentoCalculo.PercentualParaFracao(DecimalCalculo.DeCurrency(aliquotaFixa.Value));
  Result := aliquotaDecimal.ParaDouble;
end;

function CalculoCbsIbsService.Calcular(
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

var
  expressaoAliquota, expressaoBaseCalculo, expressaoAliquotaEfetiva, expressaoTributoCalculado, expressaoTributoDevido,
  expressaoPercentualDiferimento, expressaoValorDiferimento: StringNullable;

  tratamentoTrib: TratamentoTributarioEtd;
  tratTribDesoneracao: TratamentoTributarioEtd; // Adicionado para preencher o grupo gRed, ex: 200024
  resultadoCbsIbsRedDeson: ResultadoCbsIbs;
  classificacaoTrib: ClassificacaoTributariaCalculoModel;
  classificacaoItem: ClassificacaoTributariaCalculoModel;
  situacaoTributaria: SituacaoTributariaEtd;
  percentualReducao: CurrencyNullable;
  //inputExpressao: ExpressaoInput;
  variaveisBuilder: IVariaveisAvaliadorBuilder;
  variaveis: VariaveisAvaliador;
  grupoReducao: ReducaoAliquotaModel;
  grupoDesoneracao: ResultadoTributacaoRegular;
  compraGovernamental: TributacaoCompraGovernamentalModel;
  //grupoDiferimento: DiferimentoModel;
  cst, cClassTrib: string;
  possuiAjuste, possuiPercentualReducao, aliquotaDivididaPorCem: Boolean;
  aliquotaInformadaAplicada: Boolean;
  aliquotaInformada: CurrencyNullable;
  tipoAliquota: TipoAliquotaEnum;
  //TemTributacaoRegular: Boolean;

  valorAjuste, valorRedutor, baseCalculoInformada, quantidade, impostoSeletivoInformado,
  valorAliquotaPadraoOuReferencia, valorAliquotaReferencia, valorAliquotaAdValorem, valorAliquotaAdRem,
  valorPercentualReducao, valorAliquota: DoubleNullable;
  valorAliquotaAdRemPrincipal, valorAliquotaAdRemSecundaria, variacaoPontoPercentual: CurrencyNullable;
  resultadoAliquota, resultadoAliquotaEfetiva, resultadoBaseCalculo,
  resultadoTributoCalculado, resultadoTributoDevido,
  resultadoPercentualDiferimento, resultadoValorDiferimento: CurrencyNullable;
  resultadoAliquotaDecimal, resultadoAliquotaEfetivaDecimal, resultadoBaseCalculoDecimal,
  resultadoTributoCalculadoDecimal, resultadoTributoDevidoDecimal,
  resultadoPercentualDiferimentoDecimal, resultadoValorDiferimentoDecimal,
  tributoCalculadoExato, percentualDiferimento: DecimalCalculo;
  fatorPercentual, aliquotaDecimal, aliquotaPublicadaDecimal, pBio, pDif: DecimalCalculo;
  aliquotaFinal: Currency;
begin
  cst := '';
  cClassTrib := '';
  compraGovernamental := TributacaoCompraGovernamentalModel.NullInstance();
  //exprBuilder := nil;
  //valorAliquota := NULL_NUMBER;

  tratamentoTrib := FTratamentosTribRepo.ObterTratamentoTributario( Tratamento.IdTratamentoTributario );
  classificacaoTrib := FClassificacoesTribRepo.ObterClassificacaoCalculo( Tratamento.IdClassificacaoTributaria );

  situacaoTributaria := FSituacaoTributariaService.ConsultarSituacaoTributariaPorCodigo(Item.CST, TipoTributo, Data);

  if TemTributacaoRegular then
  begin
    cst := Item.TributacaoRegular.CST;
    cClassTrib := Item.TributacaoRegular.cClassTrib;
  end;

  expressaoAliquota              := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoAliquota.Value);
  expressaoBaseCalculo           := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoBaseCalculo);
  expressaoAliquotaEfetiva       := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoAliquotaEfetiva.Value);
  expressaoTributoCalculado      := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoTributoCalculado);
  expressaoTributoDevido         := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoTributoDevido);
  expressaoPercentualDiferimento := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoPercentualDiferimento.Value);
  expressaoValorDiferimento      := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoValorDiferimento.Value);

  possuiAjuste := tratamentoTrib.InPossuiAjuste;
  if possuiAjuste then
    raise Exception.CreateFmt('Falta implementar ajuste - Id %d - cClassTrib: %s', [classificacaoTrib.Id, classificacaoTrib.Codigo]);

  {
  boolean incompativelComSuspensao = tratamentoTributario.isInIncompativelComSuspensao();
  boolean exigeGrupoDesoneracao = tratamentoTributario.isInExigeGrupoDesoneracao();
  boolean possuiAjuste = tratamentoTributario.isInPossuiAjuste();
  boolean possuiRedutor = tratamentoTributario.isInPossuiRedutor();
  }

  possuiPercentualReducao := tratamentoTrib.InPossuiPercentualReducao;

  valorPercentualReducao.SetNull();
  valorAjuste.SetNull();
  valorRedutor.SetNull();
  percentualReducao := CurrencyNullable.NullInstance();

  baseCalculoInformada.SetValue( Item.BaseCalculo.Value );
  quantidade.SetValue( Item.QuantidadeEfetiva );
  impostoSeletivoInformado.SetNull();

  if not Item.ImpostoSeletivo.IsNull then
    impostoSeletivoInformado.SetValue( item.ImpostoSeletivo.ValorImpostoSeletivoInformado );

  /////////////////////////////////
  valorAliquotaPadraoOuReferencia.SetNull();
  valorAliquotaReferencia.SetNull();
  valorAliquotaAdValorem.SetNull();
  valorAliquotaAdRem.SetNull();
  valorAliquota.SetNull();
  // para tratar a monofasia
  valorAliquotaAdRemPrincipal.SetNull();
  valorAliquotaAdRemSecundaria.SetNull();
  variacaoPontoPercentual.SetNull();
  pBio := DecimalCalculo.Zero;
  pDif := DecimalCalculo.Zero;
  /////////////////////////////////

  /////////////////////////////
  resultadoAliquota.SetNull();
  resultadoAliquotaEfetiva.SetNull();
  resultadoBaseCalculo.SetNull();
  resultadoTributoCalculado.SetNull();
  // novos
  resultadoTributoDevido.SetNull();
  resultadoPercentualDiferimento.SetNull();
  resultadoValorDiferimento.SetNull();
  resultadoAliquotaDecimal := DecimalCalculo.Zero;
  resultadoAliquotaEfetivaDecimal := DecimalCalculo.Zero;
  /////////////////////////////

  if possuiPercentualReducao then
  begin
    percentualReducao := BuscarPercentualReducao(classificacaoTrib.Id, TipoTributo, Data);


    fatorPercentual := ArredondamentoCalculo.PercentualParaFracao(DecimalCalculo.DeCurrency(percentualReducao.Value));
    valorPercentualReducao.SetValue( fatorPercentual.ParaDouble );
  end;

  tipoAliquota := TipoAliquotaEnum( IndexText(classificacaoTrib.TipoAliquota,
    ['Padrao', 'Uniforme nacional (referencia)', 'Uniforme setorial', 'Fixa', 'Sem aliquota',
     'Aliquotas Combinadas (Ad Valorem e Ad Rem)']
  ));

  // Ajuste para 510001: o Java forca o tipo "Padrao" (CalculoCbsIbsService.java:209-215).
  if classificacaoTrib.Codigo = '510001' then
    tipoAliquota := taPadrao;

  aliquotaInformada := ObterAliquotaNominal(TipoTributo, Item);
  aliquotaInformadaAplicada := False;
  aliquotaDivididaPorCem := False;
  case tipoAliquota of
    taPadrao:
      begin
        if not aliquotaInformada.IsNull then
        begin
          valorAliquota.SetValue( PercentualNominalParaFracao(aliquotaInformada.Value) );
          aliquotaInformadaAplicada := True;
        end
        else
          valorAliquota.SetValue( BuscarAliquotaPadrao( TipoTributo, CodigoUF, CodigoMun, Data ));
        aliquotaDivididaPorCem := True;
      end;

    taUniformeNacional:
      begin
        if not aliquotaInformada.IsNull then
        begin
          valorAliquota.SetValue( PercentualNominalParaFracao(aliquotaInformada.Value) );
          aliquotaInformadaAplicada := True;
        end
        else
          valorAliquota.SetValue( BuscarAliquotaReferencia( TipoTributo, Data ));
        aliquotaDivididaPorCem := True;
      end;

    taUniformeSetorial:
      // esse tipo de alíquota provavelmente vai exigir vínculo com cClassTrib para serviços financeiros
      begin
        if tratamentoTrib.InPossuiMonofasia then
        begin
          valorAliquotaAdRemPrincipal.SetValue( CONST_ALIQUOTA_GASOLINA_TIPO_A );
          valorAliquotaAdRemSecundaria.SetValue( CONST_ALIQUOTA_EAC );
          pBio := ArredondamentoCalculo.PercentualParaFracao(DecimalCalculo.DeInteiro(CONST_PBIO));
          pDif := ArredondamentoCalculo.PercentualParaFracao(DecimalCalculo.DeInteiro(CONST_PDIF));
          variacaoPontoPercentual.SetValue( CONST_VARIACAO_EAC );
        end
        else
        begin
          if not aliquotaInformada.IsNull then
          begin
            valorAliquota.SetValue( PercentualNominalParaFracao(aliquotaInformada.Value) );
            aliquotaInformadaAplicada := True;
          end
          else
            valorAliquota.SetValue( BuscarAliquotaUniformeSetorial( Item.NBS, TipoTributo, classificacaoTrib.Id, Data ));
          aliquotaDivididaPorCem := True;
        end;
      end;

    taFixa:
      begin
        if not aliquotaInformada.IsNull then
        begin
          valorAliquota.SetValue( PercentualNominalParaFracao(aliquotaInformada.Value) );
          aliquotaInformadaAplicada := True;
        end
        else
          valorAliquota.SetValue( BuscarAliquotaFixa( TipoTributo, classificacaoTrib.Id, Data ));
        aliquotaDivididaPorCem := True;
      end;

    taSemAliquota:
      begin
        if not aliquotaInformada.IsNull then
        begin
          valorAliquota.SetValue( PercentualNominalParaFracao(aliquotaInformada.Value) );
          aliquotaInformadaAplicada := True;
          aliquotaDivididaPorCem := True;
        end
        else
          // fixar o valor 0 no tratamento tributário, por enquanto
          valorAliquota.SetValue( ZeroValue );
      end;

    taAliquotaCombinada:
      // para fazer
      ;

    else
      raise Exception.CreateFmt('Tipo de alíquota (%s) desconhecido para cClassTrib %s e CST %s',
        [ classificacaoTrib.TipoAliquota, classificacaoTrib.Codigo, cst ]);
  end;

  variaveisBuilder := VariaveisAvaliadorBuilder.Create()
    .Aliquota(valorAliquota.Value)
    .Quantidade(quantidade.Value)
    .PercentualReducao(valorPercentualReducao.Value)
    .AliquotaPadraoOuReferencia(valorAliquotaPadraoOuReferencia.Value)
    .AliquotaReferencia(valorAliquotaReferencia.Value)
    .AliquotaAdValorem(valorAliquotaAdValorem.Value)
    .AliquotaAdRem(valorAliquotaAdRem.Value)
    .Ajuste(valorAjuste.Value)
    .Redutor(valorRedutor.Value)
    .AliquotaAdRemPrincipal(valorAliquotaAdRemPrincipal.Value)
    .AliquotaAdRemSecundaria(valorAliquotaAdRemSecundaria.Value)
    .VariacaoPontoPercentual(variacaoPontoPercentual.Value)
    .SetPBio(pBio)
    // No Java o pDif alimenta a mesma variavel do percentual de diferimento.
    .SetPercentualDiferimento(pDif);

  //putExpressao := exprBuilder.Build();

  // As aliquotas e o pDif publicados internamente ficam em percentual (Currency); os
  // grupos convertem para fracao apenas as aliquotas ao replicar as formulas do Java.
  {$REGION 'Aliquota'}
  if aliquotaInformadaAplicada and not ExpressaoUsaAliquota(expressaoAliquota.Value) then
  begin
    // A aliquota nominal informada prevalece sobre uma expressao fixa persistida,
    // como "0" ou "2.08/100".
    resultadoAliquotaDecimal := PercentualNominalParaFracaoDecimal(aliquotaInformada.Value);
    if aliquotaDivididaPorCem then
      resultadoAliquotaDecimal := PublicarAliquota(resultadoAliquotaDecimal);
    aliquotaPublicadaDecimal := ArredondamentoCalculo.FracaoParaPercentual(resultadoAliquotaDecimal);
    aliquotaPublicadaDecimal := ArredondamentoCalculo.AliquotaPublicada(aliquotaPublicadaDecimal);
    resultadoAliquota.SetValue(aliquotaPublicadaDecimal.ParaCurrency);
  end
  else if not expressaoAliquota.IsNullOrWhiteSpace() then
  begin
    variaveis := variaveisBuilder.Build();
    resultadoAliquotaDecimal := FAvaliador.Evaluate( expressaoAliquota.Value, variaveis );
    if aliquotaDivididaPorCem then
      resultadoAliquotaDecimal := PublicarAliquota(resultadoAliquotaDecimal);
    aliquotaPublicadaDecimal := ArredondamentoCalculo.FracaoParaPercentual(resultadoAliquotaDecimal);
    aliquotaPublicadaDecimal := ArredondamentoCalculo.AliquotaPublicada(aliquotaPublicadaDecimal);
    resultadoAliquota.SetValue(aliquotaPublicadaDecimal.ParaCurrency);
  end;
  variaveisBuilder.SetAliquota(resultadoAliquotaDecimal);
  {$ENDREGION}

  {$REGION 'AliquotaEfetiva'}
  // A variavel pRedutorCompraGov fica disponivel apenas na avaliacao da expressao
  // de aliquota efetiva (espelho de CalculoCbsIbsService.java variaveis1).
  variaveisBuilder.PRedutorCompraGov(PRedutorCompraGov);
  if not expressaoAliquotaEfetiva.IsNullOrWhiteSpace() then
  begin
    variaveis := variaveisBuilder.Build();
    resultadoAliquotaEfetivaDecimal := FAvaliador.Evaluate( expressaoAliquotaEfetiva.Value, variaveis );
    if aliquotaDivididaPorCem then
      resultadoAliquotaEfetivaDecimal := PublicarAliquota(resultadoAliquotaEfetivaDecimal);
    aliquotaPublicadaDecimal := ArredondamentoCalculo.FracaoParaPercentual(resultadoAliquotaEfetivaDecimal);
    aliquotaPublicadaDecimal := ArredondamentoCalculo.AliquotaPublicada(aliquotaPublicadaDecimal);
    resultadoAliquotaEfetiva.SetValue(aliquotaPublicadaDecimal.ParaCurrency);
  end;
  variaveisBuilder.SetAliquotaEfetiva(resultadoAliquotaEfetivaDecimal);
  {$ENDREGION}

  {$REGION 'BaseCalculo'}
  variaveisBuilder
    .ImpostoSeletivoInformado(impostoSeletivoInformado.Value)
    .BaseCalculoInformada(baseCalculoInformada.Value )
    .ImpostoSeletivoCalculado(ValorImpostoSeletivoCalculado);

  variaveis := variaveisBuilder.Build();
  resultadoBaseCalculoDecimal := FAvaliador.Evaluate( expressaoBaseCalculo.Value, variaveis);
  if not tratamentoTrib.InPossuiMonofasia then
    resultadoBaseCalculoDecimal := ArredondamentoCalculo.ValorFiscal(resultadoBaseCalculoDecimal);
  if resultadoBaseCalculoDecimal.MenorQue(DecimalCalculo.Zero) then
  begin
    resultadoBaseCalculoDecimal := DecimalCalculo.Zero;
            // aqui deveria ser lançada uma exceção
            // flexibilidade para a plataforma
  end;

  resultadoBaseCalculo.SetValue( resultadoBaseCalculoDecimal.ParaCurrency );
  variaveisBuilder.SetBaseCalculo(resultadoBaseCalculoDecimal);
  {$ENDREGION}

  {$REGION 'TributoCalculado'}
  variaveis := variaveisBuilder.Build();
  tributoCalculadoExato := FAvaliador.Evaluate(expressaoTributoCalculado.Value, variaveis);
  resultadoTributoCalculadoDecimal := ArredondamentoCalculo.ValorFiscal(tributoCalculadoExato);
  resultadoTributoCalculado.SetValue( resultadoTributoCalculadoDecimal.ParaCurrency );

  // O tributo devido e a monofasia usam o valor publicado; o diferimento usa o exato.
  variaveisBuilder.SetTributoCalculado(resultadoTributoCalculadoDecimal);
  {$ENDREGION}

  {$REGION 'TributoDevido'}
  if not ExpressaoTributoDevido.IsNullOrWhiteSpace() then
  begin
    variaveis := variaveisBuilder.Build();
    resultadoTributoDevidoDecimal := FAvaliador.Evaluate(expressaoTributoDevido.Value, variaveis);
    resultadoTributoDevidoDecimal := ArredondamentoCalculo.ValorFiscal(resultadoTributoDevidoDecimal);
    resultadoTributoDevido.SetValue(resultadoTributoDevidoDecimal.ParaCurrency);
  end;
  {$ENDREGION}

  {$REGION 'PercentualDiferimento e ValorDiferimento'}
  if not expressaoPercentualDiferimento.IsNullOrWhiteSpace()
    and not expressaoValorDiferimento.IsNullOrWhiteSpace() then
  begin
    variaveis := variaveisBuilder.Build();
    resultadoPercentualDiferimentoDecimal := FAvaliador.Evaluate(
      ExpressaoPercentualDiferimento.Value, variaveis
    );
    resultadoPercentualDiferimentoDecimal := PublicarAliquota(resultadoPercentualDiferimentoDecimal);
    // O pDif publicado fica em percentual; a expressao de vDif recebe a fracao.
    percentualDiferimento := ArredondamentoCalculo.FracaoParaPercentual(resultadoPercentualDiferimentoDecimal);
    percentualDiferimento := ArredondamentoCalculo.AliquotaPublicada(percentualDiferimento);
    resultadoPercentualDiferimento.SetValue(percentualDiferimento.ParaCurrency);
    variaveisBuilder.SetPercentualDiferimento(
      ArredondamentoCalculo.PercentualParaFracao(DecimalCalculo.DeCurrency(resultadoPercentualDiferimento.Value)));
    variaveisBuilder.SetTributoCalculado(tributoCalculadoExato);

    variaveis := variaveisBuilder.Build();
    resultadoValorDiferimentoDecimal := FAvaliador.Evaluate(
      expressaoValorDiferimento.Value, variaveis
    );
    resultadoValorDiferimentoDecimal := ArredondamentoCalculo.ValorFiscal(resultadoValorDiferimentoDecimal);
    resultadoValorDiferimento.SetValue(resultadoValorDiferimentoDecimal.ParaCurrency);

    // O diferimento e descontado uma unica vez do tributo calculado publicado.
    resultadoTributoDevidoDecimal := resultadoTributoCalculadoDecimal.Subtrair(resultadoValorDiferimentoDecimal);
    if resultadoTributoDevidoDecimal.MenorQue(DecimalCalculo.Zero) then
      resultadoTributoDevidoDecimal := DecimalCalculo.Zero;
    resultadoTributoDevido.SetValue(resultadoTributoDevidoDecimal.ParaCurrency);
  end;
  {$ENDREGION}


  if not situacaoTributaria.InGrupoIbsCbs then
  begin
    Result := ResultadoCbsIbs.NullInstance();
    Exit;
  end;

  {$REGION 'Grupo Reducao e Grupo Desoneracao'}
  if TemTributacaoRegular then
  begin
    // No fluxo do item com desoneracao, o tratamento principal e o regular; o
    // tratamento do item (200022/200024, por exemplo) chega em TratamentoTribRegular.
    // O gRed deve considerar a classificacao do ITEM, nao a regular.
    classificacaoItem := ClassificacaoTributariaCalculoModel.NullInstance();
    if not TratamentoTribRegular.IsNull then
      classificacaoItem := FClassificacoesTribRepo.ObterClassificacaoCalculo(
        TratamentoTribRegular.IdClassificacaoTributaria);

    if classificacaoTrib.InGrupoReducao or
       ((TpEnteGov = tegUnassigned) and classificacaoItem.InGrupoReducao) then
    begin
      if TpEnteGov <> tegUnassigned then
      begin
        // Compra governamental: nao suprimir o grupo de reducao com tributacao
        // regular + compra gov (espelho de CalculoCbsIbsService.java v0039).
        grupoReducao := ObterGrupoReducao(
          resultadoAliquotaEfetiva, percentualReducao, aliquotaDivididaPorCem
        );
      end
      else
      begin
        // DIFERENCA DELIBERADA EM RELACAO AO JAVA v0073.
        // O Java (CalculoCbsIbsService.java:505) devolve grupoReducao = null em
        // tributacao regular sem ente governamental. O WS da NFe, porem, rejeita a
        // nota nesse cenario ("Nao informado o grupo de reducao de aliquota
        // Estadual"), mesmo com o gTribRegular preenchido. Por isso o ERP mantem o
        // workaround da v0029 abaixo: recalcula o item sem o tratamento regular e
        // publica o gRed resultante. Nao suprimir sem antes validar o WS.
        resultadoCbsIbsRedDeson :=  Self.Calcular(
          TipoTributo,
          CodigoUF,
          CodigoMun,
          Item,
          TratamentoTribRegular,
          ValorImpostoSeletivoCalculado,
          TratamentoClassificacaoModel.NullInstance(),
          False,
          Data,
          TpEnteGov,
          PRedutorCompraGov
        );
        grupoReducao := resultadoCbsIbsRedDeson.GrupoReducao;
      end;
    end
    else
      grupoReducao := ReducaoAliquotaModel.NullInstance();

    grupoDesoneracao := ObterGrupoDesoneracao( cst, cClassTrib,
      resultadoBaseCalculo.Value,
      resultadoAliquota.Value,
      percentualReducao,
      aliquotaDivididaPorCem,
      possuiPercentualReducao
    );
  end
  else
  begin
    if classificacaoTrib.InGrupoReducao then
      grupoReducao := ObterGrupoReducao(resultadoAliquotaEfetiva, percentualReducao, aliquotaDivididaPorCem)
    else
      grupoReducao := ReducaoAliquotaModel.NullInstance();

    grupoDesoneracao := ResultadoTributacaoRegular.NullInstance();
  end;

  {$REGION 'Regra do Java v0073 (CalculoCbsIbsService.java:505) mantida apenas como registro; o WS da NFe exige o gRed e a regra ativa e a do ramo acima'}
  {
  if not classificacaoTrib.InGrupoReducao or TemTributacaoRegular then
    grupoReducao := ReducaoAliquotaModel.NullInstance()
  else
    grupoReducao := ObterGrupoReducao( resultadoAliquotaEfetiva, valorPercentualReducao, aliquotaDivididaPorCem );

  if TemTributacaoRegular then
    grupoDesoneracao := ObterGrupoDesoneracao( cst, cClassTrib,
      resultadoBaseCalculo.Value, resultadoAliquota.Value, valorPercentualReducao, aliquotaDivididaPorCem, possuiPercentualReducao
    )
  else
    grupoDesoneracao := ResultadoTributacaoRegular.NullInstance();
  }
  {$ENDREGION}

  {$ENDREGION}

  if TemTributacaoRegular then
    aliquotaFinal := ZeroValue
  else
  begin
    aliquotaDecimal := resultadoAliquotaDecimal;
    if aliquotaDivididaPorCem then
      aliquotaDecimal := ArredondamentoCalculo.FracaoParaPercentual(aliquotaDecimal);
    aliquotaDecimal := ArredondamentoCalculo.AliquotaPublicada(aliquotaDecimal);
    aliquotaFinal := aliquotaDecimal.ParaCurrency;
  end;

  compraGovernamental := ObterGrupoCompraGov(
    TpEnteGov,
    TipoTributo,
    resultadoAliquotaEfetiva.Value,
    resultadoTributoDevido.Value
  );

  Result := ResultadoCbsIbs.Create(
    aliquotaFinal,
    resultadoBaseCalculo,
    quantidade.Value,
    NumberService.IfThenCurr(TemTributacaoRegular, ZeroValue, resultadoTributoCalculado.Value),
    NumberService.IfThenCurr(TemTributacaoRegular, ZeroValue, resultadoTributoDevido.Value),
    grupoReducao,
    grupoDesoneracao{e isso mesmo, na calculadora java esta assim},
    compraGovernamental,
    ObterGrupoDiferimento(resultadoValorDiferimento, resultadoPercentualDiferimento),
    ObterGrupoMonofasia(
      classificacaoTrib,
      Item.QuantidadeEfetiva,
      FracaoDaAliquota(resultadoAliquota),
      FracaoDaAliquota(resultadoAliquotaEfetiva),
      resultadoTributoCalculado.Value,
      resultadoTributoDevido.Value,
      variacaoPontoPercentual
    )
  );
end;

function CalculoCbsIbsService.ObterAliquotaNominal(TipoTributo: TipoTributoEnum;
  const Item: ItemCalculoInput): CurrencyNullable;
begin
  Result := CurrencyNullable.NullInstance();

  if Item.AliquotasNominais.IsNull then
    Exit;

  case TipoTributo of
    tbtCBS: Result := Item.AliquotasNominais.Cbs;
    tbtIBSUF: Result := Item.AliquotasNominais.IbsEstadual;
    tbtIBSMun: Result := Item.AliquotasNominais.IbsMunicipal;
    else
      Result := CurrencyNullable.NullInstance();
  end;
end;

class function CalculoCbsIbsService.PercentualNominalParaFracaoDecimal(const Percentual: Currency): DecimalCalculo;
begin
  // Percentual (4 casas) -> fracao exata; nao passa por Currency depois da divisao,
  // para preservar nominais com 3-4 casas percentuais (ex.: 3.285 -> 0.03285).
  Result := ArredondamentoCalculo.PercentualParaFracao(DecimalCalculo.DeCurrency(Percentual));
end;

class function CalculoCbsIbsService.PercentualNominalParaFracao(const Percentual: Currency): Double;
var
  fracao: DecimalCalculo;
begin
  fracao := PercentualNominalParaFracaoDecimal(Percentual);
  Result := fracao.ParaDouble;
end;

class function CalculoCbsIbsService.ExpressaoUsaAliquota(const Expressao: string): Boolean;
var
  texto: string;
  i: Integer;
  c: Char;
begin
  Result := False;

  if Trim(Expressao) = '' then
    Exit;

  // \baliquota\b: troca todo caractere que nao forma palavra por espaco e
  // procura o token isolado, sem casar com aliquotaEfetiva ou aliquotaAdRem.
  // Case-sensitive, como o matches do Java.
  texto := Expressao;
  for i := 1 to Length(texto) do
  begin
    c := texto[i];
    if not (((c >= 'a') and (c <= 'z')) or ((c >= 'A') and (c <= 'Z'))
      or ((c >= '0') and (c <= '9')) or (c = '_')) then
      texto[i] := ' ';
  end;

  Result := Pos(' aliquota ', ' ' + texto + ' ') > 0;
end;

function CalculoCbsIbsService.ObterGrupoCompraGov(
  TpEnteGov: TipoEnteGovernamental;
  TipoTributo: TipoTributoEnum;
  Aliquota, Valor: Currency
): TributacaoCompraGovernamentalModel;
var
  pAliq, vTrib: Currency;
begin
  if TpEnteGov = tegUnassigned then
  begin
    Result := TributacaoCompraGovernamentalModel.NullInstance();
    Exit;
  end;

  // A aliquota efetiva ja chega publicada em percentual; o Java a obtem com
  // movePointRight(2) sobre a fracao, sem dividir por 100.
  pAliq := Aliquota;
  vTrib := Valor;

  case TipoTributo of
    tbtCBS:
      Result := TributacaoCompraGovernamentalModel.Create( 0, 0, 0, 0, pAliq, vTrib );
    tbtIBSUF:
      Result := TributacaoCompraGovernamentalModel.Create( pAliq, vTrib, 0, 0, 0, 0 );
    tbtIBSMun:
      Result := TributacaoCompraGovernamentalModel.Create( 0, 0, pAliq, vTrib, 0, 0 );
  else
    raise Exception.CreateFmt('Tributo %d não possui compra governamental', [Ord(TipoTributo)]);
  end;
end;

end.
