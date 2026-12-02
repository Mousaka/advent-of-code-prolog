:- use_module(library(pio)).
:- use_module(library(dcgs)).
:- use_module(library(charsio)).
:- use_module('../utils.pl').


% state(S), [S] --> [S].

% state(S0, S), [S] --> [S0].

to_int('r', 1).
to_int('o', 2).
to_int('y', 3).
to_int('g', 4).
to_int('b', 5).
to_int('v', 6).

dist_to_color_int(Dist, I) :-
    I #= (Dist - 1) mod 6 + 1.


dist_between_color_int_(<, I1, I2, Dist):-
    Dist #= I2 - I1.
dist_between_color_int_(_, I1, I2, Dist):-
    I2_ #= I2 + 6,
    dist_between_color_int(I1,I2_,Dist).

dist_between_color_int(I1, I2, Dist) :-
    zcompare(C, I1, I2),
    dist_between_color_int_(C, I1, I2, Dist).

commands(N0, N) -->  [X], { char_type(X, alpha), 
                            to_int(X,Color),
                            dist_to_color_int(N0,CurrentColor),
                            dist_between_color_int(CurrentColor,Color,D),
                            N1 #= N0 + D },commands(N1, N).
commands(N, N) --> eol.


solveA(N1):-
  phrase_from_file(commands(1, N), 'i2.txt'),
  N1 #= N - 1.