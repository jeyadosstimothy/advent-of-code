:- initialization(main, main).
% :- debug(info). % uncomment to turn on debug output

square(Grid, N, M, X1-Y1, S):-
    X2 is X1 + S, X2 < N,
    Y2 is Y1 + S, Y2 < M,
    get_assoc(X1-Y1, Grid, '#'),
    get_assoc(X1-Y2, Grid, '#'),
    get_assoc(X2-Y1, Grid, '#'),
    get_assoc(X2-Y2, Grid, '#').

part1(Trees, Grid, N, M, Answer):-
    MaxS is min(N, M),
    debug(info, 'part1: ~w ~w ~w', [N, M, Trees]),
    findall((X-Y)-S, (
        between(1, MaxS, S),
        debug(info, 'findall: ~w', [S]),
        member((X-Y)-_, Trees),
        debug(info, 'findall: ~w', [X-Y]),
        square(Grid, N, M, X-Y, S)),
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
    % print(Grid),
    length(Rows, N),
    nth0(0, Rows, Row0),
    length(Row0, M),
    part1(Trees, Grid, N, M, Answer1),
    format("Part 1: ~w~n", [Answer1]).
