function S = MainProgram(fileName)
% MainProgram('MININEC_L.INP')
% Utan filnamn läses MININEC_DIPOLE.INP. I stället för filnamn går det bra
% med structen från InputFile.
%
% S är en struct med programmets data. Den motsvarar SimulationState i C++:
%   S.G         1 = fri rymd, -1 = perfekt ledande jord
%   S.media     jordens egenskaper, se EnvironmentInput
%   S.freq      frekvensen, se FrequencyInput
%   S.geom      antennens geometri, se GeometryInput
%   S.sources   källorna, se ExcitationInput
%   S.loads     lasterna, se InputFile
%   S.CurrX     strömmen i varje puls (ampere, komplex)
%   S.PWR       total effekt i källorna (watt)
%   S.G0, S.BSd, S.CSd   konstanter och kommandobokstav, se nedan

if nargin < 1, fileName = 'MININEC_DIPOLE.INP'; end

% 1 REM ****** MININEC(3) **********  NOSC CODE 822 (JCL CHANGE 9) 11-26-86
% 4-19: storleksgränserna i MININEC3 (segment, laster, media, pulser) behövs inte här.
% 1494 REM ********** MAIN PROGRAM **********
S.BSd = '********************';
% 1501 REM ----- INTRINSIc IMPEDANCE OF FREE SPACE DIVIDED BY 2 PI
S.G0 = 29.979221;
fprintf('%s%s\n', S.BSd, S.BSd)
if isstruct(fileName)
    inp = fileName;
else
    inp = InputFile(fileName);
    fprintf('INPUT FILE: %s\n', fileName)
end
S.freq = FrequencyInput(inp.frequency);
S.G = inp.environment;
S.media = EnvironmentInput(inp);
% 1526 REM ----- GEOMETRY INPUT
S.geom = GeometryInput(S.G,inp.wires);
% 1292 REM ----- EXCITATION INPUT
S.sources = ExcitationInput(S.geom.N,inp.sources);
% 1294 REM ----- LOADS/NETWORKS INPUT
S.loads = LoadsInput(S.geom.N,inp.loads);
% Menyn (1528-1546) är borttagen. Strömmarna räknas ut direkt.
S.CSd = 'C';                            % IntegratePsi läser CSd: 'N' betyder närfält
S.CurrX = ImpedanceMatrixCalculation(S); % 497
S.PWR = SourceData(S);                  % 476
PrintCurrents(S);                       % 499

if nargout == 0, clear S, end       % annars skrivs S ut som ans

return