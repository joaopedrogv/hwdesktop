unit NomenclaturaServiceUnit;

interface

uses
  SysUtils, TipoComunsUnit,
  NomenclaturaResultEnumUnit,
  IClassificacaoTributariaServiceUnit,
  INcmAplicavelRepositoryUnit,
  INbsAplicavelRepositoryUnit,
  ITipoDfeClassificacaoRepositoryUnit;

type
  /// <summary>
  ///   Java equivalente: NomenclaturaService
  /// </summary>
  NomenclaturaService = class(TInterfacedObject)
  private
    FClassificacaoTributariaService: IClassificacaoTributariaService;
    FNcmAplicavelRepo: INcmAplicavelRepository;
    FNbsAplicavelRepo: INbsAplicavelRepository;
    FTipoDfeClassificacaoRepo: ITipoDfeClassificacaoRepository;
    function SiglaDfeCompativel(const Sigla: string; ClassificacaoId: Integer; Data: TDate): Boolean;
  public
    constructor Create(
      ClassificacaoTributariaService: IClassificacaoTributariaService;
      NcmAplicavelRepository: INcmAplicavelRepository;
      NbsAplicavelRepository: INbsAplicavelRepository;
      TipoDfeClassificacaoRepository: ITipoDfeClassificacaoRepository
    );

    function DeterminarNomenclatura(const Sigla: string; const CClassTrib: string; Data: TDate): NomenclaturaResultEnum;
  end;

function NormalizarSigla(const Sigla: string): string;

implementation

uses
  ClassificacaoTributariaModelUnit,
  TipoDfeClassificacaoEtdUnit;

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
  NbsAplicavelRepository: INbsAplicavelRepository;
  TipoDfeClassificacaoRepository: ITipoDfeClassificacaoRepository
);
begin
  FClassificacaoTributariaService := ClassificacaoTributariaService;
  FNcmAplicavelRepo := NcmAplicavelRepository;
  FNbsAplicavelRepo := NbsAplicavelRepository;
  FTipoDfeClassificacaoRepo := TipoDfeClassificacaoRepository;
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
var
  Vinculos: TipoDfeClassificacaoEtdList;
  SiglaNormalizada: string;
  I: Integer;
begin
  Result := False;
  SiglaNormalizada := NormalizarSigla(Sigla);

  Vinculos := FTipoDfeClassificacaoRepo.Buscar(ClassificacaoId, Data);
  try
    for I := 0 to Vinculos.Count - 1 do
      if NormalizarSigla(TipoDfeClassificacaoEtd(Vinculos.Items[I]).TipoDfe.Sigla) = SiglaNormalizada then
      begin
        Result := True;
        Exit;
      end;
  finally
    Vinculos.Free();
  end;
end;

end.
