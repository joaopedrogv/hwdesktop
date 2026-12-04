unit Test_MarcoFiscalHttpJsonClient;

interface

uses
  DUnitX.TestFramework,
  MarcoFiscalHttpJsonClientUnit,
  NetHttpJsonClientUnit;

type
  [TestFixture]
  TTestMarcoFiscalHttpJsonClient = class
  public
    // Custo unico de inicializacao do WinHTTP/TNetHTTPClient; ver Modern/.ai/context/testing-strategy.md.
    [Test]
    [IgnoreMemoryLeaks]
    procedure DeveUsarTimeoutsCurtosNoClienteDeMarcoFiscal;

    [Test]
    procedure DeveManterTimeoutPadraoDeTrintaSegundos;

    [Test]
    procedure DeveAceitarTimeoutsExplicitosNoClientePadrao;
  end;

implementation

procedure TTestMarcoFiscalHttpJsonClient.DeveUsarTimeoutsCurtosNoClienteDeMarcoFiscal;
var
  Cliente: TMarcoFiscalHttpJsonClient;
begin
  Cliente := TMarcoFiscalHttpJsonClient.Create;
  try
    Assert.AreEqual(5000, Cliente.ConnectionTimeoutMs);
    Assert.AreEqual(15000, Cliente.ResponseTimeoutMs);
  finally
    Cliente.Free;
  end;
end;

procedure TTestMarcoFiscalHttpJsonClient.DeveManterTimeoutPadraoDeTrintaSegundos;
var
  Cliente: NetHttpJsonClient;
begin
  Cliente := NetHttpJsonClient.Create;
  try
    Assert.AreEqual(30000, Cliente.ConnectionTimeoutMs);
    Assert.AreEqual(30000, Cliente.ResponseTimeoutMs);
  finally
    Cliente.Free;
  end;
end;

procedure TTestMarcoFiscalHttpJsonClient.DeveAceitarTimeoutsExplicitosNoClientePadrao;
var
  Cliente: NetHttpJsonClient;
begin
  Cliente := NetHttpJsonClient.Create(1000, 2000);
  try
    Assert.AreEqual(1000, Cliente.ConnectionTimeoutMs);
    Assert.AreEqual(2000, Cliente.ResponseTimeoutMs);
  finally
    Cliente.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalHttpJsonClient);

end.
