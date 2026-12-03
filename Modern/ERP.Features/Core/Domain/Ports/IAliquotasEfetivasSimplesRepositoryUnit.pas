unit IAliquotasEfetivasSimplesRepositoryUnit;

interface

uses
  BaseRepositoryUnit,
  AliquotasEfetivasSimplesEtdUnit;

type
  IAliquotasEfetivasSimplesRepository = class(BaseRepository)
  public
    function ObterPorId(const AId: string; AEmpresaId: Integer): AliquotasEfetivasSimplesEtd; virtual; abstract;
    function ObterPorPeriodo(AEmpresaId: Integer; const APeriodo: string): AliquotasEfetivasSimplesEtd;
      virtual; abstract;
    function Inserir(const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
      virtual; abstract;
    function Atualizar(const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
      virtual; abstract;
    function Excluir(const AId: string; AEmpresaId: Integer): Boolean; virtual; abstract;
  end;

implementation

end.
