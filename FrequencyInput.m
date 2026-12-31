function freq = FrequencyInput(F)
% freq.F     frekvens i MHz
% freq.W     vågtal, 2*pi/våglängd
% freq.W2    W*W/2
% freq.M     1/(4*pi*omega*epsilon)
% freq.SRM   radie där den förenklade kärnan används
% freq.S0    virtuell dipollängd för närfältet

global P FLG

% 1131 REM ********** FREQUENCY INPUT **********
% 1134 INPUT "FREQUENCY (MHZ)";F
% 1136 IF O$>"C" THEN PRINT #3, " ":PRINT #3, "FREQUENCY (MHZ):";F
% 1137 W=299.8/F
W = 299.8/F;
% 1138 REM -----VIRTUAL DIPOLE LENGTH FOR NEAR FIELD CALCULATION
S0 =  0.001*W;
% 1140 REM ----- 1 / (4 * PI * OMEGA * EPSILON)
M = 4.77783352*W;
% 1142 REM ----- SET SMALL RADIUS MODIFICATION CONDITION
SRM = 0.0001*W;
fprintf('    WAVE LENGTH = %10.3f METERS\n', W)
% 1145 REM ----- 2 PI / WAVELENGTH
W = 2*P/W;
W2 = W*W/2;
freq = struct('F',F,'W',W,'W2',W2,'M',M,'SRM',SRM,'S0',S0);
FLG = 0;
return