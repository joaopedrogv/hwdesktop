unit Test_ParametroCalculoSimplesService;

interface

uses
  SysUtils,
  DUnitX.TestFramework,
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  StringNullableUnit,
  BooleanNullableUnit,
  DecimalCalculoNullableUnit,
  DecimalCalculoUnit,
  VocabularioRegimeSimplesEnumUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  DestinoValorSimplesEnumUnit,
  DestinoValorSimplesNullableUnit,
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit,
  TipoDfeCalculoSimplesUnit,
  AtividadeSimplesNacionalUnit,
  ParametrizacaoSimplesNacionalUnit,
  IClassificacaoTributariaSimplesRepositoryUnit,
  ParametroCalculoSimplesServiceUnit,
  ParametrizacaoSimplesNacionalRepositoryUnit,
  CargaSimplesNacionalTesteUnit,
  StubClassificacaoTributariaSimplesRepositoryUnit;

type
  [TestFixture]
  TTestParametroCalculoSimplesService = class
  private
    FParametrizacao: ParametrizacaoSimplesNacional;
    FClassificacao: IClassificacaoTributariaSimplesRepository;
    FService: ParametroCalculoSimplesService;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure DeveIndicarParametrizacaoIndisponivelAntesDaVigencia;
    [Test]
    procedure DeveSelecionarLinhaDoVocabularioDoDocumento;
    [Test]
    procedure DeveNaoCasarAtividadeComCodigoNulo;
    [Test]
    procedure DeveResolverFatorTransicaoVigenteNaData;
  end;

  [TestFixture]
  TTestParametrizacaoSimplesNacionalConversoes = class
  public
    [Test]
    procedure DeveConverterVocabularioDaFonte;
    [Test]
    procedure DeveConverterOsCincoCodigosDeRegime;
    [Test]
    procedure DeveConverterDestinosPreservandoNulo;
    [Test]
    procedure DeveConverterFlags;
    [Test]
    procedure DeveAceitarSomenteAVersao73;
    [Test]
    procedure DeveRejeitarVersaoAlteradaDuranteALeitura;
    [Test]
    procedure DeveExporAVersaoSuportadaIgualA73;
    [Test]
    procedure DeveConverterCurrencyParaDecimalComIgualdadePorValor;
  end;

implementation

function DataPadrao: TDateTime;
begin
  Result := EncodeDate(2027, 3, 15);
end;

procedure TTestParametroCalculoSimplesService.Setup;
begin
  FParametrizacao := CargaSimplesNacionalTeste;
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

procedure TTestParametroCalculoSimplesService.DeveNaoCasarAtividadeComCodigoNulo;
var
  Parametrizacao: ParametrizacaoSimplesNacional;
  Servico: ParametroCalculoSimplesService;
  Atividade: AtividadeSimplesNacional;
  Atividades: AtividadeSimplesNacionalArray;
  Classificacao: IClassificacaoTributariaSimplesRepository;
begin
  Atividade := AtividadeSimplesNacional.Create(1, StringNullable.NullInstance,
    'descrição', StringNullable.NullInstance, StringNullable.NullInstance,
    False, EncodeDate(2027, 1, 1), DateNullable.NullInstance);
  SetLength(Atividades, 1);
  Atividades[0] := Atividade;
  Parametrizacao := ParametrizacaoSimplesNacional.Create(0, nil, nil, nil, nil,
    Atividades, nil, nil);
  Classificacao := StubClassificacaoTributariaSimplesRepository.Create;
  Servico := ParametroCalculoSimplesService.Create(Parametrizacao, Classificacao);
  try
    Assert.AreEqual(0, Length(Servico.Atividades('01', DataPadrao)));
  finally
    Servico.Free;
  end;

  Atividade := AtividadeSimplesNacional.Create(1, StringNullable.Create('01'),
    'descrição', StringNullable.NullInstance, StringNullable.NullInstance,
    False, EncodeDate(2027, 1, 1), DateNullable.NullInstance);
  Atividades[0] := Atividade;
  Parametrizacao := ParametrizacaoSimplesNacional.Create(0, nil, nil, nil, nil,
    Atividades, nil, nil);
  Servico := ParametroCalculoSimplesService.Create(Parametrizacao, Classificacao);
  try
    Assert.AreEqual(1, Length(Servico.Atividades('01', DataPadrao)));
  finally
    Servico.Free;
  end;
  Classificacao := nil;
end;

procedure TTestParametrizacaoSimplesNacionalConversoes.
  DeveConverterVocabularioDaFonte;
var
  Vocabulario: VocabularioRegimeSimplesEnum;
  Informado: Boolean;
  Falhou: Boolean;
begin
  Vocabulario := ParametrizacaoSimplesNacionalRepository.ConverterVocabulario(
    StringNullable.Create('CRT'), Informado);
  Assert.AreEqual(Ord(vrsCrt), Ord(Vocabulario));
  Assert.IsTrue(Informado);

  Vocabulario := ParametrizacaoSimplesNacionalRepository.ConverterVocabulario(
    StringNullable.Create('NFSE'), Informado);
  Assert.AreEqual(Ord(vrsOpSimpNac), Ord(Vocabulario));
  Assert.IsTrue(Informado);

  Vocabulario := ParametrizacaoSimplesNacionalRepository.ConverterVocabulario(
    StringNullable.NullInstance, Informado);
  Assert.AreEqual(Ord(vrsCrt), Ord(Vocabulario));
  Assert.IsFalse(Informado);

  Falhou := False;
  try
    ParametrizacaoSimplesNacionalRepository.ConverterVocabulario(
      StringNullable.Create('OUTRO'), Informado);
  except
    on E: EParametrizacaoSimplesNacionalCarga do
      Falhou := True;
  end;
  Assert.IsTrue(Falhou, 'vocabulario desconhecido deveria falhar');
end;

procedure TTestParametrizacaoSimplesNacionalConversoes.
  DeveConverterOsCincoCodigosDeRegime;
var
  Falhou: Boolean;
begin
  Assert.AreEqual(Ord(craSnPleno),
    Ord(ParametrizacaoSimplesNacionalRepository.ConverterCodigoRegime(
      'SN_PLENO')));
  Assert.AreEqual(Ord(craSnSublimite),
    Ord(ParametrizacaoSimplesNacionalRepository.ConverterCodigoRegime(
      'SN_SUBLIMITE')));
  Assert.AreEqual(Ord(craPendente),
    Ord(ParametrizacaoSimplesNacionalRepository.ConverterCodigoRegime(
      'PENDENTE')));
  Assert.AreEqual(Ord(craPendenteSublimite),
    Ord(ParametrizacaoSimplesNacionalRepository.ConverterCodigoRegime(
      'PENDENTE_SUBLIMITE')));
  Assert.AreEqual(Ord(craSomenteReceita),
    Ord(ParametrizacaoSimplesNacionalRepository.ConverterCodigoRegime(
      'SOMENTE_RECEITA')));

  Falhou := False;
  try
    ParametrizacaoSimplesNacionalRepository.ConverterCodigoRegime(
      'UNASSIGNED');
  except
    on E: EParametrizacaoSimplesNacionalCarga do
      Falhou := True;
  end;
  Assert.IsTrue(Falhou, 'UNASSIGNED deveria falhar');

  Falhou := False;
  try
    ParametrizacaoSimplesNacionalRepository.ConverterCodigoRegime('OUTRO');
  except
    on E: EParametrizacaoSimplesNacionalCarga do
      Falhou := True;
  end;
  Assert.IsTrue(Falhou, 'regime desconhecido deveria falhar');
end;

procedure TTestParametrizacaoSimplesNacionalConversoes.
  DeveConverterDestinosPreservandoNulo;
var
  Destino: DestinoValorSimplesNullable;
  Falhou: Boolean;
begin
  Destino := ParametrizacaoSimplesNacionalRepository.ConverterDestino(
    StringNullable.Create('DEVIDO'));
  Assert.IsTrue(Destino.HasValue);
  Assert.AreEqual(Ord(dvsDevido), Ord(Destino.Value));

  Destino := ParametrizacaoSimplesNacionalRepository.ConverterDestino(
    StringNullable.Create('PENDENTE_SUSPENSO'));
  Assert.IsTrue(Destino.HasValue);
  Assert.AreEqual(Ord(dvsPendenteSuspenso), Ord(Destino.Value));

  Destino := ParametrizacaoSimplesNacionalRepository.ConverterDestino(
    StringNullable.Create('ZERO'));
  Assert.IsTrue(Destino.HasValue);
  Assert.AreEqual(Ord(dvsZero), Ord(Destino.Value));

  Destino := ParametrizacaoSimplesNacionalRepository.ConverterDestino(
    StringNullable.NullInstance);
  Assert.IsFalse(Destino.HasValue);

  Falhou := False;
  try
    ParametrizacaoSimplesNacionalRepository.ConverterDestino(
      StringNullable.Create('OUTRO'));
  except
    on E: EParametrizacaoSimplesNacionalCarga do
      Falhou := True;
  end;
  Assert.IsTrue(Falhou, 'destino desconhecido deveria falhar');
end;

procedure TTestParametrizacaoSimplesNacionalConversoes.DeveConverterFlags;
var
  Flag: BooleanNullable;
  Falhou: Boolean;
begin
  Assert.IsFalse(ParametrizacaoSimplesNacionalRepository.ConverterFlag(0));
  Assert.IsTrue(ParametrizacaoSimplesNacionalRepository.ConverterFlag(1));

  Falhou := False;
  try
    ParametrizacaoSimplesNacionalRepository.ConverterFlag(2);
  except
    on E: EParametrizacaoSimplesNacionalCarga do
      Falhou := True;
  end;
  Assert.IsTrue(Falhou, 'flag fora de 0/1 deveria falhar');

  Flag := ParametrizacaoSimplesNacionalRepository.ConverterFlagNulavel(
    IntegerNullable.NullInstance);
  Assert.IsTrue(Flag.IsNull);

  Flag := ParametrizacaoSimplesNacionalRepository.ConverterFlagNulavel(
    IntegerNullable.Create(0));
  Assert.IsFalse(Flag.IsNull);
  Assert.IsFalse(Flag.Value);

  Flag := ParametrizacaoSimplesNacionalRepository.ConverterFlagNulavel(
    IntegerNullable.Create(1));
  Assert.IsFalse(Flag.IsNull);
  Assert.IsTrue(Flag.Value);

  Falhou := False;
  try
    ParametrizacaoSimplesNacionalRepository.ConverterFlagNulavel(
      IntegerNullable.Create(2));
  except
    on E: EParametrizacaoSimplesNacionalCarga do
      Falhou := True;
  end;
  Assert.IsTrue(Falhou, 'flag nulavel fora de 0/1 deveria falhar');
end;

procedure TTestParametrizacaoSimplesNacionalConversoes.
  DeveAceitarSomenteAVersao73;
const
  VERSOES_RECUSADAS: array[0..3] of Integer = (72, 74, 75, 0);
var
  I: Integer;
  Falhou: Boolean;
begin
  ParametrizacaoSimplesNacionalRepository.ValidarVersaoCarga(73);
  Assert.AreEqual(73,
    ParametrizacaoSimplesNacionalRepository.VersaoDeValor(73.0, True));
  Assert.AreEqual(0,
    ParametrizacaoSimplesNacionalRepository.VersaoDeValor(0, False));

  for I := 0 to High(VERSOES_RECUSADAS) do
  begin
    Falhou := False;
    try
      ParametrizacaoSimplesNacionalRepository.ValidarVersaoCarga(
        VERSOES_RECUSADAS[I]);
    except
      on E: EParametrizacaoSimplesNacionalCarga do
        Falhou := True;
    end;
    Assert.IsTrue(Falhou, Format('versao %d deveria ser recusada',
      [VERSOES_RECUSADAS[I]]));
  end;

  Falhou := False;
  try
    ParametrizacaoSimplesNacionalRepository.VersaoDeValor(73.5, True);
  except
    on E: EParametrizacaoSimplesNacionalCarga do
      Falhou := True;
  end;
  Assert.IsTrue(Falhou, 'versao nao inteira deveria ser recusada');
end;

procedure TTestParametrizacaoSimplesNacionalConversoes.
  DeveRejeitarVersaoAlteradaDuranteALeitura;
var
  Falhou: Boolean;
begin
  ParametrizacaoSimplesNacionalRepository.ExigirVersaoEstavel(73, 73);

  Falhou := False;
  try
    ParametrizacaoSimplesNacionalRepository.ExigirVersaoEstavel(73, 74);
  except
    on E: EParametrizacaoSimplesNacionalCarga do
      Falhou := True;
  end;
  Assert.IsTrue(Falhou, 'versao alterada durante a leitura deveria falhar');
end;

procedure TTestParametrizacaoSimplesNacionalConversoes.
  DeveExporAVersaoSuportadaIgualA73;
begin
  Assert.AreEqual(73, VERSAO_CARGA_SIMPLES_SUPORTADA);
end;

procedure TTestParametrizacaoSimplesNacionalConversoes.
  DeveConverterCurrencyParaDecimalComIgualdadePorValor;
var
  DeCurrency, DeTexto: DecimalCalculo;
begin
  DeCurrency := DecimalCalculo.DeCurrency(0.5);
  DeTexto := DecimalCalculo.DeTexto('0.5');
  Assert.IsTrue(DeCurrency.Igual(DeTexto));
  Assert.AreEqual(0, DeCurrency.Comparar(DeTexto));
  Assert.IsTrue(DeCurrency.Igual(DecimalCalculo.DeTexto('0.5000')));
  Assert.AreEqual('0.50', DeCurrency.ParaTexto(2));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestParametroCalculoSimplesService);
  TDUnitX.RegisterTestFixture(TTestParametrizacaoSimplesNacionalConversoes);

end.
