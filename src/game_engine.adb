-- ***************************************************************************
--                      Maze Muncher - game_engine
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
with Game_Map;
with Player;
with Ghosts;
with Ada.Text_IO; use Ada.Text_IO;
with Ada.Calendar; use Ada.Calendar;

package body Game_Engine is
   
   Current_State : Game_State := Menu;
   Last_Direction : Direction := None;
   Power_Pellet_Eaten : Boolean := False;
   Initial_Dots : Natural := 0;
   
   procedure Show_HUD is
   begin
      Move_Cursor(1, Map_Height + 2);
      Set_Color(White, True);
      Put("Score: ");
      Set_Color(Yellow, True);
      Put(Natural'Image(Player.Get_Score));
      Put("        ");  -- Clear extra digits
      
      Move_Cursor(20, Map_Height + 2);
      Set_Color(White, True);
      Put("Lives: ");
      Set_Color(Terminal_Control.Red, True);
      for I in 1..Player.Get_Lives loop
         Put("♥ ");
      end loop;
      Put("        ");  -- Clear extra hearts
      
      Move_Cursor(40, Map_Height + 2);
      Set_Color(White, True);
      Put("Dots: ");
      Set_Color(Yellow, True);
      Put(Natural'Image(Game_Map.Count_Dots));
      Put("        ");  -- Clear extra digits
      
      Reset_Color;
      Flush;
   end Show_HUD;
   
   procedure Show_Menu is
   begin
      Clear_Screen;
      Move_Cursor(10, 5);
      Set_Color(Yellow, True);
      Put("╔════════════════════════════╗");
      Move_Cursor(10, 6);
      Put("║     MAZE MUNCHER v1.0      ║");
      Move_Cursor(10, 7);
      Put("╚════════════════════════════╝");
      
      Move_Cursor(10, 9);
      Set_Color(White, True);
      Put("A Classic Maze Game in Ada!");
      
      Move_Cursor(10, 12);
      Set_Color(Terminal_Control.Cyan, False);
      Put("HOW TO PLAY:");
      Move_Cursor(10, 13);
      Put("  Arrow Keys - Move");
      Move_Cursor(10, 14);
      Put("  Q - Quit");
      
      Move_Cursor(10, 16);
      Put("  Eat all dots to win!");
      Move_Cursor(10, 17);
      Put("  Avoid ghosts (M)");
      Move_Cursor(10, 18);
      Put("  Eat power pellets (●) to turn");
      Move_Cursor(10, 19);
      Put("  ghosts blue and eat them!");
      
      Move_Cursor(10, 22);
      Set_Color(Yellow, True);
      Put("Press SPACE to start...");
      
      Reset_Color;
      Flush;
   end Show_Menu;
   
   procedure Show_Game_Over is
   begin
      Move_Cursor(10, Map_Height / 2);
      Set_Color(Terminal_Control.Red, True);
      Put("═══════════════════════════");
      Move_Cursor(10, Map_Height / 2 + 1);
      Put("     GAME OVER!");
      Move_Cursor(10, Map_Height / 2 + 2);
      Put("═══════════════════════════");
      
      Move_Cursor(10, Map_Height / 2 + 4);
      Set_Color(White, True);
      Put("Final Score: ");
      Set_Color(Yellow, True);
      Put(Natural'Image(Player.Get_Score));
      
      Move_Cursor(10, Map_Height / 2 + 6);
      Set_Color(Terminal_Control.Cyan, False);
      Put("Press SPACE to play again");
      Move_Cursor(10, Map_Height / 2 + 7);
      Put("Press Q to quit");
      
      Reset_Color;
      Flush;
   end Show_Game_Over;
   
   procedure Show_Victory is
   begin
      Move_Cursor(8, Map_Height / 2);
      Set_Color(Yellow, True);
      Put("═══════════════════════════════");
      Move_Cursor(8, Map_Height / 2 + 1);
      Put("     ★ VICTORY! ★");
      Move_Cursor(8, Map_Height / 2 + 2);
      Put("═══════════════════════════════");
      
      Move_Cursor(8, Map_Height / 2 + 4);
      Set_Color(White, True);
      Put("You ate all the dots!");
      Move_Cursor(8, Map_Height / 2 + 5);
      Put("Final Score: ");
      Set_Color(Yellow, True);
      Put(Natural'Image(Player.Get_Score));
      
      Move_Cursor(8, Map_Height / 2 + 7);
      Set_Color(Terminal_Control.Cyan, False);
      Put("Press SPACE to play again");
      Move_Cursor(8, Map_Height / 2 + 8);
      Put("Press Q to quit");
      
      Reset_Color;
      Flush;
   end Show_Victory;
   
   procedure Process_Input is
      C : Character;
   begin
      C := Get_Key;
      
      if C = ASCII.NUL then
         return;
      end if;
      
      if C = 'q' or C = 'Q' then
         Current_State := Game_Over;
         return;
      end if;
      
      if Current_State = Menu or Current_State = Game_Over or Current_State = Victory then
         if C = ' ' then
            Clear_Screen;
            Current_State := Playing;
            Game_Map.Initialize_Map;
            Player.Initialize(14, 23);
            Ghosts.Initialize;
            Initial_Dots := Game_Map.Count_Dots;
         elsif C = 'q' or C = 'Q' then
            Current_State := Game_Over;
         end if;
         return;
      end if;
      
      -- Arrow keys produce escape sequences
      if C = ASCII.ESC then
         C := Get_Key;
         if C = '[' then
            C := Get_Key;
            case C is
               when 'A' => Last_Direction := Up;
               when 'B' => Last_Direction := Down;
               when 'C' => Last_Direction := Right;
               when 'D' => Last_Direction := Left;
               when others => null;
            end case;
         end if;
      -- Also support WASD
      elsif C = 'w' or C = 'W' then
         Last_Direction := Up;
      elsif C = 's' or C = 'S' then
         Last_Direction := Down;
      elsif C = 'a' or C = 'A' then
         Last_Direction := Left;
      elsif C = 'd' or C = 'D' then
         Last_Direction := Right;
      end if;
   end Process_Input;
   
   procedure Initialize is
   begin
      Terminal_Control.Initialize_Terminal;
      Current_State := Menu;
   end Initialize;
   
   procedure Run is
      Frame_Duration : constant Duration := 0.15;  -- ~6-7 FPS
      Next_Frame : Time;
   begin
      Show_Menu;
      
      loop
         Next_Frame := Clock + Frame_Duration;
         
         Process_Input;
         
         case Current_State is
            when Menu =>
               null;  -- Menu already shown
               
            when Playing =>
               -- Update game state
               Player.Update(Last_Direction);
               
               -- Check collision after player moves
               if Ghosts.Check_Collision(Player.Get_Position) then
                  Player.Lose_Life;
                  if Player.Is_Alive then
                     Player.Reset_Position;
                     Ghosts.Initialize;
                     delay 1.0;
                  else
                     Current_State := Game_Over;
                  end if;
               end if;
               
               -- Check if power pellet was just eaten
               if Player.Power_Pellet_Eaten then
                  Ghosts.Set_Frightened_Mode(30);  -- 30 frames of frightened mode
               end if;
               
               Ghosts.Update_All;
               
               -- Check collision again after ghosts move
               if Ghosts.Check_Collision(Player.Get_Position) then
                  Player.Lose_Life;
                  if Player.Is_Alive then
                     Player.Reset_Position;
                     Ghosts.Initialize;
                     delay 1.0;
                  else
                     Current_State := Game_Over;
                  end if;
               end if;
               
               -- Check win condition
               if Game_Map.Count_Dots = 0 then
                  Current_State := Victory;
               end if;
               
               -- Render
               Game_Map.Render_Map;
               Player.Render;
               Ghosts.Render_All;
               Show_HUD;
               
            when Game_Over =>
               Show_Game_Over;
               
            when Victory =>
               Show_Victory;
         end case;
         
         exit when Current_State = Game_Over and then (Get_Key = 'q' or Get_Key = 'Q');
         
         delay until Next_Frame;
      end loop;
   end Run;
   
   procedure Cleanup is
   begin
      Terminal_Control.Restore_Terminal;
      Clear_Screen;
      Move_Cursor(1, 1);
      Put_Line("Thanks for playing Maze Muncher!");
   end Cleanup;
   
end Game_Engine;
