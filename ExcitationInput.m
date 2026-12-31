function sources = ExcitationInput(N,inputSources)
% inputSources   en rad per källa: [puls volt grader]
% sources        en struct per källa:
%   pulse        E(I) i BASIC
%   real, imag   spänningens real- och imaginärdel, L(I) och M(I) i BASIC

P0 = pi/180;                    % 1498 REM ----- CHANGES DEGREES TO RADIANS

% 1429 REM ********** EXCITATION INPUT **********
sources = struct('pulse',{},'real',{},'imag',{});
NS = size(inputSources,1);           % 1433 INPUT NS
%
for I = 1:NS
    % 1444 INPUT E(I),VM,VP
    EM = inputSources(I,1);
    VM = inputSources(I,2);
    VP = inputSources(I,3);
    % 1445 IF E(I)<=N THEN 1448
    if EM < 1 || EM > N
        error('MININEC:input','Source pulse must be 1-%d',N);
    end
    %
    sources(I).pulse = EM;
    sources(I).real = VM*cos(VP*P0);    % 1449 L(I)=VM*COS(VP*P0)
    sources(I).imag = VM*sin(VP*P0);    % 1450 M(I)=VM*SIN(VP*P0)
end
return
