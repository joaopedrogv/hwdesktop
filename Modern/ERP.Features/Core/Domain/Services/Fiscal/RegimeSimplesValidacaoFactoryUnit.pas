unit RegimeSimplesValidacaoFactoryUnit;

interface

uses
  IEntityValidatorUnit,
  RegimeSimplesEtdUnit;

type
  RegimeSimplesValidacaoFactory = class
  public
    class function Build(const AVigencia: RegimeSimplesEtd): IEntityValidator; static;
  end;

implementation

uses
  EntityValidatorFactoryUnit,
  DateTimeServiceUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesMetadataUnit;

{ RegimeSimplesValidacaoFactory }

class function RegimeSimplesValidacaoFactory.Build(
  const AVigencia: RegimeSimplesEtd): IEntityValidator;
begin
  Result := EntityValidatorFactory.Builder(TRegimeSimplesMetadata.GetMetadata());

  Result.FieldD('InicioVigencia', AVigencia.InicioVigencia).IsRequired();

  if AVigencia.Regime = rasNaoDefinido then
    Result.Add('Regime', 'Informe o regime de apuração do IBS e da CBS no Simples Nacional.');

  if AVigencia.Id = '' then
  begin
    if AVigencia.FimVigencia.HasValue then
      Result.Add('FimVigencia', 'Não informe o fim da vigência: ele é definido quando uma nova vigência é registrada.');
  end
  else if (AVigencia.InicioVigencia > 0) and AVigencia.FimVigencia.HasValue then
  begin
    if Trunc(AVigencia.FimVigencia.Value) < Trunc(AVigencia.InicioVigencia) then
      Result.Add('FimVigencia', 'O fim da vigência (' + DateService.ParseLocal(AVigencia.FimVigencia.Value) +
        ') não pode ser anterior ao início (' + DateService.ParseLocal(AVigencia.InicioVigencia) + ').');
  end;
end;

end.
