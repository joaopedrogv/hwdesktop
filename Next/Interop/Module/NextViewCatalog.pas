unit NextViewCatalog;

interface

uses
  Winapi.Windows, NextBaseForm;

function NextViewCreate(const AIdentifier: string; AParent: HWND): TfrmNextBase;

implementation

uses
  NextViewRegistry, OperacoesFiscaisIbsCbsComposition, GruposFiscaisComposition,
  RegrasFiscaisRtcComposition, EventosDFeComposition;

var
  FRegistry: TNextViewRegistry;

function NextViewCreate(const AIdentifier: string; AParent: HWND): TfrmNextBase;
begin
  Result := FRegistry.CreateView(AIdentifier, AParent);
end;

initialization
  FRegistry := TNextViewRegistry.Create;
  FRegistry.Register('operacoes.fiscais.ibscbs', TOperacoesFiscaisIbsCbsComposition.CriarConsulta);
  FRegistry.Register('grupos.fiscais', TGruposFiscaisComposition.CriarConsulta);
  FRegistry.Register('regras.fiscais.rtc', TRegrasFiscaisRtcComposition.CriarConsulta);
  FRegistry.Register('eventos.dfe', TEventosDFeComposition.CriarConsulta);

finalization
  FRegistry.Free;

end.
