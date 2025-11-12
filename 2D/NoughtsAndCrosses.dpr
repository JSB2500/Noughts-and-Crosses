program NoughtsAndCrosses;

uses
  Forms,
  UMain in 'UMain.pas' {Main},
  UNoughtsAndCrossesEngine in 'UNoughtsAndCrossesEngine.pas',
  UGameResults in 'UGameResults.pas';

{$R *.RES}
{$R BITMAPS.RES}

begin
  Application.Initialize;
  Application.Title := 'Noughts and Crosses';
  Application.CreateForm(TMain, Main);
  Application.Run;
end.
