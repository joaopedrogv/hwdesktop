unit Test_MarcoFiscalTypes;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  DateUtils,
  MarcoFiscalTypesUnit;

type
  [TestFixture]
  TTestMarcoFiscalTypes = class
  public
    [Test]
    procedure DeveMapearAmbienteDeProducao;

    [Test]
    procedure DeveMapearAmbienteDeHomologacao;

    [Test]
    procedure DeveInformarNomeDoAmbiente;

    [Test]
    procedure DeveCriarChaveAparandoEspacos;

    [Test]
    procedure DeveCompararChaves;

    [Test]
    procedure DeveCriarDataVigenciaSemHora;

    [Test]
    procedure DeveConverterDataIso;

    [Test]
    procedure DeveRejeitarDataIsoComFormatoInvalido;

    [Test]
    procedure DeveRejeitarDataIsoInexistente;

    [Test]
    procedure DataNulaNaoTemValorNemIso;

    [Test]
    procedure DeveAtivarNoDiaDoMarcoEDepois;

    [Test]
    procedure NaoDeveAtivarAntesDoMarco;

    [Test]
    procedure DeveCriarRelogioZero;

    [Test]
    procedure DeveAceitarRelogioNosLimites;

    [Test]
    procedure DeveRejeitarRelogioForaDaFaixa;

    [Test]
    procedure TryCreateNaoLevantaForaDaFaixa;

    [Test]
    procedure DeveCompararRelogios;

    [Test]
    procedure DeveExporResultadoDeVigencia;

    [Test]
    procedure DeveExporResultadoDeGravacao;
  end;

implementation

uses
  MarcoFiscalConstantsUnit;

procedure TTestMarcoFiscalTypes.DeveMapearAmbienteDeProducao;
begin
  Assert.IsTrue(AmbienteExecucao.DeProducao(True).Tipo = aeProducao);
  Assert.IsTrue(AmbienteExecucao.Producao.Tipo = aeProducao);
end;

procedure TTestMarcoFiscalTypes.DeveMapearAmbienteDeHomologacao;
begin
  Assert.IsTrue(AmbienteExecucao.DeProducao(False).Tipo = aeHomologacao);
  Assert.IsTrue(AmbienteExecucao.Homologacao.Tipo = aeHomologacao);
end;

procedure TTestMarcoFiscalTypes.DeveInformarNomeDoAmbiente;
begin
  Assert.AreEqual('producao', AmbienteExecucao.Producao.Nome);
  Assert.AreEqual('homologacao', AmbienteExecucao.Homologacao.Nome);
end;

procedure TTestMarcoFiscalTypes.DeveCriarChaveAparandoEspacos;
var
  Chave: ChaveMarcoFiscal;
begin
  Chave := ChaveMarcoFiscal.Create('  NFSE.NT009.CINDOP  ');
  Assert.AreEqual('NFSE.NT009.CINDOP', Chave.Valor);
  Assert.IsFalse(Chave.IsEmpty);
end;

procedure TTestMarcoFiscalTypes.DeveCompararChaves;
var
  Chave, Outra, Diferente: ChaveMarcoFiscal;
begin
  Chave := ChaveMarcoFiscal.Create('NFSE.NT009.CINDOP');
  Outra := ChaveMarcoFiscal.Create('NFSE.NT009.CINDOP');
  Diferente := ChaveMarcoFiscal.Create('OUTRA');

  Assert.IsTrue(Chave.IsEqual(Outra));
  Assert.IsFalse(Chave.IsEqual(Diferente));
  Assert.IsTrue(ChaveMarcoFiscal.Create('   ').IsEmpty);
end;

procedure TTestMarcoFiscalTypes.DeveCriarDataVigenciaSemHora;
var
  Data: DataVigencia;
begin
  Data := DataVigencia.Create(EncodeDate(2026, 12, 7) + EncodeTime(13, 45, 0, 0));
  Assert.IsTrue(Data.HasValue);
  Assert.AreEqual(EncodeDate(2026, 12, 7), Data.Valor);
  Assert.AreEqual('2026-12-07', Data.ToIso);
end;

procedure TTestMarcoFiscalTypes.DeveConverterDataIso;
var
  Data: DataVigencia;
begin
  Data := DataVigencia.FromIso('2026-11-28');
  Assert.IsTrue(Data.HasValue);
  Assert.AreEqual(EncodeDate(2026, 11, 28), Data.Valor);
end;

procedure TTestMarcoFiscalTypes.DeveRejeitarDataIsoComFormatoInvalido;
begin
  Assert.WillRaise(
    procedure
    begin
      DataVigencia.FromIso('2026-1-28');
    end,
    EConvertError
  );
end;

procedure TTestMarcoFiscalTypes.DeveRejeitarDataIsoInexistente;
begin
  Assert.WillRaise(
    procedure
    begin
      DataVigencia.FromIso('2026-13-01');
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalTypes.DataNulaNaoTemValorNemIso;
var
  Data: DataVigencia;
begin
  Data := DataVigencia.NullInstance;
  Assert.IsFalse(Data.HasValue);
  Assert.AreEqual('', Data.ToIso);
  Assert.IsFalse(Data.AtivaEm(EncodeDate(2026, 12, 7)));
end;

procedure TTestMarcoFiscalTypes.DeveAtivarNoDiaDoMarcoEDepois;
var
  Data: DataVigencia;
begin
  Data := DataVigencia.Create(EncodeDate(2026, 12, 7));
  Assert.IsTrue(Data.AtivaEm(EncodeDate(2026, 12, 7)));
  Assert.IsTrue(Data.AtivaEm(EncodeDate(2026, 12, 8)));
end;

procedure TTestMarcoFiscalTypes.NaoDeveAtivarAntesDoMarco;
var
  Data: DataVigencia;
begin
  Data := DataVigencia.Create(EncodeDate(2026, 12, 7));
  Assert.IsFalse(Data.AtivaEm(EncodeDate(2026, 12, 6)));
end;

procedure TTestMarcoFiscalTypes.DeveCriarRelogioZero;
var
  Relogio: RelogioLogico;
begin
  Relogio := RelogioLogico.Zero;
  Assert.IsTrue(Relogio.IsZero);
  Assert.IsTrue(Relogio.Valor = 0);
end;

procedure TTestMarcoFiscalTypes.DeveAceitarRelogioNosLimites;
begin
  Assert.IsTrue(RelogioLogico.Create(0).Valor = 0);
  Assert.IsTrue(RelogioLogico.Create(1).Valor = 1);
  Assert.IsTrue(RelogioLogico.Create(32767).Valor = 32767);
  Assert.IsTrue(RelogioLogico.Create(32767).Valor = MARCO_FISCAL_RELOGIO_MAX);
end;

procedure TTestMarcoFiscalTypes.DeveRejeitarRelogioForaDaFaixa;
begin
  Assert.WillRaise(
    procedure
    begin
      RelogioLogico.Create(-1);
    end,
    ERangeError
  );

  Assert.WillRaise(
    procedure
    begin
      RelogioLogico.Create(32768);
    end,
    ERangeError
  );
end;

procedure TTestMarcoFiscalTypes.TryCreateNaoLevantaForaDaFaixa;
var
  Relogio: RelogioLogico;
begin
  Assert.IsFalse(RelogioLogico.TryCreate(-1, Relogio));
  Assert.IsTrue(Relogio.IsZero);
  Assert.IsFalse(RelogioLogico.TryCreate(32768, Relogio));
  Assert.IsTrue(RelogioLogico.TryCreate(32767, Relogio));
  Assert.IsTrue(Relogio.Valor = 32767);
end;

procedure TTestMarcoFiscalTypes.DeveCompararRelogios;
var
  Menor, Maior, Igual: RelogioLogico;
begin
  Menor := RelogioLogico.Create(10);
  Igual := RelogioLogico.Create(10);
  Maior := RelogioLogico.Create(11);

  Assert.IsTrue(Maior.MaiorQue(Menor));
  Assert.IsFalse(Menor.MaiorQue(Maior));
  Assert.IsFalse(Menor.MaiorQue(Igual));
end;

procedure TTestMarcoFiscalTypes.DeveExporResultadoDeVigencia;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  Resultado := ResultadoVigenciaFiscal.Create(fmfPadraoFonte, amaAtiva,
    DataVigencia.Create(EncodeDate(2026, 11, 28)), 'padrao');

  Assert.IsTrue(Resultado.Ativa);
  Assert.IsTrue(Resultado.UsouPadraoFonte);
  Assert.IsFalse(Resultado.SemFonte);
  Assert.AreEqual('padrao', Resultado.Diagnostico);
  Assert.AreEqual(EncodeDate(2026, 11, 28), Resultado.DataMarco.Valor);

  Resultado := ResultadoVigenciaFiscal.Create(fmfNenhuma,
    amaInativaAntesDoMarco, DataVigencia.NullInstance, 'sem fonte');

  Assert.IsFalse(Resultado.Ativa);
  Assert.IsFalse(Resultado.UsouPadraoFonte);
  Assert.IsTrue(Resultado.SemFonte);
end;

procedure TTestMarcoFiscalTypes.DeveExporResultadoDeGravacao;
var
  Resultado: TResultadoSalvarMarcoFiscal;
begin
  Resultado := TResultadoSalvarMarcoFiscal.Aplicada(42, 10,
    EncodeDate(2026, 1, 1), EncodeDate(2026, 2, 1));

  Assert.IsTrue(Resultado.Aplicado);
  Assert.IsTrue(Resultado.RelogioEfetivo = 42);
  Assert.IsTrue(Resultado.RelogioAnterior = 10);
  Assert.AreEqual(EncodeDate(2026, 1, 1), Resultado.VigenciaProducaoAnterior);
  Assert.AreEqual(EncodeDate(2026, 2, 1), Resultado.VigenciaHomologacaoAnterior);
  Assert.AreEqual('', Resultado.MotivoIgnorado);

  Resultado := TResultadoSalvarMarcoFiscal.Ignorada(10, 10,
    EncodeDate(2026, 1, 1), EncodeDate(2026, 2, 1), 'relogio_menor_ou_igual');

  Assert.IsFalse(Resultado.Aplicado);
  Assert.AreEqual('relogio_menor_ou_igual', Resultado.MotivoIgnorado);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalTypes);

end.
