unit FakeContextoSincronizacaoUnit;

interface

uses
  ISincronizacaoUnit,
  SincronizacaoTypesUnit;

type
  TFakeContextoSincronizacao = class(TInterfacedObject, IContextoSincronizacao)
  private
    FModo: TModoSincronizacao;
    FAgora: TDateTime;
    FChaveEstado: string;
    FEmpresaId: Integer;
    FLease: SincronizacaoLease;

    function GetModo: TModoSincronizacao;
    function GetAgora: TDateTime;
    function GetChaveEstado: string;
    function GetEmpresaId: Integer;
    function GetLease: SincronizacaoLease;
  public
    constructor Create(const AModo: TModoSincronizacao;
      const AAgora: TDateTime; const AChaveEstado: string;
      const AEmpresaId: Integer; const ALease: SincronizacaoLease);
  end;

implementation

constructor TFakeContextoSincronizacao.Create(
  const AModo: TModoSincronizacao; const AAgora: TDateTime;
  const AChaveEstado: string; const AEmpresaId: Integer;
  const ALease: SincronizacaoLease);
begin
  inherited Create;
  FModo := AModo;
  FAgora := AAgora;
  FChaveEstado := AChaveEstado;
  FEmpresaId := AEmpresaId;
  FLease := ALease;
end;

function TFakeContextoSincronizacao.GetModo: TModoSincronizacao;
begin
  Result := FModo;
end;

function TFakeContextoSincronizacao.GetAgora: TDateTime;
begin
  Result := FAgora;
end;

function TFakeContextoSincronizacao.GetChaveEstado: string;
begin
  Result := FChaveEstado;
end;

function TFakeContextoSincronizacao.GetEmpresaId: Integer;
begin
  Result := FEmpresaId;
end;

function TFakeContextoSincronizacao.GetLease: SincronizacaoLease;
begin
  Result := FLease;
end;

end.
