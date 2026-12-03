unit ObterAliquotasEfetivasSimplesPorIdUseCaseUnit;

interface

uses
  ISessionContextUnit,
  IAliquotasEfetivasSimplesRepositoryUnit,
  AliquotasEfetivasSimplesEtdUnit;

type
  IObterAliquotasEfetivasSimplesPorIdUseCase = interface
    ['{F644336A-EA68-4224-B6F2-C9AB69E42544}']
    function Executar(const AId: string): AliquotasEfetivasSimplesEtd;
  end;

  ObterAliquotasEfetivasSimplesPorIdUseCase = class(TInterfacedObject, IObterAliquotasEfetivasSimplesPorIdUseCase)
  private
    FSession: ISessionContext;
    FAliquotasRepo: IAliquotasEfetivasSimplesRepository;
  public
    constructor Create(ASession: ISessionContext; AAliquotasRepo: IAliquotasEfetivasSimplesRepository);
    function Executar(const AId: string): AliquotasEfetivasSimplesEtd;
  end;

implementation

{ ObterAliquotasEfetivasSimplesPorIdUseCase }

constructor ObterAliquotasEfetivasSimplesPorIdUseCase.Create(ASession: ISessionContext;
  AAliquotasRepo: IAliquotasEfetivasSimplesRepository);
begin
  FSession := ASession;
  FAliquotasRepo := AAliquotasRepo;
end;

function ObterAliquotasEfetivasSimplesPorIdUseCase.Executar(
  const AId: string): AliquotasEfetivasSimplesEtd;
begin
  Result := FAliquotasRepo.ObterPorId(AId, FSession.EmpresaId);
end;

end.
