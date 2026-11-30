unit RegraFiscalIsCadastroView;

interface

uses
  CadastroEditorView, RegraFiscalIsEtdUnit;

type
  // A regra recebida nao transfere posse: o frame guarda apenas uma copia propria.
  IRegraFiscalIsCadastroView = interface(ICadastroEditorView)
    ['{9F2B0C64-3D18-4A57-8E33-C71B5A6D2F40}']
    function PrepararInclusao: Boolean;
    function PrepararAlteracao(const ARegra: RegraFiscalIsEtd): Boolean;
    function FalhaCarga: string;
  end;

implementation

end.
