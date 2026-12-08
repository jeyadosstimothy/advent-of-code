:- use_module(library(clpfd)).
:- use_module(library(dcg/basics)).
:- use_module(library(dcg/high_order)).
:- initialization(main, main).
% :- debug(info). % uncomment to turn on debug output


buttons(Bs) --> sequence(button, " ", Bs).
button(Op-V) --> "[", operation(Op, V), "]".
operation(add, N) --> number(N).
operation(mul, N) --> "*", number(N).
operation(div, N) --> "/", number(N).
operation(rep, A-B) --> digit(A), "->", digit(B).
operation(oct, 0) --> "oct".
operation(div, 10) --> "bksp".


replace_(X, Y, X, Y).
replace_(X, _, A, A):-
    A \== X.
replace(X, Y, A, B):-
    once(replace_(X, Y, A, B)).

split_digits(N, Digits):-
    (integer(N) -> 
        number_chars(N, DigitChars),
        maplist(atom_number, DigitChars, Digits);

        maplist(atom_number, DigitChars, Digits),
        number_chars(N, DigitChars)
    ).

octal(0, 0).
octal(A, B):-
    A #> 0,
    once(octal_(A, [], B)).
octal_(0, Digits, B):-
    split_digits(B, Digits).
octal_(A, Acc0, B):-
    A #> 0,
    D #= A // 8,
    R #= A mod 8,
    Acc1 = [R | Acc0],
    octal_(D, Acc1, B).

positive(A, B, C):-
    A #>= 0, B #> 0, C #>= 0.

perform(add, B, A, C):-
    positive(A, B, C),
    C #= A * 10 + B.

perform(mul, B, A, C):-
    positive(A, B, C),
    C #= A * B.

perform(div, B, A, C):-
    positive(A, B, C),
    C #= A // B.

perform(oct, 0, A, C):-
    octal(A, C).

perform(rep, X-Y, A, C):-
    (integer(A) ->
        
        number_codes(A, As),
        maplist(replace(X, Y), As, Cs),
        number_codes(C, Cs);
        
        number_codes(C, Cs),
        maplist(replace(X, Y), As, Cs),
        number_codes(A, As)
    ).

press(Buttons, N, C):-
    press(Buttons, N, 0, C).

press(Buttons, 0, C, C).

press(Buttons, N0, A0, C):-
    N0 #> 0,
    % debug(info, "press: ~w ~w ~w~n", [N0, A0, C]),
    member(Op-B, Buttons),
    A #< 10000,
    perform(Op, B, A0, A),
    N #= N0-1,
    press(Buttons, N, A, C).

:- table(shortest(_, _, min)).
shortest(Buttons, 0, 0).
shortest(Buttons, C, N):-
    shortest(Buttons, C0, N0),
    member(Op-B, Buttons),
    perform(Op, B, C0, C),
    N is N0 + 1,
    C < 10000.

part1(Buttons, Answer):-
    findall(C, press(Buttons, 3, C), L),
    list_to_ord_set(L, OrdSet),
    debug(info, "part1: ~w~n", [OrdSet]),
    sum_list(OrdSet, Answer).

part1_v2(Buttons, Answer):-
    findall(C, (shortest(Buttons, C, N), N =< 3), L),
    list_to_ord_set(L, OrdSet),
    debug(info, "part1_v2: ~w~n", [OrdSet]),
    sum_list(OrdSet, Answer).

part2(Buttons, Answer):-
    Max is 10000,
    findall(C, (shortest(Buttons, C, N), C < Max), L),
    length(L, LN),
    list_to_ord_set(L, OrdSet),
    % debug(info, "part2: OrdSet: ~w~n", [OrdSet]),
    % findall(C, (between(0, 9999, C), \+ member(C, OrdSet)), InvL),
    % debug(info, "part2: ~w~n", [InvL]),
    sum_list(OrdSet, Answer).

main :-
    read_string(user_input, _, S),
    string_codes(S, Codes),
    phrase(buttons(Buttons), Codes),
    % print(Buttons),
    part1(Buttons, Answer1),
    format("Part 1: ~w~n", [Answer1]),
    part1_v2(Buttons, Answer1_2),
    format("Part 1 v2: ~w~n", [Answer1_2]),
    part2(Buttons, Answer2),
    format("Part 2: ~w~n", [Answer2]).
