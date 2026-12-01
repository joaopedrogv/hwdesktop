unit ISincronizacaoUnit;

interface

uses
  SincronizacaoTypesUnit;

type
  IContextoSincronizacao = interface
    ['{6E1B9C2A-3F4D-4A7B-8C5E-1D2F3A4B5C60}']
    function GetModo: TModoSincronizacao;
    function GetAgora: TDateTime;
    function GetChaveEstado: string;
    function GetEmpresaId: Integer;
    function GetLease: SincronizacaoLease;

    property Modo: TModoSincronizacao read GetModo;
    property Agora: TDateTime read GetAgora;
    property ChaveEstado: string read GetChaveEstado;
    property EmpresaId: Integer read GetEmpresaId;
    property Lease: SincronizacaoLease read GetLease;
  end;

  ISincronizacao = interface
    ['{7F2C0D3B-4A5E-4B8C-9D6F-2E3A4B5C6D71}']
    function Executar(const AContexto: IContextoSincronizacao):
      TResultadoSincronizacao;
  end;

implementation

end.
