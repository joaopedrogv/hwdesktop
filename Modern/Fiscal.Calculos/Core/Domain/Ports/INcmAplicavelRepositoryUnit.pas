unit INcmAplicavelRepositoryUnit;

interface

uses     
  CacheableRepositoryUnit,
  NcmAplicavelEtdUnit,
  TipoComunsUnit;

type                                                          
  {$IFDEF INTF_ON}
  INcmAplicavelRepository = interface
    ['{13C3C3E4-FF7A-4653-841D-FE05603F6DB8}']
    function ObterPorNcmeClassificacaoId(NCM: string; ClassificacaoId: Integer; Data: TDate): NcmsAplicaveisEtd;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean;
    /// <summary>
    ///   Java equivalente: NcmAplicavelRepository.temNcmAplicavel.
    ///   Existencia de NCM_APLICAVEL vigente para o prefixo NCM e a classificacao/data.
    /// </summary>
    function TemNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean;
    /// <summary>
    ///   Java equivalente: NcmAplicavelRepository.temExcecaoNcmAplicavel.
    ///   Existencia de excecao vigente, independentemente da vigencia da linha NCM_APLICAVEL.
    /// </summary>
    function TemExcecaoNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean;
    /// <summary>
    ///   Java equivalente: NcmAplicavelRepository.temNcmAplicavelSemExcecao.
    ///   Aplicabilidade vigente combinada com a ausencia de excecao vigente.
    /// </summary>
    function TemNcmAplicavelSemExcecao(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean;
  end;
  {$ELSE}
  INcmAplicavelRepository = class(CacheableRepository)
  public
    function ObterPorNcmeClassificacaoId(NCM: string; ClassificacaoId: Integer; Data: TDate): NcmsAplicaveisEtd; virtual; abstract;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean; virtual; abstract;
    // Metodos Java equivalentes (temNcmAplicavel / temExcecaoNcmAplicavel /
    // temNcmAplicavelSemExcecao) nao abstratos (defaults seguros) para preservar
    // os test doubles existentes sem alteracao fora do escopo do incremento.
    function TemNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean; virtual;
    function TemExcecaoNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean; virtual;
    function TemNcmAplicavelSemExcecao(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean; virtual;
  end;
  {$ENDIF}

implementation

{$IFNDEF INTF_ON}
function INcmAplicavelRepository.TemNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := False;
end;

function INcmAplicavelRepository.TemExcecaoNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := False;
end;

function INcmAplicavelRepository.TemNcmAplicavelSemExcecao(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := False;
end;
{$ENDIF}

end.
