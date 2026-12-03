unit RegimesSimplesNacionalView;

interface

uses
  ConsultaBaseView, RegimeSimplesTypesUnit, RegimeSimplesEtdUnit;

type
  IRegimesSimplesNacionalView = interface(IConsultaBaseView)
    ['{A3F1C8D2-5B47-4E90-8C16-7D2E94B0F5A1}']
    // Recebe a vigência já carregada e autorizada pela consulta; a View não a assume.
    function AbrirEdicao(const AVigencia: RegimeSimplesEtd; AEstado: EstadoVigenciaSimples): Boolean;
    function AbrirInclusao: Boolean;
  end;

implementation

end.
