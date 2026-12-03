:- use_module('../utils.pl').


trees(Map, Ts):-
    findall([R,C], (nth0(R, Map, Row), nth0(C, Row, '#')), Ts).


square(Trees, [TopRow,LeftCol,BottomRow,RightCol]) :-
    Side #> 0,
    RightCol #= LeftCol + Side,
    BottomRow #= TopRow + Side,
    tuples_in([[TopRow, LeftCol], [TopRow, RightCol],
               [BottomRow, LeftCol], [BottomRow, RightCol]], Trees),

    label([TopRow, LeftCol, BottomRow, RightCol]).


solveA(L):-
    phrase_from_file(lines(Map), 'i3.txt'),
    trees(Map, Trees),
    findall(_, square(Trees,_), Xs),
    length(Xs,L).
