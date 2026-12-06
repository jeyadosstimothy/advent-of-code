:- use_module(library(clpfd)).
:- initialization(main, main).
% :- debug(info). % uncomment to turn on debug output

match_term(_, []).
match_term([_ | I], ['?' | B]):-
    match_term(I, B).
match_term([X | I], [C | B]):-
    C \== '?',
    X = C,
    match_term(I, B).

prefix_n(A, B, L-LN, N, AN-BN):-
    AN is min(N, LN),
    length(A, AN),
    append(A, B, L),
    BN is LN - AN.

match_terms(I, []-0, N).

match_terms(I, B-BN, N):-
    prefix_n(B0, B1, B-BN, N, B0N-B1N),
    match_term(I, B0),
    match_terms(I, B1-B1N, N).

match_first(B, I, N):-
    length(B, MaxI),
    debug(info, "MaxI: ~w", MaxI),
    once((between(1, MaxI, N), debug(info, "~w", N), match_terms(I, B-MaxI, N))).

part1(S):-
    split_string(S, "\n", " \n", Lines),
    % print(Lines),
    maplist(string_chars, Lines, Barcodes),
    findall(B-I-N, (
        member(B, Barcodes),
        match_first(B, I, N)
        ), BNs),
    % print(BNs),
    pairs_values(BNs, Ns),
    sum_list(Ns, Answer),
    format("Part 1: ~w~n", [Answer]).

part2(S):-
    string_chars(S, BRaw),
    exclude([C] >> (C = '\n'), BRaw, B),
    match_first(B, I, Answer),
    format("Part 2: ~w~n", [Answer]).

main :-
    read_string(user_input, _, S),
    part1(S),
    part2(S).
    