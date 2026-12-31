function ExcitationInput(N,sources)

global P0 FLG Ea La Ma NS

% 1429 REM ********** EXCITATION INPUT **********
NS = size(sources,1);           % 1433 INPUT NS
%
for I = 1:NS
    % 1444 INPUT E(I),VM,VP
    EM = sources(I,1);
    VM = sources(I,2);
    VP = sources(I,3);
    % 1445 IF E(I)<=N THEN 1448
    if EM < 1 || EM > N
        error('MININEC:input','Source pulse must be 1-%d',N);
    end
    %
    Ea(I) = EM;
    La(I) = VM*cos(VP*P0);
    Ma(I) = VM*sin(VP*P0);
end
if FLG == 2, FLG = 1; end
return
% test av sista raden.