unit ISincronizacaoLockServiceUnit;

interface

uses
  SincronizacaoTypesUnit;

type
  ISincronizacaoLockService = interface
    ['{AC5F3A6E-7D8B-4E9F-8A9C-5B6D7E8F9A04}']
    function TryAcquire(const AChave: string; const AEmpresaId: Integer;
      const AAgora: TDateTime; const ATTLMinutos: Integer;
      out ALease: SincronizacaoLease): Boolean;
    procedure Release(const AChave: string; const AEmpresaId: Integer;
      const ALease: SincronizacaoLease; const AAgora: TDateTime);
  end;

implementation

end.
