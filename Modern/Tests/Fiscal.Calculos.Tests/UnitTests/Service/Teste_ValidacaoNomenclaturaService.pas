unit Teste_ValidacaoNomenclaturaService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  TipoComunsUnit,
  NomenclaturaResultEnumUnit,
  ModoValidacaoNomenclaturaEnumUnit,
  NomenclaturaServiceUnit,
  ValidacaoNomenclaturaServiceUnit,
  NcmAplicavelServiceUnit,
  NbsAplicavelServiceUnit,
  INcmAplicavelRepositoryUnit,
  INbsAplicavelRepositoryUnit,
  ITipoDfeClassificacaoRepositoryUnit,
  NcmAplicavelEtdUnit,
  NbsAplicavelEtdUnit,
  NbsEtdUnit,
  TipoDfeClassificacaoEtdUnit,
  TipoDfeEtdUnit,
  IClassificacaoTributariaServiceUnit,
  ClassificacaoTributariaModelUnit,
  ClassificacaoTributariaCalculoModelUnit,
  ValidacaoOutputUnit,
  ValidacaoItemOutputUnit,
  CodigosErroValidacao,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  EValidacaoRTCUnit;

const
  CLASSIFICACAO_ID = 1;
  CCLASSTRIB = '000001';
  TRIBUTOS = 'CBS e IBS';
  NCM_COMPLETO = '24021000';
  NCM_INCOMPLETO = '2402100';
  NBS_COMPLETO = '114052200';
  NBS_INCOMPLETO = '11405220';

  MSG_NCM_INCOMPATIVEL =
    'NCM não permitida para a Classificação Tributária de código 000001 no tipo de documento NFSe';
  MSG_NBS_INCOMPATIVEL =
    'NBS não permitida para a Classificação Tributária de código 000001 no tipo de documento NFe';
  MSG_NAO_PERMITIDA =
    'NCM/NBS não permitido para a Classificação Tributária de código 000001 no tipo de documento CTe';
  MSG_OBRIGATORIA_NFSE =
    'A Classificação Tributária de código 000001 exige NCM ou NBS completo para o tipo de documento NFSe';
  MSG_NCM_COMPLETO = 'NCM completo não informado';
  MSG_NBS_COMPLETO = 'NBS completo não informado';
  MSG_NCM_NAO_VINCULADA =
    'NCM de código 24021000 não vinculada à Classificação Tributária de código 000001 (CBS e IBS)';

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
  private
    FSiglas: array of string;
  public
    constructor Create(const ASiglas: array of string); reintroduce;
    function Buscar(ClassificacaoId: Integer; Data: TDate): TipoDfeClassificacaoEtdList; override;
  end;

  TFakeNcmAplicavelService = class(TInterfacedObject, INcmAplicavelService)
  public
    ValidarCodigo: Integer;
    CriticarCodigo: Integer;
    ValidarChamadas: Integer;
    CriticarChamadas: Integer;
    function Validar(const Ncm: string; ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
    function CriticarNcmContraAnexo(const Ncm: string; ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
  end;

  TFakeNbsAplicavelService = class(TInterfacedObject, INbsAplicavelService)
  public
    ValidarCodigo: Integer;
    CriticarCodigo: Integer;
    ValidarChamadas: Integer;
    CriticarChamadas: Integer;
    function Validar(const Nbs: string; ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
    function CriticarNbsContraAnexo(const Nbs: string; ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
  end;

  [TestFixture]
  TTeste_ValidacaoNomenclaturaService = class
  private
    FNcmRepo: TFakeNcmAplicavelRepository;
    FNbsRepo: TFakeNbsAplicavelRepository;
    FTipoDfeRepo: TFakeTipoDfeClassificacaoRepository;
    FNomenclatura: NomenclaturaService;
    FValidacao: ValidacaoNomenclaturaService;
    FNcmAplicavelService: TFakeNcmAplicavelService;
    FNbsAplicavelService: TFakeNbsAplicavelService;
    procedure CriarServico(ATemNcm, ATemNbs: Boolean;
      const ASiglas: array of string);
    procedure AssertarErro(const AMensagemEsperada, Sigla, CClassTrib, Ncm, Nbs: string;
      Modo: ModoValidacaoNomenclatura);
  public
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_NcmComNbs_ErroIncompativel;

    [Test]
    procedure teste_NcmIncompleto_ErroNcmCompleto;

    [Test]
    procedure teste_NcmCompleto_CriticaContraAnexo;

    [Test]
    procedure teste_NbsComNcm_ErroIncompativel;

    [Test]
    procedure teste_NbsIncompleto_ErroNbsCompleto;

    [Test]
    procedure teste_NbsCompleto_CriticaContraAnexo;

    [Test]
    procedure teste_MistoComNcmCompleto_CriticaNcm;

    [Test]
    procedure teste_MistoComNbsCompleto_CriticaNbs;

    [Test]
    procedure teste_MistoSemNomenclatura_ErroObrigatoria;

    [Test]
    procedure teste_MistoComNcmIncompleto_ErroNcmCompleto;

    [Test]
    procedure teste_SemExigenciaSemNomenclatura_Aceita;

    [Test]
    procedure teste_SemExigenciaNfseComNcm_ErroIncompativel;

    [Test]
    procedure teste_SemExigenciaNfeComNbs_ErroIncompativel;

    [Test]
    procedure teste_SemExigenciaNfeComNcm_Aceita;

    [Test]
    procedure teste_RigidoForaTrio_ErroNaoPermitida;

    [Test]
    procedure teste_PermissivoForaTrioNcm_CriticaContraAnexo;

    [Test]
    procedure teste_PermissivoForaTrioNcmIncompleto_ErroNcmCompleto;

    [Test]
    procedure teste_PermissivoForaTrioNbs_CriticaContraAnexo;

    [Test]
    procedure teste_PermissivoForaTrioNcmNaoVinculado_ErroNcmNaoVinculada;
  end;

implementation

function CriarData: TDate;
begin
  Result := EncodeDate(2026, 1, 1);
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

function TFakeNcmAplicavelRepository.ExistePorClassificacaoId(
  ClassificacaoId: Integer; Data: TDate): Boolean;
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

function TFakeNbsAplicavelRepository.ExistePorClassificacaoId(
  ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := FTem;
end;

{ TFakeTipoDfeClassificacaoRepository }

constructor TFakeTipoDfeClassificacaoRepository.Create(const ASiglas: array of string);
var
  I: Integer;
begin
  inherited Create(nil);
  SetLength(FSiglas, Length(ASiglas));
  for I := 0 to High(ASiglas) do
    FSiglas[I] := ASiglas[I];
end;

function TFakeTipoDfeClassificacaoRepository.Buscar(
  ClassificacaoId: Integer; Data: TDate): TipoDfeClassificacaoEtdList;
var
  I: Integer;
  TipoDfe: TipoDfeEtd;
begin
  Result := TipoDfeClassificacaoEtdList.Create();

  for I := 0 to High(FSiglas) do
  begin
    TipoDfe := TipoDfeEtd.CreateEtd(
      I + 1,
      IntegerNullable.Create(55),
      FSiglas[I],
      FSiglas[I],
      EncodeDate(2020, 1, 1),
      DateNullable.NullInstance(),
      False,
      True
    );

    Result.Add(TipoDfeClassificacaoEtd.CreateEtd(
      I + 1,
      ClassificacaoId,
      TipoDfe.Id,
      EncodeDate(2020, 1, 1),
      DateNullable.NullInstance(),
      TipoDfe
    ));
  end;
end;

{ TFakeNcmAplicavelService }

function TFakeNcmAplicavelService.Validar(const Ncm: string;
  ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
begin
  Inc(ValidarChamadas);
  Result := ValidacaoOutput.Create();
  if ValidarCodigo <> 0 then
    Result.Add(ValidacaoItemOutput.Create(ValidarCodigo));
end;

function TFakeNcmAplicavelService.CriticarNcmContraAnexo(const Ncm: string;
  ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
begin
  Inc(CriticarChamadas);
  Result := ValidacaoOutput.Create();
  if CriticarCodigo <> 0 then
    Result.Add(ValidacaoItemOutput.Create(CriticarCodigo));
end;

{ TFakeNbsAplicavelService }

function TFakeNbsAplicavelService.Validar(const Nbs: string;
  ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
begin
  Inc(ValidarChamadas);
  Result := ValidacaoOutput.Create();
  if ValidarCodigo <> 0 then
    Result.Add(ValidacaoItemOutput.Create(ValidarCodigo));
end;

function TFakeNbsAplicavelService.CriticarNbsContraAnexo(const Nbs: string;
  ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
begin
  Inc(CriticarChamadas);
  Result := ValidacaoOutput.Create();
  if CriticarCodigo <> 0 then
    Result.Add(ValidacaoItemOutput.Create(CriticarCodigo));
end;

{ TTeste_ValidacaoNomenclaturaService }

procedure TTeste_ValidacaoNomenclaturaService.CriarServico(
  ATemNcm, ATemNbs: Boolean; const ASiglas: array of string);
var
  ClassificacaoService: IClassificacaoTributariaService;
begin
  ClassificacaoService := TFakeClassificacaoTributariaService.Create(
    ClassificacaoTributariaModel.Create(CLASSIFICACAO_ID, CCLASSTRIB, '', '000'));

  FNcmRepo := TFakeNcmAplicavelRepository.Create(ATemNcm);
  FNbsRepo := TFakeNbsAplicavelRepository.Create(ATemNbs);
  FTipoDfeRepo := TFakeTipoDfeClassificacaoRepository.Create(ASiglas);
  FNcmAplicavelService := TFakeNcmAplicavelService.Create();
  FNbsAplicavelService := TFakeNbsAplicavelService.Create();

  FNomenclatura := NomenclaturaService.Create(
    ClassificacaoService, FNcmRepo, FNbsRepo, FTipoDfeRepo);
  FValidacao := ValidacaoNomenclaturaService.Create(
    FNomenclatura, FNcmAplicavelService, FNbsAplicavelService);
end;

procedure TTeste_ValidacaoNomenclaturaService.TearDown;
begin
  FValidacao.Free();
  FNcmRepo.Free();
  FNbsRepo.Free();
  FTipoDfeRepo.Free();
  FNcmAplicavelService := nil;
  FNbsAplicavelService := nil;
end;

procedure TTeste_ValidacaoNomenclaturaService.AssertarErro(
  const AMensagemEsperada, Sigla, CClassTrib, Ncm, Nbs: string;
  Modo: ModoValidacaoNomenclatura);
var
  Mensagem: string;
begin
  Mensagem := '';
  try
    FValidacao.Validar(Sigla, CLASSIFICACAO_ID, CClassTrib, Ncm, Nbs,
      TRIBUTOS, CriarData, Modo);
  except
    on E: EValidacaoRTC do
      Mensagem := E.Message;
  end;

  Assert.AreEqual(AMensagemEsperada, Mensagem);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_NcmComNbs_ErroIncompativel;
begin
  CriarServico(True, False, ['NFe']);
  AssertarErro(MSG_NBS_INCOMPATIVEL, 'NFe', CCLASSTRIB, '', NBS_COMPLETO, PERMISSIVO);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_NcmIncompleto_ErroNcmCompleto;
begin
  CriarServico(True, False, ['NFe']);
  AssertarErro(MSG_NCM_COMPLETO, 'NFe', CCLASSTRIB, NCM_INCOMPLETO, '', PERMISSIVO);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_NcmCompleto_CriticaContraAnexo;
begin
  CriarServico(True, False, ['NFe']);

  FValidacao.Validar('NFe', CLASSIFICACAO_ID, CCLASSTRIB, NCM_COMPLETO, '',
    TRIBUTOS, CriarData, PERMISSIVO);

  Assert.AreEqual(1, FNcmAplicavelService.CriticarChamadas);
  Assert.AreEqual(0, FNcmAplicavelService.ValidarChamadas);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_NbsComNcm_ErroIncompativel;
begin
  CriarServico(False, True, ['NFSe']);
  AssertarErro(MSG_NCM_INCOMPATIVEL, 'NFSe', CCLASSTRIB, NCM_COMPLETO, '', PERMISSIVO);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_NbsIncompleto_ErroNbsCompleto;
begin
  CriarServico(False, True, ['NFSe']);
  AssertarErro(MSG_NBS_COMPLETO, 'NFSe', CCLASSTRIB, '', NBS_INCOMPLETO, PERMISSIVO);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_NbsCompleto_CriticaContraAnexo;
begin
  CriarServico(False, True, ['NFSe']);

  FValidacao.Validar('NFSe', CLASSIFICACAO_ID, CCLASSTRIB, '', NBS_COMPLETO,
    TRIBUTOS, CriarData, PERMISSIVO);

  Assert.AreEqual(1, FNbsAplicavelService.CriticarChamadas);
  Assert.AreEqual(0, FNbsAplicavelService.ValidarChamadas);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_MistoComNcmCompleto_CriticaNcm;
begin
  CriarServico(True, True, ['NFSe']);

  FValidacao.Validar('NFSe', CLASSIFICACAO_ID, CCLASSTRIB, NCM_COMPLETO, '',
    TRIBUTOS, CriarData, PERMISSIVO);

  Assert.AreEqual(1, FNcmAplicavelService.CriticarChamadas);
  Assert.AreEqual(0, FNbsAplicavelService.CriticarChamadas);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_MistoComNbsCompleto_CriticaNbs;
begin
  CriarServico(True, True, ['NFSe']);

  FValidacao.Validar('NFSe', CLASSIFICACAO_ID, CCLASSTRIB, '', NBS_COMPLETO,
    TRIBUTOS, CriarData, PERMISSIVO);

  Assert.AreEqual(1, FNbsAplicavelService.CriticarChamadas);
  Assert.AreEqual(0, FNcmAplicavelService.CriticarChamadas);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_MistoSemNomenclatura_ErroObrigatoria;
begin
  CriarServico(True, True, ['NFSe']);
  AssertarErro(MSG_OBRIGATORIA_NFSE, 'NFSe', CCLASSTRIB, '', '', PERMISSIVO);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_MistoComNcmIncompleto_ErroNcmCompleto;
begin
  CriarServico(True, True, ['NFSe']);
  AssertarErro(MSG_NCM_COMPLETO, 'NFSe', CCLASSTRIB, NCM_INCOMPLETO, NBS_COMPLETO, PERMISSIVO);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_SemExigenciaSemNomenclatura_Aceita;
begin
  CriarServico(False, False, ['NFSe']);

  FValidacao.Validar('NFSe', CLASSIFICACAO_ID, CCLASSTRIB, '', '',
    TRIBUTOS, CriarData, PERMISSIVO);

  Assert.AreEqual(0, FNcmAplicavelService.ValidarChamadas);
  Assert.AreEqual(0, FNbsAplicavelService.ValidarChamadas);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_SemExigenciaNfseComNcm_ErroIncompativel;
begin
  CriarServico(False, False, ['NFSe']);
  AssertarErro(MSG_NCM_INCOMPATIVEL, 'NFSe', CCLASSTRIB, NCM_COMPLETO, '', PERMISSIVO);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_SemExigenciaNfeComNbs_ErroIncompativel;
begin
  CriarServico(False, False, ['NFe']);
  AssertarErro(MSG_NBS_INCOMPATIVEL, 'NFe', CCLASSTRIB, '', NBS_COMPLETO, PERMISSIVO);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_SemExigenciaNfeComNcm_Aceita;
begin
  CriarServico(False, False, ['NFe']);

  FValidacao.Validar('NFe', CLASSIFICACAO_ID, CCLASSTRIB, NCM_COMPLETO, '',
    TRIBUTOS, CriarData, PERMISSIVO);

  Assert.AreEqual(0, FNcmAplicavelService.ValidarChamadas);
  Assert.AreEqual(0, FNcmAplicavelService.CriticarChamadas);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_RigidoForaTrio_ErroNaoPermitida;
begin
  CriarServico(False, False, ['CTe']);
  AssertarErro(MSG_NAO_PERMITIDA, 'CTe', CCLASSTRIB, NCM_COMPLETO, '', RIGIDO);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_PermissivoForaTrioNcm_CriticaContraAnexo;
begin
  CriarServico(True, False, ['CTe']);

  FValidacao.Validar('CTe', CLASSIFICACAO_ID, CCLASSTRIB, NCM_COMPLETO, '',
    TRIBUTOS, CriarData, PERMISSIVO);

  Assert.AreEqual(1, FNcmAplicavelService.ValidarChamadas);
  Assert.AreEqual(0, FNcmAplicavelService.CriticarChamadas);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_PermissivoForaTrioNcmIncompleto_ErroNcmCompleto;
begin
  CriarServico(True, False, ['CTe']);
  FNcmAplicavelService.ValidarCodigo := ECOD_NCM_COMPLETO_NECESSARIO;

  AssertarErro(MSG_NCM_COMPLETO, 'CTe', CCLASSTRIB, NCM_INCOMPLETO, '', PERMISSIVO);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_PermissivoForaTrioNbs_CriticaContraAnexo;
begin
  CriarServico(False, True, ['CTe']);

  FValidacao.Validar('CTe', CLASSIFICACAO_ID, CCLASSTRIB, '', NBS_COMPLETO,
    TRIBUTOS, CriarData, PERMISSIVO);

  Assert.AreEqual(1, FNbsAplicavelService.ValidarChamadas);
  Assert.AreEqual(0, FNbsAplicavelService.CriticarChamadas);
end;

procedure TTeste_ValidacaoNomenclaturaService.teste_PermissivoForaTrioNcmNaoVinculado_ErroNcmNaoVinculada;
begin
  CriarServico(True, False, ['CTe']);
  FNcmAplicavelService.ValidarCodigo := ECOD_NCM_NAO_VINC_CLASSIFICACAO;

  AssertarErro(MSG_NCM_NAO_VINCULADA, 'CTe', CCLASSTRIB, NCM_COMPLETO, '', PERMISSIVO);
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_ValidacaoNomenclaturaService);

end.
