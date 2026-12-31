function RunTests
% Kör alla testfall och jämför impedans och strömmar med facit.
% Fungerar i Matlab och Octave. Starta i programmets mapp:  RunTests
%
% Facit i tests/facit är utskriften från C++-versionen, tagg v0.1:
%   Mininec-Claude tests/NAMN.inp | sed -n '/SOURCE DATA/,$p' > tests/facit/NAMN.txt
%
% Sista kolumnen är steget där funktionen införs. 0 = ska fungera nu.
% Övriga fall körs inte.
% De visas som "väntar" och räknas inte som fel. Ändra till 0 när steget är klart.

% ----- Impedans och strömmar -----
cases = {
    'MININEC_DIPOLE.INP'             0
    'MININEC_VERTICAL.INP'           0
    'MININEC_THIN.INP'               0
    'MININEC_2WIRE.INP'              0
    'MININEC_L.INP'                  0
    'tests/large_dipole.inp'         0
    'tests/source_phase.inp'         0
    'tests/jordpuls_fas.inp'         0
    'tests/tre_tradar.inp'           0
    'tests/olika_radie_segment.inp'  0
    'tests/omvanda_riktningar.inp'   0
    'tests/jord_knut_tunn.inp'       0
    'tests/ande2_jord.inp'           0
    'tests/radie_lika_SRM.inp'       0
    'tests/tva_kallor.inp'           0
    'tests/tre_kallor_jord.inp'      0
    'tests/enseg_forst.inp'          0
    'tests/enseg_sist.inp'           0
    'tests/enseg_mitt.inp'           0
    'tests/enseg_anslut.inp'         0
    'tests/enseg_jord.inp'           0
    'tests/laster_dipol.inp'         0
    'tests/laster_jord.inp'          0
    'tests/slaster_dipol.inp'        5
    'tests/slaster_jord.inp'         5
    };

% ----- Felaktiga indata ska stoppas med rätt meddelande -----
segments = 'Wire 2: number of segments must be a whole number, at least 1';
errors = {
    'tests/err_source_pulse.inp'       'Source pulse must be 1-9'                       0
    'tests/err_source_decimal.inp'     'Bad line: source 5.5 1 0'                       0
    'tests/err_decimal_comma.inp'      'Bad line: frequency 299,8'                      0
    'tests/err_extra_value.inp'        'Bad line: source 5 1 0 7'                       0
    'tests/err_zero_length.inp'        'Wire 1: zero length wire'                       0
    'tests/err_radius.inp'             'Wire 1: radius must be greater than zero'       0
    'tests/err_negative_z.inp'         'Wire 1: Z cannot be negative'                   0
    'tests/err_segments_zero.inp'      segments                                         0
    'tests/err_segments_negative.inp'  segments                                         0
    'tests/err_segments_decimal.inp'   segments                                         0
    'tests/err_source_twice.inp'       'Pulse 5 has more than one source'               0
    'tests/err_no_pulses.inp'          'Source pulse must be 1-0'                       0
    'tests/err_load_pulse.inp'         'Load pulse must be 1-9'                         0
    'tests/err_load_twice.inp'         'Pulse 3 has more than one load'                 0
    'tests/err_sload_short.inp'        'Bad line: sload 3 2'                            5
    'tests/err_sload_infinite.inp'     'Load on pulse 3 has infinite impedance'         5
    };

count = [0 0 0];        % ok, fel, väntar
for n = 1:size(cases,1)
    if cases{n,2} > 0, count = count + Waiting(cases{n,1},cases{n,2}); continue, end
    message = Run(cases{n,1});
    if isempty(message), message = Compare(cases{n,1}); end
    count = count + Report(cases{n,1},message);
end
for n = 1:size(errors,1)
    if errors{n,3} > 0, count = count + Waiting(errors{n,1},errors{n,3}); continue, end
    message = Run(errors{n,1});
    if strncmp(message,errors{n,2},length(errors{n,2}))
        message = '';
    elseif isempty(message)
        message = 'stoppades inte';
    end
    count = count + Report(errors{n,1},message);
end

fprintf('\n%d ok, %d fel, %d väntar\n',count);
if count(2) > 0, error('MININEC:test','%d testfall är fel',count(2)); end
end


function message = Run(fileName)
% Kör programmet utan utskrift. Tom text = inget fel.
message = '';
try
    evalc('MainProgram(fileName)');
catch err
    message = err.message;
end
end


function message = Compare(fileName)
% Största tillåtna avvikelse är 1e-4, som i C++-versionens tester.
tol = 1e-4;
[~,name] = fileparts(fileName);
[Z,pulse,I] = ReadResult('PSI_DATA.dat');
[Z0,pulse0,I0] = ReadResult(['tests/facit/' name '.txt']);

message = '';
if isempty(Z0) || isempty(I0)
    message = 'facit saknar data';
elseif numel(Z) ~= numel(Z0) || ~all(abs(Z-Z0) <= tol*abs(Z0))
    message = 'fel impedans';
elseif ~isequal(pulse,pulse0)
    message = 'fel rader i strömtabellen';
elseif ~all(abs(I-I0) <= tol*max(abs(I0)))
    message = 'fel strömmar';
end
end


function [Z,pulse,I] = ReadResult(fileName)
% Z = källornas impedanser. pulse = pulsnummer, E eller J. I = strömmar.
fid = fopen(fileName,'r');
if fid < 0, error('MININEC:test','Cannot open %s',fileName); end
txt = fread(fid,[1 Inf],'*char');
fclose(fid);

% Matlab: IMPEDANCE = (8.09e+01 +3.87e+01j)   C++: IMPEDANCE = 8.09e+01 , 3.87e+01j
t = regexp(txt,'IMPEDANCE = \(?(\S+)[ ,]+(\S+)j','tokens');
Z = zeros(1,numel(t));
for n = 1:numel(t)
    Z(n) = complex(str2double(t{n}{1}),str2double(t{n}{2}));
end

row = '^ *(\d+|E|J) +(\S+) +(\S+) +(\S+) +(\S+) *$';
t = regexp(txt,row,'tokens','lineanchors');
pulse = cell(1,numel(t));
I = zeros(1,numel(t));
for n = 1:numel(t)
    pulse{n} = t{n}{1};
    I(n) = complex(str2double(t{n}{2}),str2double(t{n}{3}));
end
end


function c = Report(name,message)
if isempty(message)
    c = [1 0 0];
    fprintf('ok      %s\n',name)
else
    c = [0 1 0];
    fprintf('FEL     %s: %s\n',name,message)
end
end


function c = Waiting(name,step)
c = [0 0 1];
fprintf('väntar  %s (steg %d)\n',name,step)
end
