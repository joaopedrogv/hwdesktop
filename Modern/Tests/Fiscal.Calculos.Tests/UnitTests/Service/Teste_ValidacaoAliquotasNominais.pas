unit Teste_ValidacaoAliquotasNominais;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  IPreparacaoCalculoServiceUnit,
  PreparacaoCalculoServiceInterUnit,
  CalcularTributoInputUnit,
  ItemCalculoInputUnit,
  ImpostoSeletivoInputUnit,
  TributacaoRegularInputUnit,
  PreparacaoResultadoUnit,
  ValidacaoOutputUnit,
  ValidacaoItemOutputUnit,
  TipoTributoEnumUnit,
  IMunicipiosRepositoryUnit,
  MunicipioEtdUnit,
  INcmsRepositoryUnit,
  NcmEtdUnit,
  INbsRepositoryUnit,
  NbsEtdUnit,
  ITributoSituacaoTributariaRepositoryUnit,
  TributoSituacaoTributariaEtdUnit,
  SituacaoTributariaEtdUnit,
  DateAndTimeNullableUnit,
  ITratamentoClassificacaoRepositoryUnit,
  TratamentoClassificacaoEtdUnit,
  AliquotaAdValoremDTOUnit,
  IAliquotaAdValoremProdutoRepositoryUnit,
  IAliquotaAdValoremServicoRepositoryUnit,
  IAliquotaAdRemProdutoRepositoryUnit,
  IClassificacaoTributariaServiceUnit,
  NcmAplicavelServiceUnit,
  NbsAplicavelServiceUnit,
  ClassificacaoTributariaModelUnit,
  ClassificacaoTributariaCalculoModelUnit,
  TratamentoClassificacaoModelUnit,
  AliquotaAdRemModelUnit,
  CompraGovernamentalInputUnit,
  CurrencyNullableUnit,
  BaseCalculoUnificadaServiceUnit,
  AliquotasNominaisInputUnit,
  AliquotasNominaisImpostoSeletivoUnit,
  CodigosErroValidacao,
  EValidacaoRTCUnit;

type
  TFakeMunicipiosRepository = class(IMunicipiosRepository)
  public
    constructor Create; reintroduce;
    function ObterMunicipio(Codigo: Integer): MunicipioEtd; override;
    function ListarTodos(): MunicipiosEtd; override;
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
  private
    FExigeGrupo: Boolean;
    FRetornaNil: Boolean;
  public
    constructor Create(const AExigeGrupo: Boolean; const ARetornaNil: Boolean = False); reintroduce;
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
  private
    FAliquota: CurrencyNullable;
  public
    constructor Create(const Aliquota: CurrencyNullable); reintroduce;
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
  private
    FAdRem: AliquotaAdRemModel;
  public
    constructor Create(const AdRem: AliquotaAdRemModel); reintroduce;
    function ObterAliquotaAdRem(const Ncm: string; TipoTributo: TipoTributoEnum; Data: TDate): AliquotaAdRemModel; override;
    function ExisteAliquotaAdRem(const Ncm: string; Data: TDate): Boolean; override;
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

  [TestFixture]
  TTeste_ValidacaoAliquotasNominais = class
  private
    FService: IPreparacaoCalculoServiceInter;
    FMunicipiosRepo: TFakeMunicipiosRepository;
    FNcmsRepo: TFakeNcmsRepository;
    FNbsRepo: TFakeNbsRepository;
    FTributoSituacaoRepo: TFakeTributoSituacaoTributariaRepository;
    FTratamentoClassRepo: TFakeTratamentoClassificacaoRepository;
    FAliqAdValoremProdRepo: TFakeAliquotaAdValoremProdutoRepository;
    FAliqAdValoremServRepo: TFakeAliquotaAdValoremServicoRepository;
    FAliqAdRemProdRepo: TFakeAliquotaAdRemProdutoRepository;

    procedure CriarService(const AExigeGrupo: Boolean; const ARetornaNil: Boolean = False);
    function CriarDocumento(AData: TDate): CalcularTributoInput;
    function CriarItem(const ANominal: AliquotasNominaisInput): ItemCalculoInput;
    function NominalCompleta: AliquotasNominaisInput;
    function NominalSoCbs: AliquotasNominaisInput;
    function NominalVazia: AliquotasNominaisInput;
    function Executar(const ANominal: AliquotasNominaisInput; AData: TDate;
      const AExigeGrupo: Boolean; const ARetornaNil: Boolean = False): string;
  public
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_2026_ComNominalCompleta_Reg036;

    [Test]
    procedure teste_2026_ComNominalParcial_Reg036;

    [Test]
    procedure teste_2026_SemNominal_NaoRejeita;

    [Test]
    procedure teste_2026_GrupoVazio_NaoRejeita;

    [Test]
    procedure teste_2027_GrupoExigido_SemNominal_Reg037;

    [Test]
    procedure teste_2027_GrupoExigido_NominalSemIbsMunicipal_Reg037;

    [Test]
    procedure teste_2027_GrupoExigido_NominalCompleta_NaoRejeita;

    [Test]
    procedure teste_2027_CstForaDoGrupo_SemNominal_NaoRejeita;

    [Test]
    procedure teste_2027_CstInexistente_NaoExigeNominais;
  end;

implementation

{ TFakeMunicipiosRepository }

constructor TFakeMunicipiosRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeMunicipiosRepository.ObterMunicipio(Codigo: Integer): MunicipioEtd;
begin
  Result := nil;
end;

function TFakeMunicipiosRepository.ListarTodos: MunicipiosEtd;
begin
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

constructor TFakeTributoSituacaoTributariaRepository.Create(const AExigeGrupo: Boolean;
  const ARetornaNil: Boolean);
begin
  inherited Create(nil);
  FExigeGrupo := AExigeGrupo;
  FRetornaNil := ARetornaNil;
end;

function TFakeTributoSituacaoTributariaRepository.Obter(const CST: string;
  TipoTributoId: TipoTributoEnum; Data: TDate): TributoSituacaoTributariaEtd;
var
  situacao: SituacaoTributariaEtd;
begin
  if FRetornaNil then
  begin
    Result := nil;
    Exit;
  end;

  situacao := SituacaoTributariaEtd.Create(
    1, '000', 'Situacao de teste', False, False, FExigeGrupo, False, False, False, False,
    EncodeDate(2026, 1, 1), DateNullable.NullInstance());

  Result := TributoSituacaoTributariaEtd.Create(
    1, 1, TipoTributoId, EncodeDate(2026, 1, 1), DateNullable.NullInstance(), situacao);
end;

{ TFakeTratamentoClassificacaoRepository }

constructor TFakeTratamentoClassificacaoRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeTratamentoClassificacaoRepository.ObterTratamentoClassificacaomodel(
  ClassificacaoFiscalId: Integer; Data: TDate): TratamentoClassificacaoModel;
begin
  Result := TratamentoClassificacaoModel.Create(1, 1, False, False);
end;

function TFakeTratamentoClassificacaoRepository.ObterTratamentoClassificacao(
  ClassificacaoFiscalId: Integer; Data: TDate): TratamentoClassificacaoEtd;
begin
  Result := nil;
end;

function TFakeTratamentoClassificacaoRepository.ObterTratamentoClassificacao(
  const cClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate): TratamentoClassificacaoEtd;
begin
  Result := nil;
end;

{ TFakeAliquotaAdValoremProdutoRepository }

constructor TFakeAliquotaAdValoremProdutoRepository.Create(const Aliquota: CurrencyNullable);
begin
  inherited Create(nil);
  FAliquota := Aliquota;
end;

function TFakeAliquotaAdValoremProdutoRepository.ObterAliquota(const Ncm: string;
  TipoTributo: TipoTributoEnum; Data: TDate): CurrencyNullable;
begin
  Result := FAliquota;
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

function TFakeAliquotaAdValoremServicoRepository.ObterAliquotaAdValorem(const Nbs: string;
  TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate): CurrencyNullable;
begin
  Result := CurrencyNullable.NullInstance();
end;

function TFakeAliquotaAdValoremServicoRepository.ObterAliquotaAdValoremPorClassificacaoTributaria(
  TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate): CurrencyNullable;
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

constructor TFakeAliquotaAdRemProdutoRepository.Create(const AdRem: AliquotaAdRemModel);
begin
  inherited Create(nil);
  FAdRem := AdRem;
end;

function TFakeAliquotaAdRemProdutoRepository.ObterAliquotaAdRem(const Ncm: string;
  TipoTributo: TipoTributoEnum; Data: TDate): AliquotaAdRemModel;
begin
  Result := FAdRem;
end;

function TFakeAliquotaAdRemProdutoRepository.ExisteAliquotaAdRem(const Ncm: string;
  Data: TDate): Boolean;
begin
  Result := False;
end;

{ TFakeClassificacaoTributariaService }

function TFakeClassificacaoTributariaService.ObterClassificacaoTributariaCbsIbs(
  const CClassTrib: string; Data: TDate): ClassificacaoTributariaModel;
begin
  Result := ClassificacaoTributariaModel.Create(1, '000001', '', '000');
end;

function TFakeClassificacaoTributariaService.ObterClassificacaoTributariaImpostoSeletivo(
  const CClassTrib: string; Data: TDate): ClassificacaoTributariaModel;
begin
  Result := ClassificacaoTributariaModel.Create(1, '000000', '', '000');
end;

function TFakeClassificacaoTributariaService.ObterClassificacaoTributariaCalculo(
  Id: Integer): ClassificacaoTributariaCalculoModel;
begin
  Result := ClassificacaoTributariaCalculoModel.NullInstance();
end;

{ TFakeNcmAplicavelService }

function TFakeNcmAplicavelService.Validar(const Ncm: string; ClassificacaoId: Integer;
  Data: TDate; Tributos: string): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

{ TFakeNbsAplicavelService }

function TFakeNbsAplicavelService.Validar(const Nbs: string; ClassificacaoId: Integer;
  Data: TDate; const Tributos: string): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

{ TTeste_ValidacaoAliquotasNominais }

procedure TTeste_ValidacaoAliquotasNominais.TearDown;
begin
  FService := nil;
  FAliqAdRemProdRepo.Free;
  FAliqAdValoremServRepo.Free;
  FAliqAdValoremProdRepo.Free;
  FTratamentoClassRepo.Free;
  FTributoSituacaoRepo.Free;
  FNbsRepo.Free;
  FNcmsRepo.Free;
  FMunicipiosRepo.Free;
end;

procedure TTeste_ValidacaoAliquotasNominais.CriarService(const AExigeGrupo: Boolean;
  const ARetornaNil: Boolean);
var
  classTribService: IClassificacaoTributariaService;
  ncmAplService: INcmAplicavelService;
  nbsAplService: INbsAplicavelService;
begin
  FMunicipiosRepo := TFakeMunicipiosRepository.Create();
  FNcmsRepo := TFakeNcmsRepository.Create();
  FNbsRepo := TFakeNbsRepository.Create();
  FTributoSituacaoRepo := TFakeTributoSituacaoTributariaRepository.Create(AExigeGrupo, ARetornaNil);
  FTratamentoClassRepo := TFakeTratamentoClassificacaoRepository.Create();
  FAliqAdValoremProdRepo := TFakeAliquotaAdValoremProdutoRepository.Create(CurrencyNullable.NullInstance());
  FAliqAdValoremServRepo := TFakeAliquotaAdValoremServicoRepository.Create();
  FAliqAdRemProdRepo := TFakeAliquotaAdRemProdutoRepository.Create(AliquotaAdRemModel.NullInstance());

  classTribService := TFakeClassificacaoTributariaService.Create();
  ncmAplService := TFakeNcmAplicavelService.Create();
  nbsAplService := TFakeNbsAplicavelService.Create();

  FService := PreparacaoCalculoServiceInter.Create(
    FMunicipiosRepo,
    FNcmsRepo,
    FNbsRepo,
    FTributoSituacaoRepo,
    nil,
    FTratamentoClassRepo,
    ncmAplService,
    nbsAplService,
    FAliqAdValoremProdRepo,
    FAliqAdValoremServRepo,
    FAliqAdRemProdRepo,
    nil,
    classTribService,
    BaseCalculoUnificadaService.Create(),
    nil, nil
  );
end;

function TTeste_ValidacaoAliquotasNominais.CriarDocumento(AData: TDate): CalcularTributoInput;
begin
  Result := CalcularTributoInput.Create(
    AData, 4314902, 'RS', nil, CompraGovernamentalInput.NullInstance(), 0);
end;

function TTeste_ValidacaoAliquotasNominais.CriarItem(
  const ANominal: AliquotasNominaisInput): ItemCalculoInput;
begin
  Result := ItemCalculoInput.Create(
    1,
    '24021000',
    '000001',
    '000',
    ImpostoSeletivoInput.NullInstance(),
    TributacaoRegularInput.NullInstance(),
    CurrencyNullable.Create(100),
    CurrencyNullable.Create(1),
    'UN'
  );
  Result.AliquotasNominais := ANominal;
end;

function TTeste_ValidacaoAliquotasNominais.NominalCompleta: AliquotasNominaisInput;
begin
  Result := AliquotasNominaisInput.Create(
    CurrencyNullable.Create(8.4),
    CurrencyNullable.Create(0.05),
    CurrencyNullable.Create(0.05),
    AliquotasNominaisImpostoSeletivo.NullInstance());
end;

function TTeste_ValidacaoAliquotasNominais.NominalSoCbs: AliquotasNominaisInput;
begin
  Result := AliquotasNominaisInput.Create(
    CurrencyNullable.Create(8.4),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotasNominaisImpostoSeletivo.NullInstance());
end;

function TTeste_ValidacaoAliquotasNominais.NominalVazia: AliquotasNominaisInput;
begin
  // Grupo presente, porem sem nenhum valor: nao conta como informado.
  Result := AliquotasNominaisInput.Create(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotasNominaisImpostoSeletivo.NullInstance());
end;

function TTeste_ValidacaoAliquotasNominais.Executar(const ANominal: AliquotasNominaisInput;
  AData: TDate; const AExigeGrupo: Boolean; const ARetornaNil: Boolean): string;
var
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
begin
  Result := '';
  CriarService(AExigeGrupo, ARetornaNil);

  documento := CriarDocumento(AData);
  item := CriarItem(ANominal);

  try
    FService.Preparar(documento, item);
  except
    on E: EValidacaoRTC do
      Result := E.Codigo;
    on E: Exception do
      raise;
  end;
end;

procedure TTeste_ValidacaoAliquotasNominais.teste_2026_ComNominalCompleta_Reg036;
var
  codigo: string;
begin
  codigo := Executar(NominalCompleta, EncodeDate(2026, 6, 1), False);

  Assert.AreEqual(CODIGO_ALIQUOTAS_NOMINAIS_INDEVIDAS, codigo,
    'nominais informadas em 2026 devem gerar REG-036');
end;

procedure TTeste_ValidacaoAliquotasNominais.teste_2026_ComNominalParcial_Reg036;
var
  codigo: string;
begin
  codigo := Executar(NominalSoCbs, EncodeDate(2026, 6, 1), False);

  Assert.AreEqual(CODIGO_ALIQUOTAS_NOMINAIS_INDEVIDAS, codigo,
    'qualquer nominal informada em 2026 deve gerar REG-036');
end;

procedure TTeste_ValidacaoAliquotasNominais.teste_2026_SemNominal_NaoRejeita;
var
  codigo: string;
begin
  codigo := Executar(AliquotasNominaisInput.NullInstance(), EncodeDate(2026, 6, 1), False);

  Assert.AreEqual('', codigo, 'sem nominais em 2026 nao deve gerar REG-036/REG-037');
end;

procedure TTeste_ValidacaoAliquotasNominais.teste_2026_GrupoVazio_NaoRejeita;
var
  codigo: string;
begin
  // Espelha informouAliquotasNominais: grupo presente e vazio nao conta.
  codigo := Executar(NominalVazia, EncodeDate(2026, 6, 1), False);

  Assert.AreEqual('', codigo, 'grupo nominal vazio em 2026 nao deve gerar REG-036');
end;

procedure TTeste_ValidacaoAliquotasNominais.teste_2027_GrupoExigido_SemNominal_Reg037;
var
  codigo: string;
begin
  codigo := Executar(AliquotasNominaisInput.NullInstance(), EncodeDate(2027, 1, 1), True);

  Assert.AreEqual(CODIGO_ALIQUOTAS_NOMINAIS_NAO_INFORMADAS, codigo,
    'grupo IBS/CBS em 2027 sem nominais deve gerar REG-037');
end;

procedure TTeste_ValidacaoAliquotasNominais.teste_2027_GrupoExigido_NominalSemIbsMunicipal_Reg037;
var
  codigo: string;
begin
  codigo := Executar(NominalSoCbs, EncodeDate(2027, 1, 1), True);

  Assert.AreEqual(CODIGO_ALIQUOTAS_NOMINAIS_NAO_INFORMADAS, codigo,
    'nominais incompletas em 2027 devem gerar REG-037');
end;

procedure TTeste_ValidacaoAliquotasNominais.teste_2027_GrupoExigido_NominalCompleta_NaoRejeita;
var
  codigo: string;
begin
  codigo := Executar(NominalCompleta, EncodeDate(2027, 1, 1), True);

  Assert.AreEqual('', codigo, 'nominais completas em 2027 nao devem rejeitar');
end;

procedure TTeste_ValidacaoAliquotasNominais.teste_2027_CstForaDoGrupo_SemNominal_NaoRejeita;
var
  codigo: string;
begin
  codigo := Executar(AliquotasNominaisInput.NullInstance(), EncodeDate(2027, 1, 1), False);

  Assert.AreEqual('', codigo, 'CST fora do grupo IBS/CBS nao exige nominais');
end;

procedure TTeste_ValidacaoAliquotasNominais.teste_2027_CstInexistente_NaoExigeNominais;
var
  codigo: string;
begin
  // Java: situacaoTributaria == null nao exige o grupo nominal.
  codigo := Executar(AliquotasNominaisInput.NullInstance(), EncodeDate(2027, 1, 1), True, True);

  Assert.AreEqual('', codigo, 'CST inexistente em 2027 nao deve gerar REG-037');
end;

function TFakeNcmAplicavelService.CriticarNcmContraAnexo(const Ncm: string; ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

function TFakeNbsAplicavelService.CriticarNbsContraAnexo(const Nbs: string; ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_ValidacaoAliquotasNominais);

end.
