-- ***************************************************************************
--                      Maze Muncher - player
--
--           Copyright (C) 2026 By Ulrik Hørlyk Hjort
--
-- Permission is hereby granted, free of charge, to any person obtaining
-- a copy of this software and associated documentation files (the
-- "Software"), to deal in the Software without restriction, including
-- without limitation the rights to use, copy, modify, merge, publish,
-- distribute, sublicense, and/or sell copies of the Software, and to
-- permit persons to whom the Software is furnished to do so, subject to
-- the following conditions:
--
-- The above copyright notice and this permission notice shall be
-- included in all copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
-- EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
-- MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
-- NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE
-- LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION
-- OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION
-- WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
-- ***************************************************************************
with Terminal_Control; use Terminal_Control;
with Ada.Text_IO; use Ada.Text_IO;

package body Player is
   
   Player_Pos : Position;
   Start_Pos : Position;
   Player_Score : Natural := 0;
   Player_Lives : Natural := 3;
   Mouth_Open : Boolean := True;
   Just_Ate_Power_Pellet : Boolean := False;
   
   procedure Initialize (Start_X, Start_Y : Integer) is
   begin
      Player_Pos.X := Start_X;
      Player_Pos.Y := Start_Y;
      Start_Pos.X := Start_X;
      Start_Pos.Y := Start_Y;
      Player_Score := 0;
      Player_Lives := 3;
   end Initialize;
   
   procedure Update (Dir : Direction) is
      New_X : Integer := Player_Pos.X;
      New_Y : Integer := Player_Pos.Y;
      Cell : Cell_Type;
   begin
      -- Reset power pellet flag
      Just_Ate_Power_Pellet := False;
      
      -- Calculate new position
      case Dir is
         when Up    => New_Y := Player_Pos.Y - 1;
         when Down  => New_Y := Player_Pos.Y + 1;
         when Left  => New_X := Player_Pos.X - 1;
         when Right => New_X := Player_Pos.X + 1;
         when None  => null;
      end case;
      
      -- Handle wrap-around tunnels (at Y=15)
      if New_Y = 15 then
         if New_X < 1 then
            New_X := Map_Width;
         elsif New_X > Map_Width then
            New_X := 1;
         end if;
      end if;
      
      -- Check collision with walls
      Cell := Game_Map.Get_Cell(New_X, New_Y);
      
      if Cell /= Wall then
         Player_Pos.X := New_X;
         Player_Pos.Y := New_Y;
         
         -- Collect dots
         if Cell = Dot then
            Game_Map.Set_Cell(New_X, New_Y, Empty);
            Player_Score := Player_Score + 10;
         elsif Cell = Power_Pellet then
            Game_Map.Set_Cell(New_X, New_Y, Empty);
            Player_Score := Player_Score + 50;
            Just_Ate_Power_Pellet := True;
         end if;
      end if;
      
      -- Toggle mouth animation
      Mouth_Open := not Mouth_Open;
   end Update;
   
   procedure Render is
      C : Character;
   begin
      Move_Cursor(Player_Pos.X, Player_Pos.Y);
      Set_Color(Yellow, True);
      
      if Mouth_Open then
         Put("C");
      else
         Put("O");
      end if;
      
      Reset_Color;
   end Render;
   
   function Get_Position return Position is
   begin
      return Player_Pos;
   end Get_Position;
   
   function Get_Score return Natural is
   begin
      return Player_Score;
   end Get_Score;
   
   function Get_Lives return Natural is
   begin
      return Player_Lives;
   end Get_Lives;
   
   procedure Add_Score (Points : Natural) is
   begin
      Player_Score := Player_Score + Points;
   end Add_Score;
   
   procedure Lose_Life is
   begin
      if Player_Lives > 0 then
         Player_Lives := Player_Lives - 1;
      end if;
   end Lose_Life;
   
   procedure Reset_Position is
   begin
      Player_Pos := Start_Pos;
   end Reset_Position;
   
   function Is_Alive return Boolean is
   begin
      return Player_Lives > 0;
   end Is_Alive;
   
   function Power_Pellet_Eaten return Boolean is
   begin
      return Just_Ate_Power_Pellet;
   end Power_Pellet_Eaten;
   
end Player;
