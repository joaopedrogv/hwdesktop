unit FakeDataAtualProviderUnit;

interface

uses
  IDataAtualProviderUnit;

type
  TFakeDataAtualProvider = class(TInterfacedObject, IDataAtualProvider)
  private
    FDataAtual: TDate;
    FChamadas: Integer;
  public
    constructor Create(ADataAtual: TDate);

    function Hoje: TDate;

    property DataAtual: TDate read FDataAtual write FDataAtual;
    property Chamadas: Integer read FChamadas;
  end;

implementation

{ TFakeDataAtualProvider }

constructor TFakeDataAtualProvider.Create(ADataAtual: TDate);
begin
  inherited Create;

  FDataAtual := ADataAtual;
end;

function TFakeDataAtualProvider.Hoje: TDate;
begin
  Inc(FChamadas);
  Result := FDataAtual;
end;

end.
