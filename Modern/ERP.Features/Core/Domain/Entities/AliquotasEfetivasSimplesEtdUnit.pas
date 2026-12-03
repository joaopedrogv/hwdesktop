unit AliquotasEfetivasSimplesEtdUnit;

interface

uses
  Contnrs,
  BooleanNullableUnit,
  AliquotasSimplesTypesUnit;

type
  AliquotasEfetivasSimplesEtd = class
  private
    FId: string;
    FCodEmpresa: Integer;
    FPeriodo: string;
    FFatorR: BooleanNullable;
    FAnexoI: ParAliquotasSimples;
    FAnexoII: ParAliquotasSimples;
    FAnexoIII: ParAliquotasSimples;
    FAnexoIIISemRedistribuicao: ParAliquotasSimples;
    FAnexoIV: ParAliquotasSimples;
    FAnexoIVSemRedistribuicao: ParAliquotasSimples;
    FAnexoV: ParAliquotasSimples;
    FAnexoVSemRedistribuicao: ParAliquotasSimples;
    FDataCadastro: TDateTime;
    FDataAlteracao: TDateTime;
  public
    constructor Create(); overload;
    constructor Create(
      const AId: string;
      ACodEmpresa: Integer;
      const APeriodo: string;
      const AFatorR: BooleanNullable;
      const AAnexoI: ParAliquotasSimples;
      const AAnexoII: ParAliquotasSimples;
      const AAnexoIII: ParAliquotasSimples;
      const AAnexoIIISemRedistribuicao: ParAliquotasSimples;
      const AAnexoIV: ParAliquotasSimples;
      const AAnexoIVSemRedistribuicao: ParAliquotasSimples;
      const AAnexoV: ParAliquotasSimples;
      const AAnexoVSemRedistribuicao: ParAliquotasSimples;
      ADataCadastro: TDateTime;
      ADataAlteracao: TDateTime
    ); overload;

    property Id: string read FId;
    property CodEmpresa: Integer read FCodEmpresa write FCodEmpresa;
    property Periodo: string read FPeriodo write FPeriodo;
    property FatorR: BooleanNullable read FFatorR write FFatorR;
    property AnexoI: ParAliquotasSimples read FAnexoI write FAnexoI;
    property AnexoII: ParAliquotasSimples read FAnexoII write FAnexoII;
    property AnexoIII: ParAliquotasSimples read FAnexoIII write FAnexoIII;
    property AnexoIIISemRedistribuicao: ParAliquotasSimples
      read FAnexoIIISemRedistribuicao write FAnexoIIISemRedistribuicao;
    property AnexoIV: ParAliquotasSimples read FAnexoIV write FAnexoIV;
    property AnexoIVSemRedistribuicao: ParAliquotasSimples
      read FAnexoIVSemRedistribuicao write FAnexoIVSemRedistribuicao;
    property AnexoV: ParAliquotasSimples read FAnexoV write FAnexoV;
    property AnexoVSemRedistribuicao: ParAliquotasSimples
      read FAnexoVSemRedistribuicao write FAnexoVSemRedistribuicao;
    property DataCadastro: TDateTime read FDataCadastro;
    property DataAlteracao: TDateTime read FDataAlteracao;
  end;

  AliquotasEfetivasSimplesEtdList = class(TObjectList);

implementation

{ AliquotasEfetivasSimplesEtd }

constructor AliquotasEfetivasSimplesEtd.Create;
begin
  FId := '';
  FCodEmpresa := 0;
  FPeriodo := '';
  FFatorR := BooleanNullable.NullInstance();
  FAnexoI := ParAliquotasSimples.Vazio();
  FAnexoII := ParAliquotasSimples.Vazio();
  FAnexoIII := ParAliquotasSimples.Vazio();
  FAnexoIIISemRedistribuicao := ParAliquotasSimples.Vazio();
  FAnexoIV := ParAliquotasSimples.Vazio();
  FAnexoIVSemRedistribuicao := ParAliquotasSimples.Vazio();
  FAnexoV := ParAliquotasSimples.Vazio();
  FAnexoVSemRedistribuicao := ParAliquotasSimples.Vazio();
  FDataCadastro := 0;
  FDataAlteracao := 0;
end;

constructor AliquotasEfetivasSimplesEtd.Create(
  const AId: string;
  ACodEmpresa: Integer;
  const APeriodo: string;
  const AFatorR: BooleanNullable;
  const AAnexoI: ParAliquotasSimples;
  const AAnexoII: ParAliquotasSimples;
  const AAnexoIII: ParAliquotasSimples;
  const AAnexoIIISemRedistribuicao: ParAliquotasSimples;
  const AAnexoIV: ParAliquotasSimples;
  const AAnexoIVSemRedistribuicao: ParAliquotasSimples;
  const AAnexoV: ParAliquotasSimples;
  const AAnexoVSemRedistribuicao: ParAliquotasSimples;
  ADataCadastro: TDateTime;
  ADataAlteracao: TDateTime
);
begin
  FId := AId;
  FCodEmpresa := ACodEmpresa;
  FPeriodo := APeriodo;
  FFatorR := AFatorR;
  FAnexoI := AAnexoI;
  FAnexoII := AAnexoII;
  FAnexoIII := AAnexoIII;
  FAnexoIIISemRedistribuicao := AAnexoIIISemRedistribuicao;
  FAnexoIV := AAnexoIV;
  FAnexoIVSemRedistribuicao := AAnexoIVSemRedistribuicao;
  FAnexoV := AAnexoV;
  FAnexoVSemRedistribuicao := AAnexoVSemRedistribuicao;
  FDataCadastro := ADataCadastro;
  FDataAlteracao := ADataAlteracao;
end;

end.
