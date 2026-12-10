:- use_module(library(clpfd)).
:- use_module(library(dcg/basics)).
:- use_module(library(dcg/high_order)).
:- initialization(main, main).
% :- debug(info). % uncomment to turn on debug output


edges(S, Es) --> number(S), "-", sequence(number, ",", Es).

edge(S-E, S, E).
edge(S-E, E, S).

edge_count(Edges, N, Count):- 
    findall(S-E, (edge(S-E, N, _), member(S-E, Edges)), MatchingEdges),
    length(MatchingEdges, Count).

:- table dist_(_, _, _, min).
dist_(Edges, A, A, 0).
dist_(Edges, A, B, D):-
    dist_(Edges, N, B, D0),
    edge(S-E, A, N),
    member(S-E, Edges),
    D is D0 + 1.

dist(Edges, A0, B0, D0):-
    dist_(Edges, A, B0, D),
    A = A0,
    D = D0.

part1(Nodes, Edges, Answer):-
    findall(N, (member(N, Nodes), edge_count(Edges, N, 2)), Corners),
    Corners = [P, Q, R, S],
    dist(Edges, M, P, D),
    dist(Edges, M, Q, D),
    dist(Edges, M, R, D),
    dist(Edges, M, S, D),
    Answer is M.

parse(user_input, Edges, Nodes):-
    read_string(user_input, _, RawS),
    split_string(RawS, "\n", "\n", Lines),
    maplist(
        [Line, S-Es]>>(string_codes(Line, Codes), phrase(edges(S, Es), Codes)), 
        Lines,
        EdgeList),
    findall(X-Y, (
        member(X-Es, EdgeList),
        member(Y, Es)
    ), Edges_),
    sort(Edges_, Edges),
    findall(N, (
        member(X-Y, Edges),
        edge(X-Y, N, _)
    ), Nodes_),
    sort(Nodes_, Nodes).

main :-
    parse(user_input, Edges, Nodes),
    % print(Edges),
    % print(Nodes),
    part1(Nodes, Edges, Answer1),
    format("Part 1: ~w~n", [Answer1]).
