unit FakeSincronizacaoLockServiceUnit;

interface

uses
  Classes,
  SincronizacaoTypesUnit,
  ISincronizacaoLockServiceUnit;

type
  TFakeSincronizacaoLockService = class(TInterfacedObject,
    ISincronizacaoLockService)
  private
    FDisponivel: Boolean;
    FToken: string;
    FExpiraEm: TDateTime;
    FSimularLeaseExpirado: Boolean;
    FSimularColisaoDeInsert: Boolean;
    FChavesAdquiridas: TStringList;
    FEmpresasAdquiridas: TStringList;
    FLiberacoes: Integer;
    FChaveLiberada: string;
    FEmpresaLiberada: Integer;
    FLeaseLiberado: SincronizacaoLease;
    FFalharLiberacao: Boolean;
    FAoAdquirir: TNotifyEvent;
    FUltimaAgoraAquisicao: TDateTime;
    FUltimoTTLAquisicao: Integer;
    FUltimaEmpresaIdAquisicao: Integer;
    FUltimaLeaseAdquirida: SincronizacaoLease;
  public
    constructor Create;
    destructor Destroy; override;

    function TryAcquire(const AChave: string; const AEmpresaId: Integer;
      const AAgora: TDateTime; const ATTLMinutos: Integer;
      out ALease: SincronizacaoLease): Boolean;
    procedure Release(const AChave: string; const AEmpresaId: Integer;
      const ALease: SincronizacaoLease; const AAgora: TDateTime);

    property Disponivel: Boolean read FDisponivel write FDisponivel;
    property Token: string read FToken write FToken;
    property ExpiraEm: TDateTime read FExpiraEm write FExpiraEm;
    property SimularLeaseExpirado: Boolean read FSimularLeaseExpirado
      write FSimularLeaseExpirado;
    property SimularColisaoDeInsert: Boolean read FSimularColisaoDeInsert
      write FSimularColisaoDeInsert;
    property ChavesAdquiridas: TStringList read FChavesAdquiridas;
    property EmpresasAdquiridas: TStringList read FEmpresasAdquiridas;
    property Liberacoes: Integer read FLiberacoes;
    property ChaveLiberada: string read FChaveLiberada;
    property EmpresaLiberada: Integer read FEmpresaLiberada;
    property LeaseLiberado: SincronizacaoLease read FLeaseLiberado;
    property FalharLiberacao: Boolean read FFalharLiberacao
      write FFalharLiberacao;
    property AoAdquirir: TNotifyEvent read FAoAdquirir write FAoAdquirir;
    property UltimaAgoraAquisicao: TDateTime read FUltimaAgoraAquisicao;
    property UltimoTTLAquisicao: Integer read FUltimoTTLAquisicao;
    property UltimaEmpresaIdAquisicao: Integer read FUltimaEmpresaIdAquisicao;
    property UltimaLeaseAdquirida: SincronizacaoLease read FUltimaLeaseAdquirida;
  end;

implementation

uses
  SysUtils,
  DateUtils;

constructor TFakeSincronizacaoLockService.Create;
begin
  inherited Create;
  FDisponivel := True;
  FToken := 'token-de-lease-de-teste';
  FChavesAdquiridas := TStringList.Create;
  FEmpresasAdquiridas := TStringList.Create;
  FLeaseLiberado := SincronizacaoLease.NullInstance;
end;

destructor TFakeSincronizacaoLockService.Destroy;
begin
  FChavesAdquiridas.Free;
  FEmpresasAdquiridas.Free;
  inherited;
end;

function TFakeSincronizacaoLockService.TryAcquire(const AChave: string;
  const AEmpresaId: Integer; const AAgora: TDateTime;
  const ATTLMinutos: Integer; out ALease: SincronizacaoLease): Boolean;
var
  ExpiraEm: TDateTime;
begin
  ALease := SincronizacaoLease.NullInstance;
  Result := False;

  if not FDisponivel then
    Exit;

  if FSimularColisaoDeInsert then
    Exit;

  if FExpiraEm <> 0 then
    ExpiraEm := FExpiraEm
  else
    ExpiraEm := IncMinute(AAgora, ATTLMinutos);

  if FSimularLeaseExpirado then
    ExpiraEm := IncMinute(AAgora, -1);

  ALease := SincronizacaoLease.Create(FToken, ExpiraEm);
  FUltimaAgoraAquisicao := AAgora;
  FUltimoTTLAquisicao := ATTLMinutos;
  FUltimaEmpresaIdAquisicao := AEmpresaId;
  FUltimaLeaseAdquirida := ALease;
  FChavesAdquiridas.Add(AChave);
  FEmpresasAdquiridas.Add(IntToStr(AEmpresaId));

  if Assigned(FAoAdquirir) then
    FAoAdquirir(Self);

  Result := True;
end;

procedure TFakeSincronizacaoLockService.Release(const AChave: string;
  const AEmpresaId: Integer; const ALease: SincronizacaoLease;
  const AAgora: TDateTime);
begin
  Inc(FLiberacoes);
  FChaveLiberada := AChave;
  FEmpresaLiberada := AEmpresaId;
  FLeaseLiberado := ALease;

  if FFalharLiberacao then
    raise Exception.Create('Falha simulada ao liberar o lease.');
end;

end.
