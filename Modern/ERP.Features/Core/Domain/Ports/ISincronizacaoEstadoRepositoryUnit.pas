unit ISincronizacaoEstadoRepositoryUnit;

interface

uses
  SincronizacaoTypesUnit;

type
  ISincronizacaoEstadoRepository = interface
    ['{BD6A4B7F-8E9C-4F0A-9B0D-6C7E8F9A0B15}']
    function ObterEstado(const AChave: string;
      const AEmpresaId: Integer): TSincronizacaoEstado;

    function GravarSucesso(const AChave: string; const AEmpresaId: Integer;
      const ALease: SincronizacaoLease; const ACursor: SmallInt;
      const AAgora: TDateTime; const AAgoraConfirmacao: TDateTime;
      const AResultado: string): Boolean;

    function GravarFalhaSeDono(const AChave: string; const AEmpresaId: Integer;
      const ALease: SincronizacaoLease;
      const AAgoraTentativa: TDateTime;
      const AAgoraConfirmacao: TDateTime;
      const AResultado: string): Boolean;
  end;

implementation

end.
