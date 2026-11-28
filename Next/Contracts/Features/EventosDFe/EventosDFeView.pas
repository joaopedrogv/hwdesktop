unit EventosDFeView;

interface

uses
  ConsultaBaseView, TipoEventoDFeUnit, EventoDFe112150EtdUnit,
  EventoDFe211130EtdUnit;

type
  IEventosDFeView = interface(IConsultaBaseView)
    ['{D39A7182-A4B5-40C6-9DD7-E28D9EAFB0C7}']
    // A view apresenta o modal de tipo; a permissão é verificada pelo apresentador antes da chamada.
    function SelecionarTipoEvento(out ATipo: TipoEventoDFe): Boolean;
    function AbrirInclusao(const AChave, ATitulo: string;
      ATipo: TipoEventoDFe): Boolean;
    function AbrirEdicao112150(const AEvento: EventoDFe112150Etd): Boolean;
    function AbrirEdicao211130(const AEvento: EventoDFe211130Etd): Boolean;
  end;

implementation

end.
