unit ListarRegrasFiscaisIsUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  IRegrasFiscaisIsRepositoryUnit,
  RegraFiscalIsEtdUnit;

type
  ListarRegrasFiscaisIsUseCase = class(BaseUseCase)
  private
    FRegrasFiscaisIsRepo: IRegrasFiscaisIsRepository;
  public
    constructor Create(const RegrasFiscaisIsRepo: IRegrasFiscaisIsRepository);

    function Executar(const RegraAtualId: string): RegrasFiscaisIsEtd;
  end;

implementation

{ ListarRegrasFiscaisIsUseCase }

constructor ListarRegrasFiscaisIsUseCase.Create(const RegrasFiscaisIsRepo: IRegrasFiscaisIsRepository);
begin
  FRegrasFiscaisIsRepo := RegrasFiscaisIsRepo;
end;

function ListarRegrasFiscaisIsUseCase.Executar(const RegraAtualId: string): RegrasFiscaisIsEtd;
begin
  Result := FRegrasFiscaisIsRepo.ListCurrentAndActives(RegraAtualId);
end;

end.
