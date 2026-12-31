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
%
% inp.frequency    frekvens i MHz
% inp.environment  1 eller -1
% inp.wires        en rad per tråd:  [S1 X1 Y1 Z1 X2 Y2 Z2 A]
% inp.sources      en rad per källa: [puls volt grader]
% inp.loads        en struct per last: pulse, resistance, reactance,
%                  numerator, denominator (tomma om lasten är R + jX)

inp.frequency = 0;
inp.environment = 0;
inp.wires = zeros(0,8);
inp.sources = zeros(0,3);
inp.loads = struct('pulse',{},'resistance',{},'reactance',{}, ...
    'numerator',{},'denominator',{});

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
