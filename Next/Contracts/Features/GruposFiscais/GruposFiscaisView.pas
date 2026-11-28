unit GruposFiscaisView;

interface

uses
  ConsultaBaseView, GrupoFiscalEtdUnit;

type
  IGruposFiscaisView = interface(IConsultaBaseView)
    ['{7B2E4C1A-58D3-4F6B-9A2E-C4D1E8F30B57}']
    // Recebe a entidade ja carregada e autorizada pela consulta; a View nao a assume.
    function AbrirEdicao(const AGrupo: GrupoFiscalEtd): Boolean;
    function AbrirInclusao: Boolean;
  end;

implementation

end.
