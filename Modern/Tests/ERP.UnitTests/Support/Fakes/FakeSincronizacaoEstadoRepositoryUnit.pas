unit FakeSincronizacaoEstadoRepositoryUnit;

interface

uses
  System.Generics.Collections,
  ISincronizacaoEstadoRepositoryUnit,
  SincronizacaoTypesUnit;

type
  TEstadoSincronizacaoFake = class
  public
    Cursor: SmallInt;
    UltimaSincronizacao: TDateTime;
    UltimaTentativa: TDateTime;
    Resultado: string;
    TokenDono: string;
    ExpiraEm: TDateTime;
  end;

  TFakeSincronizacaoEstadoRepository = class(TInterfacedObject,
    ISincronizacaoEstadoRepository)
  private
    FEstados: TObjectDictionary<string, TEstadoSincronizacaoFake>;
    FFalharLeitura: Boolean;
    FSimularLeasePerdido: Boolean;
    FSimularFalhaGravacao: Boolean;
    FGravacoesSucesso: Integer;
    FGravacoesFalha: Integer;
    FUltimaChave: string;
    FUltimaEmpresaId: Integer;
    FUltimaLease: SincronizacaoLease;
    FUltimoCursor: SmallInt;
    FUltimoAgora: TDateTime;
    FUltimaConfirmacao: TDateTime;
    FUltimoResultado: string;

    function ChaveEstado(const AChave: string;
      const AEmpresaId: Integer): string;
    function Estado(const AChave: string;
      const AEmpresaId: Integer): TEstadoSincronizacaoFake;
    procedure RegistrarEscrita(const AChave: string; const AEmpresaId: Integer;
      const ALease: SincronizacaoLease);
  public
    constructor Create;
    destructor Destroy; override;

    procedure ConfigurarCursor(const AChave: string; const ACursor: SmallInt;
      const AEmpresaId: Integer = 0);
    procedure ConfigurarEstado(const AChave: string;
      const AUltimaSincronizacao, AUltimaTentativa: TDateTime;
      const AResultado: string; const AEmpresaId: Integer = 0);
    procedure ConfigurarDono(const AChave, AToken: string;
      const AExpiraEm: TDateTime; const AEmpresaId: Integer = 0);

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

    function EstadoDe(const AChave: string;
      const AEmpresaId: Integer = 0): TEstadoSincronizacaoFake;

    property FalharLeitura: Boolean read FFalharLeitura write FFalharLeitura;
    property SimularLeasePerdido: Boolean read FSimularLeasePerdido
      write FSimularLeasePerdido;
    property SimularFalhaGravacao: Boolean read FSimularFalhaGravacao
      write FSimularFalhaGravacao;
    property GravacoesSucesso: Integer read FGravacoesSucesso;
    property GravacoesFalha: Integer read FGravacoesFalha;
    property UltimaChave: string read FUltimaChave;
    property UltimaEmpresaId: Integer read FUltimaEmpresaId;
    property UltimaLease: SincronizacaoLease read FUltimaLease;
    property UltimoCursor: SmallInt read FUltimoCursor;
    property UltimoAgora: TDateTime read FUltimoAgora;
    property UltimaConfirmacao: TDateTime read FUltimaConfirmacao;
    property UltimoResultado: string read FUltimoResultado;
  end;

implementation

uses
  SysUtils;

constructor TFakeSincronizacaoEstadoRepository.Create;
begin
  inherited Create;
  FEstados := TObjectDictionary<string, TEstadoSincronizacaoFake>.Create(
    [doOwnsValues]);
  FUltimaLease := SincronizacaoLease.NullInstance;
end;

destructor TFakeSincronizacaoEstadoRepository.Destroy;
begin
  FEstados.Free;
  inherited;
end;

function TFakeSincronizacaoEstadoRepository.ChaveEstado(const AChave: string;
  const AEmpresaId: Integer): string;
begin
  Result := AChave + '|' + IntToStr(AEmpresaId);
end;

function TFakeSincronizacaoEstadoRepository.Estado(const AChave: string;
  const AEmpresaId: Integer): TEstadoSincronizacaoFake;
var
  Chave: string;
begin
  Chave := ChaveEstado(AChave, AEmpresaId);

  if not FEstados.TryGetValue(Chave, Result) then
  begin
    Result := TEstadoSincronizacaoFake.Create;
    FEstados.Add(Chave, Result);
  end;
end;

procedure TFakeSincronizacaoEstadoRepository.RegistrarEscrita(
  const AChave: string; const AEmpresaId: Integer;
  const ALease: SincronizacaoLease);
begin
  FUltimaChave := AChave;
  FUltimaEmpresaId := AEmpresaId;
  FUltimaLease := ALease;
end;

procedure TFakeSincronizacaoEstadoRepository.ConfigurarCursor(
  const AChave: string; const ACursor: SmallInt; const AEmpresaId: Integer);
begin
  Estado(AChave, AEmpresaId).Cursor := ACursor;
end;

procedure TFakeSincronizacaoEstadoRepository.ConfigurarEstado(
  const AChave: string; const AUltimaSincronizacao, AUltimaTentativa: TDateTime;
  const AResultado: string; const AEmpresaId: Integer);
var
  Item: TEstadoSincronizacaoFake;
begin
  Item := Estado(AChave, AEmpresaId);
  Item.UltimaSincronizacao := AUltimaSincronizacao;
  Item.UltimaTentativa := AUltimaTentativa;
  Item.Resultado := AResultado;
end;

procedure TFakeSincronizacaoEstadoRepository.ConfigurarDono(
  const AChave, AToken: string; const AExpiraEm: TDateTime;
  const AEmpresaId: Integer);
var
  Item: TEstadoSincronizacaoFake;
begin
  Item := Estado(AChave, AEmpresaId);
  Item.TokenDono := AToken;
  Item.ExpiraEm := AExpiraEm;
end;

function TFakeSincronizacaoEstadoRepository.ObterEstado(const AChave: string;
  const AEmpresaId: Integer): TSincronizacaoEstado;
var
  Item: TEstadoSincronizacaoFake;
begin
  if FFalharLeitura then
    raise ESincronizacaoEstadoInvalido.Create(
      'FakeSincronizacaoEstadoRepository: falha de leitura simulada.');

  Item := Estado(AChave, AEmpresaId);
  Result := TSincronizacaoEstado.Create(
    Item.Cursor,
    Item.UltimaSincronizacao,
    Item.UltimaTentativa,
    Item.Resultado
  );
end;

function TFakeSincronizacaoEstadoRepository.GravarSucesso(
  const AChave: string; const AEmpresaId: Integer;
  const ALease: SincronizacaoLease; const ACursor: SmallInt;
  const AAgora: TDateTime; const AAgoraConfirmacao: TDateTime;
  const AResultado: string): Boolean;
var
  Item: TEstadoSincronizacaoFake;
begin
  Result := False;

  if ALease.IsNull then
    Exit;

  if FSimularLeasePerdido then
    Exit;

  Item := Estado(AChave, AEmpresaId);

  if (Item.TokenDono = '') or (Item.TokenDono <> ALease.Token)
    or (Item.ExpiraEm <= AAgoraConfirmacao) then
    Exit;

  Item.Cursor := ACursor;
  Item.UltimaTentativa := AAgora;
  Item.UltimaSincronizacao := AAgora;
  Item.Resultado := AResultado;

  Inc(FGravacoesSucesso);
  RegistrarEscrita(AChave, AEmpresaId, ALease);
  FUltimoCursor := ACursor;
  FUltimoAgora := AAgora;
  FUltimaConfirmacao := AAgoraConfirmacao;
  FUltimoResultado := AResultado;
  Result := True;
end;

function TFakeSincronizacaoEstadoRepository.GravarFalhaSeDono(
  const AChave: string; const AEmpresaId: Integer;
  const ALease: SincronizacaoLease; const AAgoraTentativa: TDateTime;
  const AAgoraConfirmacao: TDateTime; const AResultado: string): Boolean;
var
  Item: TEstadoSincronizacaoFake;
begin
  Result := False;

  if ALease.IsNull then
    Exit;

  if FSimularLeasePerdido then
    Exit;

  if FSimularFalhaGravacao then
    raise Exception.Create(
      'FakeSincronizacaoEstadoRepository: falha simulada ao gravar a tentativa.');

  Item := Estado(AChave, AEmpresaId);

  if (Item.TokenDono = '') or (Item.TokenDono <> ALease.Token)
    or (Item.ExpiraEm <= AAgoraConfirmacao) then
    Exit;

  Item.UltimaTentativa := AAgoraTentativa;
  Item.Resultado := AResultado;

  Inc(FGravacoesFalha);
  RegistrarEscrita(AChave, AEmpresaId, ALease);
  FUltimoAgora := AAgoraTentativa;
  FUltimaConfirmacao := AAgoraConfirmacao;
  FUltimoResultado := AResultado;
  Result := True;
end;

function TFakeSincronizacaoEstadoRepository.EstadoDe(const AChave: string;
  const AEmpresaId: Integer): TEstadoSincronizacaoFake;
begin
  Result := Estado(AChave, AEmpresaId);
end;

end.
