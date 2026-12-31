function PWR = SourceData(S)
% PWR   total effekt i källorna

CurrX = S.CurrX;

% 476 REM ********** SOURCE DATA **********
fprintf('\n%s SOURCE DATA %s\n', S.BSd, S.BSd);
PWR = 0;
NS = numel(S.sources);
for I = 1:NS
    Ea = S.sources(I).pulse;
    La = S.sources(I).real;
    Ma = S.sources(I).imag;
    cR = real(CurrX(Ea));
    cI = imag(CurrX(Ea));
    T = cR*cR + cI*cI;
    T1 = (La*cR + Ma*cI)/T;
    T2 = (Ma*cR - La*cI)/T;
    O2 = (La*cR+Ma*cI)/2;
    PWR = PWR + O2;
    fprintf('PULSE %d VOLTAGE = %5.1f%+5.1fj\n', Ea, La,Ma);
    fprintf('CURRENT = (%e %+ej)\n', cR, cI);
    fprintf('IMPEDANCE = (%e %+ej)\n',T1, T2);
    fprintf('POWER = %e WATTS\n\n', O2);
end
if NS > 1
   fprintf('\n TOTAL POWER = %e WATTS\n', PWR);
end
return