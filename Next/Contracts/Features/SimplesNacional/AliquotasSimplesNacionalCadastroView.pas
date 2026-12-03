unit AliquotasSimplesNacionalCadastroView;

interface

uses
  CadastroEditorView, AliquotasEfetivasSimplesEtdUnit;

type
  // A linha recebida não transfere posse: o frame guarda apenas uma cópia própria.
  IAliquotasSimplesNacionalCadastroView = interface(ICadastroEditorView)
    ['{2D6F9A43-7B18-4C05-9E71-6F3A8D2B5C40}']
    function PrepararInclusao: Boolean;
    function PrepararAlteracao(const AAliquotas: AliquotasEfetivasSimplesEtd): Boolean;
  end;

implementation

end.
