-- ***************************************************************************
--                      Maze Muncher - ghosts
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
with Game_Map;
with Ada.Numerics.Discrete_Random;

package body Ghosts is
   
   All_Ghosts : Ghost_Array;
   Frightened_Timer : Natural := 0;
   
   type Direction_Choice is (Up, Down, Left, Right);
   package Random_Direction is new Ada.Numerics.Discrete_Random(Direction_Choice);
   Gen : Random_Direction.Generator;
   
   procedure Initialize is
   begin
      Random_Direction.Reset(Gen);
      
      -- Red ghost (Blinky) - top left area on corridor
      All_Ghosts(1).Pos.X := 7;
      All_Ghosts(1).Pos.Y := 7;
      All_Ghosts(1).Color := Game_Types.Red;
      All_Ghosts(1).Mode := Chase;
      All_Ghosts(1).Direction := Right;
      
      -- Pink ghost (Pinky) - top right area on corridor
      All_Ghosts(2).Pos.X := 21;
      All_Ghosts(2).Pos.Y := 7;
      All_Ghosts(2).Color := Game_Types.Pink;
      All_Ghosts(2).Mode := Chase;
      All_Ghosts(2).Direction := Left;
      
      -- Cyan ghost (Inky) - middle left on corridor
      All_Ghosts(3).Pos.X := 7;
      All_Ghosts(3).Pos.Y := 19;
      All_Ghosts(3).Color := Game_Types.Cyan;
      All_Ghosts(3).Mode := Chase;
      All_Ghosts(3).Direction := Right;
      
      -- Orange ghost (Clyde) - middle right on corridor
      All_Ghosts(4).Pos.X := 21;
      All_Ghosts(4).Pos.Y := 19;
      All_Ghosts(4).Color := Game_Types.Orange;
      All_Ghosts(4).Mode := Chase;
      All_Ghosts(4).Direction := Left;
   end Initialize;
   
   function Get_Valid_Directions (Pos : Position) return Natural is
      Count : Natural := 0;
   begin
      if Game_Map.Get_Cell(Pos.X, Pos.Y - 1) /= Wall then Count := Count + 1; end if;
      if Game_Map.Get_Cell(Pos.X, Pos.Y + 1) /= Wall then Count := Count + 1; end if;
      if Game_Map.Get_Cell(Pos.X - 1, Pos.Y) /= Wall then Count := Count + 1; end if;
      if Game_Map.Get_Cell(Pos.X + 1, Pos.Y) /= Wall then Count := Count + 1; end if;
      return Count;
   end Get_Valid_Directions;
   
   procedure Update_Ghost (G : in out Ghost) is
      New_X : Integer := G.Pos.X;
      New_Y : Integer := G.Pos.Y;
      Cell : Cell_Type;
      Tries : Natural := 0;
      New_Dir : Direction_Choice;
   begin
      -- Simple AI: try to move in current direction, if blocked choose random valid direction
      loop
         New_X := G.Pos.X;
         New_Y := G.Pos.Y;
         
         case G.Direction is
            when Up    => New_Y := New_Y - 1;
            when Down  => New_Y := New_Y + 1;
            when Left  => New_X := New_X - 1;
            when Right => New_X := New_X + 1;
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
         
         Cell := Game_Map.Get_Cell(New_X, New_Y);
         
         if Cell /= Wall then
            G.Pos.X := New_X;
            G.Pos.Y := New_Y;
            exit;
         else
            -- Choose a new random direction
            New_Dir := Random_Direction.Random(Gen);
            case New_Dir is
               when Direction_Choice'(Up)    => G.Direction := Up;
               when Direction_Choice'(Down)  => G.Direction := Down;
               when Direction_Choice'(Left)  => G.Direction := Left;
               when Direction_Choice'(Right) => G.Direction := Right;
            end case;
            
            Tries := Tries + 1;
            exit when Tries > 4;
         end if;
      end loop;
   end Update_Ghost;
   
   procedure Update_All is
   begin
      if Frightened_Timer > 0 then
         Frightened_Timer := Frightened_Timer - 1;
         if Frightened_Timer = 0 then
            for I in All_Ghosts'Range loop
               All_Ghosts(I).Mode := Chase;
            end loop;
         end if;
      end if;
      
      for I in All_Ghosts'Range loop
         Update_Ghost(All_Ghosts(I));
      end loop;
   end Update_All;
   
   procedure Render_All is
   begin
      for I in All_Ghosts'Range loop
         Move_Cursor(All_Ghosts(I).Pos.X, All_Ghosts(I).Pos.Y);
         
         if All_Ghosts(I).Mode = Frightened then
            Set_Color(Terminal_Control.Blue, False);
            Put("ω");
         else
            case All_Ghosts(I).Color is
               when Game_Types.Red =>
                  Set_Color(Terminal_Control.Red, True);
                  Put("M");
               when Game_Types.Pink =>
                  Set_Color(Terminal_Control.Magenta, True);
                  Put("M");
               when Game_Types.Cyan =>
                  Set_Color(Terminal_Control.Cyan, True);
                  Put("M");
               when Game_Types.Orange =>
                  Set_Color(Terminal_Control.Yellow, False);
                  Put("M");
            end case;
         end if;
      end loop;
      Reset_Color;
   end Render_All;
   
   function Check_Collision (Pos : Position) return Boolean is
   begin
      for I in All_Ghosts'Range loop
         if All_Ghosts(I).Pos.X = Pos.X and All_Ghosts(I).Pos.Y = Pos.Y then
            if All_Ghosts(I).Mode = Frightened then
               -- Ghost eaten, reset to center of ghost home
               All_Ghosts(I).Pos.X := 14;
               All_Ghosts(I).Pos.Y := 15;
               All_Ghosts(I).Mode := Chase;
               return False;  -- Not fatal for player
            else
               return True;  -- Fatal collision
            end if;
         end if;
      end loop;
      return False;
   end Check_Collision;
   
   procedure Set_Frightened_Mode (Duration : Natural) is
   begin
      Frightened_Timer := Duration;
      for I in All_Ghosts'Range loop
         All_Ghosts(I).Mode := Frightened;
      end loop;
   end Set_Frightened_Mode;
   
   function Get_Ghosts return Ghost_Array is
   begin
      return All_Ghosts;
   end Get_Ghosts;
   
end Ghosts;
