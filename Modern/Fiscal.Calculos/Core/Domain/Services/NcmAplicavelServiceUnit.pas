unit NcmAplicavelServiceUnit;

interface

uses
  ValidacaoOutputUnit,
  INcmAplicavelRepositoryUnit,
  TipoComunsUnit;

type

  INcmAplicavelService = interface
    ['{3763FAAB-F361-4D80-B144-9417881A4C8A}']
    function Validar(const Ncm: string; ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
    function CriticarNcmContraAnexo(const Ncm: string; ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
  end;

  NcmAplicavelService = class(TInterfacedObject, INcmAplicavelService)
  private
     FNcmAplicavelRepo: INcmAplicavelRepository;
     function Criticar(const Ncm: string; ClassificacaoId: Integer; Data: TDate;
       const Tributos: string; TemClassificacaoTributaria: Boolean): ValidacaoOutput;
  public
    constructor Create(NcmAplicavelRepo: INcmAplicavelRepository);

    function Validar(const Ncm: string; ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
    function CriticarNcmContraAnexo(const Ncm: string; ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
  end;

implementation

uses
  SysUtils, ValidacaoItemOutputUnit, CodigosErroValidacao;

{ NcmAplicavelService }

constructor NcmAplicavelService.Create(NcmAplicavelRepo: INcmAplicavelRepository);
begin
  FNcmAplicavelRepo := NcmAplicavelRepo;
end;

function NcmAplicavelService.Validar(
  const Ncm: string;
  ClassificacaoId: Integer;
  Data: TDate;
  Tributos: string
): ValidacaoOutput;
var
  possuiNcmCompleto, temClassificacaoTributaria: Boolean;
begin
  possuiNcmCompleto := Length(Trim(Ncm)) = 8;
  temClassificacaoTributaria := FNcmAplicavelRepo.ExistePorClassificacaoId(ClassificacaoId, Data);

  if temClassificacaoTributaria and not possuiNcmCompleto then
    Result.Add(ValidacaoItemOutput.Create(ECOD_NCM_COMPLETO_NECESSARIO))
  else if possuiNcmCompleto then
    Result := Criticar(Ncm, ClassificacaoId, Data, Tributos, temClassificacaoTributaria);
end;

function NcmAplicavelService.CriticarNcmContraAnexo(
  const Ncm: string;
  ClassificacaoId: Integer;
  Data: TDate;
  Tributos: string
): ValidacaoOutput;
begin
  Result := Criticar(Ncm, ClassificacaoId, Data, Tributos,
    FNcmAplicavelRepo.ExistePorClassificacaoId(ClassificacaoId, Data));
end;

// Tabela-verdade do anexo: rejeitar quando nao ha vinculo (A) ou quando a excecao (E)
// nao tem vinculo livre de excecao (S).
function NcmAplicavelService.Criticar(
  const Ncm: string;
  ClassificacaoId: Integer;
  Data: TDate;
  const Tributos: string;
  TemClassificacaoTributaria: Boolean
): ValidacaoOutput;
begin
  if not TemClassificacaoTributaria then
    Exit;

  if not FNcmAplicavelRepo.TemNcmAplicavel(Ncm, ClassificacaoId, Data) then
    Result.Add(ValidacaoItemOutput.CreateFmt(
      ECOD_NCM_NAO_VINC_CLASSIFICACAO, 'NCM %S - ClassificacaoId %d - %s', [Ncm, ClassificacaoId, Tributos]
    ))
  else if FNcmAplicavelRepo.TemExcecaoNcmAplicavel(Ncm, ClassificacaoId, Data) and
    not FNcmAplicavelRepo.TemNcmAplicavelSemExcecao(Ncm, ClassificacaoId, Data) then
    Result.Add(ValidacaoItemOutput.CreateFmt(
      ECOD_NCM_NAO_VINC_CLASSIFICACAO, 'NCM %S - ClassificacaoId %d - %s', [Ncm, ClassificacaoId, Tributos]
    ));
end;

end.
