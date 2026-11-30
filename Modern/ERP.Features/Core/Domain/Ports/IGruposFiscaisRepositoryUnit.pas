unit IGruposFiscaisRepositoryUnit;

interface

uses
  BaseRepositoryUnit,
  TipoTributoFiscalEnumUnit,
  GrupoFiscalEtdUnit;

type
  IGruposFiscaisRepository = class(BaseRepository)
  public
    function Post(Input: GrupoFiscalEtd): GrupoFiscalEtd; virtual; abstract;
    function Put(Input: GrupoFiscalEtd): GrupoFiscalEtd; virtual; abstract;
    function GetById(const Id: string): GrupoFiscalEtd; virtual; abstract;
    function ListCurrentAndActives(const CurrentId: string;
      TipoTributo: TipoTributoFiscalEnum): GruposFiscaisEtd; virtual; abstract;
    function ListarComAnexoVinculado(): GruposFiscaisEtd; virtual; abstract;
    procedure RemoverLogicamente(const Id: string); virtual; abstract;
  end;

implementation

end.
