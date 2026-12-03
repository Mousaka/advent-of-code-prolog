:- use_module('../utils.pl').

tree('#').
clear('.').

    

square(Map) :-
    length(Map, L),
    % Side of square
    Side #> 0,
    Side #=< L,
    LeftColumnIndex #< RightColumnIndex,
    LeftColumnIndex #< RightColumnIndex,
    Side #= RightColumnIndex - LeftColumnIndex,
    Side #= BottomRowIndex - TopRowIndex,
    Side #= RightColumnIndex - LeftColumnIndex,

    nth0(TopRowIndex, Map, TopRow),
    nth0(BottomRowIndex, Map, BottomRow),
    nth0(LeftColumnIndex, TopRow, Tree11),
    nth0(RightColumnIndex, TopRow, Tree12),
    nth0(LeftColumnIndex, BottomRow, Tree21),
    nth0(RightColumnIndex, BottomRow, Tree22),

    maplist(tree, [Tree11,Tree12,Tree21,Tree22]).




solveA(L):-
    phrase_from_file(lines(Ls), 'i3.txt'),
    % phrase_from_file(lines(Ls), 'e3.txt'),
    findall(_, square(Ls), Xs),
    length(Xs,L).
