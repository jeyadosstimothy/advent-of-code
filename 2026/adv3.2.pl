:- initialization(main, main).
% :- debug(info). % uncomment to turn on debug output

turn(Grid, N, M, X0-Y0, Xd0-Yd0, X1-Y1, Xd1-Yd1):-
    X1 is X0 + Xd0,
    Y1 is Y0 + Yd0,
    Xd1 is Yd0,
    Yd1 is -Xd0,
    X1 < N,
    Y1 < M,
    X1 >= 0,
    Y1 >= 0,
    get_assoc(X1-Y1, Grid, '#').

square(Grid, N, M, X1-Y1, Xd1-Yd1):-
    turn(Grid, N, M, X1-Y1, Xd1-Yd1, X2-Y2, Xd2-Yd2),
    turn(Grid, N, M, X2-Y2, Xd2-Yd2, X3-Y3, Xd3-Yd3),
    turn(Grid, N, M, X3-Y3, Xd3-Yd3, X4-Y4, Xd4-Yd4).

part2(Trees, Grid, N, M, Answer):-
    MaxS is min(N, M),
    debug(info, 'part2: ~w ~w ~w', [N, M, Trees]),
    findall((X-Y)-S, (
        member((X-Y)-_, Trees),
        between(1, MaxS, S),
        % debug(info, 'findall: ~w', [S]),
        % debug(info, 'findall: ~w', [X-Y]),
        between(1, S, D),
        Yd is S-D,
        square(Grid, N, M, X-Y, D-Yd)),
    Squares),
    debug(info, "~w", [Squares]),
    length(Squares, Answer).


main :-
    read_string(user_input, _, S),
    split_string(S, "\n", " \n", Lines),
    maplist(string_chars, Lines, Rows),
    findall((X-Y)-C, (nth0(X, Rows, Row), nth0(Y, Row, C)), Pairs),
    include([(X-Y)-C] >> (C = '#'), Pairs, Trees),
    % print(Trees),
    list_to_assoc(Trees, Grid),
    % print_grid(Grid),
    length(Rows, N),
    nth0(0, Rows, Row0),
    length(Row0, M),
    part2(Trees, Grid, N, M, Answer2),
    format("Part 2: ~w~n", [Answer2]).
