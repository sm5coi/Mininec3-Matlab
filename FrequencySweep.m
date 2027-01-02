function result = FrequencySweep(inp,f,progress)
% Räknar ut källornas impedans för flera frekvenser.
%
%   FrequencySweep('MININEC_L.INP',280:1:320)       ritar R, X och SWR
%   r = FrequencySweep('MININEC_L.INP',280:1:320);  ritar inte
%   r = FrequencySweep(inp,f);      inp är samma struct som InputFile ger
%
% result.f      frekvenserna i MHz
% result.pulse  källornas pulser
% result.Z      impedans i ohm, en rad per frekvens och en kolumn per källa
%
% Filens egen frekvens används inte. Laster R + jX är lika för alla
% frekvenser. S-parameterlaster följer med frekvensen.
%
% progress(n,antal) anropas före varje frekvens. Ger den false avbryts
% svepet och result blir tom. Används av InputEditor.

if ischar(inp), inp = InputFile(inp); end
if isempty(f) || any(~(f > 0)), error('MININEC:input','Missing or invalid frequency'); end
if nargin < 3, progress = @(n,count) true; end

result.f = f(:);
result.pulse = inp.sources(:,1)';
result.Z = zeros(numel(f),numel(result.pulse));
for n = 1:numel(f)
    if ~progress(n,numel(f)), result = []; return, end
    inp.frequency = f(n);
    S = [];
    evalc('S = MainProgram(inp);');         % utan utskrift
    for I = 1:numel(S.sources)              % samma som i SourceData
        V = complex(S.sources(I).real,S.sources(I).imag);
        result.Z(n,I) = V/S.CurrX(S.sources(I).pulse);
    end
end

if nargout == 0
    PlotSweep(result,50)
    clear result
end
end
