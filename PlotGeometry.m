function PlotGeometry(inp,ax)
% Ritar antennen med trådar, pulsnummer, källor och laster.
%
%   PlotGeometry('MININEC_L.INP')
%   PlotGeometry(inp)               inp är samma struct som InputFile ger
%   PlotGeometry(inp,ax)            ritar i axeln ax i stället för en ny figur
%
% T1, T2, ... är trådarnas nummer. Siffrorna är pulsernas nummer, samma som
% i geometritabellen. "5,10" betyder två pulser i samma punkt (knutpunkt).
% Har en tråd många pulser skrivs bara en del av numren ut.

if ischar(inp), inp = InputFile(inp); end
g = [];
evalc('g = GeometryInput(inp.environment,inp.wires);');        % utan utskrift
if nargin < 2, ax = axes('Parent',figure); end

wireColor = [0.6 0.6 0.6];
pulseColor = [0 0.5 0.45];
sourceColor = [0.85 0.2 0.1];
loadColor = [0.1 0.45 0.85];

% ----- Axlarnas gränser -----
XYZ1 = inp.wires(:,2:4);
XYZ2 = inp.wires(:,5:7);
low = min([XYZ1; XYZ2],[],1);
high = max([XYZ1; XYZ2],[],1);
if inp.environment < 0, low(3) = 0; end
width = max(high-low);                      % en rak tråd har ingen bredd i två led
middle = (low+high)/2;
half = max((high-low)/2 + 0.1*width, 0.25*width);
low = middle - half;
high = middle + half;
if inp.environment < 0, low(3) = -0.1*width; end     % plats för markering vid jord

if ~isempty(get(ax,'Children')), legend(ax,'off'), end     % gammal figur
cla(ax)
hold(ax,'on')

% ----- Trådar -----
% Siffrorna läggs till höger om tråden och trådens namn till vänster. Lutar
% tråden uppåt höger i bilden hamnar siffrorna under den, annars över.
right = [cosd(-37.5); sind(-37.5); 0];                      % view(3)
up = [-sind(30)*sind(-37.5); sind(30)*cosd(-37.5); cosd(30)];
below = (g.CABG*right).*(g.CABG*up) > 1e-9;
side = {'bottom','top'};
for I = 1:g.NW
    plot3(ax,[XYZ1(I,1) XYZ2(I,1)],[XYZ1(I,2) XYZ2(I,2)], ...
        [XYZ1(I,3) XYZ2(I,3)],'-','Color',wireColor,'LineWidth',2);
    P = XYZ1(I,:) + (floor(inp.wires(I,1)/2)+0.5)/inp.wires(I,1) * ...
        (XYZ2(I,:)-XYZ1(I,:));              % mitt på ett segment, inte på en puls
    text(P(1),P(2),P(3),sprintf('T%d  ',I),'Parent',ax,'Color',wireColor, ...
        'FontWeight','bold','HorizontalAlignment','right', ...
        'VerticalAlignment',side{2-below(I)});
end

% ----- Pulser. Puls p på tråd w har sin mittpunkt i brytpunkt 2*w-1+p -----
i1 = 2*g.Wp - 1 + (1:g.N);
P = [g.Xa(i1)' g.Ya(i1)' g.Za(i1)'];
h = [];
names = {};
if g.N > 0
    h = plot3(ax,P(:,1),P(:,2),P(:,3),'o','Color',pulseColor, ...
        'MarkerFaceColor',pulseColor,'MarkerSize',4);
    names{end+1} = 'puls';
end
sourcePulse = inp.sources(:,1)';
loadPulse = [inp.loads.pulse];
[h,names] = Mark(ax,P,loadPulse,'s',loadColor,'last',h,names);
[h,names] = Mark(ax,P,sourcePulse,'o',sourceColor,'källa',h,names);

% ----- Pulsnummer, ett gemensamt för pulser i samma punkt -----
done = false(1,g.N);
for p = 1:g.N
    if done(p), continue, end
    d = max(abs(P - repmat(P(p,:),g.N,1)),[],2);
    same = find(d <= 1e-9*width)';
    done(same) = true;
    step = NumberStep(sum(g.Wp == g.Wp(p)));
    marked = any(ismember(same,[sourcePulse loadPulse]));
    if numel(same) == 1 && mod(p,step) ~= 0 && ~marked, continue, end
    txt = sprintf('%d,',same);
    space = blanks(2 + 2*marked);           % plats för markeringen
    text(P(p,1),P(p,2),P(p,3),[space txt(1:end-1)],'Parent',ax, ...
        'HorizontalAlignment','left', ...
        'VerticalAlignment',side{1+below(g.Wp(p))});
end
if inp.environment < 0                      % jordplan, sist så att den inte skymmer
    patch('Parent',ax,'XData',[low(1) high(1) high(1) low(1)], ...
        'YData',[low(2) low(2) high(2) high(2)],'ZData',[0 0 0 0], ...
        'FaceColor',[0.4 0.65 0.3],'FaceAlpha',0.2,'EdgeColor','none');
end
hold(ax,'off')

axis(ax,'equal')
set(ax,'XLim',[low(1) high(1)],'YLim',[low(2) high(2)],'ZLim',[low(3) high(3)])
view(ax,3)
grid(ax,'on')
xlabel(ax,'X (m)'), ylabel(ax,'Y (m)'), zlabel(ax,'Z (m)')
if ~isempty(h), legend(h,names,'Location','northeast'); end

heading = {sprintf('%d trådar, %d pulser',g.NW,g.N)};
missing = [sourcePulse loadPulse];
missing = missing(missing < 1 | missing > g.N);
if ~isempty(missing)
    heading{2} = ['Källa eller last på puls som inte finns:' sprintf(' %d',missing)];
end
title(ax,heading)
end


function [h,names] = Mark(ax,P,pulse,marker,color,name,h,names)
% Markerar källor eller laster. Pulser som inte finns hoppas över.
pulse = pulse(pulse >= 1 & pulse <= size(P,1));
if isempty(pulse), return, end
h = [h plot3(ax,P(pulse,1),P(pulse,2),P(pulse,3),marker, ...
    'Color',color,'LineWidth',2,'MarkerSize',10)];
names{end+1} = name;
end


function step = NumberStep(count)
% Skriv ut högst omkring 25 nummer per tråd: vart 1:a, 2:a, 5:e, 10:e, ...
steps = [1 2 5]' * 10.^(0:6);
step = steps(find(count./steps(:) <= 25,1));
end
