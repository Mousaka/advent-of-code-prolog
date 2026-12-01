:- use_module(library(pio)).
:- use_module(library(dcgs)).
:- use_module(library(charsio)).
:- use_module(library(pairs)).
:- use_module('../utils.pl').


count_same_first([], _, C, C, []).
count_same_first([Y|Xs], X, C0, C, Rest):-
    if_(Y = X
        ,(C1 #= C0 + 1,
          count_same_first(Xs, X, C1, C, Rest)
         )
        ,(C = C0, Rest = [Y|Xs])).

count_loop([], []).
count_loop([X|Xs], [C-X|Cs]):-
    count_same_first(Xs, X, 1, C, Rest),
    count_loop(Rest, Cs).


solveA_(Ns, Res) :-
    mergesort(Ns,Sorted),
    count_loop(Sorted,Cs),
    keysort(Cs,SCs),
    reverse(SCs,RSVs),
    pairs_values(RSVs, [A,B,C|_]),
    Res #= A * B * C.
    

solveA(S) :-
    phrase_from_file(numbers(Ns), 'i1.txt'),
    solveA_(Ns,S).

%% B

solveB_(Ns, Res) :-
    mergesort(Ns,Sorted),
    count_loop(Sorted,Cs),
    keysort(Cs,SCs),
    pairs_values(SCs, [A,B,C|_]),
    Res #= A * B * C.

solveB(S) :-
    phrase_from_file(numbers(Ns), 'i1.txt'),
    solveB_(Ns,S).