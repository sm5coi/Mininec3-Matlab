function S = MainProgram(fileName)
% MainProgram('MININEC_L.INP')
% Utan filnamn läses MININEC_DIPOLE.INP.
%
% S är en struct med programmets data. Den motsvarar SimulationState i C++:
%   S.freq      frekvensen, se FrequencyInput
%   S.sources   källorna, se ExcitationInput
%   S.loads     lasterna, se InputFile

global P P0 CSd BSd G0 G
global N NW CABG Sa Na Cp Wp Xa Ya Za A ELM FLG

if nargin < 1, fileName = 'MININEC_DIPOLE.INP'; end

% 1 REM ****** MININEC(3) **********  NOSC CODE 822 (JCL CHANGE 9) 11-26-86
% 4-19: storleksgränserna i MININEC3 (segment, laster, media, pulser) behövs inte här.
% 1494 REM ********** MAIN PROGRAM **********
% 1496 REM ----- PI
P = pi;
% 1498 REM ----- CHANGES DEGREES TO RADIANS
P0 = pi/180;
BSd = '********************';
% 1501 REM ----- INTRINSIc IMPEDANCE OF FREE SPACE DIVIDED BY 2 PI
G0 = 29.979221;
fprintf('%s%s\n', BSd, BSd)
inp = InputFile(fileName);
fprintf('INPUT FILE: %s\n', fileName)
S.freq = FrequencyInput(inp.frequency);
G = EnvironmentInput(inp.environment);
% 1526 REM ----- GEOMETRY INPUT
[N,NW,CABG,Sa,Na,Cp,Wp,Xa,Ya,Za,A,ELM] = GeometryInput(G,inp.wires);
% 1292 REM ----- EXCITATION INPUT
S.sources = ExcitationInput(N,inp.sources);
% 1294 REM ----- LOADS/NETWORKS INPUT
S.loads = LoadsInput(N,inp.loads);
% 1296
FLG = 0;
% Menyn (1528-1546) är borttagen. Strömmarna räknas ut direkt.
CSd = 'C';      % IntegratePsi läser CSd: 'N' betyder närfält
PrintCurrents(S);

if nargout == 0, clear S, end       % annars skrivs S ut som ans

return