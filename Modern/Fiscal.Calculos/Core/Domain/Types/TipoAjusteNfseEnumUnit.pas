unit TipoAjusteNfseEnumUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/model/input/basecalculo/enumeration/TipoAjusteNfse.java
// Mapeamento: no Java o codigo do tipo e texto; tanNaoDefinido cobre ausente ou desconhecido.

interface

type
  TipoAjusteNfse = (
    tanNaoDefinido = 0,
    tanProfissionalParceiro = 9,
    tanSubcontratacao = 101,
    tanConsorcio = 102,
    tanIntermediacao = 103,
    tanCessaoMaoObra = 104,
    tanRessarcimento = 105,
    tanOutros = 199
  );

function TipoAjusteNfseCodigo(ATipo: TipoAjusteNfse): string;
function TipoAjusteNfseDeCodigo(const ACodigo: string): TipoAjusteNfse;
function TipoAjusteNfseEhConhecido(const ACodigo: string): Boolean;
function TipoAjusteNfseRepercuteIbsCbs(const ACodigo: string): Boolean;
function TipoAjusteNfseRepercuteSN(const ACodigo: string): Boolean;
function TipoAjusteNfseRequerDescricao(const ACodigo: string): Boolean;

implementation

function TipoAjusteNfseCodigo(ATipo: TipoAjusteNfse): string;
begin
  case ATipo of
    tanProfissionalParceiro: Result := '9';
    tanSubcontratacao: Result := '101';
    tanConsorcio: Result := '102';
    tanIntermediacao: Result := '103';
    tanCessaoMaoObra: Result := '104';
    tanRessarcimento: Result := '105';
    tanOutros: Result := '199';
  else
    Result := '';
  end;
end;

function TipoAjusteNfseDeCodigo(const ACodigo: string): TipoAjusteNfse;
begin
  if ACodigo = '9' then
    Result := tanProfissionalParceiro
  else if ACodigo = '101' then
    Result := tanSubcontratacao
  else if ACodigo = '102' then
    Result := tanConsorcio
  else if ACodigo = '103' then
    Result := tanIntermediacao
  else if ACodigo = '104' then
    Result := tanCessaoMaoObra
  else if ACodigo = '105' then
    Result := tanRessarcimento
  else if ACodigo = '199' then
    Result := tanOutros
  else
    Result := tanNaoDefinido;
end;

function TipoAjusteNfseEhConhecido(const ACodigo: string): Boolean;
begin
  Result := TipoAjusteNfseDeCodigo(ACodigo) <> tanNaoDefinido;
end;

function TipoAjusteNfseRepercuteIbsCbs(const ACodigo: string): Boolean;
var
  tipo: TipoAjusteNfse;
begin
  tipo := TipoAjusteNfseDeCodigo(ACodigo);
  Result := (tipo = tanSubcontratacao) or (tipo = tanConsorcio) or
    (tipo = tanIntermediacao) or (tipo = tanCessaoMaoObra) or
    (tipo = tanRessarcimento) or (tipo = tanOutros);
end;

function TipoAjusteNfseRepercuteSN(const ACodigo: string): Boolean;
begin
  Result := TipoAjusteNfseDeCodigo(ACodigo) = tanProfissionalParceiro;
end;

function TipoAjusteNfseRequerDescricao(const ACodigo: string): Boolean;
begin
  Result := TipoAjusteNfseDeCodigo(ACodigo) = tanOutros;
end;

end.
