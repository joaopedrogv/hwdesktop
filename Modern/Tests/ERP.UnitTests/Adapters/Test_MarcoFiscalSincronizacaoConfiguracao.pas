unit Test_MarcoFiscalSincronizacaoConfiguracao;

interface

uses
  DUnitX.TestFramework,
  ISincronizacaoConfiguracaoProviderUnit,
  MarcoFiscalSincronizacaoConfiguracaoUnit,
  SincronizacaoTypesUnit;

type
  [TestFixture]
  TTestMarcoFiscalSincronizacaoConfiguracao = class
  private
    FProvider: ISincronizacaoConfiguracaoProvider;

    function Obter: TConfiguracaoRotinaSincronizacao;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveIdentificarLinhaInternaDaRotina;

    [Test]
    procedure DeveFornecerCadenciaDaRotina;

    [Test]
    procedure DeveFornecerTTLTimeoutsETamanhoDePagina;

    [Test]
    procedure NaoDeveUsarAsCincoChavesAntigas;
  end;

implementation

procedure TTestMarcoFiscalSincronizacaoConfiguracao.Setup;
begin
  FProvider := TMarcoFiscalSincronizacaoConfiguracao.Create;
end;

procedure TTestMarcoFiscalSincronizacaoConfiguracao.TearDown;
begin
  FProvider := nil;
end;

function TTestMarcoFiscalSincronizacaoConfiguracao.Obter:
  TConfiguracaoRotinaSincronizacao;
begin
  Result := FProvider.Obter;
end;

procedure TTestMarcoFiscalSincronizacaoConfiguracao.DeveIdentificarLinhaInternaDaRotina;
var
  Configuracao: TConfiguracaoRotinaSincronizacao;
begin
  Configuracao := Obter;

  Assert.AreEqual('marco_fiscal_sincronizacao', Configuracao.ChaveEstado);
  Assert.AreEqual(0, Configuracao.EmpresaId);
end;

procedure TTestMarcoFiscalSincronizacaoConfiguracao.DeveFornecerCadenciaDaRotina;
var
  Configuracao: TConfiguracaoRotinaSincronizacao;
begin
  Configuracao := Obter;

  Assert.AreEqual(60, Configuracao.FrequenciaSucessoMinutos);
  Assert.AreEqual(15, Configuracao.FrequenciaFalhaMinutos);
end;

procedure TTestMarcoFiscalSincronizacaoConfiguracao.DeveFornecerTTLTimeoutsETamanhoDePagina;
var
  Configuracao: TConfiguracaoRotinaSincronizacao;
begin
  Configuracao := Obter;

  Assert.AreEqual(10, Configuracao.LeaseTTLMinutos);
  Assert.AreEqual(5000, Configuracao.TimeoutConexaoMs);
  Assert.AreEqual(15000, Configuracao.TimeoutRespostaMs);
  Assert.AreEqual(1000, Configuracao.TamanhoPagina);
end;

procedure TTestMarcoFiscalSincronizacaoConfiguracao.NaoDeveUsarAsCincoChavesAntigas;
var
  Configuracao: TConfiguracaoRotinaSincronizacao;
begin
  Configuracao := Obter;

  Assert.AreNotEqual('marco_fiscal_ultimo_relogio_logico', Configuracao.ChaveEstado);
  Assert.AreNotEqual('marco_fiscal_ultima_sincronizacao', Configuracao.ChaveEstado);
  Assert.AreNotEqual('marco_fiscal_ultima_tentativa', Configuracao.ChaveEstado);
  Assert.AreNotEqual('marco_fiscal_resultado_ultima_tentativa', Configuracao.ChaveEstado);
  Assert.AreNotEqual('marco_fiscal_sincronizacao_lock', Configuracao.ChaveEstado);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalSincronizacaoConfiguracao);

end.
