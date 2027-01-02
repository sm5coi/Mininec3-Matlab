function inp = InputFile(fileName)
% Läser indatafilen. Samma format som i C++-versionen:
%
%   environment -1              1 = fri rymd, -1 = perfekt ledande jord
%   frequency 299.8             MHz
%   4 0 0 0  0 0 0.191  0.004   segment, ände 1, ände 2, radie (meter)
%   source 1 1 0                puls, volt, grader
%   load 3 50 -20               puls, R, X (ohm), valfri
%   sload 8 2  2 1  0.02 1e-5  0 1e-7
%                               puls, grad, täljare och nämnare för S^0, S^1, ...
%                               S = jw, L i mikrohenry, C i mikrofarad, valfri
%   boundary 2                  1 = rak gräns, 2 = cirkulär. Vid flera medier
%   medium 13 0.005             dielektricitetskonstant, S/m, valfri
%   medium 4 0.001  9 -2        från och med det andra även början och höjd (meter)
%   radials 120 0.001           antal jordradialer, trådradie (meter), valfri
%
% inp.frequency    frekvens i MHz
% inp.environment  1 eller -1
% inp.wires        en rad per tråd:  [S1 X1 Y1 Z1 X2 Y2 Z2 A]
% inp.sources      en rad per källa: [puls volt grader]
% inp.loads        en struct per last: pulse, resistance, reactance,
%                  numerator, denominator (tomma om lasten är R + jX)
% inp.media        en rad per medium: [dielektricitetskonstant S/m början höjd]
%                  Tom = perfekt ledande jord. Medium 1 har början och höjd 0.
% inp.boundary     1 eller 2, 0 = raden saknas
% inp.radials      [antal trådradie], [0 0] = inga

inp.frequency = 0;
inp.environment = 0;
inp.wires = zeros(0,8);
inp.sources = zeros(0,3);
inp.loads = struct('pulse',{},'resistance',{},'reactance',{}, ...
    'numerator',{},'denominator',{});
inp.media = zeros(0,4);
inp.boundary = 0;
inp.radials = [0 0];

fid = fopen(fileName,'r');
if fid < 0, Fail(['Cannot open ' fileName]); end
txt = fread(fid,[1 Inf],'*char');
fclose(fid);

lines = regexp(txt,'\r?\n','split');
for n = 1:numel(lines)
    line = strtrim(lines{n});
    if isempty(line), continue, end         % tom rad
    words = regexp(line,'\s+','split');

    switch words{1}
        case 'frequency'
            inp.frequency = ReadNumbers(words(2:end),1,line);
        case 'environment'
            v = ReadNumbers(words(2:end),1,line);
            if v ~= fix(v), Fail(['Bad line: ' line]); end
            inp.environment = v;
        case 'source'
            v = ReadNumbers(words(2:end),3,line);
            if v(1) ~= fix(v(1)), Fail(['Bad line: ' line]); end
            if any(inp.sources(:,1) == v(1))        % kontrolleras inte i MININEC3
                Fail(sprintf('Pulse %d has more than one source',v(1)));
            end
            inp.sources(end+1,:) = v;
        case 'load'
            v = ReadNumbers(words(2:end),3,line);
            if v(1) ~= fix(v(1)), Fail(['Bad line: ' line]); end
            newLoad.pulse = v(1);
            newLoad.resistance = v(2);
            newLoad.reactance = v(3);
            newLoad.numerator = [];
            newLoad.denominator = [];
            inp.loads(end+1) = CheckLoad(newLoad,inp.loads);
        case 'sload'
            if numel(words) < 3, Fail(['Bad line: ' line]); end
            v = ReadNumbers(words(2:end),numel(words)-1,line);
            order = v(2);
            if v(1) ~= fix(v(1)) || order < 0 || order ~= fix(order) || ...
                    numel(v) ~= 2 + 2*(order+1)
                Fail(['Bad line: ' line]);
            end
            newLoad.pulse = v(1);
            newLoad.resistance = 0;
            newLoad.reactance = 0;
            newLoad.numerator = v(3:2:end);         % S^0, S^1, ...
            newLoad.denominator = v(4:2:end);
            inp.loads(end+1) = CheckLoad(newLoad,inp.loads);
        case 'medium'
            if isempty(inp.media)
                v = [ReadNumbers(words(2:end),2,line) 0 0];     % 1400
            else
                v = ReadNumbers(words(2:end),4,line);           % 1400, 1420, 1425
            end
            inp.media(end+1,:) = v;
        case 'boundary'
            v = ReadNumbers(words(2:end),1,line);               % 1393
            if v ~= 1 && v ~= 2, Fail(['Bad line: ' line]); end
            inp.boundary = v;
        case 'radials'
            v = ReadNumbers(words(2:end),2,line);               % 1406, 1411
            if v(1) ~= fix(v(1)) || any(v <= 0), Fail(['Bad line: ' line]); end
            inp.radials = v;
        otherwise                           % trådrad
            v = ReadNumbers(words,8,line);
            if v(1) < 1 || v(1) ~= fix(v(1))        % 1168, här även negativa tal och decimaltal
                Fail(sprintf(['Wire %d: number of segments must be ' ...
                    'a whole number, at least 1'],size(inp.wires,1)+1));
            end
            inp.wires(end+1,:) = v;
    end
end

if inp.frequency <= 0, Fail('Missing or invalid frequency'); end
if abs(inp.environment) ~= 1, Fail('environment must be 1 or -1'); end
CheckMedia(inp)
if isempty(inp.wires), Fail('No wires'); end
if isempty(inp.sources), Fail('No sources'); end

% Samma kontroller av trådarna som i MININEC3
for I = 1:size(inp.wires,1)
    XYZ1 = inp.wires(I,2:4);
    XYZ2 = inp.wires(I,5:7);
    if inp.environment < 0 && (XYZ1(3) < 0 || XYZ2(3) < 0)      % 1172, 1176
        Fail(sprintf('Wire %d: Z cannot be negative',I));
    end
    if isequal(XYZ1,XYZ2)                                       % 1177
        Fail(sprintf('Wire %d: zero length wire',I));
    end
    if inp.wires(I,8) <= 0                                      % 1181
        Fail(sprintf('Wire %d: radius must be greater than zero',I));
    end
end
end


function CheckMedia(inp)
% Samma kontroller som i C++-versionen
NM = size(inp.media,1);
if NM > 0 && inp.environment ~= -1, Fail('medium needs environment -1'); end   % 1376
if NM > 1 && inp.boundary == 0
    Fail('More than one medium needs boundary 1 or 2');
end
if NM < 2 && inp.boundary ~= 0                                  % 1389
    Fail('boundary needs more than one medium');
end
if inp.radials(1) > 0 && inp.boundary ~= 2                      % 1403
    Fail('radials needs boundary 2');
end
for I = 2:NM                                % kontrolleras inte i MININEC3
    if (I > 2 && inp.media(I,3) <= inp.media(I-1,3)) || ...
            (inp.boundary == 2 && inp.media(I,3) <= 0)
        Fail(sprintf(['Medium %d: must start farther out than the medium ' ...
            'before it'],I));
    end
end
if any(inp.media(:,1) < 1) || any(inp.media(:,2) < 0)   % kontrolleras inte i MININEC3
    Fail(['medium: dielectric constant must be at least 1 and ' ...
        'conductivity at least 0']);
end
end


function newLoad = CheckLoad(newLoad,loads)
% MININEC3 lägger ihop två laster på samma puls i serie. Här är det ett fel.
if any([loads.pulse] == newLoad.pulse)
    Fail(sprintf('Pulse %d has more than one load',newLoad.pulse));
end
end


function v = ReadNumbers(words,count,line)
% Exakt count tal med decimalpunkt. str2double räcker inte som kontroll,
% eftersom den läser 299,8 som 2998.
number = '^[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?$';
ok = numel(words) == count;
if ok, ok = ~any(cellfun(@isempty,regexp(words,number,'once'))); end
if ~ok, Fail(['Bad line: ' line]); end
v = str2double(words);
end


function Fail(message)
error('MININEC:input','%s',message);
end
