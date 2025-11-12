
{Algorithm 2}

procedure TNoughtsAndCrossesEngine.SearchNextLevel(Level:TInteger;ComputersMove:TBoolean;var NumComputerMovesToWin,NumPlayerMovesToWin:TInteger);
var
  i:TInteger;
begin
  for i:=0 to 8 do
  begin
    if Pieces[i]=0 then
    begin
      if ComputersMove then
        Pieces[i]:=1
      else
        Pieces[i]:=2;

      case CheckForLine(i) of
        0: SearchNextLevel(Level+1,not ComputersMove,NumComputerMovesToWin,NumPlayerMovesToWin);
        1: if NumComputerMovesToWin>Level then NumComputerMovesToWin:=Level;
        2: if NumPlayerMovesToWin>Level then NumPlayerMovesToWin:=Level;
      end;

      Pieces[i]:=0;
    end;
  end;
end;

procedure TNoughtsAndCrossesEngine.Algorithm2_CalculateComputerMove;
var
  i:TInteger;
  MaxPlayerMovesToWin,BestPosition:TInteger;
begin
  for i:=0 to 8 do
  begin
    if Pieces[i]=0 then
    begin
      NumComputerMovesToWin[i]:=1000;
      NumPlayerMovesToWin[i]:=1000;

      Pieces[i]:=1;

      case CheckForLine(i) of
        0: SearchNextLevel(2,False,NumComputerMovesToWin[i],NumPlayerMovesToWin[i]);
        1: NumComputerMovesToWin[i]:=1;
        2: NumPlayerMovesToWin[i]:=1;
      end;

      Pieces[i]:=0;
      Done[i]:=True;
    end
    else
      Done[i]:=False;
  end;

  // Check for a computer win.
  for i:=0 to 8 do
  begin
    if Done[i] then
    begin
      if (NumComputerMovesToWin[i]=1) then
      begin
        Pieces[i]:=1;
        Exit;
      end;
    end;
  end;

  // Choose position for max number of player moves to win. 
  MaxPlayerMovesToWin:=0;
  BestPosition:=0;
  for i:=0 to 8 do
  begin
    if Done[i] then
    begin
      if (NumPlayerMovesToWin[i]>MaxPlayerMovesToWin) then
      begin
        MaxPlayerMovesToWin:=NumPlayerMovesToWin[i];
        BestPosition:=i;
      end;
    end;
  end;

  if MaxPlayerMovesToWin<>0 then
  begin
    Pieces[BestPosition]:=1;
    Exit;
  end;

  DoRandomMove;
end;

