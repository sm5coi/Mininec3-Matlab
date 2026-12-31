function MainProgram(fileName)
% MainProgram('MININEC_L.INP')
% Utan filnamn läses MININEC_DIPOLE.INP.

global MS ML MA MM MP P P0 CSd BSd Os G0 G
global fidPsi fidGau fidZRZI
global N NW CABG Sa Na Cp Wp Xa Ya Za A ELM FLG F

if nargin < 1, fileName = 'MININEC_DIPOLE.INP'; end

% 1 REM ****** MININEC(3) **********  NOSC CODE 822 (JCL CHANGE 9) 11-26-86
% 4 REM ----- MAXIMUM NUMBER OF SEGMENTS (PULSES + 2 * WIRES) = 150
MS = 150;
% 10 REM ----- MAXIMUM NUMBER OF LOADS = 11
ML = 11;
% 12 REM ----- MAXIMUM ORDER OF S-PARAMETER LOADS = 8
MA = 8;
% 15 REM ----- MAXIMUM NUMBER OF MEDIA = 6
MM = 6;
% 19 REM ----- MAXIMUM NUMBER OF PULSES = 50 
MP = 50;
% 1494 REM ********** MAIN PROGRAM **********
% 1496 REM ----- PI
P = pi;
% 1498 REM ----- CHANGES DEGREES TO RADIANS
P0 = pi/180;
BSd = '********************';
% 1501 REM ----- INTRINSIc IMPEDANCE OF FREE SPACE DIVIDED BY 2 PI
G0 = 29.979221;
% 1513 REM ----- IDENTIFY OUTPUT DEVICE
Os = 'D';
fprintf('%s%s\n', BSd, BSd)
inp = InputFile(fileName);
fprintf('INPUT FILE: %s\n', fileName)
F = inp.frequency;
FrequencyInput(F);
G = EnvironmentInput(inp.environment);
% 1526 REM ----- GEOMETRY INPUT
[N,NW,CABG,Sa,Na,Cp,Wp,Xa,Ya,Za,A,ELM,g_] = GeometryInput(G,inp.wires);
% 1292 REM ----- EXCITATION INPUT
ExcitationInput(N,inp.sources);
% 1294 REM ----- LOADS/NETWORKS INPUT
LoadsInput(N,inp.loads);
% 1296
FLG = 0;
fidPsi = fopen('PSI_DATA.dat','w');
fidGau = fopen('GAUSS_DATA.dat','w');
fidZRZI = fopen('Impedans.dat','w');
% Menyn (1528-1546) är borttagen. Strömmarna räknas ut direkt.
CSd = 'C';      % Gosub135 läser CSd: 'N' betyder närfält
PrintCurrents;

fclose(fidPsi);
fclose(fidGau);
fclose(fidZRZI);

return