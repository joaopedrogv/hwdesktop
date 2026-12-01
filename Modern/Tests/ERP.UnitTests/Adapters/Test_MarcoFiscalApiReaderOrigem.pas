unit Test_MarcoFiscalApiReaderOrigem;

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
  TTestMarcoFiscalApiReaderOrigem = class
  private
    FHttp: TFakeHttpJsonClient;
    FHttpIntf: IHttpJsonClient;
    FReader: MarcoFiscalApiReader;

    function UrlInicial: string;
    procedure ConfigurarPrimeiraPagina(const ANextUrl: string);
    procedure ExecutarComNextUrl(const ANextUrl: string);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveSeguirNextUrlDaMesmaOrigem;

    [Test]
    procedure DeveAbortarComHostDiferente;

    [Test]
    procedure DeveAbortarComEsquemaHttp;

    [Test]
    procedure DeveAbortarComPortaDiferente;

    [Test]
    procedure DeveAbortarComUrlRelativa;
  end;

implementation

uses
  MarcoFiscalConstantsUnit;

const
  BASE_URL = 'https://data.exemplo.test';
  DATABASE = 'hwdesktop-sync';
  NEXT_MESMA_ORIGEM = 'https://data.exemplo.test/hwdesktop-sync/marco_fiscal.json?_next=1';

procedure TTestMarcoFiscalApiReaderOrigem.Setup;
begin
  FHttp := TFakeHttpJsonClient.Create;
  FHttpIntf := FHttp;
  FReader := MarcoFiscalApiReader.Create(FHttpIntf);
  FReader.Configurar(BASE_URL, 'token-teste', DATABASE);
end;

procedure TTestMarcoFiscalApiReaderOrigem.TearDown;
begin
  FReader.Free;
  FHttpIntf := nil;
end;

function TTestMarcoFiscalApiReaderOrigem.UrlInicial: string;
begin
  Result := Format('%s/%s/%s.json?relogio_logico__gt=0&_sort=relogio_logico&_size=%d&_shape=objects',
    [BASE_URL, DATABASE, MARCO_FISCAL_API_TABLE, MARCO_FISCAL_TAMANHO_PAGINA]);
end;

procedure TTestMarcoFiscalApiReaderOrigem.ConfigurarPrimeiraPagina(
  const ANextUrl: string);
begin
  FHttp.ConfigurarResposta(UrlInicial,
    '{"ok":true,"rows":[{"chave":"A","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":10}],' +
    '"next_url":"' + ANextUrl + '","truncated":false}');
end;

procedure TTestMarcoFiscalApiReaderOrigem.ExecutarComNextUrl(
  const ANextUrl: string);
var
  Marcos: MarcosFiscaisEtd;
  Abortou: Boolean;
begin
  ConfigurarPrimeiraPagina(ANextUrl);
  Abortou := False;

  try
    Marcos := FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
    Marcos.Free;
  except
    Abortou := True;
  end;

  Assert.IsTrue(Abortou, 'A leitura deveria ter sido abortada.');
  Assert.AreEqual(1, FHttp.TotalDeChamadas);
  Assert.IsFalse(FHttp.FoiChamado(ANextUrl));
end;

procedure TTestMarcoFiscalApiReaderOrigem.DeveSeguirNextUrlDaMesmaOrigem;
var
  Marcos: MarcosFiscaisEtd;
begin
  ConfigurarPrimeiraPagina(NEXT_MESMA_ORIGEM);
  FHttp.ConfigurarResposta(NEXT_MESMA_ORIGEM,
    '{"ok":true,"rows":[{"chave":"B","vigencia_producao":"2026-12-07",' +
    '"vigencia_homologacao":"2026-11-28","relogio_logico":11}],"truncated":false}');

  Marcos := FReader.ObterMarcosFiscais(RelogioLogico.Create(0));
  try
    Assert.AreEqual(2, Marcos.Count);
    Assert.IsTrue(FHttp.FoiChamado(NEXT_MESMA_ORIGEM));
  finally
    Marcos.Free;
  end;
end;

procedure TTestMarcoFiscalApiReaderOrigem.DeveAbortarComHostDiferente;
begin
  ExecutarComNextUrl('https://outro.exemplo.test/hwdesktop-sync/marco_fiscal.json?_next=1');
end;

procedure TTestMarcoFiscalApiReaderOrigem.DeveAbortarComEsquemaHttp;
begin
  ExecutarComNextUrl('http://data.exemplo.test/hwdesktop-sync/marco_fiscal.json?_next=1');
end;

procedure TTestMarcoFiscalApiReaderOrigem.DeveAbortarComPortaDiferente;
begin
  ExecutarComNextUrl('https://data.exemplo.test:8443/hwdesktop-sync/marco_fiscal.json?_next=1');
end;

procedure TTestMarcoFiscalApiReaderOrigem.DeveAbortarComUrlRelativa;
begin
  ExecutarComNextUrl('/hwdesktop-sync/marco_fiscal.json?_next=1');
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalApiReaderOrigem);

end.
