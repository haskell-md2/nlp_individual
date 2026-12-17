with Ada.Text_IO;               use Ada.Text_IO;
with Ada.Long_Float_Text_IO;
with Ada.Containers;
with Ada.Containers.Vectors;
with Ada.Strings;               use Ada.Strings;
with Ada.Strings.Unbounded;     use Ada.Strings.Unbounded;
with Ada.Strings.Fixed;         use Ada.Strings.Fixed;
with Ada.Exceptions;            use Ada.Exceptions;
with Ada.Command_Line;

procedure Main is

   type Point is record
      X : Long_Float;
      Y : Long_Float;
   end record;

   function "=" (Left, Right : Point) return Boolean is
     (Left.X = Right.X and Left.Y = Right.Y);

   use type Ada.Containers.Count_Type;

   package Point_Vectors is new Ada.Containers.Vectors
     (Index_Type   => Positive,
      Element_Type => Point);

   use Point_Vectors;

   package Polygon_Vectors is new Ada.Containers.Vectors
     (Index_Type   => Positive,
      Element_Type => Point_Vectors.Vector);



   task type Polygon_Worker (Id : Positive) is
      entry Start (Vertices : Point_Vectors.Vector);
      entry Get_Result (Area : out Long_Float);
   end Polygon_Worker;

   type Worker_Access is access Polygon_Worker;

   type Worker_Array is
     array (Positive range <>) of Worker_Access;




  function Calculate_Area
     (Vertices : Point_Vectors.Vector) return Long_Float
   is
      Sum : Long_Float := 0.0;
      J   : Positive;
   begin 
      if Vertices.Length < 3 then
         raise Constraint_Error with
           "A polygon must have at least three vertices";
      end if;

      for I in Vertices.First_Index .. Vertices.Last_Index loop

         if I = Vertices.Last_Index then
            J := Vertices.First_Index;
         else
            J := I + 1;
         end if;

         Sum := Sum
           + Vertices.Element (I).X * Vertices.Element (J).Y
           - Vertices.Element (J).X * Vertices.Element (I).Y;

      end loop;

      return abs Sum / 2.0;
   end Calculate_Area;


   task body Polygon_Worker is
      Computed_Area : Long_Float := 0.0;
      Local_Vertices : Point_Vectors.Vector;
   begin

      accept Start (Vertices : Point_Vectors.Vector) do
         Local_Vertices := Vertices;

         Put_Line
         ("[Task" & Positive'Image (Id) &
            "] Received polygon");
      end Start;

      Computed_Area := Calculate_Area (Local_Vertices);

      Put_Line
      ("[Task" & Positive'Image (Id) &
         "] Calculation completed");

      accept Get_Result (Area : out Long_Float) do
         Area := Computed_Area;
      end Get_Result;

   end Polygon_Worker;


   function Is_Whitespace (C : Character) return Boolean is
   begin
      return C = ' ' or else C = Character'Val (9)
            or else C = ASCII.CR;
   end Is_Whitespace;

   procedure Parse_Point
   (Line : String;
      P    : out Point)
   is
      Position : Integer := Line'First;

      function Read_Token return String is
         First : Integer;
      begin

         while Position <= Line'Last
         and then Is_Whitespace (Line (Position))
         loop
            Position := Position + 1;
         end loop;

         if Position > Line'Last then
            raise Constraint_Error with "Missing coordinate";
         end if;

         First := Position;

         while Position <= Line'Last
         and then not Is_Whitespace (Line (Position))
         loop
            Position := Position + 1;
         end loop;

         return Line (First .. Position - 1);
      end Read_Token;

      Token_X : constant String := Read_Token;
      Token_Y : constant String := Read_Token;

   begin

      while Position <= Line'Last
      and then Is_Whitespace (Line (Position))
      loop
         Position := Position + 1;
      end loop;

      if Position <= Line'Last then
         raise Constraint_Error with
         "Unexpected data: " & Line (Position .. Line'Last);
      end if;

      P.X := Long_Float'Value (Token_X);
      P.Y := Long_Float'Value (Token_Y);

   exception
      when Constraint_Error =>
         raise Constraint_Error with
         "Invalid coordinate line: [" & Line & "]";
   end Parse_Point;


   procedure Load_Polygons
     (File_Name : String;
      Result    : in out Polygon_Vectors.Vector)
   is
      Input       : File_Type;
      Line        : Unbounded_String;
      Current     : Point_Vectors.Vector;
      P           : Point;
      Line_Text   : String (1 .. 1);
      pragma Unreferenced (Line_Text);

   begin
      Open (Input, In_File, File_Name);

      while not End_Of_File (Input) loop

         declare
            Text : constant String := Get_Line (Input);
         begin

            if (for all C of Text => Is_Whitespace (C)) then

               if not Current.Is_Empty then
                  if Current.Length < 3 then
                     raise Constraint_Error with
                       "A polygon must have at least three vertices";
                  end if;

                  Result.Append (Current);
                  Current.Clear;
               end if;

            else

               Parse_Point (Text, P);
               Current.Append (P);

            end if;

         end;

      end loop;


      if not Current.Is_Empty then

         if Current.Length < 3 then
            raise Constraint_Error with
              "A polygon must have at least three vertices";
         end if;

         Result.Append (Current);

      end if;
      Close (Input);

   exception
      when others =>
         if Is_Open (Input) then
            Close (Input);
         end if;

         raise;

   end Load_Polygons;

   Polygons : Polygon_Vectors.Vector;
   Workers  : Worker_Array (1 .. 1);
   pragma Unreferenced (Workers);

begin

   Put_Line ("=== Parallel Polygon Area Calculator ===");
   New_Line;

   declare
      File_Name : constant String :=
        (if Ada.Command_Line.Argument_Count >= 1
         then Ada.Command_Line.Argument (1)
         else "input.txt");
   begin

      Load_Polygons (File_Name, Polygons);

      if Polygons.Is_Empty then
         raise Constraint_Error with
           "Input file contains no polygons";
      end if;

      declare
         N : constant Positive :=
           Positive (Polygons.Length);
         Tasks : Worker_Array (1 .. N);
         Areas : array (1 .. N) of Long_Float;
         Total_Area : Long_Float := 0.0;

      begin

         Put_Line
           ("Number of polygons:" & Positive'Image (N));
         New_Line;

         for I in 1 .. N loop
            Tasks (I) := new Polygon_Worker (I);
         end loop;

         Put_Line ("Starting parallel calculations...");
         New_Line;

         for I in 1 .. N loop
            Tasks (I).Start (Polygons.Element (I));
         end loop;

         for I in 1 .. N loop
            Tasks (I).Get_Result (Areas (I));
         end loop;

         Put_Line ("=== Results ===");
         for I in 1 .. N loop
            Put ("Polygon");
            Put (Positive'Image (I));
            Put (": ");

            Ada.Long_Float_Text_IO.Put
              (Item => Areas (I),
               Fore => 1,
               Aft  => 2,
               Exp  => 0);

            New_Line;

            Total_Area := Total_Area + Areas (I);

         end loop;

         New_Line;
         Put ("Total area: ");
         Ada.Long_Float_Text_IO.Put
           (Item => Total_Area,
            Fore => 1,
            Aft  => 2,
            Exp  => 0);
         New_Line;
      end;
   end;

exception
   when E : others =>
      Put_Line
        (Standard_Error,
         "Error: " & Exception_Message (E));
      Ada.Command_Line.Set_Exit_Status
        (Ada.Command_Line.Failure);

end Main;
