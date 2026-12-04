unit Test_MarcoFiscalApiReader;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  MarcoFiscalEtdUnit,
  MarcoFiscalTypesUnit,
  MarcoFiscalApiReaderUnit,
  IHttpJsonClientUnit,
  FakeHttpJsonClientUnit;

type
  [TestFixture]
  TTestMarcoFiscalApiReader = class
  private
    FHttp: TFakeHttpJsonClient;
    FHttpIntf: IHttpJsonClient;
    FReader: MarcoFiscalApiReader;

    function UrlInicial(const ACursor: Integer): string;
    procedure ConfigurarPagina(const AUrl, ARows, ANextUrl: string;
      const AOk: Boolean = True; const ATruncated: Boolean = False);
    function Executar(const ACursor: Integer): MarcosFiscaisEtd;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    // Custo unico do cache RTTI de TMarcoFiscalApiEnvelope no REST.Json; ver Modern/.ai/context/testing-strategy.md.
    [Test]
    [IgnoreMemoryLeaks]
    procedure DeveMontarUrlComCursorEFiltros;

    // Custo unico do cache RTTI de TMarcoFiscalApiRow no REST.Json; ver Modern/.ai/context/testing-strategy.md.
    [Test]
    [IgnoreMemoryLeaks]
    procedure DeveLerLinhasDoEnvelope;

    [Test]
    procedure DeveSeguirNextUrlDaMesmaOrigem;

    [Test]
    procedure DeveAbortarQuandoTruncated;

    [Test]
    procedure DeveAbortarQuandoOkFalso;

    [Test]
    procedure DeveAbortarComJsonInvalido;

    [Test]
    procedure DeveAbortarQuandoRowsAusente;

    [Test]
    procedure DeveAbortarQuandoRowsNulo;

    [Test]
    procedure DeveAceitarRowsVazio;

    [Test]
    procedure DeveAbortarComDataInvalida;

    [Test]
    procedure DeveAbortarComChaveVazia;

    [Test]
    procedure DeveAceitarRelogioNosLimites;

    [Test]
    procedure DeveAbortarComRelogioZero;

    [Test]
    procedure DeveAbortarComRelogioAcimaDoLimite;

    [Test]
    procedure DeveAbortarComRelogioFracionario;

    [Test]
    procedure DeveAceitarAtualizadoEmAusenteENulo;

    [Test]
    procedure DeveAbortarComAtualizadoEmInvalido;

    [Test]
    procedure DeveAbortarQuandoHttpFalha;

    [Test]
    procedure DeveEnviarTokenAoReader;

    [Test]
    procedure DeveRejeitarBaseUrlSemHttps;
  end;

implementation

uses
  DateAndTimeNullableUnit,
  MarcoFiscalConstantsUnit;

const
  BASE_URL = 'https://data.exemplo.test';
  DATABASE = 'hwdesktop-sync';
  NEXT_URL = 'https://data.exemplo.test/hwdesktop-sync/marco_fiscal.json?_next=1';

procedure TTestMarcoFiscalApiReader.Setup;
begin
  FHttp := TFakeHttpJsonClient.Create;
  FHttpIntf := FHttp;
  FReader := MarcoFiscalApiReader.Create(FHttpIntf);
  FReader.Configurar(BASE_URL, 'token-teste', DATABASE);
end;

procedure TTestMarcoFiscalApiReader.TearDown;
begin
  FReader.Free;
  FHttpIntf := nil;
end;

function TTestMarcoFiscalApiReader.UrlInicial(const ACursor: Integer): string;
begin
  Result := Format('%s/%s/%s.json?relogio_logico__gt=%d&_sort=relogio_logico&_size=%d&_shape=objects',
    [BASE_URL, DATABASE, MARCO_FISCAL_API_TABLE, ACursor, MARCO_FISCAL_TAMANHO_PAGINA]);
end;

procedure TTestMarcoFiscalApiReader.ConfigurarPagina(const AUrl, ARows,
  ANextUrl: string; const AOk: Boolean; const ATruncated: Boolean);
var
  OkTexto, TruncatedTexto, NextTexto: string;
begin
  if AOk then
    OkTexto := 'true'
  else
    OkTexto := 'false';

  if ATruncated then
    TruncatedTexto := 'true'
  else
    TruncatedTexto := 'false';

  if ANextUrl <> '' then
    NextTexto := ',"next_url":"' + ANextUrl + '"'
  else
    NextTexto := '';

  FHttp.ConfigurarResposta(AUrl,
    '{"ok":' + OkTexto + ',"rows":' + ARows + NextTexto +
    ',"truncated":' + TruncatedTexto + '}');
end;

function TTestMarcoFiscalApiReader.Executar(
  const ACursor: Integer): MarcosFiscaisEtd;
begin
  Result := FReader.ObterMarcosFiscais(RelogioLogico.Create(ACursor));
end;

procedure TTestMarcoFiscalApiReader.DeveMontarUrlComCursorEFiltros;
var
  Marcos: MarcosFiscaisEtd;
begin
  ConfigurarPagina(UrlInicial(0), '[]', '');
  ConfigurarPagina(UrlInicial(42), '[]', '');

  Marcos := Executar(0);
  try
    Assert.IsTrue(FHttp.FoiChamado(UrlInicial(0)));
    Assert.IsTrue(Marcos.Count = 0);
  finally
    Marcos.Free;
  end;

  Marcos := Executar(42);
  try
    Assert.IsTrue(FHttp.FoiChamado(UrlInicial(42)));
    Assert.IsTrue(Marcos.Count = 0);
  finally
    Marcos.Free;
  end;
end;

procedure TTestMarcoFiscalApiReader.DeveLerLinhasDoEnvelope;
var
  Marcos: MarcosFiscaisEtd;
  Linha: MarcoFiscalEtd;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"chave":"NFSE.NT009.CINDOP","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":42,' +
    '"atualizado_em":"2026-11-20 10:30:00"},' +
    '{"chave":"OUTRA","vigencia_producao":"2027-01-01",' +
    '"vigencia_homologacao":"2026-12-01","relogio_logico":43}]',
    '');

  Marcos := Executar(0);
  try
    Assert.AreEqual(2, Marcos.Count);

    Linha := MarcoFiscalEtd(Marcos.Items[0]);
    Assert.AreEqual('NFSE.NT009.CINDOP', Linha.Chave);
    Assert.AreEqual(EncodeDate(2026, 12, 7), Linha.VigenciaProducao);
    Assert.AreEqual(EncodeDate(2026, 11, 28), Linha.VigenciaHomologacao);
    Assert.IsTrue(Linha.RelogioLogico = 42);
    Assert.IsFalse(Linha.AtualizadoEm.IsNull);

    Linha := MarcoFiscalEtd(Marcos.Items[1]);
    Assert.AreEqual('OUTRA', Linha.Chave);
    Assert.IsTrue(Linha.AtualizadoEm.IsNull);
  finally
    Marcos.Free;
  end;
end;

procedure TTestMarcoFiscalApiReader.DeveSeguirNextUrlDaMesmaOrigem;
var
  Marcos: MarcosFiscaisEtd;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"chave":"A","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":10}]',
    NEXT_URL);

  ConfigurarPagina(NEXT_URL,
    '[{"chave":"B","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":11}]',
    '');

  Marcos := Executar(0);
  try
    Assert.AreEqual(2, Marcos.Count);
    Assert.AreEqual('A', MarcoFiscalEtd(Marcos.Items[0]).Chave);
    Assert.AreEqual('B', MarcoFiscalEtd(Marcos.Items[1]).Chave);
    Assert.AreEqual(2, FHttp.TotalDeChamadas);
  finally
    Marcos.Free;
  end;
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarQuandoTruncated;
begin
  ConfigurarPagina(UrlInicial(0), '[]', '', True, True);

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarQuandoOkFalso;
begin
  ConfigurarPagina(UrlInicial(0), '[]', '', False, False);

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarComJsonInvalido;
begin
  FHttp.ConfigurarResposta(UrlInicial(0), '{invalido');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarQuandoRowsAusente;
begin
  FHttp.ConfigurarResposta(UrlInicial(0), '{"ok":true,"truncated":false}');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarQuandoRowsNulo;
begin
  FHttp.ConfigurarResposta(UrlInicial(0),
    '{"ok":true,"rows":null,"truncated":false}');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveAceitarRowsVazio;
var
  Marcos: MarcosFiscaisEtd;
begin
  ConfigurarPagina(UrlInicial(0), '[]', '');

  Marcos := Executar(0);
  try
    Assert.AreEqual(0, Marcos.Count);
    Assert.AreEqual(1, FHttp.TotalDeChamadas);
  finally
    Marcos.Free;
  end;
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarComDataInvalida;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"chave":"A","vigencia_producao":"07/12/2026",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":10}]', '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarComChaveVazia;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"chave":"   ","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":10}]', '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveAceitarRelogioNosLimites;
var
  Marcos: MarcosFiscaisEtd;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"chave":"A","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":1},' +
    '{"chave":"B","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":32767}]', '');

  Marcos := Executar(0);
  try
    Assert.AreEqual(2, Marcos.Count);
    Assert.IsTrue(MarcoFiscalEtd(Marcos.Items[0]).RelogioLogico = 1);
    Assert.IsTrue(MarcoFiscalEtd(Marcos.Items[1]).RelogioLogico = 32767);
  finally
    Marcos.Free;
  end;
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarComRelogioZero;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"chave":"A","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":0}]', '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarComRelogioAcimaDoLimite;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"chave":"A","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":32768}]', '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarComRelogioFracionario;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"chave":"A","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":10.5}]', '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveAceitarAtualizadoEmAusenteENulo;
var
  Marcos: MarcosFiscaisEtd;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"chave":"A","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":10},' +
    '{"chave":"B","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":11,' +
    '"atualizado_em":null}]', '');

  Marcos := Executar(0);
  try
    Assert.AreEqual(2, Marcos.Count);
    Assert.IsTrue(MarcoFiscalEtd(Marcos.Items[0]).AtualizadoEm.IsNull);
    Assert.IsTrue(MarcoFiscalEtd(Marcos.Items[1]).AtualizadoEm.IsNull);
  finally
    Marcos.Free;
  end;
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarComAtualizadoEmInvalido;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"chave":"A","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":10,' +
    '"atualizado_em":"ontem"}]', '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveAbortarQuandoHttpFalha;
begin
  FHttp.ConfigurarFalha(UrlInicial(0), 'indisponivel', 0);

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );
end;

procedure TTestMarcoFiscalApiReader.DeveEnviarTokenAoReader;
var
  Marcos: MarcosFiscaisEtd;
begin
  ConfigurarPagina(UrlInicial(0), '[]', '');

  Marcos := Executar(0);
  try
    Assert.IsTrue(FHttp.TokenFoiEnviado);
  finally
    Marcos.Free;
  end;
end;

procedure TTestMarcoFiscalApiReader.DeveRejeitarBaseUrlSemHttps;
begin
  FReader.Configurar('http://data.exemplo.test', 'token-teste', DATABASE);

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    end,
    Exception
  );

  Assert.AreEqual(0, FHttp.TotalDeChamadas);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalApiReader);

end.
