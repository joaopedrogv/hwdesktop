unit Test_ParametrizacaoSimplesNacionalCarga;

// Teste manual do desenvolvedor: exige base de testes separada do espelho de
// producao, migracao aplicada e publicacao 73 sincronizada. O Workflow nao
// executa este projeto de testes.

interface

uses
  DUnitX.TestFramework,
  IDataBaseConnectionUnit,
  IParametrizacaoSimplesNacionalRepositoryUnit,
  ParametrizacaoSimplesNacionalUnit,
  ParametroCalculoSimplesServiceUnit,
  IntegerNullableUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  DestinoValorSimplesEnumUnit;

type
  [TestFixture]
  TTestParametrizacaoSimplesNacionalCarga = class
  private
    FConnection: IDataBaseConnection;
    FRepository: IParametrizacaoSimplesNacionalRepository;
    FParametrizacao: ParametrizacaoSimplesNacional;
    FService: ParametroCalculoSimplesService;
    procedure AssertTipoReceita(AData: TDateTime; ACodigo: Integer;
      const ADescricao, AFator: string; ACompoeReceita, APendenteSuspenso,
      AExigeAliquota, AVedadoNaoTributavel: Boolean);
    procedure AssertEnquadramento(ACrt: Integer;
      const ATpRegimeIbsCbs: IntegerNullable;
      ACodigoEsperado: CodigoRegimeApuracaoSimplesEnum);
    procedure AssertVinculo(AAtividadeId, ATipoDfeId: Integer;
      APresente: Boolean);
    procedure AssertRegime(AId: Integer; ACalculaTributos, AGeraIbs: Boolean;
      ADestinoDevido, ADestinoPendenteSuspenso: DestinoValorSimplesEnum);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure DeveReproduzirParametrizacaoOficial;
    [Test]
    procedure DeveResolverTipoDfeCalculoIntegralParaNfeENfce;
    [Test]
    procedure DeveCarregarTransicaoDeCompraGovernamental;
  end;

implementation

uses
  SysUtils,
  SetupTestUnit,
  SetupUnit,
  ClassificacaoTributariaSimplesRepositoryUnit,
  ParametrizacaoSimplesNacionalRepositoryUnit,
  VocabularioRegimeSimplesEnumUnit,
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit,
  TipoDfeCalculoSimplesUnit,
  AtividadeSimplesNacionalUnit,
  TipoDfeAtividadeSimplesNacionalUnit,
  TransicaoAliquotaCompraGovSimplesUnit,
  StringNullableUnit;

function DataPadrao: TDateTime;
begin
  Result := EncodeDate(2027, 3, 15);
end;

procedure TTestParametrizacaoSimplesNacionalCarga.Setup;
begin
  ModernInitialize();
  FConnection := AppSetup.DatabaseConnection;
  FRepository := ParametrizacaoSimplesNacionalRepository.Create(FConnection);
  FParametrizacao := FRepository.Carregar;
  FService := ParametroCalculoSimplesService.Create(FParametrizacao,
    ClassificacaoTributariaSimplesRepository.Create(FConnection));
end;

procedure TTestParametrizacaoSimplesNacionalCarga.TearDown;
begin
  FreeAndNil(FService);
  FRepository := nil;
  FConnection := nil;
  ModernShutDown();
end;

procedure TTestParametrizacaoSimplesNacionalCarga.AssertTipoReceita(AData: TDateTime;
  ACodigo: Integer; const ADescricao, AFator: string; ACompoeReceita,
  APendenteSuspenso, AExigeAliquota, AVedadoNaoTributavel: Boolean);
var
  TipoReceita: TipoReceitaBrutaSimples;
begin
  Assert.IsTrue(FService.TipoReceitaBruta(ACodigo, vrsCrt, AData, TipoReceita),
    Format('tpRBSN %d sem linha vigente em %s', [ACodigo, DateToStr(AData)]));
  Assert.AreEqual(ADescricao, TipoReceita.Descricao);
  Assert.IsTrue(TipoReceita.CompoeReceita = ACompoeReceita);
  Assert.IsFalse(TipoReceita.ImpostoSeletivoCompoeReceita);
  Assert.AreEqual(AFator, TipoReceita.FatorReceita.ParaTexto(2));
  Assert.IsTrue(TipoReceita.PendenteSuspenso = APendenteSuspenso);
  Assert.IsTrue(TipoReceita.ExigeAliquota = AExigeAliquota);
  Assert.IsTrue(TipoReceita.VedadoNaoTributavel = AVedadoNaoTributavel);
  Assert.IsFalse(TipoReceita.VocabularioInformado);
end;

procedure TTestParametrizacaoSimplesNacionalCarga.AssertEnquadramento(ACrt: Integer;
  const ATpRegimeIbsCbs: IntegerNullable;
  ACodigoEsperado: CodigoRegimeApuracaoSimplesEnum);
var
  Regime: RegimeApuracaoSimples;
begin
  Assert.IsTrue(FService.Enquadramento(vrsCrt, IntegerNullable.Create(ACrt),
    ATpRegimeIbsCbs, DataPadrao, Regime),
    Format('CRT %d / tpRegimeIbsCbs %s sem enquadramento',
    [ACrt, ATpRegimeIbsCbs.ToText]));
  Assert.AreEqual(Ord(ACodigoEsperado), Ord(Regime.Codigo));
end;

procedure TTestParametrizacaoSimplesNacionalCarga.AssertVinculo(AAtividadeId,
  ATipoDfeId: Integer; APresente: Boolean);
var
  Vinculos: TipoDfeAtividadeSimplesNacionalArray;
  Vinculo: TipoDfeAtividadeSimplesNacional;
  Encontrado: Boolean;
  TextoEsperado: string;
  I: Integer;
begin
  Encontrado := False;
  Vinculos := FParametrizacao.TiposDfeAtividade;
  for I := 0 to High(Vinculos) do
  begin
    Vinculo := Vinculos[I];
    if (Vinculo.AtividadeId = AAtividadeId) and
      (Vinculo.TipoDfeId = ATipoDfeId) and
      (Trunc(Vinculo.InicioVigencia) = Trunc(EncodeDate(2027, 1, 1))) and
      Vinculo.FimVigencia.IsNull then
    begin
      Encontrado := True;
      Break;
    end;
  end;
  if APresente then
    TextoEsperado := 'True'
  else
    TextoEsperado := 'False';
  Assert.IsTrue(Encontrado = APresente,
    Format('vinculo atividade %d x tipo DFe %d: esperado %s',
    [AAtividadeId, ATipoDfeId, TextoEsperado]));
end;

procedure TTestParametrizacaoSimplesNacionalCarga.AssertRegime(AId: Integer;
  ACalculaTributos, AGeraIbs: Boolean;
  ADestinoDevido, ADestinoPendenteSuspenso: DestinoValorSimplesEnum);
var
  Regime: RegimeApuracaoSimples;
begin
  Assert.IsTrue(FService.Regime(AId, DataPadrao, Regime),
    Format('regime %d sem linha vigente', [AId]));
  Assert.IsTrue(Regime.CalculaTributos = ACalculaTributos);
  Assert.IsTrue(Regime.GeraIbs.Value = AGeraIbs);
  Assert.AreEqual(Ord(ADestinoDevido), Ord(Regime.DestinoDevido.Value));
  Assert.AreEqual(Ord(ADestinoPendenteSuspenso),
    Ord(Regime.DestinoPendenteSuspenso.Value));
end;

procedure TTestParametrizacaoSimplesNacionalCarga.DeveReproduzirParametrizacaoOficial;
var
  Data: TDateTime;
  TipoReceita: TipoReceitaBrutaSimples;
  Regime: RegimeApuracaoSimples;
  Atividades: AtividadeSimplesNacionalArray;
  Atividade: AtividadeSimplesNacional;
  Vinculos: TipoDfeAtividadeSimplesNacionalArray;
  Vinculo: TipoDfeAtividadeSimplesNacional;
  VinculosNfe: Integer;
  I: Integer;
begin
  Assert.AreEqual(14, Length(FParametrizacao.TiposReceita));
  Assert.AreEqual(5, Length(FParametrizacao.Regimes));
  Assert.AreEqual(11, Length(FParametrizacao.Enquadramentos));
  Assert.AreEqual(8, Length(FParametrizacao.TiposDfeCalculo));
  Assert.AreEqual(15, Length(FParametrizacao.Atividades));
  Assert.AreEqual(29, Length(FParametrizacao.TiposDfeAtividade));

  for I := 0 to High(FParametrizacao.TiposReceita) do
  begin
    TipoReceita := FParametrizacao.TiposReceita[I];
    Assert.IsFalse(TipoReceita.ImpostoSeletivoCompoeReceita,
      'o indicador de IS da receita bruta deve ser falso em toda a carga');
  end;

  Data := DataPadrao;
  AssertTipoReceita(Data, 0, 'Não é receita bruta', '0.00', False, False,
    False, False);
  AssertTipoReceita(Data, 1, 'Receita bruta - interna', '1.00', True, False,
    True, True);
  AssertTipoReceita(Data, 2,
    'Receita bruta - interna sem cálculo de IBS e CBS', '0.00', True, False,
    False, True);
  AssertTipoReceita(Data, 3, 'Receita bruta - exportação direta', '0.00',
    True, False, False, True);
  AssertTipoReceita(Data, 4, 'Receita bruta - exportação indireta', '1.00',
    True, True, True, True);
  AssertTipoReceita(Data, 5, 'Receita bruta - mercado interno e exportação',
    '0.50', True, False, True, True);
  AssertTipoReceita(Data, 9, 'Fornecimento incompatível com SN', '0.00', True,
    False, False, False);

  AssertTipoReceita(EncodeDate(2028, 6, 15), 1, 'Receita bruta - interna',
    '1.00', True, False, True, True);
  AssertTipoReceita(EncodeDate(2033, 6, 15), 4,
    'Receita bruta - exportação indireta', '1.00', True, True, True, True);

  AssertEnquadramento(1, IntegerNullable.NullInstance, craSnPleno);
  AssertEnquadramento(2, IntegerNullable.NullInstance, craSnSublimite);
  AssertEnquadramento(1, IntegerNullable.Create(1), craSomenteReceita);
  AssertEnquadramento(2, IntegerNullable.Create(1), craSomenteReceita);
  AssertEnquadramento(3, IntegerNullable.Create(2), craPendente);
  AssertRegime(1, True, True, dvsDevido, dvsPendenteSuspenso);
  AssertRegime(2, True, False, dvsDevido, dvsPendenteSuspenso);
  AssertRegime(3, True, True, dvsPendenteSuspenso, dvsZero);
  // SOMENTE_RECEITA nao calcula; so o codigo e o indicador tem semantica.
  Assert.IsTrue(FService.Regime(5, Data, Regime));
  Assert.AreEqual(Ord(craSomenteReceita), Ord(Regime.Codigo));
  Assert.IsFalse(Regime.CalculaTributos);
  Assert.IsTrue(Regime.GeraIbs.IsNull);
  Assert.IsFalse(Regime.DestinoDevido.HasValue);
  Assert.IsFalse(Regime.DestinoPendenteSuspenso.HasValue);
  Atividades := FService.Atividades('01', Data);
  Assert.AreEqual(1, Length(Atividades));
  Atividade := Atividades[0];
  Assert.AreEqual('I', Atividade.AnexoSemFatorR.Value);
  Assert.IsTrue(Atividade.AnexoComFatorR.IsNull);
  Assert.IsFalse(Atividade.NaoTributavel);
  Assert.AreEqual('Revenda de mercadorias, venda de mercadorias industrializadas pelo contribuinte',
    Atividade.Descricao);
  Atividades := FService.Atividades('02', Data);
  Atividade := Atividades[0];
  Assert.AreEqual('I', Atividade.AnexoSemFatorR.Value);
  Atividades := FService.Atividades('03', Data);
  Atividade := Atividades[0];
  Assert.AreEqual('II', Atividade.AnexoSemFatorR.Value);
  Atividades := FService.Atividades('04', Data);
  Atividade := Atividades[0];
  Assert.AreEqual('II', Atividade.AnexoSemFatorR.Value);

  Atividades := FService.Atividades('90', Data);
  Assert.AreEqual(1, Length(Atividades));
  Atividade := Atividades[0];
  Assert.IsTrue(Atividade.AnexoSemFatorR.IsNull);
  Assert.IsTrue(Atividade.AnexoComFatorR.IsNull);
  Assert.IsTrue(Atividade.NaoTributavel);

  Atividades := FService.Atividades('09', Data);
  Assert.AreEqual(1, Length(Atividades));
  Atividade := Atividades[0];
  Assert.AreEqual('V', Atividade.AnexoSemFatorR.Value);
  Assert.AreEqual('III', Atividade.AnexoComFatorR.Value);

  VinculosNfe := 0;
  Vinculos := FParametrizacao.TiposDfeAtividade;
  for I := 0 to High(Vinculos) do
  begin
    Vinculo := Vinculos[I];
    if (Vinculo.TipoDfeId = 2) or (Vinculo.TipoDfeId = 3) then
      Inc(VinculosNfe);
  end;
  Assert.AreEqual(10, VinculosNfe);

  AssertVinculo(1, 2, True);
  AssertVinculo(1, 3, True);
  AssertVinculo(2, 2, True);
  AssertVinculo(2, 3, True);
  AssertVinculo(3, 2, True);
  AssertVinculo(3, 3, True);
  AssertVinculo(4, 2, True);
  AssertVinculo(4, 3, True);
  AssertVinculo(15, 2, True);
  AssertVinculo(15, 3, True);
  AssertVinculo(5, 2, False);
  AssertVinculo(5, 3, False);
  AssertVinculo(7, 2, False);
  AssertVinculo(7, 3, False);

  Assert.IsTrue(FService.AtividadeAdmitida(1, 55, Data));
  Assert.IsTrue(FService.AtividadeAdmitida(1, 65, Data));
  Assert.IsTrue(FService.AtividadeAdmitida(2, 55, Data));
  Assert.IsTrue(FService.AtividadeAdmitida(2, 65, Data));
  Assert.IsTrue(FService.AtividadeAdmitida(3, 55, Data));
  Assert.IsTrue(FService.AtividadeAdmitida(3, 65, Data));
  Assert.IsTrue(FService.AtividadeAdmitida(4, 55, Data));
  Assert.IsTrue(FService.AtividadeAdmitida(4, 65, Data));
  Assert.IsTrue(FService.AtividadeAdmitida(15, 55, Data));
  Assert.IsTrue(FService.AtividadeAdmitida(15, 65, Data));
  Assert.IsFalse(FService.AtividadeAdmitida(5, 55, Data));
  Assert.IsFalse(FService.AtividadeAdmitida(5, 65, Data));
  Assert.IsFalse(FService.AtividadeAdmitida(7, 55, Data));
  Assert.IsFalse(FService.AtividadeAdmitida(7, 65, Data));
end;

procedure TTestParametrizacaoSimplesNacionalCarga.
  DeveResolverTipoDfeCalculoIntegralParaNfeENfce;
var
  Data: TDateTime;
  TipoDfe: TipoDfeCalculoSimples;
  Sigla: StringNullable;
begin
  Data := DataPadrao;

  Assert.IsTrue(FService.TipoDfeCalculo(55, Data, TipoDfe));
  Assert.AreEqual(Ord(vrsCrt), Ord(TipoDfe.Vocabulario));
  Assert.IsTrue(TipoDfe.CasasAliquotaCalculo.IsNull);
  Assert.IsTrue(TipoDfe.MaximoItens.IsNull);
  Assert.IsTrue(TipoDfe.AdmiteImpostoSeletivo);
  Assert.IsFalse(FService.TipoDfeSemTratamento(55, Data));

  Assert.IsTrue(FService.TipoDfeCalculo(65, Data, TipoDfe));
  Assert.AreEqual(Ord(vrsCrt), Ord(TipoDfe.Vocabulario));
  Assert.IsTrue(TipoDfe.CasasAliquotaCalculo.IsNull);
  Assert.IsTrue(TipoDfe.MaximoItens.IsNull);
  Assert.IsTrue(TipoDfe.AdmiteImpostoSeletivo);
  Assert.IsFalse(FService.TipoDfeSemTratamento(65, Data));

  Sigla := FService.SiglaTipoDfe(55, Data);
  Assert.IsTrue(Sigla.HasValue);
  Assert.AreEqual('NF-e', Sigla.Value);
  Sigla := FService.SiglaTipoDfe(65, Data);
  Assert.IsTrue(Sigla.HasValue);
  Assert.AreEqual('NFC-e', Sigla.Value);
  Sigla := FService.SiglaTipoDfe(91, Data);
  Assert.IsTrue(Sigla.HasValue);
  Assert.AreEqual('NFS-e', Sigla.Value);

  Assert.IsFalse(FService.TipoDfeCalculo(97, Data, TipoDfe));
end;

procedure TTestParametrizacaoSimplesNacionalCarga.
  DeveCarregarTransicaoDeCompraGovernamental;
var
  Transicoes: TransicaoAliquotaCompraGovSimplesArray;
begin
  Transicoes := FParametrizacao.Transicoes;

  Assert.AreEqual(6, Length(Transicoes));
  Assert.AreEqual('0.00', Transicoes[0].Fator.ParaTexto(2));
  Assert.IsTrue(Trunc(Transicoes[0].InicioVigencia) =
    Trunc(EncodeDate(2027, 1, 1)));
  Assert.IsFalse(Transicoes[0].FimVigencia.IsNull);
  Assert.AreEqual('1.00', Transicoes[5].Fator.ParaTexto(2));
  Assert.IsTrue(Trunc(Transicoes[5].InicioVigencia) =
    Trunc(EncodeDate(2033, 1, 1)));
  Assert.IsTrue(Transicoes[5].FimVigencia.IsNull);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestParametrizacaoSimplesNacionalCarga);

end.