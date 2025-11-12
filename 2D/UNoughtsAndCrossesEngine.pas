unit UNoughtsAndCrossesEngine;

// Engine for 2D noughts and crosses.

// Author: JSB.
// Creation date: 1/1/1997.
// Last edit date: 1/1/1997.

interface

uses
  Graphics,UTypes;

type
  TNoughtsAndCrossesEngine=class(TObject)
    private
      Done:Array[0..8] of TBoolean;
      Results:Array[0..8] of TInteger;
      procedure SearchPossiblePlayerMoves(var PlayerMoveOutcome:TInteger);
      procedure SearchPossibleComputerMoves(var ComputerMoveOutcome:TInteger);
      function CheckForLine(Position:TInteger):TInteger;
      procedure DoRandomMove;
      function CountNumPiecesUsed:TInteger;
    public
      Pieces:array[0..8] of TInteger; // 0 for blank, 1 for computer, 2 for player.
      constructor Create;
      procedure Init;
      function PlayerMove(CellIndex:TInteger):TBoolean;
      function CheckForWin(var LineIndex:TInteger):TInteger;
      procedure CalculateComputerMove;
      procedure DisplayDebugInfo(Canvas:TCanvas;X,Y:TInteger);
  end;

implementation

type
  TLine=Array[0..2] of TInteger;

  TNodeInfo=record
    NumLines:TInteger;
    Lines:Array[0..3] of TLine;
  end;

  // Info about given node position.
  TNodeInfos=array[0..8] of TNodeInfo;

  // All posible lines.
  TLines=array[0..7] of TLine;

const
  NodeInfos:TNodeInfos=((NumLines:3;Lines:((0,1,2),(0,4,8),(0,3,6),(0,0,0))),
                        (NumLines:2;Lines:((0,1,2),(1,4,7),(0,0,0),(0,0,0))),
                        (NumLines:3;Lines:((0,1,2),(2,4,6),(2,5,8),(0,0,0))),
                        (NumLines:2;Lines:((0,3,6),(3,4,5),(0,0,0),(0,0,0))),
                        (NumLines:4;Lines:((3,4,5),(0,4,8),(1,4,7),(2,4,6))),
                        (NumLines:2;Lines:((3,4,5),(2,5,8),(0,0,0),(0,0,0))),
                        (NumLines:3;Lines:((0,3,6),(2,4,6),(6,7,8),(0,0,0))),
                        (NumLines:2;Lines:((6,7,8),(1,4,7),(0,0,0),(0,0,0))),
                        (NumLines:3;Lines:((6,7,8),(0,4,8),(2,5,8),(0,0,0))));

  Lines:TLines=((0,1,2),(3,4,5),(6,7,8),(0,3,6),(1,4,7),(2,5,8),(0,4,8),(2,4,6));

constructor TNoughtsAndCrossesEngine.Create;
begin
  inherited;
end;

procedure TNoughtsAndCrossesEngine.Init;
var
  i:TInteger;
begin
  for i:=0 to 8 do
    Pieces[i]:=0;
end;

function TNoughtsAndCrossesEngine.PlayerMove(CellIndex:TInteger):TBoolean;
begin
  Result:=False;
  if Pieces[CellIndex]<>0 then Exit;
  Pieces[CellIndex]:=2;
  Result:=True;
end;

function TNoughtsAndCrossesEngine.CheckForWin(var LineIndex:TInteger):TInteger;
// Notes:
// 1. Returns 1 for computer win.
//    Returns 2 for player win.
//    Returns 3 for draw.
var
  i,j,P:TInteger;
  Line:TLine;
  NumComputerPieces,NumPlayerPieces:TInteger;
  PiecesFree:TBoolean;
begin
  Result:=0;

  for i:=0 to 7 do
  begin
    Line:=Lines[i];

    NumComputerPieces:=0;
    NumPlayerPieces:=0;

    for j:=0 to 2 do
    begin
      P:=Pieces[Line[j]];
      case P of
        1: Inc(NumComputerPieces);
        2: Inc(NumPlayerPieces);
      end;
    end;

    if NumComputerPieces=3 then
    begin
      Result:=1;
      LineIndex:=i;
      Exit;
    end;

    if NumPlayerPieces=3 then
    begin
      Result:=2;
      LineIndex:=i;
      Exit;
    end;
  end;

  // Check for stalemate.
  PiecesFree:=False;
  for i:=0 to 8 do
  begin
    if Pieces[i]=0 then
    begin
      PiecesFree:=True;
      Break;
    end;
  end;

  if not PiecesFree then
  begin
    Result:=3;
    Exit;
  end;
end;

procedure TNoughtsAndCrossesEngine.DoRandomMove;
var
  i,NumPlacesLeft:TInteger;
  PlacesLeft:array[0..8] of TInteger;
  PlacesIndex:TInteger;
begin
  NumPlacesLeft:=0;
  for i:=0 to 8 do
  begin
    if Pieces[i]=0 then
    begin
      PlacesLeft[NumPlacesLeft]:=i;
      Inc(NumPlacesLeft);
    end;
  end;

  if NumPlacesLeft=0 then Exit;

  PlacesIndex:=Random(NumPlacesLeft);
  Pieces[PlacesLeft[PlacesIndex]]:=1;
end;

function TNoughtsAndCrossesEngine.CheckForLine(Position:TInteger):TInteger;
var
  i,j,NumComputerPieces,NumPlayerPieces:TInteger;
  NodeInfo:TNodeInfo;
  Line:TLine;
  P:TInteger;
begin
  Result:=0;

  NodeInfo:=NodeInfos[Position];
  for i:=0 to NodeInfo.NumLines-1 do
  begin
    Line:=NodeInfo.Lines[i];

    NumComputerPieces:=0;
    NumPlayerPieces:=0;

    for j:=0 to 2 do
    begin
      P:=Pieces[Line[j]];
      case P of
        1: Inc(NumComputerPieces);
        2: Inc(NumPlayerPieces);
      end;
    end;

    if NumComputerPieces=3 then begin Result:=1; Exit; end
    else if NumPlayerPieces=3 then begin Result:=2; Exit; end;
  end;
end;

function TNoughtsAndCrossesEngine.CountNumPiecesUsed:TInteger;
var
  i:TInteger;
begin
  Result:=0;
  for i:=0 to 8 do
    if Pieces[i]<>0 then Inc(Result); 
end;

{**************************************************************}

{Algorithm 2}

// Outcomes:
// 0
// 1 Player wins
// 2 Draw
// 3 Computer wins
// 4

procedure TNoughtsAndCrossesEngine.SearchPossiblePlayerMoves(var PlayerMoveOutcome:TInteger);
var
  i,ComputerMoveOutcome:TInteger;
  DoneSomething:TBoolean;
begin
  PlayerMoveOutcome:=4;
  DoneSomething:=False;

  for i:=0 to 8 do
  begin
    if Pieces[i]=0 then
    begin
      Pieces[i]:=2;

      case CheckForLine(i) of
        0:
        begin
          SearchPossibleComputerMoves(ComputerMoveOutcome);
          if PlayerMoveOutcome>ComputerMoveOutcome then PlayerMoveOutcome:=ComputerMoveOutcome;
        end;
        
        2: if PlayerMoveOutcome>1 then PlayerMoveOutcome:=1;
      end;

      Pieces[i]:=0;
      DoneSomething:=True;
    end;
  end;

  if not DoneSomething then
    PlayerMoveOutcome:=2;
end;

procedure TNoughtsAndCrossesEngine.SearchPossibleComputerMoves(var ComputerMoveOutcome:TInteger);
var
  i,PlayerMoveOutcome:TInteger;
  DoneSomething:TBoolean;
begin
  ComputerMoveOutcome:=0;
  DoneSomething:=False;

  for i:=0 to 8 do
  begin
    if Pieces[i]=0 then
    begin
      Pieces[i]:=1;

      case CheckForLine(i) of
        0:
        begin
          SearchPossiblePlayerMoves(PlayerMoveOutcome);
          if ComputerMoveOutcome<PlayerMoveOutcome then ComputerMoveOutcome:=PlayerMoveOutcome;
        end;

        1: if ComputerMoveOutcome<3 then ComputerMoveOutcome:=3;
      end;

      Pieces[i]:=0;
      DoneSomething:=True;
    end;
  end;

  if not DoneSomething then
    ComputerMoveOutcome:=2;
end;

procedure TNoughtsAndCrossesEngine.CalculateComputerMove;
// Notes:
// 1. There must be a place for the computer to go.
var
  i:TInteger;
  ComputerMoveOutcome,PlayerMoveOutcome:TInteger;
  BestPosition,BestResult:TInteger;
begin
  if CountNumPiecesUsed=0 then
  begin
    DoRandomMove;
    Exit;
  end;

  for i:=0 to 8 do
  begin
    ComputerMoveOutcome:=0;
    
    if Pieces[i]=0 then
    begin
      Pieces[i]:=1;

      case CheckForLine(i) of
        0:
        begin
          SearchPossiblePlayerMoves(PlayerMoveOutcome);
          if ComputerMoveOutcome<PlayerMoveOutcome then ComputerMoveOutcome:=PlayerMoveOutcome;
        end;

        1: if ComputerMoveOutcome<3 then ComputerMoveOutcome:=3;
      end;

      Pieces[i]:=0;
      Results[i]:=ComputerMoveOutcome;
      Done[i]:=True;
    end
    else
      Done[i]:=False;
  end;

  // Choose best result.
  BestPosition:=0;
  BestResult:=0; // Start with worse case.
  for i:=0 to 8 do
  begin
    if Done[i] then
    begin
      if BestResult<Results[i] then
      begin
        BestResult:=Results[i];
        BestPosition:=i;
      end;
    end;
  end;

  Pieces[BestPosition]:=1;
end;

procedure TNoughtsAndCrossesEngine.DisplayDebugInfo(Canvas:TCanvas;X,Y:TInteger);
var
  i,C:TInteger;
  S,S1,S2,S3:String;
begin
  Canvas.Pen.Color:=clBlack;
  Canvas.Pen.Style:=psSolid;
  Canvas.Pen.Width:=1;
  Canvas.Brush.Color:=clWhite;
  Canvas.Rectangle(X,Y,X+110,Y+9*14+1);

  for i:=0 to 8 do
  begin
    C:=Results[i];

    Str(i,S1);
    if Done[i] then
    begin
      S2:='True';
      Str(C,S3);
    end
    else
    begin
      S2:='False';
      S3:='';
    end;

    S:=S1+' '+S2+' '+S3;
    Canvas.TextOut(X+1,Y+14*i+1,S);
  end;
end;

{**************************************************************}

end.
