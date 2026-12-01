unit RegrasFiscaisRtcView;

interface

uses
  ConsultaBaseView, RegraFiscalIbsCbsEtdUnit, RegraFiscalIsEtdUnit, TipoTributoFiscalEnumUnit;

type
  IRegrasFiscaisRtcView = interface(IConsultaBaseView)
    ['{3C9B7E14-6A2D-4F85-9B71-D2E5C8A40F63}']
    // O modal devolve o tributo escolhido; False quando o usuario cancela, sem aba e sem autorizacao.
    function SelecionarTributo(out ATributo: TipoTributoFiscalEnum): Boolean;
    // A chave identifica o tributo e a View prepara o editor correspondente.
    function AbrirInclusao(const AChave, ATitulo: string): Boolean;
    // Recebe a entidade ja carregada e autorizada pela consulta; a View nao a assume.
    function AbrirEdicao(const ARegra: RegraFiscalIbsCbsEtd): Boolean;
    function AbrirEdicaoIs(const ARegra: RegraFiscalIsEtd): Boolean;
  end;

implementation

end.
