unit StubClassificacaoTributariaRepositoryUnit;

interface

uses
  IClassificacaoTributariaRepositoryUnit,
  ClassificacaoTributariaEtdUnit,
  ClassificacaoTributariaModelUnit,
  ClassificacaoTributariaCalculoModelUnit,
  TipoComunsUnit,
  TipoTributoEnumUnit;

type
  TClassificacaoTributariaRepositoryStub = class(IClassificacaoTributariaRepository)
  private
    FClassificacao: ClassificacaoTributariaModel;
    FChamadas: Integer;
    FUltimoCClassTrib: string;
    FUltimoTipoTributo: TipoTributoEnum;
    FUltimaData: TDate;
    procedure UnexpectedCall(const AMethod: string);
  public
    constructor Create;

    function ObterClassificacaoTributaria(const CClassTrib: string; TipoTributo: TipoTributoEnum;
      Data: TDate): ClassificacaoTributariaModel; override;
    function ObterClassificacaoCalculo(Id: Integer): ClassificacaoTributariaCalculoModel; override;
    function ObterTodasEAtual(const CClassTribAtual: string;
      TipoTributo: TipoTributoEnum): ClassificacoesTributariasEtd; override;
    function ObterClassificacaoCbsIbs(const CClassTrib: string; Data: TDate): ClassificacaoTributariaEtd; override;

    property Classificacao: ClassificacaoTributariaModel
      read FClassificacao write FClassificacao;
    property Chamadas: Integer read FChamadas;
    property UltimoCClassTrib: string read FUltimoCClassTrib;
    property UltimoTipoTributo: TipoTributoEnum read FUltimoTipoTributo;
    property UltimaData: TDate read FUltimaData;
  end;

implementation

uses
  SysUtils;

{ TClassificacaoTributariaRepositoryStub }

constructor TClassificacaoTributariaRepositoryStub.Create;
begin
  inherited Create(nil);
  FClassificacao := ClassificacaoTributariaModel.NullInstance();
end;

procedure TClassificacaoTributariaRepositoryStub.UnexpectedCall(const AMethod: string);
begin
  raise Exception.Create('Unexpected call to TClassificacaoTributariaRepositoryStub.' + AMethod);
end;

function TClassificacaoTributariaRepositoryStub.ObterClassificacaoTributaria(
  const CClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate): ClassificacaoTributariaModel;
begin
  Inc(FChamadas);
  FUltimoCClassTrib := CClassTrib;
  FUltimoTipoTributo := TipoTributo;
  FUltimaData := Data;

  Result := FClassificacao;
end;

function TClassificacaoTributariaRepositoryStub.ObterClassificacaoCalculo(
  Id: Integer): ClassificacaoTributariaCalculoModel;
begin
  UnexpectedCall('ObterClassificacaoCalculo');
  Result := ClassificacaoTributariaCalculoModel.NullInstance();
end;

function TClassificacaoTributariaRepositoryStub.ObterTodasEAtual(
  const CClassTribAtual: string; TipoTributo: TipoTributoEnum): ClassificacoesTributariasEtd;
begin
  UnexpectedCall('ObterTodasEAtual');
  Result := nil;
end;

function TClassificacaoTributariaRepositoryStub.ObterClassificacaoCbsIbs(
  const CClassTrib: string; Data: TDate): ClassificacaoTributariaEtd;
begin
  UnexpectedCall('ObterClassificacaoCbsIbs');
  Result := nil;
end;

end.
