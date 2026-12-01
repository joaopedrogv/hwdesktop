unit RegraFiscalIsEtdUnit;

interface

uses
  DateAndTimeNullableUnit,
  StatusRegistroEnumUnit,
  TipoComunsUnit,
  Contnrs;

type
  RegraFiscalIsEtd = class
  private
    FId: string;
    FDescricao: string;
    FCClassTrib: string;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
    FDataCadastro: TDateTime;
    FDataAlteracao: TDateTime;
    FAtivo: StatusRegistroEnum;
    FEmpresasId: TArrayInteger;
  public
    constructor Create(); overload;
    constructor Create(
      const Id: string;
      const Descricao: string;
      const CClassTrib: string;
      InicioVigencia: TDate;
      const FimVigencia: DateNullable;
      DataCadastro: TDateTime;
      DataAlteracao: TDateTime;
      Ativo: StatusRegistroEnum;
      const EmpresasId: TArrayInteger
    ); overload;

    function Clone(): RegraFiscalIsEtd;

    property Id: string read FId;
    property Descricao: string read FDescricao write FDescricao;
    property CClassTrib: string read FCClassTrib write FCClassTrib;
    property InicioVigencia: TDate read FInicioVigencia write FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia write FFimVigencia;
    property DataCadastro: TDateTime read FDataCadastro;
    property DataAlteracao: TDateTime read FDataAlteracao;
    property Ativo: StatusRegistroEnum read FAtivo write FAtivo;
    property EmpresasId: TArrayInteger read FEmpresasId write FEmpresasId;
  end;

  RegrasFiscaisIsEtd = class(TObjectList);

implementation

uses
  SysUtils;

{ RegraFiscalIsEtd }

function RegraFiscalIsEtd.Clone: RegraFiscalIsEtd;
begin
  Result := RegraFiscalIsEtd.Create(
    FId,
    FDescricao,
    FCClassTrib,
    FInicioVigencia,
    FFimVigencia,
    FDataCadastro,
    FDataAlteracao,
    FAtivo,
    FEmpresasId
  );
end;

constructor RegraFiscalIsEtd.Create(
  const Id: string;
  const Descricao: string;
  const CClassTrib: string;
  InicioVigencia: TDate;
  const FimVigencia: DateNullable;
  DataCadastro: TDateTime;
  DataAlteracao: TDateTime;
  Ativo: StatusRegistroEnum;
  const EmpresasId: TArrayInteger
);
begin
  FId := Id;
  FDescricao := Descricao;
  FCClassTrib := CClassTrib;
  FInicioVigencia := InicioVigencia;
  FFimVigencia := FimVigencia;
  FDataCadastro := DataCadastro;
  FDataAlteracao := DataAlteracao;
  FAtivo := Ativo;
  FEmpresasId := EmpresasId;
end;

constructor RegraFiscalIsEtd.Create;
begin
  FId := '';
  FAtivo := saAtivo;
  FInicioVigencia := Date();
  SetLength(FEmpresasId, 0);
end;

end.
