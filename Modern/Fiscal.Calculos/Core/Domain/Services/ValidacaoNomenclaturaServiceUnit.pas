unit ValidacaoNomenclaturaServiceUnit;

interface

uses
  TipoComunsUnit,
  NomenclaturaResultEnumUnit,
  ModoValidacaoNomenclaturaEnumUnit,
  NomenclaturaServiceUnit,
  NcmAplicavelServiceUnit,
  NbsAplicavelServiceUnit;

type
  ValidacaoNomenclaturaService = class
  private
    FNomenclaturaService: NomenclaturaService;
    FNcmAplicavelService: INcmAplicavelService;
    FNbsAplicavelService: INbsAplicavelService;
    procedure ExigirNcm(
      const Sigla, CClassTrib, Ncm, Nbs, Tributos: string;
      ClassificacaoId: Integer; Data: TDate
    );
    procedure ExigirNbs(
      const Sigla, CClassTrib, Ncm, Nbs, Tributos: string;
      ClassificacaoId: Integer; Data: TDate
    );
    procedure ExigirNcmOuNbs(
      const Sigla, CClassTrib, Ncm, Nbs, Tributos: string;
      ClassificacaoId: Integer; Data: TDate
    );
    procedure ValidarSemExigencia(
      const Sigla, CClassTrib, Ncm, Nbs, Tributos: string;
      ClassificacaoId: Integer; Data: TDate; Modo: ModoValidacaoNomenclatura
    );
    procedure CriticarNcmContraAnexo(
      const Ncm, CClassTrib, Tributos: string;
      ClassificacaoId: Integer; Data: TDate
    );
    procedure CriticarNbsContraAnexo(
      const Nbs, CClassTrib, Tributos: string;
      ClassificacaoId: Integer; Data: TDate
    );
    procedure ValidarNcmAplicavel(
      const Ncm, CClassTrib, Tributos: string;
      ClassificacaoId: Integer; Data: TDate
    );
    procedure ValidarNbsAplicavel(
      const Nbs, CClassTrib, Tributos: string;
      ClassificacaoId: Integer; Data: TDate
    );
  public
    constructor Create(
      NomenclaturaService: NomenclaturaService;
      NcmAplicavelService: INcmAplicavelService;
      NbsAplicavelService: INbsAplicavelService
    );
    destructor Destroy; override;

    procedure Validar(
      const Sigla: string;
      ClassificacaoId: Integer;
      const CClassTrib, ANcm, ANbs, Tributos: string;
      Data: TDate;
      Modo: ModoValidacaoNomenclatura
    );
  end;

implementation

uses
  SysUtils,
  CodigosErroValidacao,
  EValidacaoRTCUnit,
  ValidacaoOutputUnit;

const
  MSG_NCM_COMPLETO = 'NCM completo não informado';
  MSG_NBS_COMPLETO = 'NBS completo não informado';

function EhTrioRigido(const SiglaNormalizada: string): Boolean;
begin
  Result := (SiglaNormalizada = 'NFE') or
    (SiglaNormalizada = 'NFCE') or
    (SiglaNormalizada = 'NFSE');
end;

function MensagemNaoPermitida(const Nomenclatura, CClassTrib, Sigla: string): string;
begin
  Result := Format(
    '%s não permitida para a Classificação Tributária de código %s no tipo de documento %s',
    [Nomenclatura, CClassTrib, Sigla]);
end;

function MensagemNcmNaoVinculada(const Ncm, CClassTrib, Tributos: string): string;
begin
  Result := Format(
    'NCM de código %s não vinculada à Classificação Tributária de código %s (%s)',
    [Ncm, CClassTrib, Tributos]);
end;

function MensagemNbsNaoVinculada(const Nbs, CClassTrib, Tributos: string): string;
begin
  Result := Format(
    'NBS de código %s não vinculada à Classificação Tributária de código %s (%s)',
    [Nbs, CClassTrib, Tributos]);
end;

{ ValidacaoNomenclaturaService }

constructor ValidacaoNomenclaturaService.Create(
  NomenclaturaService: NomenclaturaService;
  NcmAplicavelService: INcmAplicavelService;
  NbsAplicavelService: INbsAplicavelService
);
begin
  FNomenclaturaService := NomenclaturaService;
  FNcmAplicavelService := NcmAplicavelService;
  FNbsAplicavelService := NbsAplicavelService;
end;

destructor ValidacaoNomenclaturaService.Destroy;
begin
  FNomenclaturaService.Free();

  inherited;
end;

procedure ValidacaoNomenclaturaService.Validar(
  const Sigla: string;
  ClassificacaoId: Integer;
  const CClassTrib, ANcm, ANbs, Tributos: string;
  Data: TDate;
  Modo: ModoValidacaoNomenclatura
);
begin
  case FNomenclaturaService.DeterminarNomenclatura(Sigla, CClassTrib, Data) of
    NCM, EXCECAO_NCM:
      ExigirNcm(Sigla, CClassTrib, ANcm, ANbs, Tributos, ClassificacaoId, Data);
    NBS, EXCECAO_NBS:
      ExigirNbs(Sigla, CClassTrib, ANcm, ANbs, Tributos, ClassificacaoId, Data);
    MISTO:
      ExigirNcmOuNbs(Sigla, CClassTrib, ANcm, ANbs, Tributos, ClassificacaoId, Data);
    SEM:
      ValidarSemExigencia(Sigla, CClassTrib, ANcm, ANbs, Tributos, ClassificacaoId, Data, Modo);
  end;
end;

procedure ValidacaoNomenclaturaService.ExigirNcm(
  const Sigla, CClassTrib, Ncm, Nbs, Tributos: string;
  ClassificacaoId: Integer; Data: TDate
);
begin
  if Trim(Nbs) <> '' then
    raise EValidacaoRTC.Create(CODIGO_NOMENCLATURA_INCOMPATIVEL_TIPO_DFE, MensagemNaoPermitida('NBS', CClassTrib, Sigla));

  if Length(Trim(Ncm)) <> 8 then
    raise EValidacaoRTC.Create(MSG_NCM_COMPLETO);

  CriticarNcmContraAnexo(Ncm, CClassTrib, Tributos, ClassificacaoId, Data);
end;

procedure ValidacaoNomenclaturaService.ExigirNbs(
  const Sigla, CClassTrib, Ncm, Nbs, Tributos: string;
  ClassificacaoId: Integer; Data: TDate
);
begin
  if Trim(Ncm) <> '' then
    raise EValidacaoRTC.Create(CODIGO_NOMENCLATURA_INCOMPATIVEL_TIPO_DFE, MensagemNaoPermitida('NCM', CClassTrib, Sigla));

  if Length(Trim(Nbs)) <> 9 then
    raise EValidacaoRTC.Create(MSG_NBS_COMPLETO);

  CriticarNbsContraAnexo(Nbs, CClassTrib, Tributos, ClassificacaoId, Data);
end;

procedure ValidacaoNomenclaturaService.ExigirNcmOuNbs(
  const Sigla, CClassTrib, Ncm, Nbs, Tributos: string;
  ClassificacaoId: Integer; Data: TDate
);
begin
  if Trim(Ncm) <> '' then
  begin
    if Length(Trim(Ncm)) <> 8 then
      raise EValidacaoRTC.Create(MSG_NCM_COMPLETO);

    CriticarNcmContraAnexo(Ncm, CClassTrib, Tributos, ClassificacaoId, Data);
  end
  else if Trim(Nbs) <> '' then
  begin
    if Length(Trim(Nbs)) <> 9 then
      raise EValidacaoRTC.Create(MSG_NBS_COMPLETO);

    CriticarNbsContraAnexo(Nbs, CClassTrib, Tributos, ClassificacaoId, Data);
  end
  else
    raise EValidacaoRTC.Create(CODIGO_NOMENCLATURA_OBRIGATORIA_NAO_INFORMADA, Format(
      'A Classificação Tributária de código %s exige NCM ou NBS completo para o tipo de documento %s',
      [CClassTrib, Sigla]));
end;

procedure ValidacaoNomenclaturaService.ValidarSemExigencia(
  const Sigla, CClassTrib, Ncm, Nbs, Tributos: string;
  ClassificacaoId: Integer; Data: TDate; Modo: ModoValidacaoNomenclatura
);
var
  NcmInformado, NbsInformado: Boolean;
  SiglaNormalizada: string;
begin
  NcmInformado := Trim(Ncm) <> '';
  NbsInformado := Trim(Nbs) <> '';

  if not NcmInformado and not NbsInformado then
    Exit;

  SiglaNormalizada := NormalizarSigla(Sigla);

  if EhTrioRigido(SiglaNormalizada) then
  begin
    if SiglaNormalizada = 'NFSE' then
    begin
      if NcmInformado then
        raise EValidacaoRTC.Create(CODIGO_NOMENCLATURA_INCOMPATIVEL_TIPO_DFE, MensagemNaoPermitida('NCM', CClassTrib, Sigla));
    end
    else if NbsInformado then
      raise EValidacaoRTC.Create(CODIGO_NOMENCLATURA_INCOMPATIVEL_TIPO_DFE, MensagemNaoPermitida('NBS', CClassTrib, Sigla));

    Exit;
  end;

  if Modo = RIGIDO then
    raise EValidacaoRTC.Create(CODIGO_NOMENCLATURA_NAO_PERMITIDA_TIPO_DFE, Format(
      'NCM/NBS não permitido para a Classificação Tributária de código %s no tipo de documento %s',
      [CClassTrib, Sigla]));

  if NcmInformado then
    ValidarNcmAplicavel(Ncm, CClassTrib, Tributos, ClassificacaoId, Data)
  else
    ValidarNbsAplicavel(Nbs, CClassTrib, Tributos, ClassificacaoId, Data);
end;

procedure ValidacaoNomenclaturaService.CriticarNcmContraAnexo(
  const Ncm, CClassTrib, Tributos: string;
  ClassificacaoId: Integer; Data: TDate
);
var
  Validacoes: ValidacaoOutput;
begin
  Validacoes := FNcmAplicavelService.CriticarNcmContraAnexo(Ncm, ClassificacaoId, Data, Tributos);
  if not Validacoes.IsValid then
    raise EValidacaoRTC.Create(MensagemNcmNaoVinculada(Ncm, CClassTrib, Tributos));
end;

procedure ValidacaoNomenclaturaService.CriticarNbsContraAnexo(
  const Nbs, CClassTrib, Tributos: string;
  ClassificacaoId: Integer; Data: TDate
);
var
  Validacoes: ValidacaoOutput;
begin
  Validacoes := FNbsAplicavelService.CriticarNbsContraAnexo(Nbs, ClassificacaoId, Data, Tributos);
  if not Validacoes.IsValid then
    raise EValidacaoRTC.Create(MensagemNbsNaoVinculada(Nbs, CClassTrib, Tributos));
end;

procedure ValidacaoNomenclaturaService.ValidarNcmAplicavel(
  const Ncm, CClassTrib, Tributos: string;
  ClassificacaoId: Integer; Data: TDate
);
var
  Validacoes: ValidacaoOutput;
begin
  Validacoes := FNcmAplicavelService.Validar(Ncm, ClassificacaoId, Data, Tributos);

  if Validacoes.IsValid then
    Exit;

  if Validacoes.Validacoes[0].Codigo = ECOD_NCM_COMPLETO_NECESSARIO then
    raise EValidacaoRTC.Create(MSG_NCM_COMPLETO);

  raise EValidacaoRTC.Create(MensagemNcmNaoVinculada(Ncm, CClassTrib, Tributos));
end;

procedure ValidacaoNomenclaturaService.ValidarNbsAplicavel(
  const Nbs, CClassTrib, Tributos: string;
  ClassificacaoId: Integer; Data: TDate
);
var
  Validacoes: ValidacaoOutput;
begin
  Validacoes := FNbsAplicavelService.Validar(Nbs, ClassificacaoId, Data, Tributos);

  if Validacoes.IsValid then
    Exit;

  if Validacoes.Validacoes[0].Codigo = ECOD_NBS_COMPLETO_NECESSARIO then
    raise EValidacaoRTC.Create(MSG_NBS_COMPLETO);

  raise EValidacaoRTC.Create(MensagemNbsNaoVinculada(Nbs, CClassTrib, Tributos));
end;

end.
