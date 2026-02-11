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
with Ada.Text_IO; use Ada.Text_IO;
with Interfaces.C;

package body Terminal_Control is
   
   procedure Clear_Screen is
   begin
      Put (ASCII.ESC & "[2J");
      Put (ASCII.ESC & "[H");
      Flush;
   end Clear_Screen;
   
   procedure Hide_Cursor is
   begin
      Put (ASCII.ESC & "[?25l");
      Flush;
   end Hide_Cursor;
   
   procedure Show_Cursor is
   begin
      Put (ASCII.ESC & "[?25h");
      Flush;
   end Show_Cursor;
   
   procedure Move_Cursor (X, Y : Integer) is
   begin
      Put (ASCII.ESC & "[" & Integer'Image(Y)(2..Integer'Image(Y)'Last) & 
           ";" & Integer'Image(X)(2..Integer'Image(X)'Last) & "H");
      Flush;
   end Move_Cursor;
   
   procedure Set_Color (Foreground : Integer; Bright : Boolean := False) is
      Color_Code : Integer := 30 + Foreground;
   begin
      if Bright then
         Put (ASCII.ESC & "[1;" & Integer'Image(Color_Code)(2..Integer'Image(Color_Code)'Last) & "m");
      else
         Put (ASCII.ESC & "[0;" & Integer'Image(Color_Code)(2..Integer'Image(Color_Code)'Last) & "m");
      end if;
      Flush;
   end Set_Color;
   
   procedure Reset_Color is
   begin
      Put (ASCII.ESC & "[0m");
      Flush;
   end Reset_Color;
   
   procedure Initialize_Terminal is
      Result : Integer;
      function C_System (Command : Interfaces.C.char_array) return Integer;
      pragma Import (C, C_System, "system");
   begin
      Result := C_System (Interfaces.C.To_C ("stty -echo -icanon min 0 time 0"));
      Hide_Cursor;
      Clear_Screen;
   end Initialize_Terminal;
   
   procedure Restore_Terminal is
      Result : Integer;
      function C_System (Command : Interfaces.C.char_array) return Integer;
      pragma Import (C, C_System, "system");
   begin
      Show_Cursor;
      Reset_Color;
      Result := C_System (Interfaces.C.To_C ("stty echo icanon"));
   end Restore_Terminal;
   
   function Key_Available return Boolean is
   begin
      -- In non-canonical mode with min=0, Get_Immediate returns immediately
      return not End_Of_File;
   end Key_Available;
   
   function Get_Key return Character is
      C : Character;
      Available : Boolean;
   begin
      Get_Immediate (C, Available);
      if Available then
         return C;
      else
         return ASCII.NUL;
      end if;
   end Get_Key;
   
end Terminal_Control;
