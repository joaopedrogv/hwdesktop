unit NbsAplicavelServiceUnit;

interface

uses
  ValidacaoOutputUnit,
  INbsAplicavelRepositoryUnit,
  TipoComunsUnit;

type

  INbsAplicavelService = interface
    ['{DE57C39A-E41C-4D13-B993-8E6EEA981CB0}']
    function Validar(const Nbs: string; ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
    function CriticarNbsContraAnexo(const Nbs: string; ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
  end;

  /// <summary>
  ///   Java equivalente: NbsAplicavelService
  /// </summary>
  NbsAplicavelService = class(TInterfacedObject, INbsAplicavelService)
  private
     FNbsAplicavelRepo: INbsAplicavelRepository;
     function Criticar(const Nbs: string; ClassificacaoId: Integer; Data: TDate;
       const Tributos: string; TemClassificacaoTributaria: Boolean): ValidacaoOutput;
  public
    constructor Create(NbsAplicavelRepo: INbsAplicavelRepository);

    /// <summary>
    ///   Metodo Java equivalente: validarNbsAplicavel.
    /// </summary>
    function Validar(const Nbs: string; ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
    function CriticarNbsContraAnexo(const Nbs: string; ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
  end;

implementation

uses
  SysUtils, ValidacaoItemOutputUnit, CodigosErroValidacao;

{ NbsAplicavelService }

constructor NbsAplicavelService.Create(NbsAplicavelRepo: INbsAplicavelRepository);
begin
  FNbsAplicavelRepo := NbsAplicavelRepo;
end;

function NbsAplicavelService.Validar(
  const Nbs: string;
  ClassificacaoId: Integer;
  Data: TDate;
  const Tributos: string
): ValidacaoOutput;
var
  possuiNbsCompleto, temClassificacaoTributaria: Boolean;
begin
  possuiNbsCompleto := Length(Trim(Nbs)) = 9;
  temClassificacaoTributaria := FNbsAplicavelRepo.ExistePorClassificacaoId(ClassificacaoId, Data);

  if temClassificacaoTributaria and not possuiNbsCompleto then
    Result.Add(ValidacaoItemOutput.Create(ECOD_NBS_COMPLETO_NECESSARIO))
  else if possuiNbsCompleto then
    Result := Criticar(Nbs, ClassificacaoId, Data, Tributos, temClassificacaoTributaria);
end;

function NbsAplicavelService.CriticarNbsContraAnexo(
  const Nbs: string;
  ClassificacaoId: Integer;
  Data: TDate;
  const Tributos: string
): ValidacaoOutput;
begin
  Result := Criticar(Nbs, ClassificacaoId, Data, Tributos,
    FNbsAplicavelRepo.ExistePorClassificacaoId(ClassificacaoId, Data));
end;

// Tabela-verdade do anexo: rejeitar quando nao ha vinculo (A) ou quando a excecao (E)
// nao tem vinculo livre de excecao (S).
function NbsAplicavelService.Criticar(
  const Nbs: string;
  ClassificacaoId: Integer;
  Data: TDate;
  const Tributos: string;
  TemClassificacaoTributaria: Boolean
): ValidacaoOutput;
begin
  if not TemClassificacaoTributaria then
    Exit;

  if not FNbsAplicavelRepo.TemNbsAplicavel(Nbs, ClassificacaoId, Data) then
    Result.Add(ValidacaoItemOutput.CreateFmt(
      ECOD_NBS_NAO_VINC_CLASSIFICACAO, 'NBS %S - ClassificacaoId %d - %s', [Nbs, ClassificacaoId, Tributos]
    ))
  else if FNbsAplicavelRepo.TemExcecaoNbsAplicavel(Nbs, ClassificacaoId, Data) and
    not FNbsAplicavelRepo.TemNbsAplicavelSemExcecao(Nbs, ClassificacaoId, Data) then
    Result.Add(ValidacaoItemOutput.CreateFmt(
      ECOD_NBS_NAO_VINC_CLASSIFICACAO, 'NBS %S - ClassificacaoId %d - %s', [Nbs, ClassificacaoId, Tributos]
    ));
end;

end.
