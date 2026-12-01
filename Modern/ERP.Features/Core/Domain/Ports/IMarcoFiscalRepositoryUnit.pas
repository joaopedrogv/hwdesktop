unit IMarcoFiscalRepositoryUnit;

interface

uses
  BaseRepositoryUnit,
  MarcoFiscalEtdUnit,
  MarcoFiscalTypesUnit;

type
  IMarcoFiscalRepository = class(BaseRepository)
  public
    function ObterPorChave(const AChave: string): MarcoFiscalEtd; virtual; abstract;

    function SalvarSeMaisRecente(
      const AMarco: MarcoFiscalEtd): TResultadoSalvarMarcoFiscal;
      virtual; abstract;
  end;

implementation

end.
