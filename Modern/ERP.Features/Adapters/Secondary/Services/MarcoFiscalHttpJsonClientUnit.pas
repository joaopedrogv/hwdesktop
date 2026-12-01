// Delphi Rio
unit MarcoFiscalHttpJsonClientUnit;

interface

uses
  NetHttpJsonClientUnit;

type
  TMarcoFiscalHttpJsonClient = class(NetHttpJsonClient)
  public
    constructor Create;
  end;

implementation

uses
  MarcoFiscalConstantsUnit;

constructor TMarcoFiscalHttpJsonClient.Create;
begin
  inherited Create(
    MARCO_FISCAL_HTTP_CONNECT_TIMEOUT_MS,
    MARCO_FISCAL_HTTP_RESPONSE_TIMEOUT_MS
  );
end;

end.
