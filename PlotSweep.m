function PlotSweep(result,Z0,fig)
% Ritar R, X och SWR mot frekvensen. result kommer från FrequencySweep.
%
%   PlotSweep(result,50)
%   PlotSweep(result,50,fig)        ritar i figuren fig

if nargin < 3, fig = figure; end
colors = [0 0.5 0.45; 0.85 0.2 0.1; 0.1 0.45 0.85; 0.8 0.55 0; 0.55 0.3 0.7];
s = SWR(result.Z,Z0);
count = numel(result.pulse);

% ----- R och X -----
ax = subplot(2,1,1,'Parent',fig);
hold(ax,'on')
names = cell(1,2*count);
for I = 1:count
    c = colors(mod(I-1,size(colors,1))+1,:);
    plot(ax,result.f,real(result.Z(:,I)),'-','Color',c,'LineWidth',1.5)
    plot(ax,result.f,imag(result.Z(:,I)),'--','Color',c,'LineWidth',1.5)
    names{2*I-1} = sprintf('R puls %d',result.pulse(I));
    names{2*I} = sprintf('X puls %d',result.pulse(I));
end
hold(ax,'off')
Finish(ax,result.f,names,'Ohm')

% ----- SWR -----
ax = subplot(2,1,2,'Parent',fig);
hold(ax,'on')
names = cell(1,count);
for I = 1:count
    c = colors(mod(I-1,size(colors,1))+1,:);
    plot(ax,result.f,s(:,I),'-','Color',c,'LineWidth',1.5)
    names{I} = sprintf('puls %d',result.pulse(I));
end
hold(ax,'off')
Finish(ax,result.f,names,sprintf('SWR (%g ohm)',Z0))
xlabel(ax,'Frekvens (MHz)')

[low,k] = min(s(:));
if isinf(low)
    title(ax,'SWR saknas, källorna tar emot effekt')
    return
end
if low < 8                                  % höga värden är ointressanta
    top = max(s(s <= 10));
    set(ax,'YLim',[1 max(2,1.05*top)])
end
[n,I] = ind2sub(size(s),k);
title(ax,sprintf('Lägst SWR %.2f vid %.5g MHz (puls %d)',low,result.f(n), ...
    result.pulse(I)))
end


function Finish(ax,f,names,txt)
grid(ax,'on')
box(ax,'on')
if min(f) < max(f), set(ax,'XLim',[min(f) max(f)]), end
ylabel(ax,txt)
legend(ax,names,'Location','eastoutside')
end
