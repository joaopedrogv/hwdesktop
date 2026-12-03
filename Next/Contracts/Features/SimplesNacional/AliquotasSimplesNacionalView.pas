unit AliquotasSimplesNacionalView;

interface

uses
  ConsultaBaseView, AliquotasEfetivasSimplesEtdUnit;

type
  IAliquotasSimplesNacionalView = interface(IConsultaBaseView)
    ['{8E4B2D71-3C9A-4F58-B6D2-1A7C5E903F84}']
    // Recebe a linha já carregada e autorizada pela consulta; a View não a assume.
    function AbrirEdicao(const AAliquotas: AliquotasEfetivasSimplesEtd): Boolean;
    function AbrirInclusao: Boolean;
  end;

implementation

end.
