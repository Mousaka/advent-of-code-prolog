:- use_module(library(pio)).
:- use_module(library(dcgs)).
:- use_module(library(charsio)).
:- use_module('../utils.pl').

to_int('r', 1).
to_int('o', 2).
to_int('y', 3).
to_int('g', 4).
to_int('b', 5).
to_int('v', 6).

dist_to_color_int(Dist, I) :-
    I #= (Dist - 1) mod 6 + 1.

dist_between_color_ints(I1, I2, Dist) :-
    Dist #= (I2 - I1 - 1) mod 6 + 1. 


distance([Color|Cs], N0, N):-
    dist_to_color_int(N0, CurrentColor),
    dist_between_color_ints(CurrentColor,Color, D),
    N1 #= N0 + D,
    distance(Cs, N1, N).

distance([], N, N).


color_ints([I|Is]) --> [X], { char_type(X, alpha),to_int(X, I)}, color_ints(Is). % number
color_ints([]) --> eol.

order(as_is, Cs, Cs).
order(flipped, Cs, Flipped):-
    % B
    mergesort(Cs, Sorted),
    r_first_flip(Sorted, Flipped). 


r_first_flip(Cs,Flipped):-
    append(Taken, Rest, Cs),
    Taken = [X|_], % Not empty
    X = 1, % Can't find a solution if first color is not r.
    maplist(\=(X),Rest),
    maplist(=(X),Taken),
    reverse(Rest,RestRev),
    append(Taken, RestRev, Flipped).


solve(Order,N1):-
    phrase_from_file(color_ints(Cs), 'i2.txt'),
    order(Order, Cs, Opt),
    distance(Opt, 1, N),
    N1 #= N - 1. % Fix off by one.

solveA(S) :-
    solve(as_is,S).

solveB(S) :-
    solve(flipped,S).