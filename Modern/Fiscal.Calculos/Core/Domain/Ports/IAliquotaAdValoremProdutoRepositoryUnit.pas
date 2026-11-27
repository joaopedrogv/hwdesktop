unit IAliquotaAdValoremProdutoRepositoryUnit;

interface

uses                                       
  CacheableRepositoryUnit,
  TipoTributoEnumUnit,
  CurrencyNullableUnit,
  TipoComunsUnit,
  AliquotaAdValoremDTOUnit;

type
  IAliquotaAdValoremProdutoRepository = class(CacheableRepository)
  public
    function ObterAliquota(const Ncm: string; TipoTributo: TipoTributoEnum; Data: TDate): CurrencyNullable; virtual; abstract;
    function ExisteNcmAdValorem(const Ncm: string; Data: TDate): Boolean; virtual; abstract;
    function BuscarAliquotaAdValorem(const Ncm: string; Data: TDate): AliquotaAdValoremDTO; virtual; abstract;
  end;

implementation

end.
