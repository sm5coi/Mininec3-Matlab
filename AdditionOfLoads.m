function [ZR,ZI] = AdditionOfLoads(S,ZR,ZI)

g = S.geom;

% 342 REM ********** ADDITION OF LOADS **********
% 343 IF NL=0 THEN 377
% 345 FOR I=1 TO NL
for I = 1:numel(S.loads)
    if isempty(S.loads(I).numerator)      % 346 IF L$="N" THEN 366
        LR = S.loads(I).resistance;       % 366 LR=LA(1,I,1)
        LI = S.loads(I).reactance;        % 367 LI=LA(2,I,1)
    else
        [LR,LI] = SParameterLoad(S.loads(I),S.freq.F);
    end
    J = S.loads(I).pulse;                 % 368 J=LP(I)
    F2 = 1/S.freq.M;                % 369 F2=1/M
    % 370 IF C%(J,1)<>-C%(J,2) THEN 372
    % 371 IF K<0 THEN F2=2/M            (K är alltid negativ här, efter loopen 230-332)
    if g.Cp(J,1) == -g.Cp(J,2), F2 = 2/S.freq.M; end
    ZR(J,J) = ZR(J,J) + F2*LI;          % 372 ZR(J,J)=ZR(J,J)+F2*LI
    ZI(J,J) = ZI(J,J) - F2*LR;          % 373 ZI(J,J)=ZI(J,J)-F2*LR
end                                     % 374 NEXT I
return


function [LR,LI] = SParameterLoad(L0,F)
% 347 REM ----- S-PARAMETER LOADS
% F i MHz ger w i 1e6 rad/s, så L anges i mikrohenry och C i mikrofarad.
% LA(1,I,J) = numerator(J+1) och LA(2,I,J) = denominator(J+1)
numerator = L0.numerator;
denominator = L0.denominator;
LS = numel(numerator) - 1;

F5 = 2*pi*F;                                        % 344 F5=2*P*F
U1 = 0;                                             % 348 U1=0
U2 = 0;                                             % 349 U2=0
D1 = 0;                                             % 350 D1=0
D2 = 0;                                             % 351 D2=0
S = 1;                                              % 352 S=1
for J = 0:2:LS                                      % 353 FOR J=0 TO LS(I) STEP 2
    U1 = U1 + numerator(J+1)*S*F5^J;                % 354 U1=U1+LA(1,I,J)*S*F5^J
    D1 = D1 + denominator(J+1)*S*F5^J;              % 355 D1=D1+LA(2,I,J)*S*F5^J
    L = J + 1;                                      % 356 L=J+1
    if L <= LS                                      % i BASIC är koefficienten 0 när L > LS(I)
        U2 = U2 + numerator(L+1)*S*F5^L;            % 357 U2=U2+LA(1,I,L)*S*F5^L
        D2 = D2 + denominator(L+1)*S*F5^L;          % 358 D2=D2+LA(2,I,L)*S*F5^L
    end
    S = -S;                                         % 359 S=-S
end                                                 % 360 NEXT J
D = D1*D1 + D2*D2;                                  % 362 D=D1*D1+D2*D2
if D == 0                                           % division med noll i BASIC
    error('MININEC:input','Load on pulse %d has infinite impedance',L0.pulse);
end
LI = (U2*D1 - D2*U1)/D;                             % 363 LI=(U2*D1-D2*U1)/D
LR = (U1*D1 + U2*D2)/D;                             % 364 LR=(U1*D1+U2*D2)/D
return
