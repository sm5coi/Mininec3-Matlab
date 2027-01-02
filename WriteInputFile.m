function WriteInputFile(fileName,inp)
% Skriver en indatafil. inp är samma struct som InputFile ger:
%
%   inp = InputFile('MININEC_L.INP');
%   inp.frequency = 300;
%   WriteInputFile('NY.INP',inp)
%
% Innehållet kontrolleras av InputFile innan filen skrivs. Är något fel
% blir det samma felmeddelande som vid läsning, och en befintlig fil
% lämnas orörd. Pulsernas nummer mot antalet pulser kontrolleras först
% när programmet körs, precis som vid läsning.

txt = [sprintf('environment %s\n',Numbers(inp.environment)) ...
    sprintf('frequency %s\n',Numbers(inp.frequency))];
for I = 1:size(inp.wires,1)
    v = inp.wires(I,:);
    txt = [txt sprintf('%s  %s  %s\n',Numbers(v(1:4)), ...
        Numbers(v(5:7)),Numbers(v(8:end)))];
end
for I = 1:size(inp.sources,1)
    txt = [txt sprintf('source %s\n',Numbers(inp.sources(I,:)))];
end
for I = 1:numel(inp.loads)
    L0 = inp.loads(I);
    if isempty(L0.numerator)                % R + jX
        txt = [txt sprintf('load %s\n', ...
            Numbers([L0.pulse L0.resistance L0.reactance]))];
    else                                    % S-parameterlast
        txt = [txt sprintf('sload %s',Numbers([L0.pulse numel(L0.numerator)-1]))];
        for J = 1:numel(L0.numerator)       % S^0, S^1, ...
            txt = [txt sprintf('  %s', ...
                Numbers([L0.numerator(J) L0.denominator(J)]))];
        end
        txt = [txt sprintf('\n')];
    end
end

% Kontrollera texten i en tillfällig fil först
tempFile = tempname;
WriteText(tempFile,txt);
try
    InputFile(tempFile);
catch err
    delete(tempFile);
    rethrow(err);
end
delete(tempFile);

WriteText(fileName,txt);
end


function txt = Numbers(v)
% Tal med mellanslag emellan, så korta som möjligt men utan avrundning.
% Trådändar kopplas bara ihop om koordinaterna är exakt lika.
words = cell(1,numel(v));
for n = 1:numel(v)
    for digits = 15:17                      % 17 siffror räcker alltid
        words{n} = sprintf('%.*g',digits,v(n));
        if str2double(words{n}) == v(n), break, end
    end
end
txt = strjoin(words,' ');
end


function WriteText(fileName,txt)
fid = fopen(fileName,'w');
if fid < 0, error('MININEC:input','Cannot write %s',fileName); end
fwrite(fid,txt,'char');
fclose(fid);
end
