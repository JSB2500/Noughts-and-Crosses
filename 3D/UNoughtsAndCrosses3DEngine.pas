unit UNoughtsAndCrosses3DEngine;

// Engine for 2D noughts and crosses.

// Author: JSB.
// Creation date: 1/1/1997.
// Last edit date: 1/1/1997.

interface

uses
  Graphics,UTypes;

type
  TNoughtsAndCrosses3DEngine=class(TObject)
    private
      Done:Array[0..26] of TBoolean;
      MoveOutcomes:Array[0..26] of TInteger;
      MoveSteps:Array[0..26] of TInteger;
      procedure SearchPossiblePlayerMoves(Level:TInteger;var PlayerMoveOutcome,NumMoves:TInteger);
      procedure SearchPossibleComputerMoves(Level:TInteger;var ComputerMoveOutcome,NumMoves:TInteger);
      function CheckForLine(Position:TInteger):TInteger;
      procedure DoRandomMove;
      function CountNumPiecesUsed:TInteger;
      procedure SetupNodeInfos;
    public
      Pieces:array[0..26] of TInteger; // 0 for blank, 1 for computer, 2 for player.
      constructor Create;
      procedure Init;
      function PlayerMove(CellIndex:TInteger):TBoolean;
      function CheckForWin(PositionIndex:TInteger;var LineIndex:TInteger):TInteger;
      procedure CalculateComputerMove(var CellIndex:TInteger);
      procedure DisplayDebugInfo(Canvas:TCanvas;X,Y:TInteger);
  end;

implementation

type
  // 'TLine' lists the indices of the positions that make up a line of 3.
  TLine=Array[0..2] of TInteger;

  TNodeInfo=record
    NumLines:TInteger;
    Lines:Array[0..12] of TLine;
  end;

  // Info about given node position.
  // Indicates which nodes form lines which go through each given node. 
  TNodeInfos=array[0..26] of TNodeInfo;

var
  NodeInfos:TNodeInfos;

constructor TNoughtsAndCrosses3DEngine.Create;
begin
  inherited;

  SetupNodeInfos;
end;

procedure TNoughtsAndCrosses3DEngine.SetupNodeInfos;
type
  TVector=Record X,Y,Z:TInteger; end;
  TDirections=Array[0..12] of TVector;
const
  // 'Directions' stores the increments necessary travel in each of the
  // 13 possible directions. Only positive directions are included, since
  // the negative directions are extensions of the positive directions.
  Directions:TDirections=((X:1;Y:0;Z:0),(X:1;Y:1;Z:0),(X:0;Y:1;Z:0),(X:-1;Y:1;Z:0),
    (X:-1;Y:-1;Z:1),(X:0;Y:-1;Z:1),(X:1;Y:-1;Z:1),
    (X:-1;Y:0;Z:1),(X:0;Y:0;Z:1),(X:1;Y:0;Z:1),
    (X:-1;Y:1;Z:1),(X:0;Y:1;Z:1),(X:1;Y:1;Z:1));
var
  i,j,NumLines:TInteger;
  X,Y,Z:TInteger;
  Position:TInteger;
  A,B,A0,A1,A2:TVector;
  fd:Text;
begin
  for X:=0 to 2 do
  begin
    for Y:=0 to 2 do
    begin
      for Z:=0 to 2 do
      begin
        NumLines:=0;

        Position:=X+Y*3+Z*9;

        for j:=0 to 12 do
        begin
          B:=Directions[j];

          A.X:=X; A.Y:=Y; A.Z:=Z;
          while (A.X>=0) and (A.X<=2) and (A.Y>=0) and (A.Y<=2) and (A.Z>=0) and (A.Z<=2) do
          begin
            A.X:=A.X-B.X; A.Y:=A.Y-B.Y; A.Z:=A.Z-B.Z;
          end;

          A0.X:=A.X+B.X; A0.Y:=A.Y+B.Y; A0.Z:=A.Z+B.Z;
          A1.X:=A0.X+B.X; A1.Y:=A0.Y+B.Y; A1.Z:=A0.Z+B.Z;
          A2.X:=A1.X+B.X; A2.Y:=A1.Y+B.Y; A2.Z:=A1.Z+B.Z;

          if (A2.X>=0) and (A2.X<=2) and (A2.Y>=0) and (A2.Y<=2) and (A2.Z>=0) and (A2.Z<=2) then
          begin
            NodeInfos[Position].Lines[NumLines][0]:=A0.X+A0.Y*3+A0.Z*9;
            NodeInfos[Position].Lines[NumLines][1]:=A1.X+A1.Y*3+A1.Z*9;
            NodeInfos[Position].Lines[NumLines][2]:=A2.X+A2.Y*3+A2.Z*9;
            Inc(NumLines);
          end;
        end;

        NodeInfos[Position].NumLines:=NumLines;
      end;
    end;
  end;

(*
  // Debug.
  AssignFile(fd,'Debug.Txt');
  Rewrite(fd);
  for i:=0 to 26 do
  begin
    Write(fd,i,': ');
    for j:=0 to NodeInfos[i].NumLines-1 do
      Write(fd,'(',NodeInfos[i].Lines[j][0],',',NodeInfos[i].Lines[j][1],',',NodeInfos[i].Lines[j][2],') ');
    Writeln(fd);
  end;
  Close(fd);
*)
end;

procedure TNoughtsAndCrosses3DEngine.Init;
var
  i:TInteger;
begin
  for i:=0 to 26 do
    Pieces[i]:=0;
end;

function TNoughtsAndCrosses3DEngine.PlayerMove(CellIndex:TInteger):TBoolean;
begin
  Result:=False;
  if Pieces[CellIndex]<>0 then Exit;
  Pieces[CellIndex]:=2;
  Result:=True;
end;

function TNoughtsAndCrosses3DEngine.CheckForWin(PositionIndex:TInteger;var LineIndex:TInteger):TInteger;
// Returns: 0 for nothing, 1 for computer win, 2 for player win, 3 for draw.
var
  i:TInteger;
  PiecesFree:TBoolean;
begin
  Result:=CheckForLine(PositionIndex);

  if Result=0 then
  begin
    // Check for stalemate.
    PiecesFree:=False;
    for i:=0 to 26 do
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
end;

procedure TNoughtsAndCrosses3DEngine.DoRandomMove;
var
  i,NumPlacesLeft:TInteger;
  PlacesLeft:array[0..26] of TInteger;
  PlacesIndex:TInteger;
begin
  NumPlacesLeft:=0;
  for i:=0 to 26 do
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

function TNoughtsAndCrosses3DEngine.CheckForLine(Position:TInteger):TInteger;
// Returns: 0 for nothing, 1 for computer win, 2 for player win.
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

function TNoughtsAndCrosses3DEngine.CountNumPiecesUsed:TInteger;
var
  i:TInteger;
begin
  Result:=0;
  for i:=0 to 26 do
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

procedure TNoughtsAndCrosses3DEngine.SearchPossiblePlayerMoves(Level:TInteger;var PlayerMoveOutcome,NumMoves:TInteger);
var
  i,ComputerMoveOutcome,ComputerMoveNumMoves:TInteger;
  DoneSomething:TBoolean;
begin
  PlayerMoveOutcome:=4;
  DoneSomething:=False;

  if Level<4 then
  begin
    for i:=0 to 26 do
    begin
      if Pieces[i]=0 then
      begin
        Pieces[i]:=2;

        case CheckForLine(i) of
          0:
          begin
            SearchPossibleComputerMoves(Level+1,ComputerMoveOutcome,ComputerMoveNumMoves);
            if PlayerMoveOutcome>ComputerMoveOutcome then
            begin
              PlayerMoveOutcome:=ComputerMoveOutcome;
              NumMoves:=ComputerMoveNumMoves;
            end
            else if PlayerMoveOutcome=ComputerMoveOutcome then
            begin
              if NumMoves>ComputerMoveNumMoves then NumMoves:=ComputerMoveNumMoves;
            end;
          end;

          2:
          begin
            if PlayerMoveOutcome>1 then
            begin
              PlayerMoveOutcome:=1;
              NumMoves:=Level+1;
            end
            else if PlayerMoveOutcome=1 then
            begin
              if NumMoves>Level+1 then NumMoves:=Level+1;
            end;
          end;
        end;

        Pieces[i]:=0;
        DoneSomething:=True;
      end;
    end;
  end;

  if not DoneSomething then
  begin
    PlayerMoveOutcome:=2;
    NumMoves:=Level+1;
  end;
end;

procedure TNoughtsAndCrosses3DEngine.SearchPossibleComputerMoves(Level:TInteger;var ComputerMoveOutcome,NumMoves:TInteger);
var
  i,PlayerMoveOutcome,PlayerMoveNumMoves:TInteger;
  DoneSomething:TBoolean;
begin
  ComputerMoveOutcome:=0;
  DoneSomething:=False;

  if Level<4 then
  begin
    for i:=0 to 26 do
    begin
      if Pieces[i]=0 then
      begin
        Pieces[i]:=1;

        case CheckForLine(i) of
          0:
          begin
            SearchPossiblePlayerMoves(Level+1,PlayerMoveOutcome,PlayerMoveNumMoves);
            if ComputerMoveOutcome<PlayerMoveOutcome then
            begin
              ComputerMoveOutcome:=PlayerMoveOutcome;
              NumMoves:=PlayerMoveNumMoves;
            end
            else if ComputerMoveOutcome=PlayerMoveOutcome then
            begin
              if NumMoves>PlayerMoveNumMoves then NumMoves:=PlayerMoveNumMoves;
            end;
          end;

          1:
          begin
            if ComputerMoveOutcome<3 then
            begin
              ComputerMoveOutcome:=3;
              NumMoves:=Level+1;
            end
            else if ComputerMoveOutcome=3 then
            begin
              if NumMoves>Level+1 then NumMoves:=Level+1;
            end;
          end;
        end;

        Pieces[i]:=0;
        DoneSomething:=True;
      end;
    end;
  end;

  if not DoneSomething then
  begin
    ComputerMoveOutcome:=2;
    NumMoves:=Level+1;
  end;
end;

procedure TNoughtsAndCrosses3DEngine.CalculateComputerMove(var CellIndex:TInteger);
// Notes:
// 1. There must be a place for the computer to go.
var
  i:TInteger;
  ComputerMoveOutcome,PlayerMoveOutcome,PlayerMoveNumMoves:TInteger;
  NumMoves:TInteger;
  BestPosition,BestOutcome,BestNumMoves:TInteger;
begin
  if CountNumPiecesUsed=0 then
  begin
    DoRandomMove;
    Exit;
  end;

  for i:=0 to 26 do
  begin
    ComputerMoveOutcome:=0;

    if Pieces[i]=0 then
    begin
      Pieces[i]:=1;

      case CheckForLine(i) of
        0:
        begin
          SearchPossiblePlayerMoves(1,PlayerMoveOutcome,PlayerMoveNumMoves);
          ComputerMoveOutcome:=PlayerMoveOutcome;
          NumMoves:=PlayerMoveNumMoves;
        end;

        1:
        begin
          ComputerMoveOutcome:=3;
          NumMoves:=1;
        end;
      end;

      Pieces[i]:=0;
      MoveOutcomes[i]:=ComputerMoveOutcome;
      MoveSteps[i]:=NumMoves;
      Done[i]:=True;
    end
    else
      Done[i]:=False;
  end;

  // Choose best result.
  BestPosition:=0;
  BestOutcome:=0; // Start with worse case.
  BestNumMoves:=0;
  for i:=0 to 26 do
  begin
    if Done[i] then
    begin
      if BestOutcome<=MoveOutcomes[i] then
      begin
        if BestNumMoves<MoveSteps[i] then
        begin
          BestOutcome:=MoveOutcomes[i];
          BestNumMoves:=MoveSteps[i];
          BestPosition:=i;
        end;
      end;
    end;
  end;

  Pieces[BestPosition]:=1;
  CellIndex:=BestPosition;
end;

procedure TNoughtsAndCrosses3DEngine.DisplayDebugInfo(Canvas:TCanvas;X,Y:TInteger);
var
  i,j,Index,A,B:TInteger;
  S,S1,S2,S3,S4:String;
begin
  Canvas.Pen.Color:=clBlack;
  Canvas.Pen.Style:=psSolid;
  Canvas.Pen.Width:=1;
  Canvas.Brush.Color:=clWhite;
  Canvas.Rectangle(X,Y,X+220,Y+9*14+1);

  for j:=0 to 2 do
  begin
    for i:=0 to 8 do
    begin
      Index:=i+j*9;
      A:=MoveOutcomes[Index];
      B:=MoveSteps[Index];

      Str(Index,S1);
      if Done[Index] then
      begin
        S2:='True';
        Str(A,S3);
        Str(B,S4);
      end
      else
      begin
        S2:='False';
        S3:='';
        S4:='';
      end;

      S:=S1+' '+S2+' '+S3+' '+S4;
      Canvas.TextOut(X+1+70*j,Y+14*i+1,S);
    end;
  end;
end;

{**************************************************************}

end.
