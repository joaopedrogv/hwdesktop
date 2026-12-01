unit StubGruposFiscaisRepositoryUnit;

interface

uses
  IGruposFiscaisRepositoryUnit,
  TipoTributoFiscalEnumUnit,
  GrupoFiscalEtdUnit;

type
  TGruposFiscaisRepositoryStub = class(IGruposFiscaisRepository)
  private
    FListRetorno: GruposFiscaisEtd;
    FGetByIdRetorno: GrupoFiscalEtd;
    FUltimoGetById: string;
    FListChamado: Boolean;
    FUltimoListCurrentId: string;
    FUltimoListTipoTributo: TipoTributoFiscalEnum;
  public
    constructor Create;
    destructor Destroy; override;

    function Post(Input: GrupoFiscalEtd): GrupoFiscalEtd; override;
    function Put(Input: GrupoFiscalEtd): GrupoFiscalEtd; override;
    function GetById(const Id: string): GrupoFiscalEtd; override;
    function ListCurrentAndActives(const CurrentId: string;
      TipoTributo: TipoTributoFiscalEnum): GruposFiscaisEtd; override;
    function ListarComAnexoVinculado(): GruposFiscaisEtd; override;
    procedure RemoverLogicamente(const Id: string); override;

    property ListRetorno: GruposFiscaisEtd read FListRetorno write FListRetorno;
    property GetByIdRetorno: GrupoFiscalEtd read FGetByIdRetorno write FGetByIdRetorno;
    property UltimoGetById: string read FUltimoGetById;
    property ListChamado: Boolean read FListChamado;
    property UltimoListCurrentId: string read FUltimoListCurrentId;
    property UltimoListTipoTributo: TipoTributoFiscalEnum read FUltimoListTipoTributo;
  end;

implementation

uses
  SysUtils;

{ TGruposFiscaisRepositoryStub }

constructor TGruposFiscaisRepositoryStub.Create;
begin
  inherited Create(nil);
end;

destructor TGruposFiscaisRepositoryStub.Destroy;
begin
  FListRetorno.Free;
  FGetByIdRetorno.Free;
  inherited;
end;

function TGruposFiscaisRepositoryStub.Post(Input: GrupoFiscalEtd): GrupoFiscalEtd;
begin
  raise Exception.Create('Post nao usado no teste');
end;

function TGruposFiscaisRepositoryStub.Put(Input: GrupoFiscalEtd): GrupoFiscalEtd;
begin
  raise Exception.Create('Put nao usado no teste');
end;

function TGruposFiscaisRepositoryStub.GetById(const Id: string): GrupoFiscalEtd;
begin
  FUltimoGetById := Id;

  if Assigned(FGetByIdRetorno) then
    Result := GrupoFiscalEtd(FGetByIdRetorno.Clone)
  else
    Result := nil;
end;

function TGruposFiscaisRepositoryStub.ListCurrentAndActives(
  const CurrentId: string; TipoTributo: TipoTributoFiscalEnum): GruposFiscaisEtd;
begin
  FListChamado := True;
  FUltimoListCurrentId := CurrentId;
  FUltimoListTipoTributo := TipoTributo;

  Result := FListRetorno;
  FListRetorno := nil;
end;

function TGruposFiscaisRepositoryStub.ListarComAnexoVinculado: GruposFiscaisEtd;
begin
  raise Exception.Create('ListarComAnexoVinculado nao usado no teste');
end;

procedure TGruposFiscaisRepositoryStub.RemoverLogicamente(const Id: string);
begin
  raise Exception.Create('RemoverLogicamente nao usado no teste');
end;

end.
