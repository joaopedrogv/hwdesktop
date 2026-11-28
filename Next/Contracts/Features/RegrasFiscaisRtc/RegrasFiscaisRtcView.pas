unit RegrasFiscaisRtcView;

interface

uses
  ConsultaBaseView, RegraFiscalIbsCbsEtdUnit;

type
  IRegrasFiscaisRtcView = interface(IConsultaBaseView)
    ['{3C9B7E14-6A2D-4F85-9B71-D2E5C8A40F63}']
    // Recebe a entidade ja carregada e autorizada pela consulta; a View nao a assume.
    function AbrirEdicao(const ARegra: RegraFiscalIbsCbsEtd): Boolean;
    function AbrirInclusao: Boolean;
  end;

implementation

end.
