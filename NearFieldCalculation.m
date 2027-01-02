function NearFieldCalculation(S,kind,x,y,z,power)
% Skriver ut närfältet i ett rutnät av punkter.
%
%   S = MainProgram('MININEC_L.INP');
%   NearFieldCalculation(S,'E',0.5,0,0:0.1:1)       elektriskt, V/m
%   NearFieldCalculation(S,'H',0.5,0,0:0.1:1)       magnetiskt, A/m
%   NearFieldCalculation(S,'E',1:5,0,2,100)         vid 100 W
%
% x, y och z är vektorer i meter. Alla kombinationer räknas, som i MININEC3.

% 873 REM ********** NEAR FIELD CALCULATION **********
% 885-898: startvärde, steg och antal för x, y och z ges som vektorer här.
if nargin < 6, power = S.PWR; end
if ~(power > 0), power = S.PWR; end         % 908

% 922-930: x ändras snabbast, sedan y och sist z
[Y,X,Z] = meshgrid(y,x,z);
F = NearField(S,kind,X,Y,Z,power);
PK = PeakField(F);

name = 'ELECTRIC';
unit = 'V/M';                               % 937
if kind == 'H'
    name = 'MAGNETIC';
    unit = 'AMPS/M';                        % 938
end
fprintf('\n%s    NEAR FIELDS     %s\n', S.BSd, S.BSd);         % 878
fprintf('POWER LEVEL = %.5g WATTS\n', power);                  % 906
for m = 1:numel(X)
    % 931 REM ----- NEAR FIELD HEADER
    fprintf('\n%sNEAR %s FIELDS%s\n', S.BSd, name, S.BSd);     % 933, 934
    fprintf('         FIELD POINT: X = %g  Y = %g  Z = %g\n', X(m), Y(m), Z(m));   % 935
    fprintf('  VECTOR          REAL     IMAGINARY     MAGNITUDE     PHASE\n');     % 936
    fprintf(' COMPONENT%12s%14s%14s       DEG\n', unit, unit, unit);               % 939
    for I = 1:3
        fprintf('%4s      %14.4e%14.4e%14.4e%10.2f\n', char('W'+I), ...      % 1086-1089
            real(F(m,I)), imag(F(m,I)), abs(F(m,I)), angle(F(m,I))*180/pi);
    end
    fprintf('   MAXIMUM OR PEAK FIELD = %.4e %s\n', PK(m), unit);        % 1122
end                                         % 1126-1128
end
