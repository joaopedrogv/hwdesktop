unit FiscalCalculosSNFactoryUnit;

interface

uses
  IDatabaseConnectionUnit,
  IParametrizacaoSimplesNacionalRepositoryUnit,
  SimplesNacionalNaoAssistidoServiceUnit;

type
  FiscalCalculosSNFactory = class(TObject)
  private
    FDatabaseConnection: IDatabaseConnection;
    FParametrizacao: IParametrizacaoSimplesNacionalRepository;
  public
    constructor Create(const ADatabaseConnection: IDatabaseConnection;
      const AParametrizacao: IParametrizacaoSimplesNacionalRepository);
    function CriarSimplesNacionalNaoAssistidoService:
      ISimplesNacionalNaoAssistidoService;
  end;

implementation

uses
  IClassificacaoTributariaSimplesRepositoryUnit,
  ClassificacaoTributariaSimplesRepositoryUnit;

constructor FiscalCalculosSNFactory.Create(
  const ADatabaseConnection: IDatabaseConnection;
  const AParametrizacao: IParametrizacaoSimplesNacionalRepository);
begin
  inherited Create;
  FDatabaseConnection := ADatabaseConnection;
  FParametrizacao := AParametrizacao;
end;

function FiscalCalculosSNFactory.CriarSimplesNacionalNaoAssistidoService:
  ISimplesNacionalNaoAssistidoService;
var
  Classificacao: IClassificacaoTributariaSimplesRepository;
begin
  Classificacao := ClassificacaoTributariaSimplesRepository.Create(
    FDatabaseConnection);
  Result := SimplesNacionalNaoAssistidoService.Create(FParametrizacao,
    Classificacao);
end;

end.
