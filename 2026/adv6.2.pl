:- use_module(library(clpfd)).
:- use_module(library(dcg/basics)).
:- use_module(library(dcg/high_order)).
:- initialization(main, main).
% :- debug(info). % uncomment to turn on debug output


edges(S, Es) --> number(S), "-", sequence(number, ",", Es).

:- dynamic edge/2.
:- dynamic node/1.

edges_all(N, Ns):-
    node(N),
    findall(M, edge(N, M), Ns).

edge_count(N, Count):- 
    edges_all(N, Ns),
    length(Ns, Count).

:- table dist_(_, _, min).
dist_(A, A, 0).
dist_(A, B, D):-
    dist_(A, N, D0),
    edge(N, B),
    D is D0 + 1.

:- dynamic dist/3.
load_dist_facts(A):-
    findall((A-B)-D, dist_(A, B, D), Ds),
    retractall(dist(A, _, _)),
    forall(member((A-B)-D, Ds), assertz(dist(A, B, D))).

part1(Answer):-
    findall(N, (edge_count(N, 2)), Corners),
    forall(member(C, Corners), load_dist_facts(C)),
    findall(M, maplist({M, D}/[C]>>dist(C, M, D), Corners), Answer).

neighbour(X0-Y0, X1-Y1):-
    Directions = [0-1, 0-(-1), 1-0, (-1)-0],
    member(Dx-Dy, Directions),
    X1 is X0 + Dx,
    Y1 is Y0 + Dy.

dist_coord(X0-Y0, X1-Y1, D):-
    D is abs(X0-X1) + abs(Y0-Y1).

:- table reachable_/4.
reachable_(N0, X0-Y0, N0, X0-Y0).
reachable_(N0, X0-Y0, N2, X2-Y2):-
    reachable_(N0, X0-Y0, N1, X1-Y1),
    dist(N0, N1, D1),
    D2 is D1 + 1,
    edge(N1, N2),
    dist(N0, N2, D2),
    dist_coord(X0-Y0, X1-Y1, D1),
    neighbour(X1-Y1, X2-Y2),
    dist_coord(X0-Y0, X2-Y2, D2).

:- dynamic reachable/4.
load_reachable_facts(N0, X0-Y0):-
    findall([N0, X0-Y0, N2, X2-Y2], reachable_(N0, X0-Y0, N2, X2-Y2), L),
    retractall(reachable(N0, X0-Y0, _, _)),
    forall(member([N0, X0-Y0, N2, X2-Y2], L), assertz(reachable(N0, X0-Y0, N2, X2-Y2))).

part2_(Mappings, Find, Answer):-
    member(Find-(Fx-Fy), Mappings),
    Answer = [Fx-Fy].

part2_(Mappings, Find, Answer):-  
    \+ member(Find-_, Mappings),  
    findall(Xf-Yf, (
        maplist({Find, Xf-Yf}/[N-(X-Y)]>>reachable(N, X-Y, Find, Xf-Yf), Mappings)),
    As),
    sort(As, Answer).

part2(Mappings, Find, Answer):-
    forall(member(N-(X-Y), Mappings), (load_dist_facts(N), load_reachable_facts(N, X-Y))),
    part2_(Mappings, Find, Answer).

corner_coords(Corners, CornerCoords):- 

    permutation(Corners, [P, Q, R, S]),

    dist(P, Q, D),
    dist(P, R, D),
    D2 is D * 2,
    dist(P, S, D2),
    
    CornerCoords = [P-(0-0), Q-(0-D), R-(D-0), S-(D-D)].

find_coord([F-(Fx-Fy) | RelativeMappings], Mappings, Find, X-Y):-
    maplist({Dx-Dy}/[N-(Rx-Ry), N-(Mx-My)] >> (Dx is Rx-Mx, Dy is Ry-My), RelativeMappings, Mappings),
    X is Fx - Dx,
    Y is Fy - Dy.

part2_v2(Mappings, Find, Answer):-
    \+ member(Find-(Fx-Fy), Mappings),
    findall(N, (edge_count(N, 2)), Corners),
    forall(member(C, Corners), load_dist_facts(C)),
    corner_coords(Corners, CornerCoords),
    forall(member(N-(X-Y), CornerCoords), (load_reachable_facts(N, X-Y))),
    % format("part2_v2 CornerCoords: ~w~n", [CornerCoords]),
    findall(M-(Mx-My), (member(M-_, [Find-_ | Mappings]), part2_(CornerCoords, M, Mxys), member(Mx-My, Mxys), Mx>=0, My >=0), RelativeMappings),
    % format("part2_v2 RelativeMappings: ~w~n", [RelativeMappings]),
    find_coord(RelativeMappings, Mappings, Find, Answer).

parse(user_input):-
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
    retractall(edge(_,_)),
    forall(member(S-E, Edges), (assertz(edge(S, E)), assertz(edge(E, S)))),
    findall(N, edge(N, _), Nodes_),
    sort(Nodes_, Nodes),
    retractall(node(_)),
    forall(member(N, Nodes), assertz(node(N))).

main :-
    parse(user_input),
    part1(Answer1),
    format("Part 1: ~w~n", [Answer1]),
    % Mappings = [1-(11-20), 2-(10-22), 3-(12-20)], Find = 7,
    Mappings = [1-(47-30), 2-(29-59), 3-(56-35)], Find = 2026,
    part2(Mappings, Find, Answer2),
    format("Part 2: ~w~n", [Answer2]),
    part2_v2(Mappings, Find, Answer2_V2),
    format("Part 2 v2: ~w~n", [Answer2_V2]).
