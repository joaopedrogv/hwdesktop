unit ObterRegraFiscalIsPorIdUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  IRegrasFiscaisIsRepositoryUnit,
  RegraFiscalIsEtdUnit;

type
  ObterRegraFiscalIsPorIdUseCase = class(BaseUseCase)
  private
    FRegrasFiscaisIsRepo: IRegrasFiscaisIsRepository;
  public
    constructor Create(const RegrasFiscaisIsRepo: IRegrasFiscaisIsRepository);

    function Executar(const Id: string): RegraFiscalIsEtd;
  end;

implementation

{ ObterRegraFiscalIsPorIdUseCase }

constructor ObterRegraFiscalIsPorIdUseCase.Create(const RegrasFiscaisIsRepo: IRegrasFiscaisIsRepository);
begin
  FRegrasFiscaisIsRepo := RegrasFiscaisIsRepo;
end;

function ObterRegraFiscalIsPorIdUseCase.Executar(const Id: string): RegraFiscalIsEtd;
begin
  Result := FRegrasFiscaisIsRepo.GetById(Id);
end;

end.
