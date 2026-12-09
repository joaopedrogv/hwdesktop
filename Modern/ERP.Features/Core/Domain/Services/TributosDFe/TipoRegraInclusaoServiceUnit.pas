unit TipoRegraInclusaoServiceUnit;

interface

uses
  TipoRegraTributoDFeEnumUnit;

type
  TipoRegraInclusaoService = class
  public
    // Tipo de calculo do item que ainda nao tem registro de IBS/CBS.
    class function Padrao(AEmissaoPropria, ADevolucao, AEmInclusao,
      ATemOperacaoInterna, AVeiculo: Boolean): TipoRegraTributoDFeEnum; static;
  end;

implementation

{ TipoRegraInclusaoService }

class function TipoRegraInclusaoService.Padrao(AEmissaoPropria, ADevolucao,
  AEmInclusao, ATemOperacaoInterna, AVeiculo: Boolean): TipoRegraTributoDFeEnum;
var
  Automatica: Boolean;
begin
  if AEmissaoPropria then
    Automatica := (not ADevolucao) or AEmInclusao
  else
    // O veiculo de terceiro depende do recalculo em Automatica para gravar o IBS/CBS.
    Automatica := AVeiculo or (AEmInclusao and ATemOperacaoInterna);

  if Automatica then
    Result := tctAutomatica
  else
    Result := tctNenhuma;
end;

end.
