-- ***************************************************************************
--                      Maze Muncher - terminal_control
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
with Ada.Text_IO;

package Terminal_Control is
   
   procedure Clear_Screen;
   procedure Hide_Cursor;
   procedure Show_Cursor;
   procedure Move_Cursor (X, Y : Integer);
   procedure Set_Color (Foreground : Integer; Bright : Boolean := False);
   procedure Reset_Color;
   
   procedure Initialize_Terminal;
   procedure Restore_Terminal;
   
   function Key_Available return Boolean;
   function Get_Key return Character;
   
   -- Color constants
   Black   : constant := 0;
   Red     : constant := 1;
   Green   : constant := 2;
   Yellow  : constant := 3;
   Blue    : constant := 4;
   Magenta : constant := 5;
   Cyan    : constant := 6;
   White   : constant := 7;
   
end Terminal_Control;
