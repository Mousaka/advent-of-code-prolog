:- use_module('../utils.pl').
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).

name(X) --> number(X).

pair(X, Y, P) :-
    compare(C, X, Y),
    pair_(C, X, Y, P).

pair_(<, X, Y, X-Y).
pair_(=, X, Y, X-Y).
pair_(>, X, Y, Y-X).

lamp(Xys) -->  name(X), "-", name(Y), names(Ys), { maplist(pair(X), [Y|Ys], Xys) }.

names([X|Xs]) --> names_(Xs, X).
names([]) --> [].

names_(Xs, X) --> ",", name(X), names(Xs).

swap(X-Y, Y-X).

corners([], [], []).
corners([X-Ys|Ps], Cs, Rest) :-
    length(Ys, L),
    compare(C, L, 2),
    corner_(C, X-Ys, Cs, Rest, Cs1, Rest1),
    corners(Ps, Cs1, Rest1).

corner_(<, P, Cs, [P|Rs], Cs, Rs).
corner_(=, P, [P|Cs], Rs, Cs, Rs).
corner_(>, P, Cs, [P|Rs], Cs, Rs).

max_filter(_,[], [], []).

max_(<, P, [P|Filtered], Rest, Filtered, Rest).
max_(=, P, Filtered, [P|Rest], Filtered, Rest).
max_(>, P, Filtered, [P|Rest], Filtered, Rest).


/* Got stuck too long not being able to translate my idea to code what worked,
    so in the end I cheated with AI to try learn something.
    My original idea was used where you step "straight" in a direction based on
    neighbours, starting from a corner, but I struggled to make it loop.
    straight/4 and aheads/4 is the result of iterating that with the AI.
    The rest was me :>.
*/
% straight(+Prev, +Cur, +G, -Path): keep going in direction Prev -> Cur
straight(Prev, Cur, G, [Prev|Path]) :-
    get_assoc(Prev, G, Ps),
    get_assoc(Cur, G, Ns),
    aheads(Ns, Ps, G, As),
    straight_(As, Cur, G, Path).

straight_([],  Cur, _, [Cur]).                       % boundary: stop
straight_([N], Cur, G, Path) :- straight(Cur, N, G, Path).

% aheads(+Ns, +Ps, +G, -As): the Ns that share exactly one neighbour with Prev
aheads([], _, _, []).
aheads([X|Xs], Ps, G, As) :-
    get_assoc(X, G, Xns),
    ord_intersection(Xns, Ps, Common),
    length(Common, L),
    compare(O, L, 1),
    ahead_(O, X, As, As1),
    aheads(Xs, Ps, G, As1).

ahead_(=, X, [X|As], As).
ahead_(>, _, As, As).


/*
    From any corner '*',
    Travel straight until you reach an edge,
    from the path traveled, start again in the middle,
    travel perpendicular to the previous path until an edge,
    pick the node in the middle of the second path.
    
    * - - . - - *
          |
          |
          . <---- Answer
          |
          |
          *
*/

s(a,MidMidEl):-
    phrase_from_file(rows(lamp, Codes)  , '6i.txt'),
    append(Codes, Edges),
    maplist(swap, Edges, Swapped),
    append(Swapped, Edges, All),
    sort(All, Sorted),
    group_pairs_by_key(Sorted, Grouped),
    corners(Grouped,[A-[B,_]|_],_),
    ord_list_to_assoc(Grouped, G),
    straight(A, B, G, Path),    % swap B and C to walk the other edge
    length(Path, L),
    Mid is L div 2 + 1, 
    MidPlus is Mid +1,
    MidMinus is Mid -1,
    nth1(Mid, Path, El),
    nth1(MidPlus, Path, ElPlus),
    nth1(MidMinus, Path, ElMinus),
    get_assoc(El, G, ElValues),
    list_to_ord_set([ElMinus,ElPlus], Sorted2),
    ord_subtract(ElValues, Sorted2, [In]),
    straight(El, In, G, Path2),    % swap B and C to walk the other edge
    nth1(Mid, Path2, MidMidEl).


% Part 1
solve(O, S):-
    s(O, S).

% Part 2
% solve(b, Trees, Xs):-
%     findall(_, knight_square(Trees,_,_), Xs).
