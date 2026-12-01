unit Teste_NcmNbsAplicavelService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  INcmAplicavelRepositoryUnit,
  INbsAplicavelRepositoryUnit,
  NcmAplicavelEtdUnit,
  NbsAplicavelEtdUnit,
  NbsEtdUnit,
  TipoComunsUnit;

type
  TFakeNcmAplicavelRepository = class(INcmAplicavelRepository)
  private
    FExistePorClassificacaoId: Boolean;
    FTemNcmAplicavel: Boolean;
    FTemExcecaoNcmAplicavel: Boolean;
    FTemNcmAplicavelSemExcecao: Boolean;
  public
    constructor Create(
      AExistePorClassificacaoId: Boolean;
      ATemNcmAplicavel: Boolean;
      ATemExcecaoNcmAplicavel: Boolean;
      ATemNcmAplicavelSemExcecao: Boolean
    ); reintroduce;

    function ObterPorNcmeClassificacaoId(NCM: string; ClassificacaoId: Integer; Data: TDate): NcmsAplicaveisEtd; override;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean; override;
    function TemNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean; override;
    function TemExcecaoNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean; override;
    function TemNcmAplicavelSemExcecao(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean; override;
  end;

  TFakeNbsAplicavelRepository = class(INbsAplicavelRepository)
  private
    FExistePorClassificacaoId: Boolean;
    FTemNbsAplicavel: Boolean;
    FTemExcecaoNbsAplicavel: Boolean;
    FTemNbsAplicavelSemExcecao: Boolean;
  public
    constructor Create(
      AExistePorClassificacaoId: Boolean;
      ATemNbsAplicavel: Boolean;
      ATemExcecaoNbsAplicavel: Boolean;
      ATemNbsAplicavelSemExcecao: Boolean
    ); reintroduce;

    function ObterPorNbseClassificacaoId(NCM: string; ClassificacaoId: Integer; Data: TDate): NbssAplicaveisEtd; override;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean; override;
    function TemNbsAplicavel(const Nbs: string; ClassificacaoId: Integer; Data: TDate): Boolean; override;
    function TemExcecaoNbsAplicavel(const Nbs: string; ClassificacaoId: Integer; Data: TDate): Boolean; override;
    function TemNbsAplicavelSemExcecao(const Nbs: string; ClassificacaoId: Integer; Data: TDate): Boolean; override;
  end;

  [TestFixture]
  TTeste_NcmNbsAplicavelService = class
  public
    [Test]
    procedure teste_Ncm_MatrizTabelaVerdade;

    [Test]
    procedure teste_Nbs_MatrizTabelaVerdade;

    [Test]
    procedure teste_Ncm_IncompletoComClassificacao_ECodigoCompleto;

    [Test]
    procedure teste_Nbs_IncompletoComClassificacao_ECodigoCompleto;

    [Test]
    procedure teste_Ncm_SemClassificacao_Aceita;

    [Test]
    procedure teste_Nbs_SemClassificacao_Aceita;
  end;

implementation

uses
  NcmAplicavelServiceUnit,
  NbsAplicavelServiceUnit,
  ValidacaoOutputUnit,
  ValidacaoItemOutputUnit,
  CodigosErroValidacao;

const
  NCM_COMPLETO = '24021000';
  NCM_INCOMPLETO = '2402100';
  NBS_COMPLETO = '114052200';
  NBS_INCOMPLETO = '11405220';
  CLASSIFICACAO_ID = 200002;
  TRIBUTOS = 'CBS e IBS';

type
  TCombinacao = record
    A: Boolean;
    E: Boolean;
    S: Boolean;
    Rejeita: Boolean;
  end;

const
  // Regra v0073: rejeitar quando !A ou (E e !S).
  COMBINACOES: array[0..7] of TCombinacao = (
    (A: False; E: False; S: False; Rejeita: True),
    (A: False; E: False; S: True;  Rejeita: True),
    (A: False; E: True;  S: False; Rejeita: True),
    (A: False; E: True;  S: True;  Rejeita: True),
    (A: True;  E: False; S: False; Rejeita: False),
    (A: True;  E: False; S: True;  Rejeita: False),
    (A: True;  E: True;  S: False; Rejeita: True),
    (A: True;  E: True;  S: True;  Rejeita: False)
  );

function CriarData: TDate;
begin
  Result := EncodeDate(2026, 1, 1);
end;

function ContarCodigo(const V: ValidacaoOutput; Codigo: Integer): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := Low(V.Validacoes) to High(V.Validacoes) do
    if V.Validacoes[I].Codigo = Codigo then
      Inc(Result);
end;

{ TFakeNcmAplicavelRepository }

constructor TFakeNcmAplicavelRepository.Create(AExistePorClassificacaoId,
  ATemNcmAplicavel, ATemExcecaoNcmAplicavel, ATemNcmAplicavelSemExcecao: Boolean);
begin
  inherited Create(nil);
  FExistePorClassificacaoId := AExistePorClassificacaoId;
  FTemNcmAplicavel := ATemNcmAplicavel;
  FTemExcecaoNcmAplicavel := ATemExcecaoNcmAplicavel;
  FTemNcmAplicavelSemExcecao := ATemNcmAplicavelSemExcecao;
end;

function TFakeNcmAplicavelRepository.ObterPorNcmeClassificacaoId(NCM: string;
  ClassificacaoId: Integer; Data: TDate): NcmsAplicaveisEtd;
begin
  Result := nil;
end;

function TFakeNcmAplicavelRepository.ExistePorClassificacaoId(ClassificacaoId: Integer;
  Data: TDate): Boolean;
begin
  Result := FExistePorClassificacaoId;
end;

function TFakeNcmAplicavelRepository.TemNcmAplicavel(const Ncm: string;
  ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := FTemNcmAplicavel;
end;

function TFakeNcmAplicavelRepository.TemExcecaoNcmAplicavel(const Ncm: string;
  ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := FTemExcecaoNcmAplicavel;
end;

function TFakeNcmAplicavelRepository.TemNcmAplicavelSemExcecao(const Ncm: string;
  ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := FTemNcmAplicavelSemExcecao;
end;

{ TFakeNbsAplicavelRepository }

constructor TFakeNbsAplicavelRepository.Create(AExistePorClassificacaoId,
  ATemNbsAplicavel, ATemExcecaoNbsAplicavel, ATemNbsAplicavelSemExcecao: Boolean);
begin
  inherited Create(nil);
  FExistePorClassificacaoId := AExistePorClassificacaoId;
  FTemNbsAplicavel := ATemNbsAplicavel;
  FTemExcecaoNbsAplicavel := ATemExcecaoNbsAplicavel;
  FTemNbsAplicavelSemExcecao := ATemNbsAplicavelSemExcecao;
end;

function TFakeNbsAplicavelRepository.ObterPorNbseClassificacaoId(NCM: string;
  ClassificacaoId: Integer; Data: TDate): NbssAplicaveisEtd;
begin
  Result := nil;
end;

function TFakeNbsAplicavelRepository.ExistePorClassificacaoId(ClassificacaoId: Integer;
  Data: TDate): Boolean;
begin
  Result := FExistePorClassificacaoId;
end;

function TFakeNbsAplicavelRepository.TemNbsAplicavel(const Nbs: string;
  ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := FTemNbsAplicavel;
end;

function TFakeNbsAplicavelRepository.TemExcecaoNbsAplicavel(const Nbs: string;
  ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := FTemExcecaoNbsAplicavel;
end;

function TFakeNbsAplicavelRepository.TemNbsAplicavelSemExcecao(const Nbs: string;
  ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := FTemNbsAplicavelSemExcecao;
end;

{ TTeste_NcmNbsAplicavelService }

procedure TTeste_NcmNbsAplicavelService.teste_Ncm_MatrizTabelaVerdade;
var
  I: Integer;
  Combinacao: TCombinacao;
  Repo: TFakeNcmAplicavelRepository;
  Service: INcmAplicavelService;
  Output: ValidacaoOutput;
begin
  for I := Low(COMBINACOES) to High(COMBINACOES) do
  begin
    Combinacao := COMBINACOES[I];
    Repo := TFakeNcmAplicavelRepository.Create(True, Combinacao.A, Combinacao.E, Combinacao.S);
    try
      Service := NcmAplicavelService.Create(Repo);
      try
        Output := Service.Validar(NCM_COMPLETO, CLASSIFICACAO_ID, CriarData, TRIBUTOS);
        if Combinacao.Rejeita then
        begin
          Assert.AreEqual(1, ContarCodigo(Output, ECOD_NCM_NAO_VINC_CLASSIFICACAO),
            Format('NCM A=%s E=%s S=%s deve rejeitar', [BoolToStr(Combinacao.A, True),
              BoolToStr(Combinacao.E, True), BoolToStr(Combinacao.S, True)]));
        end
        else
          Assert.AreEqual(0, ContarCodigo(Output, ECOD_NCM_NAO_VINC_CLASSIFICACAO),
            Format('NCM A=%s E=%s S=%s deve aceitar', [BoolToStr(Combinacao.A, True),
              BoolToStr(Combinacao.E, True), BoolToStr(Combinacao.S, True)]));
        Output := ValidacaoOutput.Create();
      finally
        Service := nil;
      end;
    finally
      Repo.Free;
    end;
  end;
end;

procedure TTeste_NcmNbsAplicavelService.teste_Nbs_MatrizTabelaVerdade;
var
  I: Integer;
  Combinacao: TCombinacao;
  Repo: TFakeNbsAplicavelRepository;
  Service: NbsAplicavelService;
  Output: ValidacaoOutput;
begin
  for I := Low(COMBINACOES) to High(COMBINACOES) do
  begin
    Combinacao := COMBINACOES[I];
    Repo := TFakeNbsAplicavelRepository.Create(True, Combinacao.A, Combinacao.E, Combinacao.S);
    try
      Service := NbsAplicavelService.Create(Repo);
      try
        Output := Service.Validar(NBS_COMPLETO, CLASSIFICACAO_ID, CriarData, TRIBUTOS);
        if Combinacao.Rejeita then
        begin
          Assert.AreEqual(1, ContarCodigo(Output, ECOD_NBS_NAO_VINC_CLASSIFICACAO),
            Format('NBS A=%s E=%s S=%s deve rejeitar', [BoolToStr(Combinacao.A, True),
              BoolToStr(Combinacao.E, True), BoolToStr(Combinacao.S, True)]));
        end
        else
          Assert.AreEqual(0, ContarCodigo(Output, ECOD_NBS_NAO_VINC_CLASSIFICACAO),
            Format('NBS A=%s E=%s S=%s deve aceitar', [BoolToStr(Combinacao.A, True),
              BoolToStr(Combinacao.E, True), BoolToStr(Combinacao.S, True)]));
      finally
        Service.Free;
      end;
    finally
      Repo.Free;
    end;
  end;
end;

procedure TTeste_NcmNbsAplicavelService.teste_Ncm_IncompletoComClassificacao_ECodigoCompleto;
var
  Repo: TFakeNcmAplicavelRepository;
  Service: NcmAplicavelService;
  Output: ValidacaoOutput;
begin
  Repo := TFakeNcmAplicavelRepository.Create(True, True, False, True);
  try
    Service := NcmAplicavelService.Create(Repo);
    try
      Output := Service.Validar(NCM_INCOMPLETO, CLASSIFICACAO_ID, CriarData, TRIBUTOS);
      Assert.AreEqual(1, ContarCodigo(Output, ECOD_NCM_COMPLETO_NECESSARIO));
    finally
      Service.Free;
    end;
  finally
    Repo.Free;
  end;
end;

procedure TTeste_NcmNbsAplicavelService.teste_Nbs_IncompletoComClassificacao_ECodigoCompleto;
var
  Repo: TFakeNbsAplicavelRepository;
  Service: NbsAplicavelService;
  Output: ValidacaoOutput;
begin
  Repo := TFakeNbsAplicavelRepository.Create(True, True, False, True);
  try
    Service := NbsAplicavelService.Create(Repo);
    try
      Output := Service.Validar(NBS_INCOMPLETO, CLASSIFICACAO_ID, CriarData, TRIBUTOS);
      Assert.AreEqual(1, ContarCodigo(Output, ECOD_NBS_COMPLETO_NECESSARIO));
    finally
      Service.Free;
    end;
  finally
    Repo.Free;
  end;
end;

procedure TTeste_NcmNbsAplicavelService.teste_Ncm_SemClassificacao_Aceita;
var
  Repo: TFakeNcmAplicavelRepository;
  Service: NcmAplicavelService;
  Output: ValidacaoOutput;
begin
  Repo := TFakeNcmAplicavelRepository.Create(False, False, False, False);
  try
    Service := NcmAplicavelService.Create(Repo);
    try
      Output := Service.Validar(NCM_COMPLETO, CLASSIFICACAO_ID, CriarData, TRIBUTOS);
      Assert.IsTrue(Output.IsValid(), 'classificacao sem anexo aceita o NCM sem critica');
    finally
      Service.Free;
    end;
  finally
    Repo.Free;
  end;
end;

procedure TTeste_NcmNbsAplicavelService.teste_Nbs_SemClassificacao_Aceita;
var
  Repo: TFakeNbsAplicavelRepository;
  Service: NbsAplicavelService;
  Output: ValidacaoOutput;
begin
  Repo := TFakeNbsAplicavelRepository.Create(False, False, False, False);
  try
    Service := NbsAplicavelService.Create(Repo);
    try
      Output := Service.Validar(NBS_COMPLETO, CLASSIFICACAO_ID, CriarData, TRIBUTOS);
      Assert.IsTrue(Output.IsValid(), 'classificacao sem anexo aceita a NBS sem critica');
    finally
      Service.Free;
    end;
  finally
    Repo.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_NcmNbsAplicavelService);

end.
