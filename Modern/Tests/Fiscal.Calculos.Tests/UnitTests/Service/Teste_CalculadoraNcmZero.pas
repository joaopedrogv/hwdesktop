unit Teste_CalculadoraNcmZero;

interface

uses
  DUnitX.TestFramework,
  ProcessamentoItemServiceNovoUnit,
  PreparacaoResultadoUnit,
  CalcularTributoInputUnit,
  ItemCalculoInputUnit,
  ImpostoSeletivoInputUnit,
  TributacaoRegularInputUnit,
  ComponentesBaseCalculoInputUnit,
  CompraGovernamentalInputUnit,
  CurrencyNullableUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  TipoDfeEtdUnit,
  OperacaoTributacaoModelUnit,
  TributosModelUnit,
  ICalculoTributoServiceUnit,
  INcmsRepositoryUnit,
  NcmEtdUnit,
  INbsRepositoryUnit,
  NbsEtdUnit,
  ITributoSituacaoTributariaRepositoryUnit,
  TributoSituacaoTributariaEtdUnit,
  TipoTributoEnumUnit,
  ITratamentoClassificacaoRepositoryUnit,
  TratamentoClassificacaoEtdUnit,
  TratamentoClassificacaoModelUnit,
  AliquotaAdValoremDTOUnit,
  IAliquotaAdValoremProdutoRepositoryUnit,
  IAliquotaAdValoremServicoRepositoryUnit,
  IAliquotaAdRemProdutoRepositoryUnit,
  AliquotaAdRemModelUnit,
  RedutorCompraGovernamentalServiceUnit,
  TipoEnteGovernamentalEnumUnit,
  IClassificacaoTributariaServiceUnit,
  ClassificacaoTributariaModelUnit,
  ClassificacaoTributariaCalculoModelUnit,
  NcmAplicavelServiceUnit,
  NbsAplicavelServiceUnit,
  ValidacaoOutputUnit,
  IBaseCalculoUnificadaServiceUnit,
  BaseCalculoUnificadaServiceUnit,
  INcmAplicavelRepositoryUnit,
  INbsAplicavelRepositoryUnit,
  NcmAplicavelEtdUnit,
  NbsAplicavelEtdUnit,
  ITipoDfeClassificacaoRepositoryUnit,
  TipoDfeClassificacaoEtdUnit,
  NomenclaturaServiceUnit,
  TipoDfeClassificacaoServiceUnit,
  ValidacaoNomenclaturaServiceUnit,
  ModoValidacaoNomenclaturaEnumUnit;

type
  TFakeCalculoTributoService = class(TInterfacedObject, ICalculoTributoService)
  public
    Chamadas: Integer;
    OperacaoRecebida: OperacaoTributacaoModel;
    function Calcular(const Operacao: OperacaoTributacaoModel): TributosModel;
  end;

  TFakeNcmsRepository = class(INcmsRepository)
  public
    constructor Create; reintroduce;
    function ObterNcm(const Ncm: string; Data: TDate): NcmEtd; override;
    function ObterNcmMaisRecente(const Ncm: string): NcmEtd; override;
  end;

  TFakeNbsRepository = class(INbsRepository)
  public
    constructor Create; reintroduce;
    function ObterNbs(const Nbs: string; Data: TDate): NbsEtd; override;
  end;

  TFakeTributoSituacaoTributariaRepository = class(ITributoSituacaoTributariaRepository)
  public
    constructor Create; reintroduce;
    function Obter(const CST: string; TipoTributoId: TipoTributoEnum; Data: TDate): TributoSituacaoTributariaEtd; override;
  end;

  TFakeTratamentoClassificacaoRepository = class(ITratamentoClassificacaoRepository)
  public
    constructor Create; reintroduce;
    function ObterTratamentoClassificacaomodel(ClassificacaoFiscalId: Integer; Data: TDate): TratamentoClassificacaoModel; override;
    function ObterTratamentoClassificacao(ClassificacaoFiscalId: Integer; Data: TDate): TratamentoClassificacaoEtd; override;
    function ObterTratamentoClassificacao(const cClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate): TratamentoClassificacaoEtd; override;
  end;

  TFakeAliquotaAdValoremProdutoRepository = class(IAliquotaAdValoremProdutoRepository)
  public
    constructor Create; reintroduce;
    function ObterAliquota(const Ncm: string; TipoTributo: TipoTributoEnum; Data: TDate): CurrencyNullable; override;
    function ExisteNcmAdValorem(const Ncm: string; Data: TDate): Boolean; override;
    function BuscarAliquotaAdValorem(const Ncm: string; Data: TDate): AliquotaAdValoremDTO; override;
  end;

  TFakeAliquotaAdValoremServicoRepository = class(IAliquotaAdValoremServicoRepository)
  public
    constructor Create; reintroduce;
    function ObterAliquotaAdValorem(const Nbs: string; TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate): CurrencyNullable; override;
    function ObterAliquotaAdValoremPorClassificacaoTributaria(TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate): CurrencyNullable; override;
    function ExisteNbsAdValorem(const Nbs: string; Data: TDate): Boolean; override;
    function BuscarAliquotaAdValorem(const Nbs: string; Data: TDate): AliquotaAdValoremDTO; override;
  end;

  TFakeAliquotaAdRemProdutoRepository = class(IAliquotaAdRemProdutoRepository)
  public
    constructor Create; reintroduce;
    function ObterAliquotaAdRem(const Ncm: string; TipoTributo: TipoTributoEnum; Data: TDate): AliquotaAdRemModel; override;
    function ExisteAliquotaAdRem(const Ncm: string; Data: TDate): Boolean; override;
  end;

  TFakeRedutorCompraGovernamentalService = class(TInterfacedObject, IRedutorCompraGovernamentalService)
  public
    function BuscarValorRedutor(TpEnteGov: TipoEnteGovernamental; const Data: TDate): Currency;
  end;

  TFakeClassificacaoTributariaService = class(TInterfacedObject, IClassificacaoTributariaService)
  public
    function ObterClassificacaoTributariaCbsIbs(const CClassTrib: string; Data: TDate): ClassificacaoTributariaModel;
    function ObterClassificacaoTributariaImpostoSeletivo(const CClassTrib: string; Data: TDate): ClassificacaoTributariaModel;
    function ObterClassificacaoTributariaCalculo(Id: Integer): ClassificacaoTributariaCalculoModel;
  end;

  TFakeNcmAplicavelService = class(TInterfacedObject, INcmAplicavelService)
  public
    function Validar(const Ncm: string; ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
    function CriticarNcmContraAnexo(const Ncm: string; ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
  end;

  TFakeNbsAplicavelService = class(TInterfacedObject, INbsAplicavelService)
  public
    function Validar(const Nbs: string; ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
    function CriticarNbsContraAnexo(const Nbs: string; ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
  end;

  TFakeNcmAplicavelRepo = class(INcmAplicavelRepository)
  public
    constructor Create; reintroduce;
    function ObterPorNcmeClassificacaoId(NCM: string; ClassificacaoId: Integer; Data: TDate): NcmsAplicaveisEtd; override;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean; override;
  end;

  TFakeNbsAplicavelRepo = class(INbsAplicavelRepository)
  public
    constructor Create; reintroduce;
    function ObterPorNbseClassificacaoId(NCM: string; ClassificacaoId: Integer; Data: TDate): NbssAplicaveisEtd; override;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean; override;
  end;

  TFakeTipoDfeClassificacaoRepo = class(ITipoDfeClassificacaoRepository)
  public
    constructor Create; reintroduce;
    function Buscar(ClassificacaoId: Integer; Data: TDate): TipoDfeClassificacaoEtdList; override;
  end;

  [TestFixture]
  TTeste_CalculadoraNcmZero = class
  private
    FService: ProcessamentoItemService;
    FCalculo: TFakeCalculoTributoService;
    FNcmsRepo: TFakeNcmsRepository;
    FNbsRepo: TFakeNbsRepository;
    FTributoSituacaoRepo: TFakeTributoSituacaoTributariaRepository;
    FTratamentoClassRepo: TFakeTratamentoClassificacaoRepository;
    FAliqAdValoremProdRepo: TFakeAliquotaAdValoremProdutoRepository;
    FAliqAdValoremServRepo: TFakeAliquotaAdValoremServicoRepository;
    FAliqAdRemProdRepo: TFakeAliquotaAdRemProdutoRepository;
    FNcmAplicavelRepo: TFakeNcmAplicavelRepo;
    FNbsAplicavelRepo: TFakeNbsAplicavelRepo;
    FTipoDfeClassificacaoRepo: TFakeTipoDfeClassificacaoRepo;
    FTipoDfeClassificacaoService: TipoDfeClassificacaoService;
    FValidacaoNomenclaturaService: ValidacaoNomenclaturaService;

    function CriarDocumento: CalcularTributoInput;
    function CriarItem(const ANCM, ANBS: string): ItemCalculoInput;
    function CriarTipoDfe(APermiteNcmZero: Boolean): TipoDfeEtd;
    procedure CriarService;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_AjustarNcm_ComPermissao_AnulaCemDuploZero;
    [Test]
    procedure teste_AjustarNcm_ComPermissao_AnulaOitoZeros;
    [Test]
    procedure teste_AjustarNcm_ComPermissao_MantemNcmValido;
    [Test]
    procedure teste_AjustarNcm_SemPermissao_MantemNcm;
    [Test]
    procedure teste_AjustarNcm_NullInstance_NaoAltera;
    [Test]
    procedure teste_AjustarNcm_NaoAlteraNbs;
    [Test]
    procedure teste_ProcessarItem_ComTipoDfe_AnulaNcmZeroEPreservaNbs;
    [Test]
    procedure teste_ProcessarItem_SemTipoDfe_PreservaNcmZero;
  end;

implementation

uses
  SysUtils;

{ TFakeCalculoTributoService }

function TFakeCalculoTributoService.Calcular(const Operacao: OperacaoTributacaoModel): TributosModel;
begin
  Inc(Chamadas);
  OperacaoRecebida := Operacao;
  Result := nil;
end;

{ TFakeNcmsRepository }

constructor TFakeNcmsRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeNcmsRepository.ObterNcm(const Ncm: string; Data: TDate): NcmEtd;
begin
  Result := nil;
end;

function TFakeNcmsRepository.ObterNcmMaisRecente(const Ncm: string): NcmEtd;
begin
  Result := nil;
end;

{ TFakeNbsRepository }

constructor TFakeNbsRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeNbsRepository.ObterNbs(const Nbs: string; Data: TDate): NbsEtd;
begin
  Result := nil;
end;

{ TFakeTributoSituacaoTributariaRepository }

constructor TFakeTributoSituacaoTributariaRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeTributoSituacaoTributariaRepository.Obter(
  const CST: string; TipoTributoId: TipoTributoEnum; Data: TDate
): TributoSituacaoTributariaEtd;
begin
  Result := nil;
end;

{ TFakeTratamentoClassificacaoRepository }

constructor TFakeTratamentoClassificacaoRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeTratamentoClassificacaoRepository.ObterTratamentoClassificacaomodel(
  ClassificacaoFiscalId: Integer; Data: TDate
): TratamentoClassificacaoModel;
begin
  Result := TratamentoClassificacaoModel.Create(1, 1, False, False);
end;

function TFakeTratamentoClassificacaoRepository.ObterTratamentoClassificacao(
  ClassificacaoFiscalId: Integer; Data: TDate
): TratamentoClassificacaoEtd;
begin
  Result := nil;
end;

function TFakeTratamentoClassificacaoRepository.ObterTratamentoClassificacao(
  const cClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate
): TratamentoClassificacaoEtd;
begin
  Result := nil;
end;

{ TFakeAliquotaAdValoremProdutoRepository }

constructor TFakeAliquotaAdValoremProdutoRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeAliquotaAdValoremProdutoRepository.ObterAliquota(
  const Ncm: string; TipoTributo: TipoTributoEnum; Data: TDate
): CurrencyNullable;
begin
  Result := CurrencyNullable.NullInstance();
end;

function TFakeAliquotaAdValoremProdutoRepository.ExisteNcmAdValorem(const Ncm: string;
  Data: TDate): Boolean;
begin
  Result := False;
end;

function TFakeAliquotaAdValoremProdutoRepository.BuscarAliquotaAdValorem(const Ncm: string;
  Data: TDate): AliquotaAdValoremDTO;
begin
  Result := AliquotaAdValoremDTO.NullInstance();
end;

{ TFakeAliquotaAdValoremServicoRepository }

constructor TFakeAliquotaAdValoremServicoRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeAliquotaAdValoremServicoRepository.ObterAliquotaAdValorem(
  const Nbs: string; TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate
): CurrencyNullable;
begin
  Result := CurrencyNullable.NullInstance();
end;

function TFakeAliquotaAdValoremServicoRepository.ObterAliquotaAdValoremPorClassificacaoTributaria(
  TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate
): CurrencyNullable;
begin
  Result := CurrencyNullable.NullInstance();
end;

function TFakeAliquotaAdValoremServicoRepository.ExisteNbsAdValorem(const Nbs: string;
  Data: TDate): Boolean;
begin
  Result := False;
end;

function TFakeAliquotaAdValoremServicoRepository.BuscarAliquotaAdValorem(const Nbs: string;
  Data: TDate): AliquotaAdValoremDTO;
begin
  Result := AliquotaAdValoremDTO.NullInstance();
end;

{ TFakeAliquotaAdRemProdutoRepository }

constructor TFakeAliquotaAdRemProdutoRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeAliquotaAdRemProdutoRepository.ObterAliquotaAdRem(
  const Ncm: string; TipoTributo: TipoTributoEnum; Data: TDate
): AliquotaAdRemModel;
begin
  Result := AliquotaAdRemModel.NullInstance();
end;

function TFakeAliquotaAdRemProdutoRepository.ExisteAliquotaAdRem(const Ncm: string;
  Data: TDate): Boolean;
begin
  Result := False;
end;

{ TFakeRedutorCompraGovernamentalService }

function TFakeRedutorCompraGovernamentalService.BuscarValorRedutor(
  TpEnteGov: TipoEnteGovernamental; const Data: TDate
): Currency;
begin
  Result := 0;
end;

{ TFakeClassificacaoTributariaService }

function TFakeClassificacaoTributariaService.ObterClassificacaoTributariaCbsIbs(
  const CClassTrib: string; Data: TDate
): ClassificacaoTributariaModel;
begin
  Result := ClassificacaoTributariaModel.Create(1, '000001', '', '000');
end;

function TFakeClassificacaoTributariaService.ObterClassificacaoTributariaImpostoSeletivo(
  const CClassTrib: string; Data: TDate
): ClassificacaoTributariaModel;
begin
  Result := ClassificacaoTributariaModel.NullInstance();
end;

function TFakeClassificacaoTributariaService.ObterClassificacaoTributariaCalculo(
  Id: Integer
): ClassificacaoTributariaCalculoModel;
begin
  Result := ClassificacaoTributariaCalculoModel.NullInstance();
end;

{ TFakeNcmAplicavelService }

function TFakeNcmAplicavelService.Validar(
  const Ncm: string; ClassificacaoId: Integer; Data: TDate; Tributos: string
): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

{ TFakeNbsAplicavelService }

function TFakeNbsAplicavelService.Validar(
  const Nbs: string; ClassificacaoId: Integer; Data: TDate; const Tributos: string
): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

{ TTeste_CalculadoraNcmZero }

procedure TTeste_CalculadoraNcmZero.Setup;
begin
  CriarService();
end;

procedure TTeste_CalculadoraNcmZero.TearDown;
begin
  // O servico libera o fake de calculo ao ser destruido (posse por referencia de interface).
  FService.Free();
  FService := nil;
  FCalculo := nil;

  FNcmAplicavelRepo.Free();
  FNbsAplicavelRepo.Free();
  FTipoDfeClassificacaoRepo.Free();

  FAliqAdRemProdRepo.Free();
  FAliqAdValoremServRepo.Free();
  FAliqAdValoremProdRepo.Free();
  FTratamentoClassRepo.Free();
  FTributoSituacaoRepo.Free();
  FNbsRepo.Free();
  FNcmsRepo.Free();
end;

procedure TTeste_CalculadoraNcmZero.CriarService;
var
  redutorService: IRedutorCompraGovernamentalService;
  classificacaoService: IClassificacaoTributariaService;
  ncmAplicavelService: INcmAplicavelService;
  nbsAplicavelService: INbsAplicavelService;
begin
  FCalculo := TFakeCalculoTributoService.Create();
  FNcmsRepo := TFakeNcmsRepository.Create();
  FNbsRepo := TFakeNbsRepository.Create();
  FTributoSituacaoRepo := TFakeTributoSituacaoTributariaRepository.Create();
  FTratamentoClassRepo := TFakeTratamentoClassificacaoRepository.Create();
  FAliqAdValoremProdRepo := TFakeAliquotaAdValoremProdutoRepository.Create();
  FAliqAdValoremServRepo := TFakeAliquotaAdValoremServicoRepository.Create();
  FAliqAdRemProdRepo := TFakeAliquotaAdRemProdutoRepository.Create();

  redutorService := TFakeRedutorCompraGovernamentalService.Create();
  classificacaoService := TFakeClassificacaoTributariaService.Create();
  ncmAplicavelService := TFakeNcmAplicavelService.Create();
  nbsAplicavelService := TFakeNbsAplicavelService.Create();

  FNcmAplicavelRepo := TFakeNcmAplicavelRepo.Create();
  FNbsAplicavelRepo := TFakeNbsAplicavelRepo.Create();
  FTipoDfeClassificacaoRepo := TFakeTipoDfeClassificacaoRepo.Create();
  FTipoDfeClassificacaoService := TipoDfeClassificacaoService.Create(FTipoDfeClassificacaoRepo);
  FValidacaoNomenclaturaService := ValidacaoNomenclaturaService.Create(
    NomenclaturaService.Create(classificacaoService, FNcmAplicavelRepo, FNbsAplicavelRepo,
      FTipoDfeClassificacaoRepo),
    ncmAplicavelService, nbsAplicavelService);

  FService := ProcessamentoItemService.Create(
    FCalculo,
    FNcmsRepo,
    FNbsRepo,
    FTributoSituacaoRepo,
    nil, // IClassificacaoTributariaRepository nao e consultado por ProcessarItem
    FTratamentoClassRepo,
    ncmAplicavelService,
    nbsAplicavelService,
    FAliqAdValoremProdRepo,
    FAliqAdValoremServRepo,
    FAliqAdRemProdRepo,
    redutorService,
    classificacaoService,
    BaseCalculoUnificadaService.Create(),
    FTipoDfeClassificacaoService,
    FValidacaoNomenclaturaService
  );
end;

function TTeste_CalculadoraNcmZero.CriarDocumento: CalcularTributoInput;
begin
  Result := CalcularTributoInput.Create(
    EncodeDate(2026, 1, 1), 4314902, 'RS', nil,
    CompraGovernamentalInput.NullInstance(), 0);
end;

function TTeste_CalculadoraNcmZero.CriarItem(const ANCM, ANBS: string): ItemCalculoInput;
begin
  Result := ItemCalculoInput.Create(
    1,
    ANCM,
    ANBS,
    '000001',
    '000',
    ImpostoSeletivoInput.NullInstance(),
    TributacaoRegularInput.NullInstance(),
    CurrencyNullable.Create(100),
    CurrencyNullable.Create(1),
    'UN',
    ComponentesBaseCalculoInput.NullInstance()
  );
end;

function TTeste_CalculadoraNcmZero.CriarTipoDfe(APermiteNcmZero: Boolean): TipoDfeEtd;
begin
  Result := TipoDfeEtd.CreateEtd(
    1,
    IntegerNullable.Create(57),
    'NFSE',
    'Nota Fiscal de Servico Eletronica',
    EncodeDate(2020, 1, 1),
    DateNullable.NullInstance(),
    APermiteNcmZero,
    True
  );
end;

procedure TTeste_CalculadoraNcmZero.teste_AjustarNcm_ComPermissao_AnulaCemDuploZero;
var
  item: ItemCalculoInput;
begin
  item := CriarItem('00', '');
  item.AjustarNcm(CriarTipoDfe(True));

  Assert.AreEqual('', item.NCM,
    'NCM "00" deve ser anulado quando o tipo de documento permite NCM zero');
end;

procedure TTeste_CalculadoraNcmZero.teste_AjustarNcm_ComPermissao_AnulaOitoZeros;
var
  item: ItemCalculoInput;
begin
  item := CriarItem('00000000', '');
  item.AjustarNcm(CriarTipoDfe(True));

  Assert.AreEqual('', item.NCM,
    'NCM "00000000" deve ser anulado quando o tipo de documento permite NCM zero');
end;

procedure TTeste_CalculadoraNcmZero.teste_AjustarNcm_ComPermissao_MantemNcmValido;
var
  item: ItemCalculoInput;
begin
  item := CriarItem('24021000', '' );
  item.AjustarNcm(CriarTipoDfe(True));

  Assert.AreEqual('24021000', item.NCM,
    'NCM valido nao deve ser anulado apenas por o tipo permitir NCM zero');
end;

procedure TTeste_CalculadoraNcmZero.teste_AjustarNcm_SemPermissao_MantemNcm;
var
  item: ItemCalculoInput;
begin
  item := CriarItem('00', '');
  item.AjustarNcm(CriarTipoDfe(False));

  Assert.AreEqual('00', item.NCM,
    'NCM zero deve ser mantido quando o tipo de documento nao permite NCM zero');
end;

procedure TTeste_CalculadoraNcmZero.teste_AjustarNcm_NullInstance_NaoAltera;
var
  item: ItemCalculoInput;
begin
  item := CriarItem('00000000', '');
  item.AjustarNcm(TipoDfeEtd.NullInstance());

  Assert.AreEqual('00000000', item.NCM,
    'tipo de documento ausente nao deve ajustar o NCM');
end;

procedure TTeste_CalculadoraNcmZero.teste_AjustarNcm_NaoAlteraNbs;
var
  item: ItemCalculoInput;
begin
  item := CriarItem('00', '109052100');
  item.AjustarNcm(CriarTipoDfe(True));

  Assert.AreEqual('', item.NCM, 'o NCM zero deve ser anulado');
  Assert.AreEqual('109052100', item.NBS, 'o ajuste do NCM nao pode alterar o NBS');
end;

procedure TTeste_CalculadoraNcmZero.teste_ProcessarItem_ComTipoDfe_AnulaNcmZeroEPreservaNbs;
var
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
  resultado: ProcessamentoItemResult;
begin
  documento := CriarDocumento();
  item := CriarItem('00', '109052100');

  resultado := FService.ProcessarItem(
    documento, item, documento.GetFatoGeradorAplicavel(), CriarTipoDfe(True));
  try
    Assert.AreEqual(1, FCalculo.Chamadas, 'o item deve chegar ao calculo');
    Assert.AreEqual('', FCalculo.OperacaoRecebida.NCM,
      'o NCM "00" deve chegar anulado ao calculo quando o tipo permite NCM zero');
    Assert.AreEqual('109052100', FCalculo.OperacaoRecebida.NBS,
      'o NBS deve chegar preservado ao calculo');
    Assert.AreEqual('00', item.NCM,
      'o ajuste ocorre na copia local e nao altera o item do chamador');
  finally
    resultado.Free();
  end;
end;

procedure TTeste_CalculadoraNcmZero.teste_ProcessarItem_SemTipoDfe_PreservaNcmZero;
var
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
  resultado: ProcessamentoItemResult;
begin
  documento := CriarDocumento();
  item := CriarItem('00', '');

  resultado := FService.ProcessarItem(documento, item, documento.GetFatoGeradorAplicavel());
  try
    Assert.AreEqual(1, FCalculo.Chamadas, 'o item deve chegar ao calculo');
    Assert.AreEqual('00', FCalculo.OperacaoRecebida.NCM,
      'sem tipo de documento o NCM zero deve ser preservado (caminho legado)');
  finally
    resultado.Free();
  end;
end;

function TFakeNcmAplicavelService.CriticarNcmContraAnexo(const Ncm: string; ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

function TFakeNbsAplicavelService.CriticarNbsContraAnexo(const Nbs: string; ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

constructor TFakeNcmAplicavelRepo.Create;
begin
  inherited Create(nil);
end;

function TFakeNcmAplicavelRepo.ObterPorNcmeClassificacaoId(NCM: string;
  ClassificacaoId: Integer; Data: TDate): NcmsAplicaveisEtd;
begin
  Result := nil;
end;

function TFakeNcmAplicavelRepo.ExistePorClassificacaoId(ClassificacaoId: Integer;
  Data: TDate): Boolean;
begin
  Result := False;
end;

constructor TFakeNbsAplicavelRepo.Create;
begin
  inherited Create(nil);
end;

function TFakeNbsAplicavelRepo.ObterPorNbseClassificacaoId(NCM: string;
  ClassificacaoId: Integer; Data: TDate): NbssAplicaveisEtd;
begin
  Result := nil;
end;

function TFakeNbsAplicavelRepo.ExistePorClassificacaoId(ClassificacaoId: Integer;
  Data: TDate): Boolean;
begin
  Result := False;
end;

constructor TFakeTipoDfeClassificacaoRepo.Create;
begin
  inherited Create(nil);
end;

function TFakeTipoDfeClassificacaoRepo.Buscar(ClassificacaoId: Integer;
  Data: TDate): TipoDfeClassificacaoEtdList;
var
  TipoDfe: TipoDfeEtd;
begin
  TipoDfe := TipoDfeEtd.CreateEtd(
    1, IntegerNullable.Create(57), 'NFSE', '', EncodeDate(2020, 1, 1),
    DateNullable.NullInstance(), True, True);
  Result := TipoDfeClassificacaoEtdList.Create(True);
  Result.Add(TipoDfeClassificacaoEtd.CreateEtd(
    1, ClassificacaoId, 1, EncodeDate(2020, 1, 1),
    DateNullable.NullInstance(), TipoDfe));
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_CalculadoraNcmZero);



end.
