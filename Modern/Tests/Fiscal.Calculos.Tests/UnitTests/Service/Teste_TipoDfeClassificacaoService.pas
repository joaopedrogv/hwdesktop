unit Teste_TipoDfeClassificacaoService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  TipoComunsUnit,
  TipoDfeEtdUnit,
  TipoDfeClassificacaoEtdUnit,
  ITipoDfeClassificacaoRepositoryUnit,
  TipoDfeClassificacaoServiceUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  EValidacaoRTCUnit;

const
  MSG_NAO_VINCULADA =
    'Classificação Tributária de código 200002 não vinculada ao tipo de documento fiscal (tpDoc) 55 (CBS e IBS)';

type
  TFakeTipoDfeClassificacaoRepository = class(ITipoDfeClassificacaoRepository)
  private
    FIdsTipoDfe: array of Integer;
    FChamadas: Integer;
  public
    constructor Create(const AIdsTipoDfe: array of Integer); reintroduce;
    function Buscar(ClassificacaoId: Integer; Data: TDate): TipoDfeClassificacaoEtdList; override;
    property Chamadas: Integer read FChamadas;
  end;

  [TestFixture]
  TTeste_TipoDfeClassificacaoService = class
  public
    [Test]
    procedure teste_VinculoVigente_NaoLanca;

    [Test]
    procedure teste_NadaVigente_LancaMensagemOficial;

    [Test]
    procedure teste_SemVinculo_LancaMensagemOficial;

    [Test]
    procedure teste_TipoDfeNulo_NaoValidaNemConsulta;

    [Test]
    procedure teste_Buscar_DevolveVinculosVigentes;
  end;

implementation

function CriarData: TDate;
begin
  Result := EncodeDate(2026, 1, 1);
end;

function CriarTipoDfe(AId: Integer): TipoDfeEtd;
begin
  Result := TipoDfeEtd.CreateEtd(
    AId,
    IntegerNullable.Create(55),
    'NFe',
    'Nota Fiscal Eletronica',
    EncodeDate(2020, 1, 1),
    DateNullable.NullInstance(),
    False,
    True
  );
end;

{ TFakeTipoDfeClassificacaoRepository }

constructor TFakeTipoDfeClassificacaoRepository.Create(const AIdsTipoDfe: array of Integer);
var
  I: Integer;
begin
  inherited Create(nil);
  SetLength(FIdsTipoDfe, Length(AIdsTipoDfe));
  for I := 0 to High(AIdsTipoDfe) do
    FIdsTipoDfe[I] := AIdsTipoDfe[I];
end;

function TFakeTipoDfeClassificacaoRepository.Buscar(
  ClassificacaoId: Integer;
  Data: TDate
): TipoDfeClassificacaoEtdList;
var
  I: Integer;
  TipoDfe: TipoDfeEtd;
begin
  Inc(FChamadas);
  Result := TipoDfeClassificacaoEtdList.Create();

  for I := 0 to High(FIdsTipoDfe) do
  begin
    TipoDfe := CriarTipoDfe(FIdsTipoDfe[I]);
    Result.Add(TipoDfeClassificacaoEtd.CreateEtd(
      I + 1,
      ClassificacaoId,
      TipoDfe.Id,
      EncodeDate(2020, 1, 1),
      DateNullable.NullInstance(),
      TipoDfe
    ));
  end;
end;

{ TTeste_TipoDfeClassificacaoService }

procedure TTeste_TipoDfeClassificacaoService.teste_VinculoVigente_NaoLanca;
var
  Repositorio: TFakeTipoDfeClassificacaoRepository;
  Servico: TipoDfeClassificacaoService;
begin
  Repositorio := TFakeTipoDfeClassificacaoRepository.Create([1]);
  Servico := TipoDfeClassificacaoService.Create(Repositorio);
  try
    Servico.ValidarVinculo(CriarTipoDfe(1), 200002, '200002', 'CBS e IBS', CriarData);

    Assert.AreEqual(1, Repositorio.Chamadas);
  finally
    Servico.Free();
    Repositorio.Free();
  end;
end;

procedure TTeste_TipoDfeClassificacaoService.teste_NadaVigente_LancaMensagemOficial;
var
  Repositorio: TFakeTipoDfeClassificacaoRepository;
  Servico: TipoDfeClassificacaoService;
  Mensagem: string;
begin
  Repositorio := TFakeTipoDfeClassificacaoRepository.Create([]);
  Servico := TipoDfeClassificacaoService.Create(Repositorio);
  try
    Mensagem := '';
    try
      Servico.ValidarVinculo(CriarTipoDfe(1), 200002, '200002', 'CBS e IBS', CriarData);
      Assert.Fail('vinculo fora de vigencia deveria lancar EValidacaoRTC');
    except
      on E: EValidacaoRTC do
        Mensagem := E.Message;
    end;

    Assert.AreEqual(MSG_NAO_VINCULADA, Mensagem);
  finally
    Servico.Free();
    Repositorio.Free();
  end;
end;

procedure TTeste_TipoDfeClassificacaoService.teste_SemVinculo_LancaMensagemOficial;
var
  Repositorio: TFakeTipoDfeClassificacaoRepository;
  Servico: TipoDfeClassificacaoService;
  Mensagem: string;
begin
  Repositorio := TFakeTipoDfeClassificacaoRepository.Create([2]);
  Servico := TipoDfeClassificacaoService.Create(Repositorio);
  try
    Mensagem := '';
    try
      Servico.ValidarVinculo(CriarTipoDfe(1), 200002, '200002', 'CBS e IBS', CriarData);
      Assert.Fail('classificacao sem vinculo deveria lancar EValidacaoRTC');
    except
      on E: EValidacaoRTC do
        Mensagem := E.Message;
    end;

    Assert.AreEqual(MSG_NAO_VINCULADA, Mensagem);
  finally
    Servico.Free();
    Repositorio.Free();
  end;
end;

procedure TTeste_TipoDfeClassificacaoService.teste_TipoDfeNulo_NaoValidaNemConsulta;
var
  Repositorio: TFakeTipoDfeClassificacaoRepository;
  Servico: TipoDfeClassificacaoService;
begin
  Repositorio := TFakeTipoDfeClassificacaoRepository.Create([1]);
  Servico := TipoDfeClassificacaoService.Create(Repositorio);
  try
    Servico.ValidarVinculo(TipoDfeEtd.NullInstance(), 200002, '200002', 'CBS e IBS', CriarData);

    Assert.AreEqual(0, Repositorio.Chamadas);
  finally
    Servico.Free();
    Repositorio.Free();
  end;
end;

procedure TTeste_TipoDfeClassificacaoService.teste_Buscar_DevolveVinculosVigentes;
var
  Repositorio: TFakeTipoDfeClassificacaoRepository;
  Servico: TipoDfeClassificacaoService;
  Vinculos: TipoDfeClassificacaoEtdList;
begin
  Repositorio := TFakeTipoDfeClassificacaoRepository.Create([1, 2]);
  Servico := TipoDfeClassificacaoService.Create(Repositorio);
  try
    Vinculos := Servico.Buscar(200002, CriarData);
    try
      Assert.AreEqual(2, Vinculos.Count);
      Assert.AreEqual(1, TipoDfeClassificacaoEtd(Vinculos.Items[0]).TipoDfe.Id);
      Assert.AreEqual(2, TipoDfeClassificacaoEtd(Vinculos.Items[1]).TipoDfe.Id);
    finally
      Vinculos.Free();
    end;
  finally
    Servico.Free();
    Repositorio.Free();
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_TipoDfeClassificacaoService);

end.
