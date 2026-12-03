unit RegimesSimplesNacionalCadastroView;

interface

uses
  CadastroEditorView, RegimeSimplesTypesUnit, RegimeSimplesEtdUnit;

type
  // A vigência recebida não transfere posse: o frame guarda apenas uma cópia própria.
  IRegimesSimplesNacionalCadastroView = interface(ICadastroEditorView)
    ['{5C9E2B74-1D38-4A6F-B0E5-3F8A71C4D926}']
    function PrepararInclusao: Boolean;
    function PrepararAlteracao(const AVigencia: RegimeSimplesEtd; AEstado: EstadoVigenciaSimples): Boolean;
  end;

implementation

end.
