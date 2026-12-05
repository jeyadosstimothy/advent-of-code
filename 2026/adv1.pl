:- initialization(main, main).
% :- debug(info). % uncomment to turn on debug output

frequencies(Ns, Counts):-
    % msort(Ns, Sorted), clumped(Sorted, Counts).
    findall(X-C, aggregate(count, member(X, Ns), C), Counts).

solve(Order, Counts, Answer):-
    sort(2, Order, Counts, Sorted),
    debug(info, "~w~n", [Sorted]),
    Sorted = [A-_, B-_, C-_ | _],
    debug(info, "~w ~w ~w~n", [A, B, C]),
    Answer is A*B*C.

main :-
    read_string(user_input, _, S),
    split_string(S, "\n", "\n", Lines),
    maplist(number_string, Ns, Lines),
    debug(info, "~w~n", [Ns]),
    frequencies(Ns, Counts),
    debug(info, "~w~n", [Counts]),
    solve(@>=, Counts, Answer1),
    format("Part 1: ~w~n", [Answer1]),
    solve(@=<, Counts, Answer2),
    format("Part 2: ~w~n", [Answer2]).
