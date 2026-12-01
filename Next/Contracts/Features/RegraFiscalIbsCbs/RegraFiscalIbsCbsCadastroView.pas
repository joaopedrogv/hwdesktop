unit RegraFiscalIbsCbsCadastroView;

interface

uses
  CadastroEditorView, RegraFiscalIbsCbsEtdUnit;

type
  TRegraFiscalIbsCbsProblemaTributacaoRegular =
    (ptrNenhum, ptrExigeNaoInformada, ptrInformadaIndevidamente);

  TRegraFiscalIbsCbsEstadoTributacaoRegular = record
    SelecaoHabilitada: Boolean;
    Problema: TRegraFiscalIbsCbsProblemaTributacaoRegular;
  end;

  // A regra recebida nao transfere posse: o frame guarda apenas uma copia propria.
  IRegraFiscalIbsCbsCadastroView = interface(ICadastroEditorView)
    ['{6B1F4A2C-9D37-4E85-8C42-1A7D5E3B9F60}']
    function PrepararInclusao: Boolean;
    function PrepararAlteracao(const ARegra: RegraFiscalIbsCbsEtd): Boolean;
    function FalhaCarga: string;
    procedure AplicarEstadoTributacaoRegular(const AEstado: TRegraFiscalIbsCbsEstadoTributacaoRegular);
    procedure OcultarProblemaTributacaoRegular;
  end;

implementation

end.
