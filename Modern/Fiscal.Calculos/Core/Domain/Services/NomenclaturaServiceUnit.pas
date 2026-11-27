unit NomenclaturaServiceUnit;

interface

uses
  SysUtils, TipoComunsUnit,
  NomenclaturaResultEnumUnit,
  IClassificacaoTributariaServiceUnit,
  INcmAplicavelRepositoryUnit,
  INbsAplicavelRepositoryUnit;

type
  /// <summary>
  ///   Java equivalente: NomenclaturaService
  /// </summary>
  NomenclaturaService = class(TInterfacedObject)
  private
    FClassificacaoTributariaService: IClassificacaoTributariaService;
    FNcmAplicavelRepo: INcmAplicavelRepository;
    FNbsAplicavelRepo: INbsAplicavelRepository;
    function SiglaDfeCompativel(const Sigla: string; ClassificacaoId: Integer; Data: TDate): Boolean;
  public
    constructor Create(
      ClassificacaoTributariaService: IClassificacaoTributariaService;
      NcmAplicavelRepository: INcmAplicavelRepository;
      NbsAplicavelRepository: INbsAplicavelRepository
    );

    function DeterminarNomenclatura(const Sigla: string; const CClassTrib: string; Data: TDate): NomenclaturaResultEnum;
  end;

implementation

uses
  ClassificacaoTributariaModelUnit;

const
  CLASSIFICACOES_EXCECAO: array[0..1] of string = ('200038', '515001');

function NormalizarSigla(const Sigla: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(Sigla) do
    case Sigla[I] of
      ' ', '-', '_', #9, #10, #13: ;
    else
      Result := Result + UpCase(Sigla[I]);
    end;
end;

function EhClassificacaoDeExcecao(const CClassTrib: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to Length(CLASSIFICACOES_EXCECAO) - 1 do
    if CClassTrib = CLASSIFICACOES_EXCECAO[I] then
    begin
      Result := True;
      Exit;
    end;
end;

function AceitaNcm(const SiglaNormalizada: string): Boolean;
begin
  Result := (SiglaNormalizada = 'NFE') or (SiglaNormalizada = 'NFCE');
end;

function AceitaNbs(const SiglaNormalizada: string): Boolean;
begin
  Result := SiglaNormalizada = 'NFSE';
end;

function TratarCasoExcecao(const SiglaNormalizada: string): NomenclaturaResultEnum;
begin
  if (SiglaNormalizada = 'NFE') or (SiglaNormalizada = 'NFCE') then
    Result := EXCECAO_NCM
  else if SiglaNormalizada = 'NFSE' then
    Result := EXCECAO_NBS
  else
    Result := SEM;
end;

function DeterminarResultado(const SiglaNormalizada, CClassTrib: string;
  NcmAplicavel, NbsAplicavel: Boolean): NomenclaturaResultEnum;
begin
  if EhClassificacaoDeExcecao(CClassTrib) then
  begin
    Result := TratarCasoExcecao(SiglaNormalizada);
    Exit;
  end;

  if AceitaNcm(SiglaNormalizada) and not AceitaNbs(SiglaNormalizada) then
  begin
    if NcmAplicavel then
      Result := NCM
    else
      Result := SEM;
    Exit;
  end;

  if AceitaNbs(SiglaNormalizada) then
  begin
    if NcmAplicavel and NbsAplicavel then
      Result := MISTO
    else if NcmAplicavel then
      Result := NCM
    else if NbsAplicavel then
      Result := NBS
    else
      Result := SEM;
    Exit;
  end;

  Result := SEM;
end;

{ NomenclaturaService }

constructor NomenclaturaService.Create(
  ClassificacaoTributariaService: IClassificacaoTributariaService;
  NcmAplicavelRepository: INcmAplicavelRepository;
  NbsAplicavelRepository: INbsAplicavelRepository
);
begin
  FClassificacaoTributariaService := ClassificacaoTributariaService;
  FNcmAplicavelRepo := NcmAplicavelRepository;
  FNbsAplicavelRepo := NbsAplicavelRepository;
end;

function NomenclaturaService.DeterminarNomenclatura(
  const Sigla: string;
  const CClassTrib: string;
  Data: TDate
): NomenclaturaResultEnum;
var
  classificacao: ClassificacaoTributariaModel;
  siglaNormalizada: string;
  ncmAplicavel, nbsAplicavel: Boolean;
begin
  classificacao := FClassificacaoTributariaService.ObterClassificacaoTributariaCbsIbs(CClassTrib, Data);
  if classificacao.IsNull then
  begin
    Result := SEM;
    Exit;
  end;

  siglaNormalizada := NormalizarSigla(Sigla);

  if not SiglaDfeCompativel(siglaNormalizada, classificacao.Id, Data) then
  begin
    Result := SEM;
    Exit;
  end;

  ncmAplicavel := FNcmAplicavelRepo.ExistePorClassificacaoId(classificacao.Id, Data);
  nbsAplicavel := FNbsAplicavelRepo.ExistePorClassificacaoId(classificacao.Id, Data);

  Result := DeterminarResultado(siglaNormalizada, CClassTrib, ncmAplicavel, nbsAplicavel);
end;

function NomenclaturaService.SiglaDfeCompativel(
  const Sigla: string;
  ClassificacaoId: Integer;
  Data: TDate
): Boolean;
begin
  // I13: siglaDfeCompativel - validar o vinculo vigente cClassTrib x TipoDfe.
  Result := True;
end;

end.
