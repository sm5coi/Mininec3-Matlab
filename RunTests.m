function RunTests
% Kör alla testfall och jämför impedans och strömmar med facit.
% Testar också att WriteInputFile skriver filer som InputFile läser likadant,
% att PlotGeometry skriver ut rätt pulsnummer och att InputEditor och
% FrequencySweep fungerar.
%
% Fjärrfältet jämförs med tests/facit_fjarrfalt. Det är utskriften från
% C++-versionen, gren objektorientering (2355f50), med två rader tillagda i
% indatafilen (13 i stället för 7 i fri rymd, 0 60 6 i stället för 0 30 4
% över verklig jord):
%   farfield D 0 15 7 0 30 4
%   farfield V 0 0 0 15 7 0 30 4
% Därifrån kommer också tests/facit för filerna med verklig jord.
%
% Närfältet jämförs med tests/facit_narfalt. Det är utskriften från
% MININEC4.BAS, körd i pcbasic utan ändringar, från raden NEAR FIELDS. Först
% kommandot C, sedan N för E och för H. MININEC_L_100W har effekten 100 W.
%
% Fungerar i Matlab och Octave. Starta i programmets mapp:  RunTests
%
% Facit i tests/facit är utskriften från C++-versionen, tagg v0.1:
%   Mininec-Claude tests/NAMN.inp | sed -n '/SOURCE DATA/,$p' > tests/facit/NAMN.txt

% ----- Impedans och strömmar -----
cases = {
    'MININEC_DIPOLE.INP'
    'MININEC_VERTICAL.INP'
    'MININEC_THIN.INP'
    'MININEC_2WIRE.INP'
    'MININEC_L.INP'
    'tests/large_dipole.inp'
    'tests/source_phase.inp'
    'tests/jordpuls_fas.inp'
    'tests/tre_tradar.inp'
    'tests/olika_radie_segment.inp'
    'tests/omvanda_riktningar.inp'
    'tests/jord_knut_tunn.inp'
    'tests/ande2_jord.inp'
    'tests/radie_lika_SRM.inp'
    'tests/tva_kallor.inp'
    'tests/tre_kallor_jord.inp'
    'tests/enseg_forst.inp'
    'tests/enseg_sist.inp'
    'tests/enseg_mitt.inp'
    'tests/enseg_anslut.inp'
    'tests/enseg_jord.inp'
    'tests/laster_dipol.inp'
    'tests/laster_jord.inp'
    'tests/slaster_dipol.inp'
    'tests/slaster_jord.inp'
    'tests/jord_l.inp'
    'tests/jord_lutande_dipol.inp'
    'tests/jord_tre_kallor.inp'
    'tests/jord_rak_grans.inp'
    'tests/jord_cirkular_grans.inp'
    'tests/jord_volt_l.inp'
    'tests/jord_volt_rak_grans.inp'
    'tests/radialer_l.inp'
    'tests/radialer_volt_dipol.inp'
    };

% ----- Felaktiga indata ska stoppas med rätt meddelande -----
segments = 'Wire 2: number of segments must be a whole number, at least 1';
errors = {
    'tests/err_source_pulse.inp'       'Source pulse must be 1-9'
    'tests/err_source_decimal.inp'     'Bad line: source 5.5 1 0'
    'tests/err_decimal_comma.inp'      'Bad line: frequency 299,8'
    'tests/err_extra_value.inp'        'Bad line: source 5 1 0 7'
    'tests/err_zero_length.inp'        'Wire 1: zero length wire'
    'tests/err_radius.inp'             'Wire 1: radius must be greater than zero'
    'tests/err_negative_z.inp'         'Wire 1: Z cannot be negative'
    'tests/err_segments_zero.inp'      segments
    'tests/err_segments_negative.inp'  segments
    'tests/err_segments_decimal.inp'   segments
    'tests/err_source_twice.inp'       'Pulse 5 has more than one source'
    'tests/err_no_pulses.inp'          'Source pulse must be 1-0'
    'tests/err_load_pulse.inp'         'Load pulse must be 1-9'
    'tests/err_load_twice.inp'         'Pulse 3 has more than one load'
    'tests/err_sload_short.inp'        'Bad line: sload 3 2'
    'tests/err_medium_free_space.inp'  'medium needs environment -1'
    'tests/err_medium_value.inp'       'medium: dielectric constant must be at least 1'
    'tests/err_medium_no_boundary.inp' 'More than one medium needs boundary 1 or 2'
    'tests/err_medium_order.inp'       'Medium 3: must start farther out'
    'tests/err_radials_boundary.inp'   'radials needs boundary 2'
    'tests/err_sload_infinite.inp'     'Load on pulse 3 has infinite impedance'
    };

count = [0 0];          % ok, fel
for n = 1:size(cases,1)
    [message,txt] = Run(cases{n});
    if isempty(message), message = Compare(cases{n},txt); end
    count = count + Report(cases{n},message);
end
for n = 1:size(errors,1)
    message = Run(errors{n,1});
    if strncmp(message,errors{n,2},length(errors{n,2}))
        message = '';
    elseif isempty(message)
        message = 'stoppades inte';
    end
    count = count + Report(errors{n,1},message);
end

% ----- WriteInputFile -----
count = count + Report('WriteInputFile: skriv och läs',WriteAndRead(cases));
count = count + Report('WriteInputFile: felaktiga data',WriteErrors);

% ----- PlotGeometry -----
count = count + Report('PlotGeometry: pulsnummer',PlotNumbers(cases));

% ----- InputEditor -----
count = count + Report('InputEditor: öppna och spara',EditorFiles(cases));
count = count + Report('InputEditor: ändra',EditorChanges);

% ----- Frekvenssvep -----
count = count + Report('SWR',CheckSWR);
count = count + Report('FrequencySweep: impedans',SweepImpedance(cases));
count = count + Report('InputEditor: beräkna och svep',EditorCompute);

% ----- Fjärrfält -----
count = count + Report('FarField: dBi, belopp och fas',CheckFarField(cases));

% ----- Närfält -----
count = count + Report('NearField: E, H och toppvärde',CheckNearField(cases));
count = count + Report('NearField: effekt och utskrift',CheckNearFieldPrint);
count = count + Report('NearField: felaktiga data',NearFieldErrors);

fprintf('\n%d ok, %d fel\n',count);
if count(2) > 0, error('MININEC:test','%d testfall är fel',count(2)); end
end


function [message,txt] = Run(fileName)
% txt = programmets utskrift. message = felmeddelande, tomt om allt gick bra.
message = '';
txt = '';
try
    txt = evalc('MainProgram(fileName)');
catch err
    message = err.message;
end
end


function message = WriteAndRead(cases)
% Det som skrivs ska läsas tillbaka exakt lika, i sista siffran.
message = '';
fileName = tempname;
try
    for n = 1:size(cases,1)
        inp = InputFile(cases{n});
        if n == 1                           % tal som inte går jämnt ut
            inp.frequency = 299.8/3;
            inp.wires(1,2:8) = [0.1+0.2 -1/3 1e-7/3 pi 1e5/7 -0.25 2^-20];
        end
        WriteInputFile(fileName,inp);
        if ~isequal(InputFile(fileName),inp)
            message = ['olika efter läsning: ' cases{n}];
            break
        end
    end
catch err
    message = err.message;
end
if exist(fileName,'file'), delete(fileName); end
end


function message = WriteErrors
% Felaktiga data ska stoppas, och filen som redan finns ska vara orörd.
fileName = tempname;
inp = InputFile('MININEC_DIPOLE.INP');
WriteInputFile(fileName,inp);
before = ReadFile(fileName);

bad = {inp inp inp};
bad{1}.wires(1,8) = 0;
bad{2}.sources(1,2) = NaN;                  % tom ruta i en editor
bad{3}.sources = zeros(0,3);
expected = {
    'Wire 1: radius must be greater than zero'
    'Bad line: source 5 NaN 0'
    'No sources'
    };
message = '';
for n = 1:numel(bad)
    got = 'stoppades inte';
    try
        WriteInputFile(fileName,bad{n});
    catch err
        got = err.message;
    end
    if ~strcmp(got,expected{n}), message = got; end
end
if ~strcmp(ReadFile(fileName),before), message = 'filen ändrades'; end
delete(fileName);
end


function message = PlotNumbers(cases)
% Varje pulsnummer ska finnas precis en gång, på rätt plats i figuren.
message = '';
fig = figure('Visible','off');
try
    ax = axes('Parent',fig);
    for n = 1:size(cases,1)
        inp = InputFile(cases{n});
        g = [];
        evalc('g = GeometryInput(inp.environment,inp.wires);');
        if g.N > 25, continue, end          % då skrivs inte alla nummer ut
        PlotGeometry(inp,ax)
        h = findobj(ax,'Type','text');
        found = [];
        for k = 1:numel(h)
            p = str2double(regexp(get(h(k),'String'),'\d+','match'));
            if any(get(h(k),'String') == 'T'), continue, end    % trådens namn
            pos = get(h(k),'Position');
            for m = p                       % rad för puls m i brytpunkterna
                i1 = 2*g.Wp(m) - 1 + m;
                if max(abs(pos - [g.Xa(i1) g.Ya(i1) g.Za(i1)])) > 1e-9
                    message = ['fel plats: ' cases{n}];
                end
            end
            found = [found p];
        end
        if ~isequal(sort(found),1:g.N), message = ['fel nummer: ' cases{n}]; end
    end
catch err
    message = err.message;
end
close(fig)
end


function message = EditorFiles(cases)
% Öppna och spara i editorn ska inte ändra något, inte ens i sista siffran.
message = '';
fileName = tempname;
fig = [];
try
    for n = 1:size(cases,1)
        inp = InputFile(cases{n});
        WriteInputFile(fileName,inp);
        fig = InputEditor(fileName,'off');
        delete(fileName);
        Press(fig,'save')
        delete(fig), fig = [];
        if ~isequal(InputFile(fileName),inp), message = ['olika: ' cases{n}]; end
    end
catch err
    message = err.message;
end
if ~isempty(fig), delete(fig), end
if exist(fileName,'file'), delete(fileName); end
end


function message = EditorChanges
% Ändra i rutorna som en användare, spara och läs tillbaka.
message = '';
fileName = tempname;
WriteInputFile(fileName,InputFile('MININEC_DIPOLE.INP'));
before = ReadFile(fileName);
fig = InputEditor(fileName,'off');
try
    % Fel ska stoppas och filen vara orörd
    SetCell(fig,'wires',1,8,'abc')
    Press(fig,'save')
    if ~strcmp(ReadFile(fileName),before), message = 'fel data sparades'; end

    SetCell(fig,'wires',1,8,'0,002')        % decimalkomma
    Press(fig,'add_wires')
    SetCell(fig,'wires',2,5,'0.1')
    Press(fig,'add_sources')
    Press(fig,'add_loads')
    Press(fig,'add_sloads')
    Press(fig,'add_media')
    Press(fig,'add_media')
    SetCell(fig,'media',2,4,'-2')
    Choose(fig,'boundary','Value',2)
    Choose(fig,'radialCount','String','120')
    Choose(fig,'radialRadius','String','0,001')
    SetCell(fig,'wires',1,4,'0.25')         % z måste vara positiv över jord
    SetCell(fig,'wires',1,7,'0.75')
    SetCell(fig,'wires',2,4,'0.75')
    SetCell(fig,'wires',2,7,'1.25')
    SetCell(fig,'sloads',1,2,'2 0.02')
    SetCell(fig,'sloads',1,3,'1 1e-5 1e-7')
    h = findobj(fig,'Tag','sources');       % ta bort första källan
    Call(get(h,'CellSelectionCallback'),h,struct('Indices',[1 2]))
    Press(fig,'remove_sources')
    Press(fig,'save')                       % mark i fri rymd är fel
    if ~strcmp(ReadFile(fileName),before), message = 'fel data sparades'; end
    Choose(fig,'environment','Value',2)
    Press(fig,'save')

    inp = InputFile(fileName);
    if ~isequal(inp.wires,[10 0 0 0.25 0 0 0.75 0.002; ...
            10 0 0 0.75 0.1 0 1.25 0.002])
        message = 'fel trådar';
    elseif ~isequal(inp.sources,[1 1 0])
        message = 'fel källor';
    elseif ~isequal([inp.loads.pulse],[1 2]) || inp.loads(1).resistance ~= 50 || ...
            ~isequal(inp.loads(2).numerator,[2 0.02 0]) || ...
            ~isequal(inp.loads(2).denominator,[1 1e-5 1e-7])
        message = 'fel laster';
    elseif ~isequal(inp.media,[13 0.005 0 0; 13 0.005 10 -2]) || ...
            inp.boundary ~= 2 || ~isequal(inp.radials,[120 0.001])
        message = 'fel mark';
    end
catch err
    message = err.message;
end
delete(fig)
delete(fileName)
end


function message = CheckSWR
message = '';
s = SWR([50 100 25 50+50i 0 -10],50);
if any(abs(s(1:4) - [1 2 2 2.618034]) > 1e-6) || ~all(isinf(s(5:6)))
    message = 'fel värde';
end
end


function message = SweepImpedance(cases)
% Sista frekvensen i svepet är filens, så där gäller facit.
message = '';
try
    for n = 1:size(cases,1)
        [~,name] = fileparts(cases{n});
        Z0 = ReadResult(ReadFile(['tests/facit/' name '.txt']));
        inp = InputFile(cases{n});
        F = inp.frequency;
        inp.frequency = 1;                  % ska inte användas
        r = FrequencySweep(inp,[0.9*F F]);
        if ~all(abs(r.Z(2,:)-Z0) <= 1e-4*abs(Z0)) || any(r.Z(1,:) == r.Z(2,:))
            message = ['fel impedans: ' cases{n}];
        end
    end
catch err
    message = err.message;
end
end


function message = EditorCompute
message = '';
before = findobj(0,'Type','figure');
fig = InputEditor('tests/tva_kallor.inp','off');
try
    Press(fig,'compute')
    c = get(findobj(fig,'Tag','result'),'Data');
    Z0 = ReadResult(ReadFile('tests/facit/tva_kallor.txt'));
    if size(c,1) ~= 2 || any(abs(str2double(c(:,2)) - real(Z0(:))) > 0.02) || ...
            any(abs(str2double(c(:,3)) - imag(Z0(:))) > 0.02)
        message = 'fel resultat';
    end
    set(findobj(fig,'Tag','points'),'String','3')
    Press(fig,'sweep')
    new = setdiff(findobj(0,'Type','figure'),[before; fig]);
    if numel(new) ~= 1, message = 'svepet ritades inte'; end
    delete(new)
    Press(fig,'pattern')
    new = setdiff(findobj(0,'Type','figure'),[before; fig]);
    if numel(new) ~= 1, message = 'diagrammet ritades inte'; end
    delete(new)
    SetCell(fig,'sources',1,2,'2')          % gammalt resultat ska bort
    if ~isempty(get(findobj(fig,'Tag','result'),'Data')), message = 'gammalt resultat'; end
catch err
    message = err.message;
end
delete(fig)
end


function message = CheckFarField(cases)
% Alla riktningar i facit. Avvikelsen räknas mot diagrammets största värde.
message = '';
number = '(-?[\d.]+(?:e[+-]\d+)?)';
try
    for n = 1:size(cases,1)
        [~,name] = fileparts(cases{n});
        txt = ReadFile(['tests/facit_fjarrfalt/' name '.txt']);
        D = ReadRows(txt,['^' repmat([' +' number],1,5) ' *$']);    % dBi
        V = ReadRows(txt,['^' repmat([' +' number],1,6) ' *$']);    % volt, grader
        S = [];
        evalc('S = MainProgram(cases{n});');

        [v,h,t] = FarFieldGain(S,D(:,1),D(:,2));
        power = 10.^([v h t]/10);
        power0 = 10.^(D(:,3:5)/10);
        if any(any(abs(power-power0) > 1e-4*max(power0(:))))
            message = ['fel dBi: ' cases{n}];
        end
        [Etheta,Ephi] = FarField(S,V(:,1),V(:,2));
        E = [Etheta Ephi];
        E0 = V(:,[3 5]).*exp(1i*V(:,[4 6])*pi/180);
        if size(V,1) ~= size(D,1) || any(any(abs(E-E0) > 3e-4*max(abs(E0(:)))))
            message = ['fel volt: ' cases{n}];
        end
    end
catch err
    message = err.message;
end
end


function message = CheckNearField(cases)
% Alla punkter i facit. Avvikelsen räknas mot det största värdet.
message = '';
checked = 0;
try
    for n = 1:size(cases,1)
        [~,name] = fileparts(cases{n});
        fileName = ['tests/facit_narfalt/' name '.txt'];
        if ~exist(fileName,'file'), continue, end
        [R,F0,PK0] = ReadNearField(ReadFile(fileName));
        S = [];
        evalc('S = MainProgram(cases{n});');
        half = size(R,1)/2;                 % först E, sedan H
        kind = 'EH';
        for m = 1:2
            k = (1:half) + (m-1)*half;
            F = NearField(S,kind(m),R(k,1),R(k,2),R(k,3));
            limit = 1e-4*max(PK0(k));       % BASIC räknar med enkel precision
            if any(any(abs(F-F0(k,:)) > limit)) || any(abs(PeakField(F)-PK0(k)) > limit)
                message = ['fel ' kind(m) ': ' cases{n}];
            end
        end
        checked = checked + 1;
    end
catch err
    message = err.message;
end
if isempty(message) && checked ~= 15, message = 'facit saknas'; end
end


function message = CheckNearFieldPrint
% Utskriften ska ha samma punkter i samma ordning som BASIC, här vid 100 W.
message = '';
try
    [R0,F0,PK0] = ReadNearField(ReadFile('tests/facit_narfalt/MININEC_L_100W.txt'));
    S = [];
    evalc('S = MainProgram(''MININEC_L.INP'');');
    txt = [evalc('NearFieldCalculation(S,''E'',[0.05 0.3],[-0.04 0.3],[0 0.3],100)') ...
        evalc('NearFieldCalculation(S,''H'',[0.05 0.3],[-0.04 0.3],[0 0.3],100)')];
    [R,F,PK] = ReadNearField(txt);
    k = PK0*ones(1,3);
    if ~isequal(size(R),size(R0)) || any(any(abs(R-R0) > 1e-6))
        message = 'fel punkter';
    elseif any(any(abs(F-F0) > 3e-4*k)) || any(abs(PK-PK0) > 3e-4*PK0)
        message = 'fel värden';
    end
catch err
    message = err.message;
end
end


function message = NearFieldErrors
message = '';
S = [];
evalc('S = MainProgram(''MININEC_L.INP'');');
S0 = S;
S0.PWR = 0;
expected = {
    S   'E'  -0.1  'Near field: Z cannot be negative'
    S   'X'   0.1  'Near field must be E or H'
    S0  'E'   0.1  'Near field needs a total power greater than zero'
    };
for n = 1:size(expected,1)
    got = 'stoppades inte';
    try
        NearField(expected{n,1},expected{n,2},1,0,expected{n,3});
    catch err
        got = err.message;
    end
    if ~strcmp(got,expected{n,4}), message = got; end
end
end


function [R,F,PK] = ReadNearField(txt)
% R = punkterna, F = fältet (komplext) och PK = toppvärdet, en rad per punkt
t = regexp(txt,'FIELD POINT: X = +(\S+) +Y = +(\S+) +Z = +(\S+)','tokens');
R = str2double(vertcat(t{:}));
v = ReadRows(txt,'^ +[XYZ] +([-\d.]\S*) +(\S+) +(\S+) +(\S+) *$');
F = reshape(complex(v(:,1),v(:,2)),3,[]).';
t = regexp(txt,'PEAK FIELD = +(\S+)','tokens');
PK = str2double(vertcat(t{:}));
end


function v = ReadRows(txt,row)
t = regexp(txt,row,'tokens','lineanchors');
v = str2double(vertcat(t{:}));
end


function SetCell(fig,tag,row,column,txt)
h = findobj(fig,'Tag',tag);
c = get(h,'Data');
c{row,column} = txt;
set(h,'Data',c)
Call(get(h,'CellEditCallback'),h,[])
end


function Choose(fig,tag,property,value)
h = findobj(fig,'Tag',tag);
set(h,property,value)
Call(get(h,'Callback'),h,[])
end


function Press(fig,tag)
h = findobj(fig,'Tag',tag);
Call(get(h,'Callback'),h,[])
end


function Call(callback,h,evt)
if iscell(callback)
    feval(callback{1},h,evt,callback{2:end})
else
    feval(callback,h,evt)
end
end


function message = Compare(fileName,txt)
% Största tillåtna avvikelse är 1e-4, som i C++-versionens tester.
tol = 1e-4;
[~,name] = fileparts(fileName);
[Z,pulse,I] = ReadResult(txt);
[Z0,pulse0,I0] = ReadResult(ReadFile(['tests/facit/' name '.txt']));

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


function txt = ReadFile(fileName)
fid = fopen(fileName,'r');
if fid < 0, error('MININEC:test','Cannot open %s',fileName); end
txt = fread(fid,[1 Inf],'*char');
fclose(fid);
end


function [Z,pulse,I] = ReadResult(txt)
% Z = källornas impedanser. pulse = pulsnummer, E eller J. I = strömmar.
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
    c = [1 0];
    fprintf('ok      %s\n',name)
else
    c = [0 1];
    fprintf('FEL     %s: %s\n',name,message)
end
end
