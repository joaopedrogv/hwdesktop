unit Test_SimplesNacionalCalculoService;

interface

uses
  SysUtils,
  DUnitX.TestFramework,
  DateAndTimeNullableUnit,
  BooleanNullableUnit,
  CurrencyNullableUnit,
  DecimalCalculoUnit,
  VocabularioRegimeSimplesEnumUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  DestinoValorSimplesEnumUnit,
  DestinoValorSimplesNullableUnit,
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit,
  EstadoItemSimplesEnumUnit,
  MotivoNaoCalculoSimplesEnumUnit,
  MotivoEstadoSimplesDomainUnit,
  TributosSimplesDomainUnit,
  SimplesNacionalCalculoServiceUnit,
  InsumoSimplesFixturesUnit;

type
  [TestFixture]
  TTestSimplesNacionalCalculoService = class
  private
    function Calcular(
      const AInsumo: InsumoCalculoSimples): TributosSimplesDomain;
    procedure AssertValor(const AEsperado: string;
      const AAtual: CurrencyNullable);
    procedure AssertAusente(const AAtual: CurrencyNullable);
    procedure AssertSomaPreservada(const ATrib: TributosSimplesDomain);
  public
    [Test]
    procedure DeveCalcularIbsECbsNoDasComRegimePleno;

    [Test]
    procedure DeveManterImpostoSeletivoForaDaReceitaBrutaComCargaOficial;

    [Test]
    procedure DeveSomarImpostoSeletivoNaReceitaBrutaQuandoParametrizado;

    [Test]
    procedure DeveAplicarMetadeDaReceitaNoTipo5;

    [Test]
    procedure DeveSuspenderExportacaoIndireta;

    [Test]
    procedure DeveZerarTributosQuandoFatorDeReceitaZero;

    [Test]
    procedure DeveZerarReceitaBrutaNoTipo0;

    [Test]
    procedure DeveCalcularSomenteCbsNoDasComExcessoDeSublimite;

    [Test]
    procedure DeveSuspenderCbsNoSublimiteComExportacaoIndireta;

    [Test]
    procedure DeveTornarPendenteNoRegimePendente;

    [Test]
    procedure DeveRetornarNaoCalculadoSomenteComReceitaBruta;

    [Test]
    procedure DeveCalcularComAliquotasDispensadas;

    [Test]
    procedure DeveApresentarAliquotaComAteQuatroCasas;

    [Test]
    procedure DeveArredondarAliquotaDoLeiauteQuandoInformada;

    [Test]
    procedure DeveDeixarGrupoImpostoSeletivoNuloQuandoAusenteNoItemCalculado;

    [Test]
    procedure DeveDescreverMotivoSemParametrosComTextoBase;

    [Test]
    procedure DeveDeslocarAliquotasNaCompraGovernamentalUniao;

    [Test]
    procedure DeveDeslocarAliquotasNaCompraGovernamentalEstado;

    [Test]
    procedure DeveDeslocarAliquotasNaCompraGovernamentalDistritoFederal;

    [Test]
    procedure DeveDeslocarAliquotasNaCompraGovernamentalMunicipio;

    [Test]
    procedure DeveDeslocarSomenteCbsNaCompraGovernamentalUniaoComSublimite;

    [Test]
    procedure DeveTratarIbsAusenteComoZeroNoDeslocamentoDaUniaoComSublimite;

    [Test]
    procedure DeveManterParInalteradoSemTpEnteGov;

    [Test]
    procedure DeveManterParInalteradoQuandoAliquotasAusentesComTpEnteGov;

    [Test]
    procedure DeveUsarAliquotaDeslocadaExataNoCalculo;

    [Test]
    procedure DevePropagarExcecaoQuandoFatorDeTransicaoAusente;

    [Test]
    procedure DeveTratarGeraIbsNuloComoFalso;

    [Test]
    procedure DeveFalharTecnicamenteQuandoDestinoDoRegimeQueCalculaForNulo;

    [Test]
    procedure DeveProduzirResultadoIdenticoComFatorDeEscalaDiferente;
  end;

implementation

function TTestSimplesNacionalCalculoService.Calcular(
  const AInsumo: InsumoCalculoSimples): TributosSimplesDomain;
var
  Resultado: ResultadoCalculoSimples;
begin
  Resultado := SimplesNacionalCalculoService.CalcularItem(AInsumo);
  Assert.AreEqual(eisCalculado, Resultado.Estado);
  Assert.IsTrue(Resultado.Motivo.IsNull);
  Result := Resultado.TribCalc;
end;

procedure TTestSimplesNacionalCalculoService.AssertValor(
  const AEsperado: string; const AAtual: CurrencyNullable);
var
  Atual, Esperado: DecimalCalculo;
begin
  Assert.IsTrue(AAtual.HasValue, 'Valor ausente; esperado ' + AEsperado);
  Atual := DecimalCalculo.DeCurrency(AAtual.Value);
  Esperado := DecimalCalculo.DeTexto(AEsperado);
  Assert.AreEqual(0, Atual.Comparar(Esperado), 'Valor esperado ' + AEsperado);
end;

procedure TTestSimplesNacionalCalculoService.AssertAusente(
  const AAtual: CurrencyNullable);
begin
  Assert.IsFalse(AAtual.HasValue);
end;

procedure TTestSimplesNacionalCalculoService.AssertSomaPreservada(
  const ATrib: TributosSimplesDomain);
var
  Ibs, Cbs, Soma: DecimalCalculo;
begin
  Assert.IsTrue(ATrib.VIBSSN.HasValue);
  Assert.IsTrue(ATrib.VCBSSN.HasValue);
  Ibs := DecimalCalculo.DeCurrency(ATrib.VIBSSN.Value);
  Cbs := DecimalCalculo.DeCurrency(ATrib.VCBSSN.Value);
  Soma := Ibs.Somar(Cbs);
  Assert.AreEqual(0, Soma.Comparar(DecimalCalculo.DeTexto('40.00')),
    'A soma de IBS e CBS deve ser preservada em 40.00');
end;

function TipoReceitaComFator(const AFator: DecimalCalculo): TipoReceitaBrutaSimples;
begin
  Result := TipoReceitaBrutaSimples.Create(1, vrsCrt, False,
    'Receita bruta - interna', True, AFator, False, True, True, False,
    EncodeDate(2027, 1, 1), DateNullable.NullInstance);
end;

procedure TTestSimplesNacionalCalculoService.DeveCalcularIbsECbsNoDasComRegimePleno;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(InsumoPadrao(RegimeCrt1, 1));

  AssertValor('1000.00', Trib.VRBSNitem);
  Assert.AreEqual(1, Trib.TpRBSN);
  Assert.AreEqual('Receita bruta - interna', Trib.TpRBSNDescricao);
  AssertValor('1000.00', Trib.VBC);
  AssertValor('1.25', Trib.PIBSSN);
  AssertValor('12.50', Trib.VIBSSN);
  AssertValor('0.00', Trib.VIBSPendSusp);
  AssertValor('2.75', Trib.PCBSSN);
  AssertValor('27.50', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);
  AssertValor('40.00', Trib.TotalItem);
  Assert.IsFalse(Trib.ImpostoSeletivo.IsNull);
  AssertValor('0.00', Trib.ImpostoSeletivo.Valor);
end;

procedure TTestSimplesNacionalCalculoService.DeveManterImpostoSeletivoForaDaReceitaBrutaComCargaOficial;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, 1, '950.00', '50.00', '1.25', '2.75'));

  AssertValor('950.00', Trib.VRBSNitem);
  AssertValor('11.88', Trib.VIBSSN);
  AssertValor('0.00', Trib.VIBSPendSusp);
  AssertValor('26.12', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);
  AssertValor('50.00', Trib.ImpostoSeletivo.Valor);
  AssertValor('88.00', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.DeveSomarImpostoSeletivoNaReceitaBrutaQuandoParametrizado;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, TipoReceitaComIsNaReceitaBruta(1),
    '950.00', '50.00', '1.25', '2.75'));

  AssertValor('1000.00', Trib.VRBSNitem);
  AssertValor('12.50', Trib.VIBSSN);
  AssertValor('0.00', Trib.VIBSPendSusp);
  AssertValor('27.50', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);
  AssertValor('50.00', Trib.ImpostoSeletivo.Valor);
  AssertValor('90.00', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.DeveAplicarMetadeDaReceitaNoTipo5;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(InsumoPadrao(RegimeCrt1, 5));

  AssertValor('1000.00', Trib.VRBSNitem);
  AssertValor('500.00', Trib.VBC);
  AssertValor('6.25', Trib.VIBSSN);
  AssertValor('0.00', Trib.VIBSPendSusp);
  AssertValor('13.75', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);
end;

procedure TTestSimplesNacionalCalculoService.DeveSuspenderExportacaoIndireta;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(InsumoPadrao(RegimeCrt1, 4));

  AssertValor('1000.00', Trib.VRBSNitem);
  AssertValor('0.00', Trib.VIBSSN);
  AssertValor('12.50', Trib.VIBSPendSusp);
  AssertValor('0.00', Trib.VCBSSN);
  AssertValor('27.50', Trib.VCBSPendSusp);
  AssertValor('0.00', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.DeveZerarTributosQuandoFatorDeReceitaZero;
const
  CODIGOS: array[0..2] of Integer = (2, 3, 9);
var
  Trib: TributosSimplesDomain;
  Codigo: Integer;
begin
  for Codigo := Low(CODIGOS) to High(CODIGOS) do
  begin
    Trib := Calcular(InsumoPadrao(RegimeCrt1, CODIGOS[Codigo]));

    AssertValor('1000.00', Trib.VRBSNitem);
    AssertValor('0.00', Trib.VBC);
    AssertValor('0.00', Trib.VIBSSN);
    AssertValor('0.00', Trib.VIBSPendSusp);
    AssertValor('0.00', Trib.VCBSSN);
    AssertValor('0.00', Trib.VCBSPendSusp);
    AssertValor('0.00', Trib.TotalItem);
  end;
end;

procedure TTestSimplesNacionalCalculoService.DeveZerarReceitaBrutaNoTipo0;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, 0, '1000.00', '50.00', '1.25', '2.75'));

  AssertValor('0.00', Trib.VRBSNitem);
  Assert.AreEqual(0, Trib.TpRBSN);
  Assert.AreEqual('Não é receita bruta', Trib.TpRBSNDescricao);
  AssertValor('0.00', Trib.VBC);
  AssertValor('0.00', Trib.VIBSSN);
  AssertValor('0.00', Trib.VIBSPendSusp);
  AssertValor('0.00', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);

  Trib := Calcular(Insumo(RegimeCrt1, TipoReceitaComIsNaReceitaBruta(0),
    '1000.00', '50.00', '1.25', '2.75'));
  AssertValor('0.00', Trib.VRBSNitem);
  Assert.AreEqual(0, Trib.TpRBSN);
  Assert.AreEqual('Não é receita bruta', Trib.TpRBSNDescricao);
  AssertValor('0.00', Trib.VBC);
  AssertValor('0.00', Trib.VIBSSN);
  AssertValor('0.00', Trib.VCBSSN);
  AssertValor('50.00', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.DeveCalcularSomenteCbsNoDasComExcessoDeSublimite;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(InsumoPadrao(RegimeCrt2, 1));

  AssertValor('1000.00', Trib.VRBSNitem);
  AssertValor('1000.00', Trib.VBC);
  AssertAusente(Trib.PIBSSN);
  AssertAusente(Trib.VIBSSN);
  AssertAusente(Trib.VIBSPendSusp);
  AssertValor('2.75', Trib.PCBSSN);
  AssertValor('27.50', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);
  AssertValor('27.50', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.DeveSuspenderCbsNoSublimiteComExportacaoIndireta;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(InsumoPadrao(RegimeCrt2, 4));

  AssertValor('1000.00', Trib.VRBSNitem);
  AssertAusente(Trib.VIBSSN);
  AssertAusente(Trib.VIBSPendSusp);
  AssertValor('0.00', Trib.VCBSSN);
  AssertValor('27.50', Trib.VCBSPendSusp);
end;

procedure TTestSimplesNacionalCalculoService.DeveTornarPendenteNoRegimePendente;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(InsumoPadrao(RegimeCrt3TpRegime2, 1));
  AssertValor('1000.00', Trib.VRBSNitem);
  AssertValor('0.00', Trib.VIBSSN);
  AssertValor('12.50', Trib.VIBSPendSusp);
  AssertValor('0.00', Trib.VCBSSN);
  AssertValor('27.50', Trib.VCBSPendSusp);

  Trib := Calcular(InsumoPadrao(RegimeCrt3TpRegime2, 5));
  AssertValor('1000.00', Trib.VRBSNitem);
  AssertValor('0.00', Trib.VIBSSN);
  AssertValor('6.25', Trib.VIBSPendSusp);
  AssertValor('0.00', Trib.VCBSSN);
  AssertValor('13.75', Trib.VCBSPendSusp);

  Trib := Calcular(InsumoPadrao(RegimeCrt3TpRegime2, 4));
  AssertValor('1000.00', Trib.VRBSNitem);
  AssertValor('0.00', Trib.VIBSSN);
  AssertValor('0.00', Trib.VIBSPendSusp);
  AssertValor('0.00', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);
end;

procedure TTestSimplesNacionalCalculoService.DeveRetornarNaoCalculadoSomenteComReceitaBruta;
var
  Motivo: MotivoEstadoSimplesDomain;
  Resultado: ResultadoCalculoSimples;
  Trib: TributosSimplesDomain;
begin
  Motivo := MotivoEstadoSimplesDomain.Create(mncCAtivSNDesconhecido,
    DescreverMotivoNaoCalculo(mncCAtivSNDesconhecido, ['99']));

  Resultado := SimplesNacionalCalculoService.CalcularItem(
    Insumo(RegimeCrt1, 1, Motivo, '1000.00', '0.00', '1.25', '2.75'));

  Assert.AreEqual(eisNaoCalculado, Resultado.Estado);
  Assert.AreEqual(mncCAtivSNDesconhecido, Resultado.Motivo.Codigo);
  Assert.AreEqual('O código de atividade ''99'' não existe ou não está '
    + 'vigente na data do fato gerador; o IBS e a CBS do item não são '
    + 'calculados.', Resultado.Motivo.Descricao);

  Trib := Resultado.TribCalc;
  AssertValor('1000.00', Trib.VRBSNitem);
  Assert.AreEqual(1, Trib.TpRBSN);
  Assert.AreEqual('Receita bruta - interna', Trib.TpRBSNDescricao);
  AssertAusente(Trib.VBC);
  AssertAusente(Trib.PIBSSN);
  AssertAusente(Trib.VIBSSN);
  AssertAusente(Trib.VIBSPendSusp);
  AssertAusente(Trib.PCBSSN);
  AssertAusente(Trib.VCBSSN);
  AssertAusente(Trib.VCBSPendSusp);
  Assert.IsTrue(Trib.ImpostoSeletivo.IsNull);
  AssertAusente(Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.DeveCalcularComAliquotasDispensadas;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, 2, '1000.00', '0.00', '', ''));

  AssertValor('1000.00', Trib.VRBSNitem);
  AssertAusente(Trib.PIBSSN);
  AssertAusente(Trib.PCBSSN);
  AssertValor('0.00', Trib.VIBSSN);
  AssertValor('0.00', Trib.VCBSSN);
  AssertValor('0.00', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.DeveApresentarAliquotaComAteQuatroCasas;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, 1, '1000.00', '0.00', '1.23456', '2.74755'));

  AssertValor('1.2346', Trib.PIBSSN);
  AssertValor('2.7476', Trib.PCBSSN);
  AssertValor('12.35', Trib.VIBSSN);
  AssertValor('27.48', Trib.VCBSSN);

  Trib := Calcular(Insumo(RegimeCrt1, 1, '100000.00', '0.00', '1.23456',
    '2.74755'));
  AssertValor('1.2346', Trib.PIBSSN);
  AssertValor('2.7476', Trib.PCBSSN);
  AssertValor('1234.56', Trib.VIBSSN);
  AssertValor('2747.55', Trib.VCBSSN);
end;

procedure TTestSimplesNacionalCalculoService.DeveArredondarAliquotaDoLeiauteQuandoInformada;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(InsumoComCasasAliquota(RegimeCrt1, 1, '1000.00', '0.00',
    '1.2345', '2.3455', 2));

  AssertValor('1.23', Trib.PIBSSN);
  AssertValor('2.35', Trib.PCBSSN);
  AssertValor('12.30', Trib.VIBSSN);
  AssertValor('23.50', Trib.VCBSSN);
end;

procedure TTestSimplesNacionalCalculoService.DeveDeixarGrupoImpostoSeletivoNuloQuandoAusenteNoItemCalculado;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, 1, '1000.00', '', '1.25', '2.75'));
  Assert.IsTrue(Trib.ImpostoSeletivo.IsNull);
  AssertValor('40.00', Trib.TotalItem);

  Trib := Calcular(Insumo(RegimeCrt2, 1, '1000.00', '', '1.25', '2.75'));
  Assert.IsTrue(Trib.ImpostoSeletivo.IsNull);
  AssertValor('27.50', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.DeveDescreverMotivoSemParametrosComTextoBase;
var
  Descricao: string;
begin
  Descricao := DescreverMotivoNaoCalculo(mncCAtivSNDesconhecido, []);
  Assert.AreEqual(DESCRICAO_MOTIVO_NAO_CALCULO[mncCAtivSNDesconhecido],
    Descricao);
end;

procedure TTestSimplesNacionalCalculoService.
  DeveDeslocarAliquotasNaCompraGovernamentalUniao;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, 1, '1000.00', '0.00', '1.25', '2.75',
    1, ''));

  AssertValor('0.00', Trib.PIBSSN);
  AssertValor('0.00', Trib.VIBSSN);
  AssertValor('0.00', Trib.VIBSPendSusp);
  AssertValor('4.00', Trib.PCBSSN);
  AssertValor('40.00', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);
  AssertValor('40.00', Trib.TotalItem);
  AssertSomaPreservada(Trib);
end;

procedure TTestSimplesNacionalCalculoService.
  DeveDeslocarAliquotasNaCompraGovernamentalEstado;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, 1, '1000.00', '0.00', '1.25', '2.75',
    2, '0.10'));

  AssertValor('1.525', Trib.PIBSSN);
  AssertValor('15.25', Trib.VIBSSN);
  AssertValor('0.00', Trib.VIBSPendSusp);
  AssertValor('2.475', Trib.PCBSSN);
  AssertValor('24.75', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);
  AssertValor('40.00', Trib.TotalItem);
  AssertSomaPreservada(Trib);
end;

procedure TTestSimplesNacionalCalculoService.
  DeveDeslocarAliquotasNaCompraGovernamentalDistritoFederal;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, 1, '1000.00', '0.00', '1.25', '2.75',
    3, '1.00'));

  AssertValor('4.00', Trib.PIBSSN);
  AssertValor('40.00', Trib.VIBSSN);
  AssertValor('0.00', Trib.VIBSPendSusp);
  AssertValor('0.00', Trib.PCBSSN);
  AssertValor('0.00', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);
  AssertValor('40.00', Trib.TotalItem);
  AssertSomaPreservada(Trib);
end;

procedure TTestSimplesNacionalCalculoService.
  DeveDeslocarAliquotasNaCompraGovernamentalMunicipio;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, 1, '1000.00', '0.00', '1.25', '2.75',
    4, '0.00'));

  AssertValor('1.25', Trib.PIBSSN);
  AssertValor('12.50', Trib.VIBSSN);
  AssertValor('0.00', Trib.VIBSPendSusp);
  AssertValor('2.75', Trib.PCBSSN);
  AssertValor('27.50', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);
  AssertValor('40.00', Trib.TotalItem);
  AssertSomaPreservada(Trib);
end;

procedure TTestSimplesNacionalCalculoService.
  DeveDeslocarSomenteCbsNaCompraGovernamentalUniaoComSublimite;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt2, 1, '1000.00', '0.00', '1.25', '2.75',
    1, ''));

  AssertAusente(Trib.PIBSSN);
  AssertAusente(Trib.VIBSSN);
  AssertAusente(Trib.VIBSPendSusp);
  AssertValor('4.00', Trib.PCBSSN);
  AssertValor('40.00', Trib.VCBSSN);
  AssertValor('0.00', Trib.VCBSPendSusp);
  AssertValor('40.00', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.
  DeveTratarIbsAusenteComoZeroNoDeslocamentoDaUniaoComSublimite;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt2, 1, '1000.00', '0.00', '', '2.75',
    1, ''));

  AssertAusente(Trib.PIBSSN);
  AssertAusente(Trib.VIBSSN);
  AssertAusente(Trib.VIBSPendSusp);
  AssertValor('2.75', Trib.PCBSSN);
  AssertValor('27.50', Trib.VCBSSN);
  AssertValor('27.50', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.
  DeveManterParInalteradoSemTpEnteGov;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(InsumoPadrao(RegimeCrt1, 1));

  AssertValor('1.25', Trib.PIBSSN);
  AssertValor('12.50', Trib.VIBSSN);
  AssertValor('2.75', Trib.PCBSSN);
  AssertValor('27.50', Trib.VCBSSN);
  AssertValor('40.00', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.
  DeveManterParInalteradoQuandoAliquotasAusentesComTpEnteGov;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, 1, '1000.00', '0.00', '', '', 2,
    '0.10'));

  AssertAusente(Trib.PIBSSN);
  AssertAusente(Trib.PCBSSN);
  AssertValor('0.00', Trib.VIBSSN);
  AssertValor('0.00', Trib.VCBSSN);
  AssertValor('0.00', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.DeveUsarAliquotaDeslocadaExataNoCalculo;
var
  Trib: TributosSimplesDomain;
begin
  Trib := Calcular(Insumo(RegimeCrt1, 1, '1000000.00', '0.00', '0.2222',
    '1.1111', 2, '0.33'));

  AssertValor('0.5889', Trib.PIBSSN);
  AssertValor('5888.63', Trib.VIBSSN);
  AssertValor('0.7444', Trib.PCBSSN);
  AssertValor('7444.37', Trib.VCBSSN);
  AssertValor('13333.00', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.
  DevePropagarExcecaoQuandoFatorDeTransicaoAusente;
var
  Propagou: Boolean;
  Mensagem: string;
begin
  Propagou := False;
  Mensagem := '';
  try
    Calcular(Insumo(RegimeCrt1, 1, '1000.00', '0.00', '1.25', '2.75', 2, ''));
  except
    on E: Exception do
    begin
      Propagou := True;
      Mensagem := E.Message;
    end;
  end;
  Assert.IsTrue(Propagou, 'fator ausente deve propagar exceção técnica');
  Assert.AreEqual('Fator de transição de compra governamental não resolvido ' +
    'para tpEnteGov 2', Mensagem);
end;

procedure TTestSimplesNacionalCalculoService.DeveTratarGeraIbsNuloComoFalso;
var
  Regime: RegimeApuracaoSimples;
  Trib: TributosSimplesDomain;
begin
  Regime := RegimeApuracaoSimples.Create(1, craSnPleno, True,
    BooleanNullable.NullInstance, DestinoValorSimplesNullable.Create(dvsDevido),
    DestinoValorSimplesNullable.Create(dvsPendenteSuspenso),
    EncodeDate(2027, 1, 1), DateNullable.NullInstance);

  Trib := Calcular(InsumoPadrao(Regime, 1));

  AssertAusente(Trib.PIBSSN);
  AssertAusente(Trib.VIBSSN);
  AssertAusente(Trib.VIBSPendSusp);
  AssertValor('2.75', Trib.PCBSSN);
  AssertValor('27.50', Trib.VCBSSN);
  AssertValor('27.50', Trib.TotalItem);
end;

procedure TTestSimplesNacionalCalculoService.
  DeveFalharTecnicamenteQuandoDestinoDoRegimeQueCalculaForNulo;
var
  Regime: RegimeApuracaoSimples;
  Propagou: Boolean;
  Mensagem: string;
begin
  Regime := RegimeApuracaoSimples.Create(1, craSnPleno, True,
    BooleanNullable.Create(True), DestinoValorSimplesNullable.Nulo,
    DestinoValorSimplesNullable.Create(dvsPendenteSuspenso),
    EncodeDate(2027, 1, 1), DateNullable.NullInstance);

  Propagou := False;
  Mensagem := '';
  try
    Calcular(InsumoPadrao(Regime, 1));
  except
    on E: Exception do
    begin
      Propagou := True;
      Mensagem := E.Message;
    end;
  end;
  Assert.IsTrue(Propagou, 'destino nulo deve levantar falha técnica');
  Assert.AreEqual('Destino do valor do Simples Nacional ausente no regime ' +
    'de apuração.', Mensagem);
end;

procedure TTestSimplesNacionalCalculoService.
  DeveProduzirResultadoIdenticoComFatorDeEscalaDiferente;
var
  ComTexto, ComCurrency: TributosSimplesDomain;
begin
  ComTexto := Calcular(Insumo(RegimeCrt1,
    TipoReceitaComFator(DecimalCalculo.DeTexto('0.5')), '1000.00', '0.00',
    '1.235', '2.75'));
  ComCurrency := Calcular(Insumo(RegimeCrt1,
    TipoReceitaComFator(DecimalCalculo.DeCurrency(0.5)), '1000.00', '0.00',
    '1.235', '2.75'));

  AssertValor('6.18', ComTexto.VIBSSN);
  AssertValor('6.18', ComCurrency.VIBSSN);
  Assert.AreEqual(0, DecimalCalculo.DeCurrency(ComTexto.VBC.Value)
    .Comparar(DecimalCalculo.DeCurrency(ComCurrency.VBC.Value)));
  Assert.AreEqual(0, DecimalCalculo.DeCurrency(ComTexto.PIBSSN.Value)
    .Comparar(DecimalCalculo.DeCurrency(ComCurrency.PIBSSN.Value)));
  Assert.AreEqual(0, DecimalCalculo.DeCurrency(ComTexto.VIBSSN.Value)
    .Comparar(DecimalCalculo.DeCurrency(ComCurrency.VIBSSN.Value)));
  Assert.AreEqual(0, DecimalCalculo.DeCurrency(ComTexto.VCBSSN.Value)
    .Comparar(DecimalCalculo.DeCurrency(ComCurrency.VCBSSN.Value)));
  Assert.AreEqual(0, DecimalCalculo.DeCurrency(ComTexto.TotalItem.Value)
    .Comparar(DecimalCalculo.DeCurrency(ComCurrency.TotalItem.Value)));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSimplesNacionalCalculoService);

end.
