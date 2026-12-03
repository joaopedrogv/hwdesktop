unit LinhaAliquotasSimplesModelUnit;

interface

uses
  TipoComunsUnit,
  BooleanNullableUnit,
  RegimeSimplesTypesUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit;

type
  SituacaoLinhaAliquotasSimples = (slaErro, slaNaoSeAplica, slaAusente, slaEncontrada);

  LinhaAliquotasSimplesModel = class
  private
    FSituacao: SituacaoLinhaAliquotasSimples;
    FEmpresaId: Integer;
    FDataFiscal: TDate;
    FPeriodo: string;
    FRegime: RegimeApuracaoSimples;
    FFatorR: BooleanNullable;
    FImpedimentoSublimite: Boolean;
    FAnexoI: ParAliquotasSimples;
    FAnexoII: ParAliquotasSimples;
    FAnexoIII: ParAliquotasSimples;
    FAnexoIIISemRedistribuicao: ParAliquotasSimples;
    FAnexoIV: ParAliquotasSimples;
    FAnexoIVSemRedistribuicao: ParAliquotasSimples;
    FAnexoV: ParAliquotasSimples;
    FAnexoVSemRedistribuicao: ParAliquotasSimples;
    FAnexosInformados: TArrayString;
    FAvisos: TArrayString;
    FMensagem: string;
    constructor Create;
  public
    class function CriarErro(AEmpresaId: Integer; ADataFiscal: TDate;
      const AMensagem: string): LinhaAliquotasSimplesModel; static;
    class function CriarNaoSeAplica(AEmpresaId: Integer; ADataFiscal: TDate;
      ARegime: RegimeApuracaoSimples; const AMensagem: string): LinhaAliquotasSimplesModel; static;
    class function CriarAusente(AEmpresaId: Integer; ADataFiscal: TDate;
      ARegime: RegimeApuracaoSimples; const APeriodo, AMensagem: string): LinhaAliquotasSimplesModel; static;
    class function CriarEncontrada(AEmpresaId: Integer; ADataFiscal: TDate;
      const AAliquotas: AliquotasEfetivasSimplesEtd; ARegime: RegimeApuracaoSimples;
      const AAvisos: TArrayString): LinhaAliquotasSimplesModel; static;

    property Situacao: SituacaoLinhaAliquotasSimples read FSituacao;
    property EmpresaId: Integer read FEmpresaId;
    property DataFiscal: TDate read FDataFiscal;
    property Periodo: string read FPeriodo;
    property Regime: RegimeApuracaoSimples read FRegime;
    property FatorR: BooleanNullable read FFatorR;
    property ImpedimentoSublimite: Boolean read FImpedimentoSublimite;
    property AnexoI: ParAliquotasSimples read FAnexoI;
    property AnexoII: ParAliquotasSimples read FAnexoII;
    property AnexoIII: ParAliquotasSimples read FAnexoIII;
    property AnexoIIISemRedistribuicao: ParAliquotasSimples read FAnexoIIISemRedistribuicao;
    property AnexoIV: ParAliquotasSimples read FAnexoIV;
    property AnexoIVSemRedistribuicao: ParAliquotasSimples read FAnexoIVSemRedistribuicao;
    property AnexoV: ParAliquotasSimples read FAnexoV;
    property AnexoVSemRedistribuicao: ParAliquotasSimples read FAnexoVSemRedistribuicao;
    property AnexosInformados: TArrayString read FAnexosInformados;
    property Avisos: TArrayString read FAvisos;
    property Mensagem: string read FMensagem;
  end;

implementation

procedure AdicionarAnexo(var AAnexos: TArrayString; const ANome: string; const APar: ParAliquotasSimples);
begin
  if APar.TemValor then
  begin
    SetLength(AAnexos, Length(AAnexos) + 1);
    AAnexos[High(AAnexos)] := ANome;
  end;
end;

function AnexosComValor(const AAliquotas: AliquotasEfetivasSimplesEtd): TArrayString;
begin
  SetLength(Result, 0);
  AdicionarAnexo(Result, 'AnexoI', AAliquotas.AnexoI);
  AdicionarAnexo(Result, 'AnexoII', AAliquotas.AnexoII);
  AdicionarAnexo(Result, 'AnexoIII', AAliquotas.AnexoIII);
  AdicionarAnexo(Result, 'AnexoIV', AAliquotas.AnexoIV);
  AdicionarAnexo(Result, 'AnexoV', AAliquotas.AnexoV);
end;

procedure InicializarVazia(const AModel: LinhaAliquotasSimplesModel);
begin
  AModel.FFatorR := BooleanNullable.NullInstance();
  AModel.FImpedimentoSublimite := False;
  AModel.FAnexoI := ParAliquotasSimples.Vazio();
  AModel.FAnexoII := ParAliquotasSimples.Vazio();
  AModel.FAnexoIII := ParAliquotasSimples.Vazio();
  AModel.FAnexoIIISemRedistribuicao := ParAliquotasSimples.Vazio();
  AModel.FAnexoIV := ParAliquotasSimples.Vazio();
  AModel.FAnexoIVSemRedistribuicao := ParAliquotasSimples.Vazio();
  AModel.FAnexoV := ParAliquotasSimples.Vazio();
  AModel.FAnexoVSemRedistribuicao := ParAliquotasSimples.Vazio();
  SetLength(AModel.FAnexosInformados, 0);
  SetLength(AModel.FAvisos, 0);
  AModel.FMensagem := '';
end;

{ LinhaAliquotasSimplesModel }

constructor LinhaAliquotasSimplesModel.Create;
begin
  InicializarVazia(Self);
end;

class function LinhaAliquotasSimplesModel.CriarErro(AEmpresaId: Integer; ADataFiscal: TDate;
  const AMensagem: string): LinhaAliquotasSimplesModel;
begin
  Result := LinhaAliquotasSimplesModel.Create();
  Result.FSituacao := slaErro;
  Result.FEmpresaId := AEmpresaId;
  Result.FDataFiscal := ADataFiscal;
  Result.FMensagem := AMensagem;
end;

class function LinhaAliquotasSimplesModel.CriarNaoSeAplica(AEmpresaId: Integer;
  ADataFiscal: TDate; ARegime: RegimeApuracaoSimples;
  const AMensagem: string): LinhaAliquotasSimplesModel;
begin
  Result := LinhaAliquotasSimplesModel.Create();
  Result.FSituacao := slaNaoSeAplica;
  Result.FEmpresaId := AEmpresaId;
  Result.FDataFiscal := ADataFiscal;
  Result.FRegime := ARegime;
  Result.FMensagem := AMensagem;
end;

class function LinhaAliquotasSimplesModel.CriarAusente(AEmpresaId: Integer;
  ADataFiscal: TDate; ARegime: RegimeApuracaoSimples; const APeriodo,
  AMensagem: string): LinhaAliquotasSimplesModel;
begin
  Result := LinhaAliquotasSimplesModel.Create();
  Result.FSituacao := slaAusente;
  Result.FEmpresaId := AEmpresaId;
  Result.FDataFiscal := ADataFiscal;
  Result.FPeriodo := APeriodo;
  Result.FRegime := ARegime;
  Result.FMensagem := AMensagem;
end;

class function LinhaAliquotasSimplesModel.CriarEncontrada(AEmpresaId: Integer;
  ADataFiscal: TDate; const AAliquotas: AliquotasEfetivasSimplesEtd;
  ARegime: RegimeApuracaoSimples; const AAvisos: TArrayString): LinhaAliquotasSimplesModel;
begin
  Result := LinhaAliquotasSimplesModel.Create();
  Result.FSituacao := slaEncontrada;
  Result.FEmpresaId := AEmpresaId;
  Result.FDataFiscal := ADataFiscal;
  Result.FPeriodo := AAliquotas.Periodo;
  Result.FRegime := ARegime;
  Result.FFatorR := AAliquotas.FatorR;
  Result.FImpedimentoSublimite := ARegime = rasCbsNoDASIbsRegular;
  Result.FAnexoI := AAliquotas.AnexoI;
  Result.FAnexoII := AAliquotas.AnexoII;
  Result.FAnexoIII := AAliquotas.AnexoIII;
  Result.FAnexoIIISemRedistribuicao := AAliquotas.AnexoIIISemRedistribuicao;
  Result.FAnexoIV := AAliquotas.AnexoIV;
  Result.FAnexoIVSemRedistribuicao := AAliquotas.AnexoIVSemRedistribuicao;
  Result.FAnexoV := AAliquotas.AnexoV;
  Result.FAnexoVSemRedistribuicao := AAliquotas.AnexoVSemRedistribuicao;
  Result.FAnexosInformados := AnexosComValor(AAliquotas);
  Result.FAvisos := AAvisos;
end;

end.
