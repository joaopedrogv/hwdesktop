unit Teste_MemoriaCalculo;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  MemoriaCalculoModelUnit,
  MemoriaCalculoServiceUnit,
  IBSCBSModelUnit,
  IFundamentacaoClassificacaoRepositoryUnit,
  FundamentacaoClassificacaoModelUnit,
  ITratamentosTributariosRepositoryUnit,
  TratamentoTributarioEtdUnit,
  TratamentoClassificacaoModelUnit,
  ResultadoCbsIbsUnit,
  ImpostoSeletivoModelUnit,
  CurrencyNullableUnit,
  ReducaoAliquotaModelUnit,
  ResultadoTributacaoRegularUnit,
  TributacaoCompraGovernamentalModelUnit,
  DiferimentoModelUnit,
  ResultadoGrupoMonofasiaUnit,
  StringNullableUnit,
  DateAndTimeNullableUnit,
  TransferenciaCreditoModelUnit,
  AjusteCompetenciaModelUnit,
  EstornoCreditoModelUnit,
  CreditoPresumidoOperacaoModelUnit,
  CreditoPresumidoIBSZFMModelUnit;

type
  TFakeFundamentacaoMemoriaRepository = class(IFundamentacaoClassificacaoRepository)
  private
    FModelo: FundamentacaoClassificacaoModel;
  public
    constructor Create(const Modelo: FundamentacaoClassificacaoModel); reintroduce;
    function ObterPorClassificacaoTributariaId(
      ClassificacaoTributariaId: Integer; Data: TDate
    ): FundamentacaoClassificacaoModel; override;
  end;

  TFakeTratamentosMemoriaRepository = class(ITratamentosTributariosRepository)
  private
    FTratamento: TratamentoTributarioEtd;
  public
    constructor Create(const Tratamento: TratamentoTributarioEtd); reintroduce;
    function ObterTratamentoTributario(Id: Integer): TratamentoTributarioEtd; override;
  end;

  [TestFixture]
  TTeste_MemoriaCalculo = class
  private
    FFundamentacaoRepo: TFakeFundamentacaoMemoriaRepository;
    FTratamentosRepo: TFakeTratamentosMemoriaRepository;
    FService: IMemoriaCalculoService;

    procedure CriarService(const TemplateMemoria: string);
    function CriarTratamento(): TratamentoTributarioEtd;
    function CriarTributo(const BaseCalculo: CurrencyNullable; Aliquota: Currency): ResultadoCbsIbs;
    function CriarIBSCBS(): IBSCBSModel;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_MemoriaPertenceAoIBSCBSNaOrdemCbsIbsUfIbsMun;

    [Test]
    procedure teste_CstSemGibscbs_UsaBaseInformadaComAliquotaZero;

    [Test]
    procedure teste_FormataMoedaEPercentualEmPtBr;

    [Test]
    procedure teste_CamposNulos_FormatamZero;

    [Test]
    procedure teste_MemoriaDoImpostoSeletivo_EmPtBr;
  end;

implementation

{ TFakeFundamentacaoMemoriaRepository }

constructor TFakeFundamentacaoMemoriaRepository.Create(const Modelo: FundamentacaoClassificacaoModel);
begin
  inherited Create(nil);
  FModelo := Modelo;
end;

function TFakeFundamentacaoMemoriaRepository.ObterPorClassificacaoTributariaId(
  ClassificacaoTributariaId: Integer; Data: TDate): FundamentacaoClassificacaoModel;
begin
  Result := FModelo;
end;

{ TFakeTratamentosMemoriaRepository }

constructor TFakeTratamentosMemoriaRepository.Create(const Tratamento: TratamentoTributarioEtd);
begin
  inherited Create(nil);
  FTratamento := Tratamento;
end;

function TFakeTratamentosMemoriaRepository.ObterTratamentoTributario(Id: Integer): TratamentoTributarioEtd;
begin
  Result := FTratamento;
end;

{ TTeste_MemoriaCalculo }

procedure TTeste_MemoriaCalculo.Setup;
begin
  FFundamentacaoRepo := nil;
  FTratamentosRepo := nil;
  FService := nil;
end;

procedure TTeste_MemoriaCalculo.TearDown;
begin
  FService := nil;
  FTratamentosRepo.Free();
  FFundamentacaoRepo.Free();
  FTratamentosRepo := nil;
  FFundamentacaoRepo := nil;
end;

procedure TTeste_MemoriaCalculo.CriarService(const TemplateMemoria: string);
begin
  FFundamentacaoRepo := TFakeFundamentacaoMemoriaRepository.Create(
    FundamentacaoClassificacaoModel.Create('Norma teste', TemplateMemoria)
  );
  FTratamentosRepo := TFakeTratamentosMemoriaRepository.Create(CriarTratamento());
  FService := MemoriaCalculoService.Create(FFundamentacaoRepo, FTratamentosRepo);
end;

function TTeste_MemoriaCalculo.CriarTratamento: TratamentoTributarioEtd;
var
  sn: StringNullable;
  dn: DateNullable;
begin
  sn := StringNullable.NullInstance();
  dn := DateNullable.NullInstance();
  Result := TratamentoTributarioEtd.Create(
    1,
    'Tratamento teste',
    sn,
    sn,
    '',
    '',
    '',
    sn,
    sn,
    False, False, False, False, False, False,
    0,
    dn
  );
end;

function TTeste_MemoriaCalculo.CriarTributo(
  const BaseCalculo: CurrencyNullable; Aliquota: Currency): ResultadoCbsIbs;
begin
  Result := ResultadoCbsIbs.Create(
    Aliquota,
    BaseCalculo,
    1,
    0,
    0,
    ReducaoAliquotaModel.NullInstance(),
    ResultadoTributacaoRegular.NullInstance(),
    TributacaoCompraGovernamentalModel.NullInstance(),
    DiferimentoModel.NullInstance(),
    ResultadoGrupoMonofasia.NullInstance()
  );
end;

function TTeste_MemoriaCalculo.CriarIBSCBS: IBSCBSModel;
begin
  Result := IBSCBSModel.Create(
    410,
    '410001',
    nil,
    nil,
    TransferenciaCreditoModel.NullInstance(),
    AjusteCompetenciaModel.NullInstance(),
    EstornoCreditoModel.NullInstance(),
    CreditoPresumidoOperacaoModel.NullInstance(),
    CreditoPresumidoIBSZFMModel.NullInstance()
  );
end;

procedure TTeste_MemoriaCalculo.teste_MemoriaPertenceAoIBSCBSNaOrdemCbsIbsUfIbsMun;
var
  ibsCbs: IBSCBSModel;
begin
  ibsCbs := CriarIBSCBS();
  try
    Assert.IsTrue(ibsCbs.MemoriaCalculo.IsNull(), 'Memoria ausente ate ser gerada');

    ibsCbs.SetMemoriaCalculo(MemoriaCalculoModel.Create(
      StringNullable.Create('memoria cbs'),
      StringNullable.Create('memoria ibs uf'),
      StringNullable.Create('memoria ibs mun')
    ));

    Assert.IsFalse(ibsCbs.MemoriaCalculo.IsNull(), 'Memoria deve pertencer ao IBSCBS');
    Assert.AreEqual('memoria cbs', ibsCbs.MemoriaCalculo.Cbs.Value, 'cbs');
    Assert.AreEqual('memoria ibs uf', ibsCbs.MemoriaCalculo.IbsUF.Value, 'ibsUF');
    Assert.AreEqual('memoria ibs mun', ibsCbs.MemoriaCalculo.IbsMun.Value, 'ibsMun');
  finally
    ibsCbs.Free();
  end;
end;

procedure TTeste_MemoriaCalculo.teste_CstSemGibscbs_UsaBaseInformadaComAliquotaZero;
var
  memoria: string;
begin
  CriarService('R$ [base_calculo]|[aliquota_ad_valorem]|[quantidade]');

  memoria := FService.GerarMemoriaCalculoCbsIbs(
    TratamentoClassificacaoModel.Create(1, 1, False, False),
    ResultadoCbsIbs.NullInstance(),
    CurrencyNullable.Create(200),
    1,
    'UN',
    EncodeDate(2026, 1, 1)
  );

  Assert.AreEqual('R$ 200,00|0,00|1,00', memoria,
    'CST sem gIBSCBS usa a base informada e aliquota zero');

  memoria := FService.GerarMemoriaCalculoCbsIbs(
    TratamentoClassificacaoModel.Create(1, 1, False, False),
    ResultadoCbsIbs.NullInstance(),
    CurrencyNullable.NullInstance(),
    1,
    'UN',
    EncodeDate(2026, 1, 1)
  );

  Assert.AreEqual('R$ 0,00|0,00|1,00', memoria,
    'Base informada ausente e formatada como zero');
end;

procedure TTeste_MemoriaCalculo.teste_FormataMoedaEPercentualEmPtBr;
var
  memoria: string;
begin
  CriarService('[base_calculo]|[aliquota_ad_valorem]|[percentual_reducao]');

  memoria := FService.GerarMemoriaCalculoCbsIbs(
    TratamentoClassificacaoModel.Create(1, 1, False, False),
    CriarTributo(CurrencyNullable.Create(1234.5), 8.4),
    CurrencyNullable.NullInstance(),
    1,
    'UN',
    EncodeDate(2026, 1, 1)
  );

  Assert.AreEqual('1.234,50|8,40|0,00', memoria,
    'Moeda e percentual no formato pt-BR');

  memoria := FService.GerarMemoriaCalculoCbsIbs(
    TratamentoClassificacaoModel.Create(1, 1, False, False),
    CriarTributo(CurrencyNullable.Create(0.05), 0.0375),
    CurrencyNullable.NullInstance(),
    1,
    'UN',
    EncodeDate(2026, 1, 1)
  );

  Assert.AreEqual('0,05|0,0375|0,00', memoria,
    'Percentual preserva ate 4 casas');
end;

procedure TTeste_MemoriaCalculo.teste_CamposNulos_FormatamZero;
var
  memoria: string;
begin
  CriarService(
    '[base_calculo]|[aliquota_ad_rem]|[percentual_reducao]|' +
    '[percentual_diferimento]|[valor_diferimento]|[aliquota_desoneracao]|[montante_desoneracao]'
  );

  memoria := FService.GerarMemoriaCalculoCbsIbs(
    TratamentoClassificacaoModel.Create(1, 1, False, False),
    CriarTributo(CurrencyNullable.NullInstance(), 0),
    CurrencyNullable.NullInstance(),
    1,
    'UN',
    EncodeDate(2026, 1, 1)
  );

  Assert.AreEqual('0,00|0,00|0,00|0,00|0,00|0,00|0,00', memoria,
    'Campos nulos e grupos ausentes formatam zero');
end;

procedure TTeste_MemoriaCalculo.teste_MemoriaDoImpostoSeletivo_EmPtBr;
var
  memoria: string;
  tributo: ImpostoSeletivoModel;
begin
  CriarService('R$ [base_calculo]|[aliquota_ad_valorem]|[aliquota_ad_rem]|[quantidade]');

  tributo := ImpostoSeletivoModel.Create(
    0,
    '000',
    1000,
    10,
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    'UN',
    1,
    100
  );

  memoria := FService.GerarMemoriaCalculoImpostoSeletivo(
    TratamentoClassificacaoModel.Create(1, 1, False, False),
    tributo,
    1,
    'UN',
    EncodeDate(2026, 1, 1)
  );

  Assert.AreEqual('R$ 1.000,00|10,00|0,00|1,00', memoria,
    'Memoria do Imposto Seletivo no formato pt-BR');
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_MemoriaCalculo);

end.
