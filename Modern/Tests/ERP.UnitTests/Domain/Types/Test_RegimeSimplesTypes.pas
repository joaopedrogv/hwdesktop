unit Test_RegimeSimplesTypes;

interface

uses
  DUnitX.TestFramework,
  RegimeSimplesTypesUnit;

type
  [TestFixture]
  TTestRegimeSimplesTypes = class
  public
    [Test]
    procedure DeveConverterCodigosValidosParaRegime;

    [Test]
    procedure DeveConverterCodigoInvalidoParaNaoDefinido;

    [Test]
    procedure DeveRetornarCodigoNumericoDoRegime;

    [Test]
    procedure DeveDescreverCadaRegime;

    [Test]
    procedure DeveCriarResultadoHabilitadoComRegimeEVigencia;

    [Test]
    procedure DeveCriarResultadoDesligadoEErroSemHabilitar;
  end;

implementation

uses
  SysUtils,
  DateAndTimeNullableUnit;

{ TTestRegimeSimplesTypes }

procedure TTestRegimeSimplesTypes.DeveConverterCodigosValidosParaRegime;
begin
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(1) = rasIbsCbsNoDAS);
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(2) = rasCbsNoDASIbsRegular);
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(3) = rasAmbosRegulares);
end;

procedure TTestRegimeSimplesTypes.DeveConverterCodigoInvalidoParaNaoDefinido;
begin
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(0) = rasNaoDefinido);
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(4) = rasNaoDefinido);
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(-1) = rasNaoDefinido);
end;

procedure TTestRegimeSimplesTypes.DeveRetornarCodigoNumericoDoRegime;
begin
  Assert.AreEqual(0, RegimeApuracaoSimplesCodigo(rasNaoDefinido));
  Assert.AreEqual(1, RegimeApuracaoSimplesCodigo(rasIbsCbsNoDAS));
  Assert.AreEqual(2, RegimeApuracaoSimplesCodigo(rasCbsNoDASIbsRegular));
  Assert.AreEqual(3, RegimeApuracaoSimplesCodigo(rasAmbosRegulares));
end;

procedure TTestRegimeSimplesTypes.DeveDescreverCadaRegime;
begin
  Assert.AreEqual('IBS e CBS no DAS', RegimeApuracaoSimplesDescricao(rasIbsCbsNoDAS));
  Assert.AreEqual('IBS regular e CBS no DAS', RegimeApuracaoSimplesDescricao(rasCbsNoDASIbsRegular));
  Assert.AreEqual('IBS e CBS no regime regular', RegimeApuracaoSimplesDescricao(rasAmbosRegulares));
  Assert.AreEqual('', RegimeApuracaoSimplesDescricao(rasNaoDefinido));
end;

procedure TTestRegimeSimplesTypes.DeveCriarResultadoHabilitadoComRegimeEVigencia;
var
  resultado: ResultadoRegimeSimples;
begin
  resultado := ResultadoRegimeSimples.CriarHabilitado(7, EncodeDate(2027, 3, 1), rasCbsNoDASIbsRegular,
    EncodeDate(2027, 1, 1), DateNullable.NullInstance());

  Assert.IsTrue(resultado.Habilitado);
  Assert.IsTrue(resultado.Situacao = srsHabilitado);
  Assert.AreEqual(7, resultado.EmpresaId);
  Assert.IsTrue(resultado.Regime = rasCbsNoDASIbsRegular);
  Assert.IsTrue(resultado.FimVigencia.IsNull);
  Assert.AreEqual('', resultado.Mensagem);
end;

procedure TTestRegimeSimplesTypes.DeveCriarResultadoDesligadoEErroSemHabilitar;
var
  desligado: ResultadoRegimeSimples;
  erro: ResultadoRegimeSimples;
begin
  desligado := ResultadoRegimeSimples.CriarDesligado(7, EncodeDate(2027, 3, 1), 'sem vigencia');
  erro := ResultadoRegimeSimples.CriarErro(7, EncodeDate(2027, 3, 1), 'vigencias conflitantes');

  Assert.IsFalse(desligado.Habilitado);
  Assert.IsTrue(desligado.Situacao = srsDesligado);
  Assert.IsTrue(desligado.Regime = rasNaoDefinido);
  Assert.AreEqual('sem vigencia', desligado.Mensagem);
  Assert.IsFalse(erro.Habilitado);
  Assert.IsTrue(erro.Situacao = srsErro);
  Assert.AreEqual('vigencias conflitantes', erro.Mensagem);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestRegimeSimplesTypes);

end.
