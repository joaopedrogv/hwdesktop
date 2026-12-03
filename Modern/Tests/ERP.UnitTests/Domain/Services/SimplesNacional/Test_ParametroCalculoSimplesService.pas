unit Test_ParametroCalculoSimplesService;

interface

uses
  SysUtils,
  DUnitX.TestFramework,
  IntegerNullableUnit,
  StringNullableUnit,
  DecimalCalculoNullableUnit,
  VocabularioRegimeSimplesEnumUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  DestinoValorSimplesEnumUnit,
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit,
  TipoDfeCalculoSimplesUnit,
  AtividadeSimplesNacionalUnit,
  TipoDfeAtividadeSimplesNacionalUnit,
  TransicaoAliquotaCompraGovSimplesUnit,
  ParametrizacaoSimplesNacionalUnit,
  IClassificacaoTributariaSimplesRepositoryUnit,
  ParametroCalculoSimplesServiceUnit,
  CargaSimplesNacional173Unit,
  StubClassificacaoTributariaSimplesRepositoryUnit;

type
  [TestFixture]
  TTestParametroCalculoSimplesService = class
  private
    FParametrizacao: ParametrizacaoSimplesNacional;
    FClassificacao: IClassificacaoTributariaSimplesRepository;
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
    procedure DeveIndicarParametrizacaoIndisponivelAntesDaVigencia;
    [Test]
    procedure DeveSelecionarLinhaDoVocabularioDoDocumento;
    [Test]
    procedure DeveResolverTipoDfeCalculoIntegralParaNfeENfce;
    [Test]
    procedure DeveCarregarTransicaoDeCompraGovernamental;
    [Test]
    procedure DeveResolverFatorTransicaoVigenteNaData;
  end;

implementation

function DataPadrao: TDateTime;
begin
  Result := EncodeDate(2027, 3, 15);
end;

procedure TTestParametroCalculoSimplesService.Setup;
begin
  FParametrizacao := CargaSimplesNacional173;
  FClassificacao := StubClassificacaoTributariaSimplesRepository.Create;
  FService := ParametroCalculoSimplesService.Create(FParametrizacao,
    FClassificacao);
end;

procedure TTestParametroCalculoSimplesService.TearDown;
begin
  FreeAndNil(FService);
  FClassificacao := nil;
  FParametrizacao := ParametrizacaoSimplesNacional.Create(0, nil, nil, nil,
    nil, nil, nil, nil);
end;

procedure TTestParametroCalculoSimplesService.AssertTipoReceita(AData: TDateTime;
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

procedure TTestParametroCalculoSimplesService.AssertEnquadramento(ACrt: Integer;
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

procedure TTestParametroCalculoSimplesService.AssertVinculo(AAtividadeId,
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

procedure TTestParametroCalculoSimplesService.AssertRegime(AId: Integer;
  ACalculaTributos, AGeraIbs: Boolean;
  ADestinoDevido, ADestinoPendenteSuspenso: DestinoValorSimplesEnum);
var
  Regime: RegimeApuracaoSimples;
begin
  Assert.IsTrue(FService.Regime(AId, DataPadrao, Regime),
    Format('regime %d sem linha vigente', [AId]));
  Assert.IsTrue(Regime.CalculaTributos = ACalculaTributos);
  Assert.IsTrue(Regime.GeraIbs = AGeraIbs);
  Assert.AreEqual(Ord(ADestinoDevido), Ord(Regime.DestinoDevido));
  Assert.AreEqual(Ord(ADestinoPendenteSuspenso),
    Ord(Regime.DestinoPendenteSuspenso));
end;

procedure TTestParametroCalculoSimplesService.DeveReproduzirParametrizacaoOficial;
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
  Assert.AreEqual(74, FParametrizacao.VersaoCarga);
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
  Atividades := FService.Atividades('01', Data);
  Assert.AreEqual(1, Length(Atividades));
  Atividade := Atividades[0];
  Assert.AreEqual('I', Atividade.Anexos);
  Assert.IsFalse(Atividade.DependeFatorR);
  Assert.IsFalse(Atividade.NaoTributavel);
  Assert.AreEqual('Revenda de mercadorias, venda de mercadorias industrializadas pelo contribuinte',
    Atividade.Descricao);
  Atividades := FService.Atividades('02', Data);
  Atividade := Atividades[0];
  Assert.AreEqual('I', Atividade.Anexos);
  Atividades := FService.Atividades('03', Data);
  Atividade := Atividades[0];
  Assert.AreEqual('II', Atividade.Anexos);
  Atividades := FService.Atividades('04', Data);
  Atividade := Atividades[0];
  Assert.AreEqual('II', Atividade.Anexos);

  Atividades := FService.Atividades('90', Data);
  Assert.AreEqual(1, Length(Atividades));
  Atividade := Atividades[0];
  Assert.AreEqual('', Atividade.Anexos);
  Assert.IsTrue(Atividade.NaoTributavel);
  Assert.IsFalse(Atividade.DependeFatorR);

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

procedure TTestParametroCalculoSimplesService.
  DeveIndicarParametrizacaoIndisponivelAntesDaVigencia;
var
  Data: TDateTime;
  TipoReceita: TipoReceitaBrutaSimples;
  Regime: RegimeApuracaoSimples;
  TipoDfe: TipoDfeCalculoSimples;
begin
  Data := EncodeDate(2026, 12, 31);

  Assert.IsFalse(FService.TipoReceitaBruta(1, vrsCrt, Data, TipoReceita));
  Assert.IsFalse(FService.Enquadramento(vrsCrt, IntegerNullable.Create(1),
    IntegerNullable.NullInstance, Data, Regime));
  Assert.IsFalse(FService.Regime(1, Data, Regime));
  Assert.IsFalse(FService.TipoDfeCalculo(55, Data, TipoDfe));
  Assert.AreEqual(0, Length(FService.Atividades('01', Data)));
  Assert.IsFalse(FService.AtividadeAdmitida(1, 55, Data));
end;

procedure TTestParametroCalculoSimplesService.
  DeveSelecionarLinhaDoVocabularioDoDocumento;
var
  Data: TDateTime;
  TipoReceita: TipoReceitaBrutaSimples;
  Regime: RegimeApuracaoSimples;
begin
  Data := DataPadrao;

  Assert.IsTrue(FService.TipoReceitaBruta(1, vrsCrt, Data, TipoReceita));
  Assert.IsFalse(TipoReceita.VocabularioInformado);
  Assert.IsTrue(FService.TipoReceitaBruta(1, vrsOpSimpNac, Data, TipoReceita));
  Assert.IsTrue(TipoReceita.VocabularioInformado);
  Assert.AreEqual(Ord(vrsOpSimpNac), Ord(TipoReceita.Vocabulario));

  Assert.IsTrue(FService.TipoReceitaBruta(4, vrsCrt, Data, TipoReceita));
  Assert.AreEqual('1.00', TipoReceita.FatorReceita.ParaTexto(2));
  Assert.IsTrue(TipoReceita.PendenteSuspenso);
  Assert.IsTrue(FService.TipoReceitaBruta(4, vrsOpSimpNac, Data, TipoReceita));
  Assert.AreEqual('0.00', TipoReceita.FatorReceita.ParaTexto(2));
  Assert.IsFalse(TipoReceita.PendenteSuspenso);

  Assert.IsFalse(FService.Enquadramento(vrsOpSimpNac,
    IntegerNullable.NullInstance, IntegerNullable.NullInstance, Data, Regime));
end;

procedure TTestParametroCalculoSimplesService.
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
  Assert.IsFalse(Sigla.HasValue);

  Assert.IsFalse(FService.TipoDfeCalculo(97, Data, TipoDfe));
end;

procedure TTestParametroCalculoSimplesService.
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

procedure TTestParametroCalculoSimplesService.DeveResolverFatorTransicaoVigenteNaData;
var
  Fator: DecimalCalculoNullable;
begin
  Fator := FService.FatorTransicao(DataPadrao);
  Assert.IsTrue(Fator.HasValue);
  Assert.AreEqual('0.00', Fator.Value.ParaTexto(2));

  Fator := FService.FatorTransicao(EncodeDate(2029, 6, 1));
  Assert.IsTrue(Fator.HasValue);
  Assert.AreEqual('0.10', Fator.Value.ParaTexto(2));

  Fator := FService.FatorTransicao(EncodeDate(2033, 1, 1));
  Assert.IsTrue(Fator.HasValue);
  Assert.AreEqual('1.00', Fator.Value.ParaTexto(2));

  Fator := FService.FatorTransicao(EncodeDate(2026, 12, 31));
  Assert.IsFalse(Fator.HasValue);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestParametroCalculoSimplesService);

end.
