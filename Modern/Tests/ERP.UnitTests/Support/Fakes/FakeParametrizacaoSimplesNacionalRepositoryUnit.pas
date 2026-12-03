unit FakeParametrizacaoSimplesNacionalRepositoryUnit;

interface

uses
  ParametrizacaoSimplesNacionalUnit,
  IParametrizacaoSimplesNacionalRepositoryUnit;

type
  FakeParametrizacaoSimplesNacionalRepository = class(TInterfacedObject,
    IParametrizacaoSimplesNacionalRepository)
  private
    FParametrizacao: ParametrizacaoSimplesNacional;
    FChamadasCarregar: Integer;
  public
    constructor Create(const AParametrizacao: ParametrizacaoSimplesNacional);
    function Carregar: ParametrizacaoSimplesNacional;
    property ChamadasCarregar: Integer read FChamadasCarregar;
  end;

implementation

constructor FakeParametrizacaoSimplesNacionalRepository.Create(
  const AParametrizacao: ParametrizacaoSimplesNacional);
begin
  inherited Create;
  FParametrizacao := AParametrizacao;
  FChamadasCarregar := 0;
end;

function FakeParametrizacaoSimplesNacionalRepository.Carregar:
  ParametrizacaoSimplesNacional;
begin
  Inc(FChamadasCarregar);
  Result := FParametrizacao;
end;

end.
