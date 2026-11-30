unit OperacoesFiscaisIbsCbsView;

interface

uses
  ConsultaBaseView, OperacoesFiscaisIbsCbsQueryDefinition,
  OperacaoFiscalIbsCbsEtdUnit, OperacaoFiscalIsEtdUnit, TipoTributoFiscalEnumUnit;

type
  IOperacoesFiscaisIbsCbsView = interface(IConsultaBaseView)
    ['{84B0BEDF-5168-40D8-853A-DF60E4201C0B}']
    // O modal devolve o tributo escolhido; False quando o usuario cancela, sem aba e sem autorizacao.
    function SelecionarTributo(out ATributo: TipoTributoFiscalEnum): Boolean;
    // A chave identifica o tributo e a View prepara o editor correspondente.
    function AbrirInclusao(const AChave, ATitulo: string): Boolean;
    // Recebe a entidade ja carregada e autorizada pela consulta; a View nao a assume.
    function AbrirEdicao(const AOperacao: OperacaoFiscalIbsCbsEtd): Boolean;
    function AbrirEdicaoIs(const AOperacao: OperacaoFiscalIsEtd): Boolean;
  end;

implementation

end.
