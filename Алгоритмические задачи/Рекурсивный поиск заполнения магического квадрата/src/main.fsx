let isMagicSquare (square: int list list) =
    let allFilled =
        square |> List.forall (List.forall (fun x -> x <> 0))
    if not allFilled then false
    else
        let sum = 15
        let rowsOk = square |> List.forall (fun row -> List.sum row = sum)
        let colsOk =
            [0..2] |> List.forall (fun col ->
                square |> List.sumBy (fun row -> row.[col]) = sum)
        let diag1 = square.[0].[0] + square.[1].[1] + square.[2].[2]
        let diag2 = square.[0].[2] + square.[1].[1] + square.[2].[0]
        rowsOk && colsOk && diag1 = sum && diag2 = sum

let isPartialValid (square: int list list) =
    let sum = 15
    let rowsOk =
        square |> List.forall (fun row ->
            if List.forall (fun x -> x <> 0) row then List.sum row = sum
            else true)
    let colsOk =
        [0..2] |> List.forall (fun col ->
            let column = square |> List.map (fun row -> row.[col])
            if List.forall (fun x -> x <> 0) column then List.sum column = sum
            else true)
    let diag1 = [square.[0].[0]; square.[1].[1]; square.[2].[2]]
    let diag2 = [square.[0].[2]; square.[1].[1]; square.[2].[0]]
    let diagsOk =
        (if List.forall (fun x -> x <> 0) diag1 then List.sum diag1 = sum else true) &&
        (if List.forall (fun x -> x <> 0) diag2 then List.sum diag2 = sum else true)
    rowsOk && colsOk && diagsOk

let rec solve (square: int list list) (used: Set<int>) : int list list option =
    if isMagicSquare square then Some square
    else
        let emptyPos =
            [for r in 0..2 do
                for c in 0..2 do
                    if square.[r].[c] = 0 then yield (r, c)]
            |> List.tryHead

        match emptyPos with
        | None -> None
        | Some (r, c) ->
            [1..9]
            |> List.filter (fun n -> not (used.Contains n))
            |> List.tryPick (fun n ->
                let newSquare =
                    square
                    |> List.mapi (fun i row ->
                        if i = r then
                            row |> List.mapi (fun j x -> if j = c then n else x)
                        else row)
                if isPartialValid newSquare then
                    solve newSquare (used.Add n)
                else
                    None)

let initialSquare = [ [0; 0; 0]; [0; 0; 0]; [0; 0; 0] ]
let result = solve initialSquare Set.empty

match result with
| Some sq ->
    printfn "Первое найденное решение магического квадрата 3×3:"
    sq |> List.iter (fun row -> printfn "%A" row)
| None ->
    printfn "Решение не найдено."