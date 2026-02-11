-- ***************************************************************************
--                      Maze Muncher - game_types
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
package Game_Types is
   
   type Direction is (Up, Down, Left, Right, None);
   
   type Position is record
      X : Integer;
      Y : Integer;
   end record;
   
   type Cell_Type is (Wall, Empty, Dot, Power_Pellet, Ghost_Home);
   
   type Ghost_Mode is (Chase, Scatter, Frightened, Dead);
   
   type Ghost_Color is (Red, Pink, Cyan, Orange);
   
   Map_Width  : constant := 28;
   Map_Height : constant := 31;
   
   type Map_Array is array (1..Map_Height, 1..Map_Width) of Cell_Type;
   
end Game_Types;
