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
