function FarFieldCalculation(S,zenith,azimuth)
% Skriver ut antennvinsten i dBi.
%
%   S = MainProgram('MININEC_L.INP');
%   FarFieldCalculation(S)                      zenit 0-90, azimut 0
%   FarFieldCalculation(S,0:15:90,0:30:90)      grader

% 620 REM ********** FAR FIELD CALCULATION **********
% 655-664: startvärde, steg och antal för vinklarna ges som vektorer här.
if nargin < 2, zenith = 0:10:90; end
if nargin < 3, azimuth = 0; end

% 678 REM ----- PATTERN HEADER
fprintf('\n%s    PATTERN DATA    %s\n', S.BSd, S.BSd);      % 679
fprintf('    ZENITH   AZIMUTH      VERTICAL    HORIZONTAL         TOTAL\n');    % 681
fprintf('     ANGLE     ANGLE  PATTERN (DB)  PATTERN (DB)  PATTERN (DB)\n');    % 682, 683

for Q1 = azimuth(:)'                        % 693 FOR I1=1 TO NA
    [P1,P2,P3] = FarFieldGain(S,zenith(:)',Q1);
    fprintf('%10.2f%10.2f%14.4f%14.4f%14.4f\n', ...           % 837
        [zenith(:)'; Q1*ones(1,numel(zenith)); P1; P2; P3]);
end                                         % 870 NEXT I1
end
