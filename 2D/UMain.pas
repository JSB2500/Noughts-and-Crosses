unit UMain;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Menus, UTypes, ExtCtrls, UGameResults;

type
  TMain = class(TForm)
    Button_NewGame: TButton;
    Menu: TMainMenu;
    Menu_Options: TMenuItem;
    Bevel1: TBevel;
    Timer: TTimer;
    MenuItem_ComputerGoesFirst: TMenuItem;
    MenuItem_DisplayDebugInfo: TMenuItem;
    procedure FormPaint(Sender: TObject);
    procedure FormMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Button_NewGameClick(Sender: TObject);
    procedure TimerTimer(Sender: TObject);
    procedure MenuItem_ComputerGoesFirstClick(Sender: TObject);
    procedure Menu_OptionsClick(Sender: TObject);
    procedure MenuItem_DisplayDebugInfoClick(Sender: TObject);
  private
    { Private declarations }
    hBitmap_Nought,hBitmap_Cross:TBitmap;
    hComputerBitmap,hPlayerBitmap:TBitmap;
    Win:TInteger;
    WiningLineIndex:TInteger;
    W1,W2,W3:TInteger;
    Highlight,ComputerGoesFirst,DisplayDebugInfo:TBoolean;
    GameResults:TGameResults;
    procedure MessageHandler_WMGetMinMaxInfo(var WMGetMinMaxInfo:TWMGetMinMaxInfo); message WM_GETMINMAXINFO;
    function FindCell(X,Y:TInteger;var CellIndex:TInteger):TBoolean;
    procedure InitNewGame;
    procedure ReDraw(ClearBackground:TBoolean);
  public
    { Public declarations }
  end;

var
  Main:TMain;

implementation

{$R *.DFM}

uses
  UNoughtsAndCrossesEngine;

var
  Engine:TNoughtsAndCrossesEngine;

const
  XOffset=10;
  YOffset=10;
  XGridSize=90;
  YGridSize=90;
  LineWidth=10;

  X1=XOffset;
  X2=X1+XGridSize;
  X3=X2+XGridSize;
  X4=X3+XGridSize;
  Y1=YOffset;
  Y2=Y1+YGridSize;
  Y3=Y2+YGridSize;
  Y4=Y3+YGridSize;

  MaxWidth=500;
  MaxHeight=340;
  
procedure TMain.FormCreate(Sender: TObject);
begin
  Engine:=TNoughtsAndCrossesEngine.Create;
  hBitmap_Nought:=TBitmap.Create;
  hBitmap_Cross:=TBitmap.Create;
  GameResults:=TGameResults.Create;

  InitNewGame;

  Width:=MaxWidth;
  Height:=MaxHeight;

  ComputerGoesFirst:=False;
  DisplayDebugInfo:=False;

  hBitmap_Nought.LoadFromResourceName(hInstance,'Bitmap_Nought');
  hBitmap_Cross.LoadFromResourceName(hInstance,'Bitmap_Cross');

  hComputerBitmap:=hBitmap_Nought;
  hPlayerBitmap:=hBitmap_Cross;
end;

procedure TMain.FormDestroy(Sender: TObject);
begin
  Engine.Free;
  hBitmap_Nought.Free;
  hBitmap_Cross.Free;
  GameResults.Free;
end;

procedure TMain.MessageHandler_WMGetMinMaxInfo(var WMGetMinMaxInfo:TWMGetMinMaxInfo);
begin
  with WMGetMinMaxInfo do
  begin
    MinMaxInfo^.ptMaxSize.X:=MaxWidth;
    MinMaxInfo^.ptMaxSize.Y:=MaxHeight;
    MinMaxInfo^.ptMaxTrackSize.X:=MaxWidth;
    MinMaxInfo^.ptMaxTrackSize.Y:=MaxHeight;
    Result:=0;
  end;
end;

procedure TMain.ReDraw(ClearBackground:TBoolean);
begin
  InvalidateRect(Handle,nil,ClearBackground);
end;

procedure TMain.FormPaint(Sender: TObject);
var
  i,j,Piece,X,Y,PieceIndex:TInteger;
begin
  if (Win=1) or (Win=2) then
  begin
    case WiningLineIndex of
      0: begin W1:=0; W2:=1; W3:=2; end;
      1: begin W1:=3; W2:=4; W3:=5; end;
      2: begin W1:=6; W2:=7; W3:=8; end;
      3: begin W1:=0; W2:=3; W3:=6; end;
      4: begin W1:=1; W2:=4; W3:=7; end;
      5: begin W1:=2; W2:=5; W3:=8; end;
      6: begin W1:=0; W2:=4; W3:=8; end;
      7: begin W1:=2; W2:=4; W3:=6; end;
    end;
  end;

  // Draw grid.
  Canvas.Pen.Width:=LineWidth;
  Canvas.Pen.Style:=psSolid;
  Canvas.Pen.Color:=clBlack;
  Canvas.MoveTo(X2,Y1); Canvas.LineTo(X2,Y4);
  Canvas.MoveTo(X3,Y1); Canvas.LineTo(X3,Y4);
  Canvas.MoveTo(X1,Y2); Canvas.LineTo(X4,Y2);
  Canvas.MoveTo(X1,Y3); Canvas.LineTo(X4,Y3);

  // Draw pieces.
  for i:=0 to 2 do
  begin
    for j:=0 to 2 do
    begin
      PieceIndex:=i*3+j;
      Piece:=Engine.Pieces[PieceIndex];
      X:=XOffset+XGridSize*j+(XGridSize div 2);
      Y:=YOffset+YGridSize*i+(YGridSize div 2);

      Canvas.CopyMode:=cmSrcAnd;

      if (Win=0) or (Win=3) or (not Highlight) or (Highlight and (PieceIndex<>W1) and (PieceIndex<>W2) and (PieceIndex<>W3)) then
      begin
        if Piece=1 then
        begin
          Canvas.Draw(X-(hComputerBitmap.Width div 2),Y-(hComputerBitmap.Height div 2),hComputerBitmap);
        end
        else if Piece=2 then
        begin
          Canvas.Draw(X-(hPlayerBitmap.Width div 2),Y-(hPlayerBitmap.Height div 2),hPlayerBitmap);
        end;
      end
      else
      begin
        Canvas.Pen.Width:=0;
        Canvas.Pen.Color:=clWhite;
        Canvas.Pen.Style:=psClear;
        Canvas.Brush.Color:=Color;
        Canvas.Rectangle(X-(XGridSize div 2)+(LineWidth div 2),Y-(YGridSize div 2)+(LineWidth div 2),
          X+(XGridSize div 2)-(LineWidth div 2),Y+(YGridSize div 2)-(LineWidth div 2));
      end;
    end;
  end;

  GameResults.Display(Canvas,370,60);

  if DisplayDebugInfo then
    Engine.DisplayDebugInfo(Canvas,370,160);
end;

function TMain.FindCell(X,Y:TInteger;var CellIndex:TInteger):TBoolean;
var
  HalfLineWidth:TInteger;
  X_Cell,Y_Cell:TInteger;
begin
  Result:=False;

  HalfLineWidth:=LineWidth div 2;
  X_Cell:=-1;
  Y_Cell:=-1;

  // See if column 0.
  if (X>(X1+HalfLineWidth)) and (X<(X2-HalfLineWidth)) then X_Cell:=0
  else
  // See if column 1.
  if (X>(X2+HalfLineWidth)) and (X<(X3-HalfLineWidth)) then X_Cell:=1
  else
  // See if column 2.
  if (X>(X3+HalfLineWidth)) and (X<(X4-HalfLineWidth)) then X_Cell:=2;

  // See if row 0.
  if (Y>(Y1+HalfLineWidth)) and (Y<(Y2-HalfLineWidth)) then Y_Cell:=0
  else
  // See if row 1.
  if (Y>(Y2+HalfLineWidth)) and (Y<(Y3-HalfLineWidth)) then Y_Cell:=1
  else
  // See if row 2.
  if (Y>(Y3+HalfLineWidth)) and (Y<(Y4-HalfLineWidth)) then Y_Cell:=2;

  if (X_Cell=-1) or (Y_Cell=-1) then Exit;

  CellIndex:=X_Cell+3*Y_Cell;
  Result:=True;
end;

procedure TMain.FormMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  CellIndex:TInteger;
  LineIndex:TInteger;
begin
  if Button<>mbLeft then Exit;
  
  if Win<>0 then Exit;

  if FindCell(X,Y,CellIndex) then
  begin
    if Engine.PlayerMove(CellIndex) then
    begin
      ReDraw(False);
      Update;

      case Engine.CheckForWin(LineIndex) of
        2:
        begin
          Win:=2; // Player wins.
          WiningLineIndex:=LineIndex;
          GameResults.AddGame(2,ComputerGoesFirst);
          ReDraw(False);
          Exit;
        end;

        3:
        begin
          Win:=3; // Draw.
          GameResults.AddGame(3,ComputerGoesFirst);
          ReDraw(False);
          Exit;
        end;
      end;

      Engine.CalculateComputerMove;
      ReDraw(False);
      Update;

      case Engine.CheckForWin(LineIndex) of
        1:
        begin
          Win:=1; // Computer wins.
          WiningLineIndex:=LineIndex;
          GameResults.AddGame(1,ComputerGoesFirst);
          ReDraw(False);
          Exit;
        end;

        3:
        begin
          Win:=3; // Draw.
          GameResults.AddGame(3,ComputerGoesFirst);
          ReDraw(False);
          Exit;
        end;
      end;
    end
    else
    begin
      Beep; Beep; Beep; Beep; Beep;
    end;
  end
  else
  begin
    Beep; Beep; Beep; Beep; Beep;
  end;
end;

procedure TMain.InitNewGame;
begin
  Engine.Init;
  Win:=0;

  if ComputerGoesFirst then
  begin
    Engine.CalculateComputerMove;
  end;
  
  ReDraw(True);
end;

procedure TMain.Button_NewGameClick(Sender: TObject);
begin
  InitNewGame;
end;

procedure TMain.TimerTimer(Sender: TObject);
var
  Rect:TRect;
begin
  Timer.Interval:=100;

  if Win<>0 then
  begin
    Timer.Interval:=350;
    Highlight:=not Highlight;
    Rect.Left:=X1;
    Rect.Right:=X4;
    Rect.Top:=Y1;
    Rect.Bottom:=Y4;
    InvalidateRect(Handle,@Rect,False);
  end;
end;

procedure TMain.MenuItem_ComputerGoesFirstClick(Sender: TObject);
begin
  ComputerGoesFirst:=not ComputerGoesFirst; 
end;

procedure TMain.Menu_OptionsClick(Sender: TObject);
begin
  MenuItem_ComputerGoesFirst.Checked:=ComputerGoesFirst;
  MenuItem_DisplayDebugInfo.Checked:=DisplayDebugInfo;
end;

procedure TMain.MenuItem_DisplayDebugInfoClick(Sender: TObject);
begin
  DisplayDebugInfo:=not DisplayDebugInfo;
  ReDraw(True);
end;

end.
