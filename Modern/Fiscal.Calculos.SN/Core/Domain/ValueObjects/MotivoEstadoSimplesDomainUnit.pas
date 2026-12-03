unit MotivoEstadoSimplesDomainUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/output/MotivoEstadoSimplesDomain.java

interface

uses
  TipoComunsUnit,
  MotivoNaoCalculoSimplesEnumUnit;

type
  MotivoEstadoSimplesDomain = record
  private
    FCodigo: MotivoNaoCalculoSimplesEnum;
    FDescricao: string;
    FInstance: RecordInstance;
  public
    class function Create(ACodigo: MotivoNaoCalculoSimplesEnum;
      const ADescricao: string): MotivoEstadoSimplesDomain; static;
    class function NullInstance: MotivoEstadoSimplesDomain; static;
    function IsNull: Boolean;
    property Codigo: MotivoNaoCalculoSimplesEnum read FCodigo;
    property Descricao: string read FDescricao;
  end;

implementation

class function MotivoEstadoSimplesDomain.Create(ACodigo: MotivoNaoCalculoSimplesEnum;
  const ADescricao: string): MotivoEstadoSimplesDomain;
begin
  Result.FCodigo := ACodigo;
  Result.FDescricao := ADescricao;
  Result.FInstance := riNotNull;
end;

class function MotivoEstadoSimplesDomain.NullInstance: MotivoEstadoSimplesDomain;
begin
  Result.FCodigo := mncRegimeSomenteReceita;
  Result.FDescricao := '';
  Result.FInstance := riNull;
end;

function MotivoEstadoSimplesDomain.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

end.
