-- ***************************************************************************
--                      Maze Muncher - game_map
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
with Game_Types; use Game_Types;
with Terminal_Control; use Terminal_Control;
with Ada.Text_IO; use Ada.Text_IO;

package body Game_Map is
   
   Game_Map_Data : Map_Array;
   
   procedure Initialize_Map is
   begin
      -- Create a maze with single-character-wide corridors (actual 1-char paths)
      
      -- Fill everything with walls first
      for Y in 1..Map_Height loop
         for X in 1..Map_Width loop
            Game_Map_Data(Y, X) := Wall;
         end loop;
      end loop;
      
      -- Create narrow corridors - only odd-numbered rows/columns for paths
      -- This creates a grid where corridors are 1 char wide with walls between
      
      -- Horizontal corridors (1 char wide)
      for X in 2..Map_Width-1 loop
         Game_Map_Data(3, X) := Empty;
         Game_Map_Data(7, X) := Empty;
         Game_Map_Data(11, X) := Empty;
         Game_Map_Data(19, X) := Empty;
         Game_Map_Data(23, X) := Empty;
         Game_Map_Data(27, X) := Empty;
      end loop;
      
      -- Vertical corridors (1 char wide) 
      for Y in 2..Map_Height-1 loop
         Game_Map_Data(Y, 3) := Empty;
         Game_Map_Data(Y, 7) := Empty;
         Game_Map_Data(Y, 11) := Empty;
         Game_Map_Data(Y, 17) := Empty;
         Game_Map_Data(Y, 21) := Empty;
         Game_Map_Data(Y, 25) := Empty;
      end loop;
      
      -- Add some additional vertical connectors for variety
      for Y in 3..6 loop
         Game_Map_Data(Y, 5) := Empty;
         Game_Map_Data(Y, 9) := Empty;
         Game_Map_Data(Y, 19) := Empty;
         Game_Map_Data(Y, 23) := Empty;
      end loop;
      
      for Y in 8..10 loop
         Game_Map_Data(Y, 5) := Empty;
         Game_Map_Data(Y, 9) := Empty;
         Game_Map_Data(Y, 13) := Empty;
         Game_Map_Data(Y, 15) := Empty;
         Game_Map_Data(Y, 19) := Empty;
         Game_Map_Data(Y, 23) := Empty;
      end loop;
      
      -- Ghost home area (center box)
      for Y in 13..17 loop
         for X in 11..17 loop
            Game_Map_Data(Y, X) := Ghost_Home;
         end loop;
      end loop;
      
      -- Corridors around ghost home
      for Y in 12..18 loop
         Game_Map_Data(Y, 9) := Empty;
         Game_Map_Data(Y, 19) := Empty;
      end loop;
      
      for X in 10..18 loop
         Game_Map_Data(12, X) := Empty;
         Game_Map_Data(18, X) := Empty;
      end loop;
      
      -- Create tunnels (wrap-around corridors) at Y=15 (middle of ghost home)
      for X in 1..Map_Width loop
         Game_Map_Data(15, X) := Empty;
      end loop;
      
      -- Lower section connectors
      for Y in 20..22 loop
         Game_Map_Data(Y, 5) := Empty;
         Game_Map_Data(Y, 9) := Empty;
         Game_Map_Data(Y, 13) := Empty;
         Game_Map_Data(Y, 15) := Empty;
         Game_Map_Data(Y, 19) := Empty;
         Game_Map_Data(Y, 23) := Empty;
      end loop;
      
      for Y in 24..26 loop
         Game_Map_Data(Y, 5) := Empty;
         Game_Map_Data(Y, 9) := Empty;
         Game_Map_Data(Y, 19) := Empty;
         Game_Map_Data(Y, 23) := Empty;
      end loop;
      
      for Y in 28..29 loop
         Game_Map_Data(Y, 5) := Empty;
         Game_Map_Data(Y, 9) := Empty;
         Game_Map_Data(Y, 13) := Empty;
         Game_Map_Data(Y, 15) := Empty;
         Game_Map_Data(Y, 19) := Empty;
         Game_Map_Data(Y, 23) := Empty;
      end loop;
      
      -- Add some horizontal connectors for complexity
      for X in 4..6 loop
         Game_Map_Data(5, X) := Empty;
         Game_Map_Data(9, X) := Empty;
         Game_Map_Data(21, X) := Empty;
         Game_Map_Data(25, X) := Empty;
      end loop;
      
      for X in 8..10 loop
         Game_Map_Data(5, X) := Empty;
         Game_Map_Data(9, X) := Empty;
         Game_Map_Data(21, X) := Empty;
         Game_Map_Data(25, X) := Empty;
      end loop;
      
      for X in 18..20 loop
         Game_Map_Data(5, X) := Empty;
         Game_Map_Data(9, X) := Empty;
         Game_Map_Data(21, X) := Empty;
         Game_Map_Data(25, X) := Empty;
      end loop;
      
      for X in 22..24 loop
         Game_Map_Data(5, X) := Empty;
         Game_Map_Data(9, X) := Empty;
         Game_Map_Data(21, X) := Empty;
         Game_Map_Data(25, X) := Empty;
      end loop;
      
      -- Center horizontal passages
      for X in 12..16 loop
         Game_Map_Data(15, X) := Empty;
      end loop;
      
      -- Additional dead-ends and T-junctions
      Game_Map_Data(4, 5) := Empty;
      Game_Map_Data(4, 9) := Empty;
      Game_Map_Data(4, 13) := Empty;
      Game_Map_Data(4, 15) := Empty;
      Game_Map_Data(4, 19) := Empty;
      Game_Map_Data(4, 23) := Empty;
      
      Game_Map_Data(26, 13) := Empty;
      Game_Map_Data(26, 15) := Empty;
      
      -- Place dots in all empty spaces
      for Y in 2..Map_Height-1 loop
         for X in 2..Map_Width-1 loop
            if Game_Map_Data(Y, X) = Empty then
               Game_Map_Data(Y, X) := Dot;
            end if;
         end loop;
      end loop;
      
      -- Place power pellets in corners
      Game_Map_Data(3, 3) := Power_Pellet;
      Game_Map_Data(3, 25) := Power_Pellet;
      Game_Map_Data(27, 3) := Power_Pellet;
      Game_Map_Data(27, 25) := Power_Pellet;
      
   end Initialize_Map;
   
   function Get_Cell (X, Y : Integer) return Cell_Type is
   begin
      if X < 1 or X > Map_Width or Y < 1 or Y > Map_Height then
         return Wall;
      end if;
      return Game_Map_Data(Y, X);
   end Get_Cell;
   
   procedure Set_Cell (X, Y : Integer; Cell : Cell_Type) is
   begin
      if X >= 1 and X <= Map_Width and Y >= 1 and Y <= Map_Height then
         Game_Map_Data(Y, X) := Cell;
      end if;
   end Set_Cell;
   
   procedure Render_Map is
   begin
      Move_Cursor(1, 1);
      
      for Y in 1..Map_Height loop
         for X in 1..Map_Width loop
            case Game_Map_Data(Y, X) is
               when Wall =>
                  Set_Color(Blue, True);
                  Put("█");
               when Dot =>
                  Set_Color(Yellow, False);
                  Put("·");
               when Power_Pellet =>
                  Set_Color(Yellow, True);
                  Put("●");
               when Empty =>
                  Put(" ");
               when Ghost_Home =>
                  Put(" ");
            end case;
         end loop;
         New_Line;
      end loop;
      Reset_Color;
   end Render_Map;
   
   function Count_Dots return Natural is
      Count : Natural := 0;
   begin
      for Y in 1..Map_Height loop
         for X in 1..Map_Width loop
            if Game_Map_Data(Y, X) = Dot or Game_Map_Data(Y, X) = Power_Pellet then
               Count := Count + 1;
            end if;
         end loop;
      end loop;
      return Count;
   end Count_Dots;
   
   function Get_Map return Map_Array is
   begin
      return Game_Map_Data;
   end Get_Map;
   
end Game_Map;
