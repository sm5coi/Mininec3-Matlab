function [CurrX] = MatSolve(S,Z)

global FLG
global CR CI

g = S.geom;

% 426 REM ********** SOLVE **********
CR = zeros(g.N,1);
CI = zeros(g.N,1);

for J = 1:numel(S.sources)              % 432 FOR J=1 TO NS
    E = S.sources(J).pulse;
    F2 = 1/S.freq.M;                    % 433 	F2=1/M
    % 434 	IF C%(E(J),1)=-C%(E(J),2) THEN F2=2/M
    if g.Cp(E,1) == -g.Cp(E,2), F2 = 2/S.freq.M; end
    CR(E) = F2*S.sources(J).imag;       % 435 	CR(E(J))=F2*M(J)
    CI(E) = -F2*S.sources(J).real;      % 436 	CI(E(J))=-F2*L(J)
end                                     % 437 NEXT J

b = complex(CR,CI);

FLG = 2;

CurrX = Z\b;

% Som i BASIC (438-474): strömmarna ersätter högerledet i CR och CI.
% FarFieldCalculation och NearField läser strömmarna där.
CR = real(CurrX);
CI = imag(CurrX);

return
