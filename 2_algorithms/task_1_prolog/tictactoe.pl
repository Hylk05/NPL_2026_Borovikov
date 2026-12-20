% 2.1 Лучший ход в крестиках-ноликах для заданной позиции (SWI-Prolog)
% Запуск: swipl tictactoe.pl [позиция]
% Позиция - строка из 9 символов: x, o и . (пустая клетка), по строкам сверху вниз.
% Ходит игрок x. Без аргумента берётся демонстрационная позиция.

:- use_module(library(main)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- initialization(main, main).

% ---------- правила игры ----------

% Восемь выигрышных линий (клетки нумеруются 1..9 слева направо, сверху вниз)
win_line([1,2,3]). win_line([4,5,6]). win_line([7,8,9]).
win_line([1,4,7]). win_line([2,5,8]). win_line([3,6,9]).
win_line([1,5,9]). win_line([3,5,7]).

% winner(+Board, ?P): игрок P занял все три клетки какой-то линии
winner(Board, P) :-
    win_line([A,B,C]),
    nth1(A, Board, P), nth1(B, Board, P), nth1(C, Board, P),
    P \== e, !.

opponent(x, o).
opponent(o, x).

% move(+Board, +Player, ?Pos, -Next): Player ставит фигуру в пустую клетку Pos.
% При неизвестной Pos предикат при откате перебирает все пустые клетки.
move(Board, Player, Pos, Next) :-
    nth1(Pos, Board, e, Rest),
    nth1(Pos, Next, Player, Rest).

% ---------- рекурсивная оценка позиции ----------

% score(+Board, +Player, -Value): оценка позиции с точки зрения x при
% наилучшей игре обеих сторон, Player - тот, чей сейчас ход.
%   1 - победа x, 0 - ничья, -1 - победа o
score(Board, Player, Value) :-
    flag(nodes, N, N + 1),            % счётчик просмотренных позиций
    score_(Board, Player, Value).

score_(Board, _, 1)  :- winner(Board, x), !.
score_(Board, _, -1) :- winner(Board, o), !.
score_(Board, _, 0)  :- \+ memberchk(e, Board), !.
score_(Board, Player, Value) :-
    opponent(Player, Other),
    % рекурсия: перебираем все свои ходы и оцениваем ответы соперника
    findall(V, ( move(Board, Player, _, Next), score(Next, Other, V) ), Values),
    (   Player == x
    ->  max_list(Values, Value)       % x выбирает лучший для себя ход
    ;   min_list(Values, Value)       % o выбирает худший для x ответ
    ).

% ---------- разбор и вывод ----------

char_cell(x, x).   char_cell('X', x).
char_cell(o, o).   char_cell('O', o).
char_cell('.', e). char_cell('_', e). char_cell('-', e).

parse_board(Text, Board) :-
    atom_chars(Text, Chars),
    length(Chars, 9),
    maplist(char_cell, Chars, Board).

cell_char(e, '.') :- !.
cell_char(X, X).

print_board(Board) :-
    format("Позиция (клетки 1..9 слева направо, сверху вниз), ходит x:~n"),
    print_rows(Board).

print_rows([]).
print_rows([A,B,C|Rest]) :-
    cell_char(A, CA), cell_char(B, CB), cell_char(C, CC),
    format(" ~w | ~w | ~w~n", [CA, CB, CC]),
    (   Rest == [] -> true ; format("---+---+---~n") ),
    print_rows(Rest).

value_text(1,  'победа x').
value_text(0,  'ничья').
value_text(-1, 'победа o').

report(Pairs) :-
    format("Оценки ходов игрока x (1 = победа x, 0 = ничья, -1 = победа o):~n"),
    forall(member(V-Pos, Pairs), format("  клетка ~d: ~d~n", [Pos, V])),
    pairs_keys(Pairs, Values),
    max_list(Values, Best),
    member(Best-Move, Pairs), !,      % первый ход с наилучшей оценкой
    value_text(Best, Text),
    flag(nodes, Nodes, Nodes),
    format("Лучший ход: клетка ~d, оценка позиции: ~d (~w).~n", [Move, Best, Text]),
    format("Просмотрено позиций: ~d~n", [Nodes]).

analyze(Board) :-
    print_board(Board),
    (   winner(Board, W)
    ->  format("Позиция уже завершена: победил ~w.~n", [W])
    ;   \+ memberchk(e, Board)
    ->  format("Позиция уже завершена: ничья.~n")
    ;   flag(nodes, _, 0),
        findall(V-Pos, ( move(Board, x, Pos, Next), score(Next, o, V) ), Pairs),
        report(Pairs)
    ).

main(Argv) :-
    (   Argv = []
    ->  Text = 'xo.o.x...'
    ;   Argv = [Text|_]
    ),
    (   parse_board(Text, Board)
    ->  analyze(Board)
    ;   format("Ошибка: позиция должна состоять из 9 символов x, o и . (точка - пустая клетка)~n"),
        halt(1)
    ).
