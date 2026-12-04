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


move([L,S], [[R2, C2], [R3, C3], [R4, C4]]):-
    % Move 1 already known to work since L and S is defined from it before.
    % C2 #= C1 + L, %    #---.
    % R2 #= R1 + S, %        | 
    %               %        # 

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
    move(Knight, [[R2, MaxC], [R3, C3], [R4, C4]]),
    tuples_in([[MinR, C1], [R2, MaxC], [R3, C3], [R4, C4]], Trees),
    labeling([bisect],[MinR, R2, R3, R4, C1, MaxC, C3, C4]).

solve(Part, L):-
    phrase_from_file(lines(Map), 'i3.txt'),
    trees(Map, Trees),
    solve(Part, Trees, Xs),
    length(Xs, L).

% Part 1
solve(a, Trees, Xs):-
    findall(_, square(Trees), Xs).

% Part 2
solve(b, Trees, Xs):-
    findall(_, knight_square(Trees,_,_), Xs).
