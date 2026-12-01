unit SituacaoOperacaoNfseEnumUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/model/input/basecalculo/enumeration/SituacaoOperacaoNfse.java

interface

type
  SituacaoOperacaoNfse = (
    sonNaoDefinido,
    sonComum,
    sonSalaoParceiro,
    sonLocacao9903
  );

function SituacaoOperacaoNfseEhLocacao(
  ASituacao: SituacaoOperacaoNfse): Boolean;
function SituacaoOperacaoNfseEhSalaoParceiro(
  ASituacao: SituacaoOperacaoNfse): Boolean;
function SituacaoOperacaoNfseIgnoraDocumentos(
  ASituacao: SituacaoOperacaoNfse): Boolean;

implementation

function SituacaoOperacaoNfseEhLocacao(
  ASituacao: SituacaoOperacaoNfse): Boolean;
begin
  Result := ASituacao = sonLocacao9903;
end;

function SituacaoOperacaoNfseEhSalaoParceiro(
  ASituacao: SituacaoOperacaoNfse): Boolean;
begin
  Result := ASituacao = sonSalaoParceiro;
end;

function SituacaoOperacaoNfseIgnoraDocumentos(
  ASituacao: SituacaoOperacaoNfse): Boolean;
begin
  Result := ASituacao = sonLocacao9903;
end;

end.
