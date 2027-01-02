function fig = InputEditor(fileName,visible)
% Editor för indatafilen.
%
%   InputEditor                     ny antenn, börjar med en dipol
%   InputEditor('MININEC_L.INP')
%
% Figuren ritas om efter varje ändring. Fel visas i rött längst ner.
% + lägger till en rad, - tar bort den markerade raden. Decimalkomma
% ändras till punkt.
%
% S-parameterlaster: täljarens och nämnarens koefficienter för S^0, S^1, ...
% med mellanslag emellan. Har den ena färre tal fylls den på med nollor.
%
% Beräkna visar impedans, SWR och effekt för källorna. Frekvenssvep ritar
% R, X och SWR i en ny figur. Samma knapp avbryter svepet. Diagram ritar
% strålningsdiagram i en ny figur, se PlotFarField.
%
% Mark: dielektricitetskonstant och ledningsförmåga för verklig jord. Den
% påverkar bara strålningsdiagrammet. Tom tabell betyder perfekt jord.
% Flera medier skrivs inifrån och ut. Radialer når till slutet av medium 1.
%
% visible = 'off' används av RunTests.

if nargin < 1, fileName = ''; end
if nargin < 2, visible = 'on'; end
if isempty(fileName)
    inp.frequency = 299.8;
    inp.environment = 1;
    inp.wires = [10 0 0 -0.25 0 0 0.25 0.001];
    inp.sources = [5 1 0];
    inp.loads = struct('pulse',{},'resistance',{},'reactance',{}, ...
        'numerator',{},'denominator',{});
    inp.media = zeros(0,4);
    inp.boundary = 0;
    inp.radials = [0 0];
else
    inp = InputFile(fileName);
end

screen = get(0,'ScreenSize');
pos = [1150 720];
pos = [max(1,(screen(3:4)-pos)/2) pos];
f = figure('Visible',visible,'NumberTitle','off','Position',pos, ...
    'CloseRequestFcn',@CloseEditor);

% ----- Knappar, frekvens och jord -----
Button(f,[0.01 0.945 0.09 0.04],'Öppna...','open',@OpenFile);
Button(f,[0.11 0.945 0.09 0.04],'Spara','save',@SaveFile);
Button(f,[0.21 0.945 0.09 0.04],'Spara som...','saveas',@SaveFileAs);
Label(f,[0.01 0.89 0.12 0.03],'Frekvens (MHz)');
H.frequency = Edit(f,[0.13 0.887 0.09 0.037],'frequency',@Changed);
H.environment = uicontrol(f,'Style','popupmenu','Units','normalized', ...
    'Position',[0.25 0.887 0.22 0.037],'Tag','environment', ...
    'String',{'Fri rymd','Jord'},'Callback',@Changed);

% ----- Beräkna och svep -----
Button(f,[0.56 0.945 0.09 0.04],'Beräkna','compute',@Compute);
H.sweep = Button(f,[0.66 0.945 0.12 0.04],'Frekvenssvep','sweep',@Sweep);
Button(f,[0.79 0.945 0.17 0.04],'Strålningsdiagram','pattern',@Pattern);
Label(f,[0.56 0.89 0.08 0.03],'Svep (MHz)');
H.from = Edit(f,[0.64 0.887 0.07 0.037],'from','');
Label(f,[0.717 0.89 0.02 0.03],'-');
H.to = Edit(f,[0.735 0.887 0.07 0.037],'to','');
H.points = Edit(f,[0.83 0.887 0.05 0.037],'points','');
set(H.points,'String','41')
Label(f,[0.887 0.89 0.08 0.03],'punkter');
H.stop = true;                              % false medan ett svep pågår

% ----- Tabeller -----
H = Table(f,H,'wires',[0.61 0.23],'Trådar (meter)', ...
    {'Segment','X1','Y1','Z1','X2','Y2','Z2','Radie'},60);
H = Table(f,H,'sources',[0.475 0.095],'Källor', ...
    {'Puls','Volt','Grader'},100);
H = Table(f,H,'loads',[0.34 0.095],'Laster R + jX (ohm)', ...
    {'Puls','R','X'},100);
H = Table(f,H,'sloads',[0.205 0.095],'S-parameterlaster (ohm, µH, µF)', ...
    {'Puls','Täljare','Nämnare'},[60 200 200]);
H = Table(f,H,'media',[0.05 0.115],'Mark (tom = perfekt)', ...
    {'Epsilon','S/m','Börjar (m)','Höjd (m)'},100);
H.boundary = uicontrol(f,'Style','popupmenu','Units','normalized', ...
    'Position',[0.145 0.168 0.10 0.033],'Tag','boundary', ...
    'String',{'Rak gräns','Cirkulär'},'Callback',@Changed);
Label(f,[0.25 0.17 0.05 0.03],'Radialer');
H.radialCount = Edit(f,[0.30 0.168 0.035 0.033],'radialCount',@Changed);
Label(f,[0.34 0.17 0.035 0.03],'radie');
H.radialRadius = Edit(f,[0.375 0.168 0.045 0.033],'radialRadius',@Changed);

Label(f,[0.56 0.165 0.2 0.03],'Resultat');
Label(f,[0.80 0.165 0.08 0.03],'Z0 (ohm)');
H.Z0 = Edit(f,[0.88 0.167 0.06 0.033],'Z0',@Dependent);
set(H.Z0,'String','50')
H.result = uitable(f,'Units','normalized','Position',[0.56 0.05 0.43 0.11], ...
    'Tag','result','Data',cell(0,5), ...
    'ColumnName',{'Puls','R (ohm)','X (ohm)','SWR','Effekt (W)'}, ...
    'ColumnFormat',repmat({'char'},1,5),'ColumnEditable',false(1,5), ...
    'ColumnWidth',{50 85 85 85 110});

H.status = Label(f,[0.01 0.005 0.98 0.03],'');
H.textColor = get(H.status,'ForegroundColor');
H.ax = axes('Parent',f,'Position',[0.58 0.27 0.36 0.56]);
H.drawn = false;
H.changed = false;
H.fileName = fileName;
guidata(f,H);
ShowInput(f,inp);

if nargout > 0, fig = f; end
end


% ==================== Delar i fönstret ====================

function h = Button(f,pos,txt,tag,callback)
h = uicontrol(f,'Style','pushbutton','Units','normalized','Position',pos, ...
    'String',txt,'Tag',tag,'Callback',callback);
end


function h = Edit(f,pos,tag,callback)
h = uicontrol(f,'Style','edit','Units','normalized','Position',pos, ...
    'Tag',tag,'Callback',callback);
end


function h = Label(f,pos,txt)
h = uicontrol(f,'Style','text','Units','normalized','Position',pos, ...
    'String',txt,'HorizontalAlignment','left', ...
    'BackgroundColor',get(f,'Color'));
end


function H = Table(f,H,name,pos,txt,columns,width)
% pos = [nederkant höjd]
n = numel(columns);
if numel(width) == 1, width = repmat(width,1,n); end
top = sum(pos) + 0.005;
Label(f,[0.01 top 0.13+0.17*(n ~= 4) 0.03],txt);
Button(f,[0.43 top 0.03 0.033],'+',['add_' name],{@AddRow,name});
Button(f,[0.47 top 0.03 0.033],'-',['remove_' name],{@RemoveRow,name});
H.(name) = uitable(f,'Units','normalized','Position',[0.01 pos(1) 0.49 pos(2)], ...
    'Tag',name,'Data',cell(0,n),'ColumnName',columns, ...
    'ColumnFormat',repmat({'char'},1,n),'ColumnEditable',true(1,n), ...
    'ColumnWidth',num2cell(width),'CellEditCallback',@Changed, ...
    'CellSelectionCallback',{@SelectRow,name});
H.selected.(name) = [];
end


% ==================== Från struct till rutor och tillbaka ====================

function ShowInput(f,inp)
H = guidata(f);
set(H.frequency,'String',Numbers(inp.frequency))
set(H.environment,'Value',1 + (inp.environment < 0))
set(H.wires,'Data',TextCells(inp.wires))
set(H.sources,'Data',TextCells(inp.sources))
loads = cell(0,3);
sloads = cell(0,3);
for I = 1:numel(inp.loads)
    L0 = inp.loads(I);
    if isempty(L0.numerator)
        loads(end+1,:) = TextCells([L0.pulse L0.resistance L0.reactance]);
    else
        sloads(end+1,:) = {Numbers(L0.pulse), Numbers(L0.numerator), ...
            Numbers(L0.denominator)};
    end
end
set(H.loads,'Data',loads)
set(H.sloads,'Data',sloads)
set(H.media,'Data',TextCells(inp.media))
set(H.boundary,'Value',max(1,inp.boundary))
set(H.radialCount,'String',Numbers(inp.radials(1)))
set(H.radialRadius,'String',Numbers(inp.radials(2)))
H.drawn = false;                            % ny antenn, börja med vanlig vy
H.selected = struct('wires',[],'sources',[],'loads',[],'sloads',[], ...
    'media',[]);
SweepRange(H,inp.frequency)
guidata(f,H);
Update(f);
end


function c = TextCells(v)
c = cell(size(v));
for n = 1:numel(v), c{n} = Numbers(v(n)); end
end


function inp = ReadInput(f)
% Samma struct som InputFile ger. Fel om något inte är ett tal.
H = guidata(f);
inp.frequency = ReadNumber(get(H.frequency,'String'),'Frekvens');
inp.environment = 3 - 2*get(H.environment,'Value');     % 1 eller -1
inp.wires = ReadTable(H.wires,'Tråd');
inp.sources = ReadTable(H.sources,'Källa');
inp.loads = struct('pulse',{},'resistance',{},'reactance',{}, ...
    'numerator',{},'denominator',{});
v = ReadTable(H.loads,'Last');
for I = 1:size(v,1)
    inp.loads(end+1) = struct('pulse',v(I,1),'resistance',v(I,2), ...
        'reactance',v(I,3),'numerator',[],'denominator',[]);
end
c = get(H.sloads,'Data');
for I = 1:size(c,1)
    place = sprintf('S-parameterlast %d, ',I);
    a = ReadNumbers(c{I,2},[place 'Täljare']);
    b = ReadNumbers(c{I,3},[place 'Nämnare']);
    n = max(numel(a),numel(b));
    a(end+1:n) = 0;
    b(end+1:n) = 0;
    inp.loads(end+1) = struct('pulse',ReadNumber(c{I,1},[place 'Puls']), ...
        'resistance',0,'reactance',0,'numerator',a,'denominator',b);
end

inp.media = ReadTable(H.media,'Mark');
NM = size(inp.media,1);
if NM > 0 && any(inp.media(1,3:4) ~= 0)
    error('MININEC:input','Mark 1: början och höjd är alltid 0');
end
inp.boundary = 0;
if NM > 1, inp.boundary = get(H.boundary,'Value'); end
inp.radials = [ReadNumber(get(H.radialCount,'String'),'Radialer') ...
    ReadNumber(get(H.radialRadius,'String'),'Radialernas radie')];
if inp.radials(1) == 0
    inp.radials = [0 0];
elseif inp.boundary ~= 2
    error('MININEC:input','Radialer kräver cirkulär gräns och minst två medier');
end
end


function v = ReadTable(h,name)
c = get(h,'Data');
columns = get(h,'ColumnName');
v = zeros(size(c,1),numel(columns));
for I = 1:size(v,1)
    for k = 1:size(v,2)
        v(I,k) = ReadNumber(c{I,k},sprintf('%s %d, %s',name,I,columns{k}));
    end
end
end


function v = ReadNumber(txt,place)
v = ReadNumbers(txt,place);
if numel(v) ~= 1, error('MININEC:input','%s: skriv ett tal',place); end
end


function v = ReadNumbers(txt,place)
% str2double räcker inte som kontroll, se InputFile
txt = strtrim(txt);
if isempty(txt), error('MININEC:input','%s: rutan är tom',place); end
words = regexp(txt,'\s+','split');
number = '^[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?$';
if any(cellfun(@isempty,regexp(words,number,'once')))
    error('MININEC:input','%s: "%s" är inte ett tal',place,txt);
end
v = str2double(words);
end


% ==================== Rita och kontrollera ====================

function Update(f)
% Ritar antennen om trådarna är rätt. Visar första felet längst ner.
H = guidata(f);
star = '';
if H.changed, star = ' *'; end
name = H.fileName;
if isempty(name), name = 'ny fil'; end
set(f,'Name',['MININEC: ' name star])
set(H.result,'Data',cell(0,5))             % gäller inte längre

try
    inp = ReadInput(f);
    wiresOnly = inp;                        % figuren behöver bara rätt trådar
    wiresOnly.frequency = 1;
    wiresOnly.sources = [1 1 0];
    wiresOnly.loads = inp.loads([]);
    wiresOnly.media = zeros(0,4);
    wiresOnly.boundary = 0;
    wiresOnly.radials = [0 0];
    Check(wiresOnly)
    [az,el] = view(H.ax);
    PlotGeometry(inp,H.ax)
    if H.drawn, view(H.ax,az,el), end       % behåll vridningen
    H.drawn = true;
    guidata(f,H);
    Check(inp)
    Status(f,'',false)
catch err
    Status(f,err.message,true)
end
end


function Check(inp)
% Samma kontroller som när filen sparas
tempFile = tempname;
WriteInputFile(tempFile,inp);
delete(tempFile);
end


function Status(f,txt,isError)
H = guidata(f);
color = H.textColor;
if isError, color = [0.85 0.2 0.1]; end
set(H.status,'String',txt,'ForegroundColor',color)
end


% ==================== Ändringar ====================

function Changed(src,~)
% Anropas när en ruta har ändrats
f = ancestor(src,'figure');
H = guidata(f);
if strcmp(get(src,'Type'),'uitable')
    c = get(src,'Data');
    if any(any(cellfun(@(t) any(t == ','),c)))
        set(src,'Data',strrep(c,',','.'))
    end
elseif strcmp(get(src,'Style'),'edit')
    set(src,'String',strrep(get(src,'String'),',','.'))
    if src == H.frequency, SweepRange(H,str2double(get(src,'String'))), end
end
H.changed = true;
guidata(f,H);
Update(f);
end


function SelectRow(src,evt,name)
f = ancestor(src,'figure');
H = guidata(f);
if isempty(evt.Indices)
    H.selected.(name) = [];
else
    H.selected.(name) = unique(evt.Indices(:,1))';
end
guidata(f,H);
end


function AddRow(src,~,name)
f = ancestor(src,'figure');
H = guidata(f);
c = get(H.(name),'Data');
switch name
    case 'wires'                            % fortsätt där förra tråden slutar
        if isempty(c)
            row = TextCells([10 0 0 0 0 0 0.25 0.001]);
        else
            row = c(end,:);
            v = str2double(row);
            row(2:4) = c(end,5:7);
            row(5:7) = TextCells(2*v(5:7) - v(2:4));
        end
    case 'sources'
        row = {FreePulse(c), '1', '0'};
    case 'loads'
        row = {FreePulse([c; get(H.sloads,'Data')]), '50', '0'};
    case 'sloads'
        row = {FreePulse([c; get(H.loads,'Data')]), '50', '1'};
    case 'media'                            % nästa börjar 10 m längre ut
        row = {'13', '0.005', '0', '0'};
        if ~isempty(c)
            row = [c(end,1:2) TextCells([str2double(c{end,3})+10 0])];
        end
end
set(H.(name),'Data',[c; row])
Changed(H.(name),[])
end


function txt = FreePulse(c)
% Första pulsen som inte finns i kolumn 1
used = str2double(c(:,1));
p = 1;
while any(used == p), p = p + 1; end
txt = Numbers(p);
end


function RemoveRow(src,~,name)
f = ancestor(src,'figure');
H = guidata(f);
c = get(H.(name),'Data');
rows = H.selected.(name);
rows = rows(rows <= size(c,1));
if isempty(rows)
    Status(f,'Markera en ruta i raden som ska tas bort',true)
    return
end
c(rows,:) = [];
H.selected.(name) = [];
guidata(f,H);
set(H.(name),'Data',c)
Changed(H.(name),[])
end


% ==================== Beräkna ====================

function SweepRange(H,F)
% Föreslå ett svep från 5 % under till 5 % över frekvensen
if ~(F > 0), return, end
set(H.from,'String',sprintf('%.4g',0.95*F))
set(H.to,'String',sprintf('%.4g',1.05*F))
end


function Dependent(src,~)
% Z0 har ändrats. Resultatet gäller inte längre, men filen är oförändrad.
Update(ancestor(src,'figure'));
end


function v = ReadField(h,place)
txt = strrep(get(h,'String'),',','.');
set(h,'String',txt)
v = ReadNumber(txt,place);
if v <= 0, error('MININEC:input','%s: måste vara större än noll',place); end
end


function Compute(src,~)
f = ancestor(src,'figure');
H = guidata(f);
try
    Z0 = ReadField(H.Z0,'Z0');
    inp = ReadInput(f);
    Check(inp)
    Status(f,'Beräknar ...',false)
    drawnow
    r = FrequencySweep(inp,inp.frequency);
    c = cell(numel(r.pulse),5);
    for I = 1:numel(r.pulse)
        Z = r.Z(I);
        P = inp.sources(I,2)^2*real(1/Z)/2;             % volt är toppvärde
        c(I,:) = {sprintf('%d',r.pulse(I)), sprintf('%.2f',real(Z)), ...
            sprintf('%.2f',imag(Z)), sprintf('%.2f',SWR(Z,Z0)), sprintf('%.4g',P)};
    end
    set(H.result,'Data',c)
    Status(f,'',false)
catch err
    set(H.result,'Data',cell(0,5))
    Status(f,err.message,true)
end
end


function Pattern(src,~)
f = ancestor(src,'figure');
H = guidata(f);
try
    inp = ReadInput(f);
    Check(inp)
    Status(f,'Beräknar ...',false)
    drawnow
    S = [];
    evalc('S = MainProgram(inp);');         % utan utskrift
    FarFieldGain(S,0,0);                    % fel här om effekten inte är positiv
    PlotFarField(S,[],[],figure('Visible',get(f,'Visible'), ...
        'NumberTitle','off','Name',['Strålningsdiagram: ' H.fileName], ...
        'Position',[100 100 900 520]));
    Status(f,'',false)
catch err
    Status(f,err.message,true)
end
end


function Sweep(src,~)
% Startar ett svep, eller avbryter det som pågår
f = ancestor(src,'figure');
H = guidata(f);
if ~H.stop
    H.stop = true;
    guidata(f,H);
    return
end
try
    Z0 = ReadField(H.Z0,'Z0');
    from = ReadField(H.from,'Svep från');
    to = ReadField(H.to,'Svep till');
    points = ReadField(H.points,'Punkter');
    if to <= from, error('MININEC:input','Svep: till måste vara större än från'); end
    if points < 2 || points ~= fix(points)
        error('MININEC:input','Punkter: skriv ett heltal, minst 2');
    end
    inp = ReadInput(f);
    Check(inp)
catch err
    Status(f,err.message,true)
    return
end

H.stop = false;
guidata(f,H);
set(H.sweep,'String','Avbryt')
name = H.fileName;
txt = '';
r = [];
try
    r = FrequencySweep(inp,linspace(from,to,points),@(n,count) Progress(f,n,count));
    if isempty(r), txt = 'Svepet avbröts'; end
catch err
    txt = err.message;
end
if ~ishghandle(f), return, end              % fönstret stängdes under svepet
H = guidata(f);
H.stop = true;
guidata(f,H);
set(H.sweep,'String','Frekvenssvep')
Status(f,txt,~isempty(txt))
if ~isempty(r)
    PlotSweep(r,Z0,figure('Visible',get(f,'Visible'),'NumberTitle','off', ...
        'Name',['Frekvenssvep: ' name]))
end
end


function go = Progress(f,n,count)
% drawnow släpper fram klick, till exempel på Avbryt
Status(f,sprintf('Beräknar %d av %d',n,count),false)
drawnow
go = ishghandle(f);
if go
    H = guidata(f);
    go = ~H.stop;
end
end


% ==================== Filer ====================

function OpenFile(src,~)
f = ancestor(src,'figure');
if ~SaveChanges(f), return, end
[name,folder] = uigetfile({'*.inp;*.INP','Indatafiler (*.inp)'},'Öppna');
if isequal(name,0), return, end
fileName = fullfile(folder,name);
try
    inp = InputFile(fileName);
catch err
    Status(f,[name ': ' err.message],true)
    return
end
H = guidata(f);
H.fileName = fileName;
H.changed = false;
guidata(f,H);
ShowInput(f,inp);
end


function SaveFile(src,~)
f = ancestor(src,'figure');
H = guidata(f);
if isempty(H.fileName)
    SaveFileAs(src,[]);
else
    Save(f,H.fileName);
end
end


function SaveFileAs(src,~)
f = ancestor(src,'figure');
H = guidata(f);
start = H.fileName;
if isempty(start), start = 'NY.INP'; end
[name,folder] = uiputfile({'*.inp;*.INP','Indatafiler (*.inp)'},'Spara som',start);
if isequal(name,0), return, end
Save(f,fullfile(folder,name));
end


function Save(f,fileName)
try
    WriteInputFile(fileName,ReadInput(f));
catch err
    Status(f,['Inte sparad. ' err.message],true)
    return
end
H = guidata(f);
H.fileName = fileName;
H.changed = false;
guidata(f,H);
Update(f);
Status(f,['Sparad: ' fileName],false)
end


function ok = SaveChanges(f)
% Frågar om ändringar ska sparas. ok = false betyder avbryt.
ok = true;
H = guidata(f);
if ~H.changed, return, end
answer = questdlg('Spara ändringarna?','MININEC','Ja','Nej','Avbryt','Ja');
if strcmp(answer,'Ja')
    SaveFile(f,[]);
    H = guidata(f);
    ok = ~H.changed;                        % false om det inte gick att spara
else
    ok = strcmp(answer,'Nej');
end
end


function CloseEditor(f,~)
if SaveChanges(f), delete(f), end
end
