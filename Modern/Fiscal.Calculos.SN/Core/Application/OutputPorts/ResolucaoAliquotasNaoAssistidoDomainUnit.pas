unit ResolucaoAliquotasNaoAssistidoDomainUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/output/ResolucaoAliquotasNaoAssistidoDomain.java

interface

uses
  TipoComunsUnit,
  BooleanNullableUnit,
  ResolucaoAliquotaItemDomainUnit;

type
  ResolucaoAliquotasNaoAssistidoDomain = record
  private
    FFatorR: BooleanNullable;
    FIndSublimite: Boolean;
    FItens: ResolucaoAliquotaItemDomainArray;
    FAvisos: TArrayString;
    FInstance: RecordInstance;
  public
    class function Create(const AFatorR: BooleanNullable;
      AIndSublimite: Boolean;
      const AItens: ResolucaoAliquotaItemDomainArray;
      const AAvisos: TArrayString): ResolucaoAliquotasNaoAssistidoDomain; static;
    class function NullInstance: ResolucaoAliquotasNaoAssistidoDomain; static;
    function IsNull: Boolean;
    property FatorR: BooleanNullable read FFatorR;
    // Java: indSublimite
    property IndSublimite: Boolean read FIndSublimite;
    property Itens: ResolucaoAliquotaItemDomainArray read FItens;
    property Avisos: TArrayString read FAvisos;
  end;

implementation

class function ResolucaoAliquotasNaoAssistidoDomain.Create(
  const AFatorR: BooleanNullable; AIndSublimite: Boolean;
  const AItens: ResolucaoAliquotaItemDomainArray;
  const AAvisos: TArrayString): ResolucaoAliquotasNaoAssistidoDomain;
begin
  Result.FFatorR := AFatorR;
  Result.FIndSublimite := AIndSublimite;
  Result.FItens := AItens;
  Result.FAvisos := AAvisos;
  Result.FInstance := riNotNull;
end;

class function ResolucaoAliquotasNaoAssistidoDomain.NullInstance:
  ResolucaoAliquotasNaoAssistidoDomain;
begin
  Result.FFatorR := BooleanNullable.NullInstance;
  Result.FIndSublimite := False;
  Result.FItens := nil;
  Result.FAvisos := nil;
  Result.FInstance := riNull;
end;

function ResolucaoAliquotasNaoAssistidoDomain.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

end.
