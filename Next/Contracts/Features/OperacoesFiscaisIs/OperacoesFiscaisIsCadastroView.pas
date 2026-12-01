unit OperacoesFiscaisIsCadastroView;

interface

uses
  CadastroEditorView, OperacaoFiscalIsEtdUnit;

type
  // A operacao recebida nao transfere posse: o frame guarda apenas uma copia propria.
  IOperacoesFiscaisIsCadastroView = interface(ICadastroEditorView)
    ['{6B1E4C7A-2F83-4D95-9A41-8C5D7E0B3F62}']
    function PrepararInclusao: Boolean;
    function PrepararAlteracao(const AOperacao: OperacaoFiscalIsEtd): Boolean;
    function FalhaCarga: string;
    procedure ExibirAnaliseCondicoes(const AResumo, ARelatorio: string);
  end;

implementation

end.
