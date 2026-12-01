unit Teste_NomenclaturaService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  NomenclaturaResultEnumUnit,
  NomenclaturaServiceUnit,
  IClassificacaoTributariaServiceUnit,
  ClassificacaoTributariaModelUnit,
  ClassificacaoTributariaCalculoModelUnit,
  INcmAplicavelRepositoryUnit,
  INbsAplicavelRepositoryUnit,
  NcmAplicavelEtdUnit,
  NbsAplicavelEtdUnit,
  NbsEtdUnit,
  ITipoDfeClassificacaoRepositoryUnit,
  TipoDfeClassificacaoEtdUnit,
  TipoDfeEtdUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit;

type
  TFakeClassificacaoTributariaService = class(TInterfacedObject, IClassificacaoTributariaService)
  private
    FClassificacao: ClassificacaoTributariaModel;
  public
    constructor Create(const AClassificacao: ClassificacaoTributariaModel); reintroduce;
    function ObterClassificacaoTributariaCbsIbs(const CClassTrib: string; Data: TDate): ClassificacaoTributariaModel;
    function ObterClassificacaoTributariaImpostoSeletivo(const CClassTrib: string; Data: TDate): ClassificacaoTributariaModel;
    function ObterClassificacaoTributariaCalculo(Id: Integer): ClassificacaoTributariaCalculoModel;
  end;

  TFakeNcmAplicavelRepository = class(INcmAplicavelRepository)
  private
    FTem: Boolean;
  public
    constructor Create(ATem: Boolean); reintroduce;
    function ObterPorNcmeClassificacaoId(NCM: string; ClassificacaoId: Integer; Data: TDate): NcmsAplicaveisEtd; override;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean; override;
  end;

  TFakeNbsAplicavelRepository = class(INbsAplicavelRepository)
  private
    FTem: Boolean;
  public
    constructor Create(ATem: Boolean); reintroduce;
    function ObterPorNbseClassificacaoId(NCM: string; ClassificacaoId: Integer; Data: TDate): NbssAplicaveisEtd; override;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean; override;
  end;

  TFakeTipoDfeClassificacaoRepository = class(ITipoDfeClassificacaoRepository)
  public
    constructor Create; reintroduce;
    function Buscar(ClassificacaoId: Integer; Data: TDate): TipoDfeClassificacaoEtdList; override;
  end;

  [TestFixture]
  TTeste_NomenclaturaService = class
  private
    FNcmRepo: TFakeNcmAplicavelRepository;
    FNbsRepo: TFakeNbsAplicavelRepository;
    FTipoDfeClassificacaoRepo: TFakeTipoDfeClassificacaoRepository;
    function CriarService(const AClassificacao: ClassificacaoTributariaModel;
      ATemNcm, ATemNbs: Boolean): NomenclaturaService;
  public
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_NfeComNcm_RetornaNcm;

    [Test]
    procedure teste_NfeSemNcm_RetornaSem;

    [Test]
    procedure teste_NfeComNbsSemNcm_IgnoraNbs;

    [Test]
    procedure teste_NfceComNcm_RetornaNcm;

    [Test]
    procedure teste_NfseComNcmENbs_RetornaMisto;

    [Test]
    procedure teste_NfseSoNcm_RetornaNcm;

    [Test]
    procedure teste_NfseSoNbs_RetornaNbs;

    [Test]
    procedure teste_NfseSemAnexo_RetornaSem;

    [Test]
    procedure teste_Cte_RetornaSem;

    [Test]
    procedure teste_Excecao200038_NfeRetornaExcecaoNcm;

    [Test]
    procedure teste_Excecao200038_NfseRetornaExcecaoNbs;

    [Test]
    procedure teste_Excecao515001_CteRetornaSem;

    [Test]
    procedure teste_SiglaNormalizada;

    [Test]
    procedure teste_ClassificacaoInexistente_RetornaSem;

    [Test]
    procedure teste_SiglaSemVinculo_RetornaSem;
  end;

implementation

function CriarData: TDate;
begin
  Result := EncodeDate(2026, 1, 1);
end;

function Classificacao(const Codigo: string): ClassificacaoTributariaModel;
begin
  Result := ClassificacaoTributariaModel.Create(1, Codigo, '', '000');
end;

{ TFakeClassificacaoTributariaService }

constructor TFakeClassificacaoTributariaService.Create(
  const AClassificacao: ClassificacaoTributariaModel);
begin
  inherited Create;
  FClassificacao := AClassificacao;
end;

function TFakeClassificacaoTributariaService.ObterClassificacaoTributariaCbsIbs(
  const CClassTrib: string; Data: TDate): ClassificacaoTributariaModel;
begin
  Result := FClassificacao;
end;

function TFakeClassificacaoTributariaService.ObterClassificacaoTributariaImpostoSeletivo(
  const CClassTrib: string; Data: TDate): ClassificacaoTributariaModel;
begin
  Result := ClassificacaoTributariaModel.NullInstance();
end;

function TFakeClassificacaoTributariaService.ObterClassificacaoTributariaCalculo(
  Id: Integer): ClassificacaoTributariaCalculoModel;
begin
  Result := ClassificacaoTributariaCalculoModel.NullInstance();
end;

{ TFakeNcmAplicavelRepository }

constructor TFakeNcmAplicavelRepository.Create(ATem: Boolean);
begin
  inherited Create(nil);
  FTem := ATem;
end;

function TFakeNcmAplicavelRepository.ObterPorNcmeClassificacaoId(NCM: string;
  ClassificacaoId: Integer; Data: TDate): NcmsAplicaveisEtd;
begin
  Result := nil;
end;

function TFakeNcmAplicavelRepository.ExistePorClassificacaoId(ClassificacaoId: Integer;
  Data: TDate): Boolean;
begin
  Result := FTem;
end;

{ TFakeNbsAplicavelRepository }

constructor TFakeNbsAplicavelRepository.Create(ATem: Boolean);
begin
  inherited Create(nil);
  FTem := ATem;
end;

function TFakeNbsAplicavelRepository.ObterPorNbseClassificacaoId(NCM: string;
  ClassificacaoId: Integer; Data: TDate): NbssAplicaveisEtd;
begin
  Result := nil;
end;

function TFakeNbsAplicavelRepository.ExistePorClassificacaoId(ClassificacaoId: Integer;
  Data: TDate): Boolean;
begin
  Result := FTem;
end;

{ TFakeTipoDfeClassificacaoRepository }

constructor TFakeTipoDfeClassificacaoRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeTipoDfeClassificacaoRepository.Buscar(ClassificacaoId: Integer;
  Data: TDate): TipoDfeClassificacaoEtdList;
const
  SIGLAS: array[0..3] of string = ('NFE', 'NFCE', 'NFSE', 'CTE');
var
  I: Integer;
  TipoDfe: TipoDfeEtd;
begin
  Result := TipoDfeClassificacaoEtdList.Create(True);
  for I := 0 to High(SIGLAS) do
  begin
    TipoDfe := TipoDfeEtd.CreateEtd(
      I + 1, IntegerNullable.Create(55 + I), SIGLAS[I], '',
      EncodeDate(2026, 1, 1), DateNullable.NullInstance());
    Result.Add(TipoDfeClassificacaoEtd.CreateEtd(
      I + 1, ClassificacaoId, I + 1, EncodeDate(2026, 1, 1),
      DateNullable.NullInstance(), TipoDfe));
  end;
end;

{ TTeste_NomenclaturaService }

function TTeste_NomenclaturaService.CriarService(
  const AClassificacao: ClassificacaoTributariaModel;
  ATemNcm, ATemNbs: Boolean): NomenclaturaService;
var
  ClassificacaoService: IClassificacaoTributariaService;
begin
  ClassificacaoService := TFakeClassificacaoTributariaService.Create(AClassificacao);
  FNcmRepo := TFakeNcmAplicavelRepository.Create(ATemNcm);
  FNbsRepo := TFakeNbsAplicavelRepository.Create(ATemNbs);
  FTipoDfeClassificacaoRepo := TFakeTipoDfeClassificacaoRepository.Create();
  Result := NomenclaturaService.Create(ClassificacaoService, FNcmRepo, FNbsRepo,
    FTipoDfeClassificacaoRepo);
end;

procedure TTeste_NomenclaturaService.TearDown;
begin
  FNcmRepo.Free;
  FNbsRepo.Free;
  FTipoDfeClassificacaoRepo.Free;
end;

procedure TTeste_NomenclaturaService.teste_NfeComNcm_RetornaNcm;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('000001'), True, False);
  try
    Assert.AreEqual(Ord(NCM), Ord(Service.DeterminarNomenclatura('NFe', '000001', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_NfeSemNcm_RetornaSem;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('000001'), False, False);
  try
    Assert.AreEqual(Ord(SEM), Ord(Service.DeterminarNomenclatura('NFe', '000001', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_NfeComNbsSemNcm_IgnoraNbs;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('000001'), False, True);
  try
    Assert.AreEqual(Ord(SEM), Ord(Service.DeterminarNomenclatura('NFe', '000001', CriarData)),
      'NFe aceita apenas NCM; NBS nao transforma o resultado em MISTO');
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_NfceComNcm_RetornaNcm;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('000001'), True, False);
  try
    Assert.AreEqual(Ord(NCM), Ord(Service.DeterminarNomenclatura('NFCe', '000001', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_NfseComNcmENbs_RetornaMisto;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('000001'), True, True);
  try
    Assert.AreEqual(Ord(MISTO), Ord(Service.DeterminarNomenclatura('NFSe', '000001', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_NfseSoNcm_RetornaNcm;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('000001'), True, False);
  try
    Assert.AreEqual(Ord(NCM), Ord(Service.DeterminarNomenclatura('NFSe', '000001', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_NfseSoNbs_RetornaNbs;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('000001'), False, True);
  try
    Assert.AreEqual(Ord(NBS), Ord(Service.DeterminarNomenclatura('NFSe', '000001', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_NfseSemAnexo_RetornaSem;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('000001'), False, False);
  try
    Assert.AreEqual(Ord(SEM), Ord(Service.DeterminarNomenclatura('NFSe', '000001', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_Cte_RetornaSem;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('000001'), True, True);
  try
    Assert.AreEqual(Ord(SEM), Ord(Service.DeterminarNomenclatura('CTe', '000001', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_Excecao200038_NfeRetornaExcecaoNcm;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('200038'), True, True);
  try
    Assert.AreEqual(Ord(EXCECAO_NCM),
      Ord(Service.DeterminarNomenclatura('NFe', '200038', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_Excecao200038_NfseRetornaExcecaoNbs;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('200038'), True, True);
  try
    Assert.AreEqual(Ord(EXCECAO_NBS),
      Ord(Service.DeterminarNomenclatura('NFSe', '200038', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_Excecao515001_CteRetornaSem;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('515001'), True, True);
  try
    Assert.AreEqual(Ord(SEM),
      Ord(Service.DeterminarNomenclatura('CTe', '515001', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_SiglaNormalizada;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(Classificacao('000001'), True, False);
  try
    Assert.AreEqual(Ord(NCM), Ord(Service.DeterminarNomenclatura('nfe', '000001', CriarData)));
    Assert.AreEqual(Ord(NCM), Ord(Service.DeterminarNomenclatura('NF-e', '000001', CriarData)));
    Assert.AreEqual(Ord(NCM), Ord(Service.DeterminarNomenclatura('NF_e', '000001', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_ClassificacaoInexistente_RetornaSem;
var
  Service: NomenclaturaService;
begin
  Service := CriarService(ClassificacaoTributariaModel.NullInstance(), True, True);
  try
    Assert.AreEqual(Ord(SEM), Ord(Service.DeterminarNomenclatura('NFe', '999999', CriarData)));
  finally
    Service.Free;
  end;
end;

procedure TTeste_NomenclaturaService.teste_SiglaSemVinculo_RetornaSem;
var
  Service: NomenclaturaService;
begin
  // A sigla normalizada precisa constar dos vinculos da classificacao (Java siglaDfeCompativel).
  Service := CriarService(Classificacao('000001'), True, True);
  try
    Assert.AreEqual(Ord(SEM), Ord(Service.DeterminarNomenclatura('MDFe', '000001', CriarData)),
      'sigla sem vinculo com a classificacao nao determina nomenclatura');
  finally
    Service.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_NomenclaturaService);

end.
