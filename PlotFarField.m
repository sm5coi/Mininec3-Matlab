function PlotFarField(S,azimuth,elevation,fig)
% Ritar strålningsdiagram i dBi: ett lodrätt och ett vågrätt snitt.
%
%   S = MainProgram('MININEC_L.INP');
%   PlotFarField(S)                 snitten går genom största strålningen
%   PlotFarField(S,90,30)           lodrätt snitt vid azimut 90 grader,
%                                   vågrätt vid elevation 30 grader
%   PlotFarField(S,[],30)           [] betyder välj själv
%
% Elevation är vinkeln över horisonten, 90 minus zenitvinkeln. Strålar
% antennen mest brantare än 60 grader uppåt läggs det vågräta snittet vid 30.

if nargin < 2, azimuth = []; end
if nargin < 3, elevation = []; end
if nargin < 4, fig = figure('Position',[100 100 900 520]); end

% ----- Sök största strålningen, var 5:e grad -----
e = 0:5:90;
if S.G > 0, e = [e -5:-5:-90]; end
[E,A] = meshgrid(e,0:5:355);
[~,~,total] = FarFieldGain(S,90-E,A);
k = find(total >= max(total(:)) - 1e-6,1);  % den första om flera är lika
if isempty(azimuth), azimuth = A(k); end
if isempty(elevation)
    elevation = E(k);
    if abs(elevation) > 60, elevation = 30; end
end

% ----- Snitten, varje grad -----
t1 = 0:360;
if S.G < 0, t1 = 0:180; end                 % inget fält under jorden
t2 = 0:360;
[v1,h1,g1] = FarFieldGain(S,90-t1,azimuth);     % över 90 blir det baksidan
[v2,h2,g2] = FarFieldGain(S,90-elevation,t2);
top = max([g1 g2]);

[m,k] = Largest(g1);
Cut(axes('Parent',fig,'Position',[0.03 0.14 0.44 0.7]),t1,v1,h1,g1,top,{ ...
    sprintf('Lodrätt snitt, azimut %g°',azimuth), ...
    sprintf('Störst %.2f dBi vid %d°',m,t1(k))});
[m,k] = Largest(g2);
ax = axes('Parent',fig,'Position',[0.53 0.14 0.44 0.7]);
h = Cut(ax,t2,v2,h2,g2,top,{ ...
    sprintf('Vågrätt snitt, elevation %g°',elevation), ...
    sprintf('Störst %.2f dBi vid %d°',m,t2(k))});
hl = legend(ax,h,{'total','vertikal','horisontell'},'Orientation','horizontal');
set(hl,'Units','normalized','Position',[0.3 0.03 0.4 0.06])
set(ax,'Position',[0.53 0.14 0.44 0.7])
end


function [m,k] = Largest(g)
% Den första om flera är lika, till exempel 0 i stället för 360 grader
m = max(g);
k = find(g >= m - 1e-4,1);
end


function h = Cut(ax,t,vertical,horizontal,total,top,heading)
% Yttersta ringen är top dBi, mitten är 40 dB svagare.
range = 40;
gray = [0.6 0.6 0.6];
hold(ax,'on')
w = (0:2:360)*pi/180;
for d = 0:10:range-10                       % ringar
    r = 1 - d/range;
    plot(ax,r*cos(w),r*sin(w),'-','Color',gray)
    text(0,r,sprintf('%.1f',top-d),'Parent',ax,'Color',gray, ...
        'FontSize',8,'VerticalAlignment','top')
end
for a = 0:30:330                            % strålar
    plot(ax,[0 cosd(a)],[0 sind(a)],':','Color',gray)
    text(1.12*cosd(a),1.12*sind(a),sprintf('%d°',a),'Parent',ax, ...
        'HorizontalAlignment','center')
end
h = [Curve(ax,t,total,top,range,'-',[0 0.5 0.45],2), ...
    Curve(ax,t,vertical,top,range,'--',[0.85 0.2 0.1],1.2), ...
    Curve(ax,t,horizontal,top,range,'--',[0.1 0.45 0.85],1.2)];
hold(ax,'off')
axis(ax,'equal')
axis(ax,[-1.25 1.25 -1.25 1.25])
axis(ax,'off')
title(ax,heading)
end


function h = Curve(ax,t,gain,top,range,style,color,width)
r = max(0,1 - (top-gain)/range);
h = plot(ax,r.*cosd(t),r.*sind(t),style,'Color',color,'LineWidth',width);
end
