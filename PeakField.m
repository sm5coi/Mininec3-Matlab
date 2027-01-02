function PK = PeakField(F)
% Det största värde som fältstyrkan når under en period, i varje punkt.
% F är svaret från NearField. Manualen ekv. 35 och 40.

% 1120 REM ----- PEAK FIELD CALCULATION
A4 = sum(abs(F).^2,2);                      % 1096, 1118
A13 = sum(F.^2,2);                          % 1094, 1095: A1 + j*A3
PK = sqrt(A4/2 + abs(A13)/2);               % 1121
end
