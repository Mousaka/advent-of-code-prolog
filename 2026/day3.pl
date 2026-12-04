:- use_module('../utils.pl').


trees(Map, Ts):-
    findall([R,C], (nth0(R, Map, Row), nth0(C, Row, '#')), Ts).


square(Trees) :-
    Side #> 0,
    RightCol #= LeftCol + Side,
    BottomRow #= TopRow + Side,
    tuples_in([[TopRow, LeftCol], [TopRow, RightCol],
               [BottomRow, LeftCol], [BottomRow, RightCol]], Trees),
    % Experimented with labeling and [bisect] made it twice as fast. Not sure how.
    labeling([bisect],[TopRow, LeftCol, BottomRow, RightCol]). 

/*
....R1C3..
.......
R2C1......
.......
......R3C4
.......
..R4C2....
*/

move([L,S], [[R1, C1], [R2, C2], [R3, C3], [R4, C4]]):-
    C2 #= C1 + L, %    #---.
    R2 #= R1 + S, %        | 
                  %        # 

    C3 #= C2 - S, %        # 
    R3 #= R2 + L, %        | 
                  %        | 
                  %        | 
                  %      #-.
    C4 #= C3 - L,
    R4 #= R3 - S. %  #
                  %  |
                  %  .---#

knight_square(Trees, Start, Knight) :-
    maplist(#=<(MinR), [R2, R3, R4]),
    maplist(#>=(MaxC), [C1, C3, C4]),
    Start = [MinR, C1],
    C1 #< MaxC,

    L #= MaxC - C1,
    S #= R2 - MinR,
    L + S #> 0,
    Knight = [L,S],
    move(Knight, [[MinR, C1], [R2, MaxC], [R3, C3], [R4, C4]]),
    tuples_in([[MinR, C1], [R2, MaxC], [R3, C3], [R4, C4]], Trees),
    labeling([bisect],[MinR, R2, R3, R4, C1, MaxC, C3, C4]).


solveA(L):-
    phrase_from_file(lines(Map), 'i3.txt'),
    trees(Map, Trees),
    % findall(_, square(Trees), Xs), % Solution A
    findall(_, knight_square(Trees,_,_), Xs), % Solution B
    length(Xs,L).
