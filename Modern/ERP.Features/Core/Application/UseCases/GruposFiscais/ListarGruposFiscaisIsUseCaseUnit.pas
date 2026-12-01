unit ListarGruposFiscaisIsUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  TipoTributoFiscalEnumUnit,
  GrupoFiscalEtdUnit, IGruposFiscaisRepositoryUnit;

type
  ListarGruposFiscaisIsUseCase = class(BaseUseCase)
  private
    FGruposFiscaisRepo: IGruposFiscaisRepository;
  public
    constructor Create(const GruposFiscaisRepo: IGruposFiscaisRepository);

    function Executar(const GrupoAtualId: string): GruposFiscaisEtd;
  end;

implementation

{ ListarGruposFiscaisIsUseCase }

constructor ListarGruposFiscaisIsUseCase.Create(const GruposFiscaisRepo: IGruposFiscaisRepository);
begin
  FGruposFiscaisRepo := GruposFiscaisRepo;
end;

function ListarGruposFiscaisIsUseCase.Executar(const GrupoAtualId: string): GruposFiscaisEtd;
begin
  Result := FGruposFiscaisRepo.ListCurrentAndActives(GrupoAtualId, tfIS);
end;

end.
