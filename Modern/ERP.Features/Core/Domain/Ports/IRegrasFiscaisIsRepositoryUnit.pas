unit IRegrasFiscaisIsRepositoryUnit;

interface

uses
  BaseRepositoryUnit,
  RegraFiscalIsEtdUnit;

type
  IRegrasFiscaisIsRepository = class(BaseRepository)
  public
    function Post(Input: RegraFiscalIsEtd): RegraFiscalIsEtd; virtual; abstract;
    function Put(Input: RegraFiscalIsEtd): RegraFiscalIsEtd; virtual; abstract;
    function GetById(const Id: string): RegraFiscalIsEtd; virtual; abstract;
    function ListCurrentAndActives(const CurrentId: string): RegrasFiscaisIsEtd; virtual; abstract;
  end;

implementation

end.
