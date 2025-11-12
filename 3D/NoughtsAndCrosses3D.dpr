program NoughtsAndCrosses3D;

uses
  Forms,
  UMain in 'UMain.pas' {Main},
  UNoughtsAndCrosses3DEngine in 'UNoughtsAndCrosses3DEngine.pas',
  UGameResults in 'UGameResults.pas';

{$R *.RES}
{$R BITMAPS.RES}

begin
  Application.Initialize;
  Application.Title := '3D Noughts and Crosses';
  Application.CreateForm(TMain, Main);
  Application.Run;
end.
