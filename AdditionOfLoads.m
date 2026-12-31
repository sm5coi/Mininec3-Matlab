function AdditionOfLoads

global Loads M Cp ZR ZI

% 342 REM ********** ADDITION OF LOADS **********
% 343 IF NL=0 THEN 377
% 345 FOR I=1 TO NL
for I = 1:numel(Loads)
    LR = Loads(I).resistance;           % 366 LR=LA(1,I,1)
    LI = Loads(I).reactance;            % 367 LI=LA(2,I,1)
    J = Loads(I).pulse;                 % 368 J=LP(I)
    F2 = 1/M;                           % 369 F2=1/M
    % 370 IF C%(J,1)<>-C%(J,2) THEN 372
    % 371 IF K<0 THEN F2=2/M            (K är alltid negativ här, efter loopen 230-332)
    if Cp(J,1) == -Cp(J,2), F2 = 2/M; end
    ZR(J,J) = ZR(J,J) + F2*LI;          % 372 ZR(J,J)=ZR(J,J)+F2*LI
    ZI(J,J) = ZI(J,J) - F2*LR;          % 373 ZI(J,J)=ZI(J,J)-F2*LR
end                                     % 374 NEXT I
return
