:- initialization(main, main).
% :- debug(info). % uncomment to turn on debug output

dist(S, E, D):- 
    string_chars("roygbvroygbv", Waypoints),
    once(nth0(I, Waypoints, S)),
    once((nth0(J, Waypoints, E), I < J)),
    D is J - I,
    debug(info, 'dist: ~w ~w ~w~n', [S, E, D]).

acc(E0, S0-A0, S-A):- 
    dist(S0, E0, D),
    S = E0,
    A is A0 + D.

part1(S, Answer):-
    string_chars(S, Cs),
    debug(info, "~w~n", [Cs]),
    foldl(acc, Cs, 'r'-0, _-Answer).

frequencies(L, Counts):-
    % msort(Ns, Sorted), clumped(Sorted, Counts).
    findall(X-C, aggregate(count, member(X, L), C), Counts).

farthest(S, Es, FarthestE-FarthestD):-
    maplist({S}/[E, E-D]>>(dist(S, E, D)), Es, EDs),
    sort(2, @>=, EDs, [FarthestE-FarthestD | _]),
    debug(info, "farthest: ~w ~w ~w~n", [S, FarthestE, FarthestD]).

decrement_count(A, Counts, NewCounts):-
    selectchk(A-C, Counts, A-C1, Counts1),
    C1 is C - 1,
    (C1 =:= 0 -> selectchk(A-C1, Counts1, NewCounts) ; NewCounts = Counts1).

travel(S, [], S, 0).

travel(S, Counts, E, D):-
    Counts = [_ | _],
    pairs_keys(Counts, Es),
    debug(info, "travel: ~w ~w~n", [S, Counts]),
    farthest(S, Es, FarthestE-FarthestD),
    decrement_count(FarthestE, Counts, NewCounts),
    travel(FarthestE, NewCounts, E, D0),
    D is D0 + FarthestD.

part2(S, Answer):-
    string_chars(S, Cs),
    debug(info, "~w~n", [Cs]),
    frequencies(Cs, Counts),
    travel('r', Counts, E, Answer),
    debug(info, "~w ~w~n", [E, Answer]).

main :-
    read_string(user_input, _, S),
    part1(S, Answer1),
    format("Part 1: ~w~n", [Answer1]),
    part2(S, Answer2),
    format("Part 2: ~w~n", [Answer2]).
