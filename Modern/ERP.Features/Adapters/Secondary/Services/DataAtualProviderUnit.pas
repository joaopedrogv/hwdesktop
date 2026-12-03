unit DataAtualProviderUnit;

interface

uses
  TipoComunsUnit,
  IDataBaseConnectionUnit,
  IDataAtualProviderUnit;

type
  DataAtualProvider = class(TInterfacedObject, IDataAtualProvider)
  private
    FConnection: IDataBaseConnection;
  public
    constructor Create(const AConnection: IDataBaseConnection);

    function Hoje: TDate;
  end;

implementation

uses
  SysUtils,
  ScalarResultUnit;

{ DataAtualProvider }

constructor DataAtualProvider.Create(const AConnection: IDataBaseConnection);
begin
  inherited Create;

  FConnection := AConnection;
end;

function DataAtualProvider.Hoje: TDate;
var
  Atual: ScalarResult;
begin
  Atual := FConnection.ExecuteScalar('SELECT CURRENT_DATE FROM RDB$DATABASE');

  if Atual.IsNull then
    raise Exception.Create('Não foi possível obter a data atual do servidor de banco de dados.');

  Result := Trunc(Atual.AsDateTime);
end;

end.
