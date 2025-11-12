unit UGameResults;

interface

uses
  Graphics,UTypes;

type
  TGameResults=class(TObject)
    private
      NumGames:TInteger;
      NumComputerFirstGames:TInteger;
      NumPlayerFirstGames:TInteger;
      NumComputerWins:TInteger;
      NumPlayerWins:TInteger;
      NumDraws:TInteger;
    public
      constructor Create;
      procedure Clear;
      procedure AddGame(Winner:TInteger;ComputerFirst:TBoolean);
      procedure Display(Canvas:TCanvas;X,Y:TInteger);
  end;

implementation

constructor TGameResults.Create;
begin
  inherited;

  Clear;
end;

procedure TGameResults.Clear;
begin
  NumGames:=0;
  NumComputerFirstGames:=0;
  NumPlayerFirstGames:=0;
  NumComputerWins:=0;
  NumPlayerWins:=0;
  NumDraws:=0;
end;

procedure TGameResults.AddGame(Winner:TInteger;ComputerFirst:TBoolean);
// Winner: 1=Computer, 2=Player, 3=Draw.
// ComputerFirst: True if computer went first.
begin
  Inc(NumGames);

  if ComputerFirst then
    Inc(NumComputerFirstGames)
  else
    Inc(NumPlayerFirstGames);

  case Winner of
    1: Inc(NumComputerWins);
    2: Inc(NumPlayerWins);
    3: Inc(NumDraws);
  end;
end;

procedure TGameResults.Display(Canvas:TCanvas;X,Y:TInteger);
const
  NumLines=6;
var
  S,S1:String;
begin
  Canvas.Pen.Color:=clBlack;
  Canvas.Pen.Style:=psSolid;
  Canvas.Pen.Width:=1;
  Canvas.Brush.Color:=clWhite;
  Canvas.Rectangle(X,Y,X+110,Y+NumLines*14+1);

  Str(NumGames,S1);
  S:='Number of games: '+S1;
  Canvas.TextOut(X+1,Y+14*0+1,S);

  Str(NumComputerFirstGames,S1);
  S:='Computer first: '+S1;
  Canvas.TextOut(X+1,Y+14*1+1,S);

  Str(NumPlayerFirstGames,S1);
  S:='Player first: '+S1;
  Canvas.TextOut(X+1,Y+14*2+1,S);

  Str(NumComputerWins,S1);
  S:='Computer wins: '+S1;
  Canvas.TextOut(X+1,Y+14*3+1,S);

  Str(NumPlayerWins,S1);
  S:='Player wins: '+S1;
  Canvas.TextOut(X+1,Y+14*4+1,S);

  Str(NumDraws,S1);
  S:='Draws: '+S1;
  Canvas.TextOut(X+1,Y+14*5+1,S);
end;

end.
