// 2.2 Подсчёт атомов в химической формуле со скобками (F#)
// Запуск: dotnet fsi formula.fsx ["формула" ...]
// Без аргументов программа разбирает набор демонстрационных формул.

open System

// Количество атомов каждого элемента: символ -> число
type Counts = Map<string, int64>

// Все 118 известных элементов, чтобы отличать "Mg" от опечатки "Xx"
let elements : Set<string> =
    set [ "H"; "He"; "Li"; "Be"; "B"; "C"; "N"; "O"; "F"; "Ne"; "Na"; "Mg"; "Al"; "Si"; "P"; "S"
          "Cl"; "Ar"; "K"; "Ca"; "Sc"; "Ti"; "V"; "Cr"; "Mn"; "Fe"; "Co"; "Ni"; "Cu"; "Zn"; "Ga"
          "Ge"; "As"; "Se"; "Br"; "Kr"; "Rb"; "Sr"; "Y"; "Zr"; "Nb"; "Mo"; "Tc"; "Ru"; "Rh"; "Pd"
          "Ag"; "Cd"; "In"; "Sn"; "Sb"; "Te"; "I"; "Xe"; "Cs"; "Ba"; "La"; "Ce"; "Pr"; "Nd"; "Pm"
          "Sm"; "Eu"; "Gd"; "Tb"; "Dy"; "Ho"; "Er"; "Tm"; "Yb"; "Lu"; "Hf"; "Ta"; "W"; "Re"; "Os"
          "Ir"; "Pt"; "Au"; "Hg"; "Tl"; "Pb"; "Bi"; "Po"; "At"; "Rn"; "Fr"; "Ra"; "Ac"; "Th"; "Pa"
          "U"; "Np"; "Pu"; "Am"; "Cm"; "Bk"; "Cf"; "Es"; "Fm"; "Md"; "No"; "Lr"; "Rf"; "Db"; "Sg"
          "Bh"; "Hs"; "Mt"; "Ds"; "Rg"; "Cn"; "Nh"; "Fl"; "Mc"; "Lv"; "Ts"; "Og" ]

let isDigit (c: char) = c >= '0' && c <= '9'
let isUpper (c: char) = c >= 'A' && c <= 'Z'
let isLower (c: char) = c >= 'a' && c <= 'z'

// Складывает два набора счётчиков
let addCounts (a: Counts) (b: Counts) : Counts =
    b |> Map.fold (fun acc key value ->
        let current = match Map.tryFind key acc with
                      | Some x -> x
                      | None -> 0L
        Map.add key (current + value) acc) a

// Умножает все счётчики на k (число после скобки)
let scale (k: int64) (m: Counts) : Counts =
    m |> Map.map (fun _ v -> v * k)

// Читает необязательное число; если его нет, множитель равен 1
let parseNumber (cs: char list) : Result<int64 * char list, string> =
    let digits = cs |> List.takeWhile isDigit
    let rest   = cs |> List.skipWhile isDigit
    if List.isEmpty digits then
        Ok (1L, rest)
    else
        let text = System.String(List.toArray digits)
        match Int64.TryParse(text) with
        | true, n when n >= 1L && n <= 9999L -> Ok (n, rest)
        | _ -> Error (sprintf "недопустимый множитель '%s' (нужно число от 1 до 9999)" text)

// Рекурсивный разбор последовательности групп.
// depth - текущая глубина вложенности скобок, acc - уже посчитанные атомы.
// Возвращает счётчики и непрочитанный остаток строки.
let rec parseSeq (cs: char list) (depth: int) (acc: Counts) : Result<Counts * char list, string> =
    match cs with
    | [] ->
        if depth > 0 then Error "не закрыта скобка '('" else Ok (acc, [])
    | ')' :: _ ->
        if depth = 0 then Error "лишняя закрывающая скобка ')'" else Ok (acc, cs)
    | '(' :: rest -> parseParen rest depth acc
    | c :: rest when isUpper c -> parseElement c rest depth acc
    | c :: _ -> Error (sprintf "недопустимый символ '%c'" c)

// Группа в скобках: рекурсивно разбираем содержимое, потом умножаем на число
and parseParen (rest: char list) (depth: int) (acc: Counts) : Result<Counts * char list, string> =
    match parseSeq rest (depth + 1) Map.empty with
    | Error e -> Error e
    | Ok (inner, ')' :: after) ->
        (match parseNumber after with
         | Error e -> Error e
         | Ok (k, rest2) -> parseSeq rest2 depth (addCounts acc (scale k inner)))
    | Ok _ -> Error "не закрыта скобка '('"

// Элемент: заглавная буква, строчные буквы и необязательное число
and parseElement (c: char) (rest: char list) (depth: int) (acc: Counts) : Result<Counts * char list, string> =
    let lowers = rest |> List.takeWhile isLower
    let after  = rest |> List.skip (List.length lowers)
    let name   = System.String(List.toArray (c :: lowers))
    if not (Set.contains name elements) then
        Error (sprintf "неизвестный элемент '%s'" name)
    else
        match parseNumber after with
        | Error e -> Error e
        | Ok (k, rest2) -> parseSeq rest2 depth (addCounts acc (Map.ofList [ (name, k) ]))

let parseFormula (text: string) : Result<Counts, string> =
    if String.IsNullOrWhiteSpace text then
        Error "пустая формула"
    else
        match parseSeq (List.ofSeq (text.Trim())) 0 Map.empty with
        | Error e -> Error e
        | Ok (counts, _) when Map.isEmpty counts -> Error "в формуле нет элементов"
        | Ok (counts, _) -> Ok counts

// Печатает результат разбора; возвращает true, если формула корректна
let analyze (formula: string) : bool =
    printfn "Формула: %s" formula
    match parseFormula formula with
    | Ok counts ->
        counts |> Map.iter (fun element n -> printfn "  %s: %d" element n)
        let total = counts |> Map.fold (fun sum _ n -> sum + n) 0L
        printfn "  Всего атомов: %d" total
        true
    | Error msg ->
        printfn "  Ошибка: %s" msg
        false

// ---------------------------- main ----------------------------
let args = fsi.CommandLineArgs |> Array.skip 1     // нулевой элемент - имя скрипта
let formulas =
    if Array.isEmpty args then
        [| "H2O"; "Mg(OH)2"; "K4(Fe(CN)6)"; "Al2(SO4)3"; "Mg(OH"; "Xx2" |]
    else
        args

let results = formulas |> Array.map analyze
if not (Array.isEmpty args) && Array.contains false results then exit 1
