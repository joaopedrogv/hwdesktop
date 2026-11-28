unit OperacoesFiscaisIbsCbsView;

interface

uses
  ConsultaBaseView, OperacoesFiscaisIbsCbsQueryDefinition,
  OperacaoFiscalIbsCbsEtdUnit;

type
  IOperacoesFiscaisIbsCbsView = interface(IConsultaBaseView)
    ['{84B0BEDF-5168-40D8-853A-DF60E4201C0B}']
    function AbrirInclusao: Boolean;
    // Recebe a entidade já carregada e autorizada pela consulta; a View não a assume.
    function AbrirEdicao(const AOperacao: OperacaoFiscalIbsCbsEtd): Boolean;
  end;

implementation

end.
