unit ErpFeaturesFactoryBaseUnit;

interface

uses
  ISessionContextUnit;

type
  ErpFeaturesFactoryBase = class
  public
    class function TokenSecretKey: string; static;
  protected
    FSession: ISessionContext;
    function CreateSecretPorEmpresaNFSe(): string;
  protected
    const
      TWOFISH_SECRET_KEY = 'SECRET-TOKEN-C9KHMq2syh45KYtd2iUL'; // Nao sei onde colocar essa SecretKey
  end;

implementation

uses
  SysUtils;

{ ErpFeaturesFactoryBase }

class function ErpFeaturesFactoryBase.TokenSecretKey: string;
begin
  Result := TWOFISH_SECRET_KEY;
end;

function ErpFeaturesFactoryBase.CreateSecretPorEmpresaNFSe: string;
begin
  Result := Format('t0k3n-%s-8L1TBc0w', [FSession.EmpresaCNPJ]);
end;

end.
