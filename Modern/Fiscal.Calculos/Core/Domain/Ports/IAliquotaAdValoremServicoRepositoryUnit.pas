unit IAliquotaAdValoremServicoRepositoryUnit;

interface

uses                 
  CacheableRepositoryUnit,
  TipoTributoEnumUnit,
  CurrencyNullableUnit,
  TipoComunsUnit,
  AliquotaAdValoremDTOUnit;

type
  IAliquotaAdValoremServicoRepository = class(CacheableRepository)
  public
    function ObterAliquotaAdValorem(
      const Nbs: string; TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate
    ): CurrencyNullable; virtual; abstract;
    function ObterAliquotaAdValoremPorClassificacaoTributaria(
      TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate
    ): CurrencyNullable; virtual; abstract;
    function ExisteNbsAdValorem(const Nbs: string; Data: TDate): Boolean; virtual; abstract;
    function BuscarAliquotaAdValorem(const Nbs: string; Data: TDate): AliquotaAdValoremDTO; virtual; abstract;
  end;

implementation

end.
