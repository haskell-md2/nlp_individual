let trim s = String.trim s

let starts_with ~prefix s =
  let lp = String.length prefix in
  String.length s >= lp && String.sub s 0 lp = prefix

let hex_digit c =
  match c with
  | '0' .. '9' -> Char.code c - Char.code '0'
  | 'a' .. 'f' -> Char.code c - Char.code 'a' + 10
  | 'A' .. 'F' -> Char.code c - Char.code 'A' + 10
  | _ -> failwith "bad hex digit"

let parse_hex s =
  let s = trim s in
  if String.length s < 1 || s.[0] <> '#' then failwith "not hex color";
  let hex = String.sub s 1 (String.length s - 1) in
  let hlen = String.length hex in
  let byte i =
    let hi = hex_digit hex.[i] in
    let lo = hex_digit hex.[i + 1] in
    (hi lsl 4) lor lo
  in
  match hlen with
  | 6 -> (byte 0, byte 2, byte 4)
  | 3 ->
      let expand i = hex_digit hex.[i] * 17 in
      (expand 0, expand 1, expand 2)
  | _ -> failwith "hex color must be #RRGGBB or #RGB"

let parse_int s =
  let s = trim s in
  if s = "" then failwith "empty integer";
  let n = String.length s in
  let rec loop i acc =
    if i >= n then acc
    else
      match s.[i] with
      | '0' .. '9' ->
          loop (i + 1) (acc * 10 + (Char.code s.[i] - Char.code '0'))
      | _ -> failwith "bad integer"
  in
  loop 0 0

let parse_rgb s =
  let s = trim s in
  let low = String.lowercase_ascii s in
  if not (starts_with ~prefix:"rgb(" low) then failwith "not rgb() color";
  let close =
    try String.index s ')'
    with Not_found -> failwith "missing ')' in rgb()"
  in
  if close < 4 then failwith "bad rgb()";
  let inside = String.sub s 4 (close - 4) in
  match String.split_on_char ',' inside with
  | [a; b; c] ->
      let r = parse_int a in
      let g = parse_int b in
      let bl = parse_int c in
      if r < 0 || r > 255 || g < 0 || g > 255 || bl < 0 || bl > 255
      then failwith "rgb component out of range";
      (r, g, bl)
  | _ -> failwith "rgb() expects 3 components"

let parse_color v =
  let v = trim v in
  if v <> "" && v.[0] = '#' then parse_hex v
  else parse_rgb v

(* Найти ':' после имени переменной, не выходя за строку/объявление *)
let find_colon s start =
  let n = String.length s in
  let rec loop i =
    if i >= n then None
    else
      match s.[i] with
      | ':' -> Some i
      | '\n' | ';' -> None
      | _ -> loop (i + 1)
  in
  loop start

let find_semicolon s start =
  let n = String.length s in
  let rec loop i =
    if i >= n then None
    else if s.[i] = ';' then Some i
    else loop (i + 1)
  in
  loop start

let skip_comment s start =
  let n = String.length s in
  let rec loop i =
    if i + 1 >= n then n
    else if s.[i] = '*' && s.[i + 1] = '/' then i + 2
    else loop (i + 1)
  in
  loop start


let parse_css content =
  let n = String.length content in
  let rec loop i acc =
    if i >= n then List.rev acc
    else if i + 1 < n && content.[i] = '/' && content.[i + 1] = '*' then
      loop (skip_comment content (i + 2)) acc
    else if i + 1 < n && content.[i] = '-' && content.[i + 1] = '-' then
      begin
        match find_colon content (i + 2) with
        | None -> loop (i + 2) acc
        | Some colon ->
            let name =
              trim (String.sub content (i + 2) (colon - (i + 2)))
            in
            begin
              match find_semicolon content (colon + 1) with
              | None -> loop (colon + 1) acc
              | Some semi ->
                  let value =
                    trim (String.sub content (colon + 1) (semi - (colon + 1)))
                  in
                  if name = "" then loop (semi + 1) acc
                  else loop (semi + 1) ((name, value) :: acc)
            end
      end
    else loop (i + 1) acc
  in
  loop 0 []

let read_file path =
  let ic = open_in_bin path in
  let len = in_channel_length ic in
  let s = really_input_string ic len in
  close_in ic;
  s

let write_palette out_path palette_name columns vars =
  let oc = open_out out_path in
  Printf.fprintf oc "GIMP Palette\n";
  Printf.fprintf oc "Name: %s\n" palette_name;
  Printf.fprintf oc "Columns: %d\n" columns;
  List.iter
    (fun (name, value) ->
      try
        let (r, g, b) = parse_color value in
        Printf.fprintf oc "%d %d %d %s\n" r g b name
      with Failure msg ->
        Printf.eprintf "Warning: skip %s=%s: %s\n" name value msg)
    vars;
  close_out oc

let usage () =
  Printf.eprintf
    "Usage: css2gpl <input.css> <output.gpl> [palette-name] [columns]\n"

let () =
  match Array.to_list Sys.argv with
  | _ :: input :: output :: rest ->
      let palette_name =
        match rest with
        | n :: _ -> n
        | [] -> "CSS Palette"
      in
      let columns =
        match rest with
        | _ :: c :: _ -> (try int_of_string c with _ -> 4)
        | _ -> 4
      in
      let content = read_file input in
      let vars = parse_css content in
      write_palette output palette_name columns vars;
      Printf.printf "Parsed %d variables; palette written to %s\n"
        (List.length vars) output
  | _ ->
      usage ();
      exit 2