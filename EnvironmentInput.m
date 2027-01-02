function media = EnvironmentInput(inp)
% Markens egenskaper. Används bara i fjärrfältet, strömmarna räknas alltid
% med perfekt ledande jord.
% media.NM    antal medier, 0 = perfekt ledande jord
% media.TB    typ av gräns, 1 = rak (x), 2 = cirkulär (radie)
% media.T     relativ dielektricitetskonstant
% media.V     ledningsförmåga i S/m
% media.Ua    x eller radie där mediet slutar, i meter. U(I) i BASIC
% media.H     mediets höjd i meter
% media.NR    antal jordradialer, de når till slutet av medium 1
% media.RR    radialtrådens radie i meter

% 1363 REM ********** ENVIROMENT INPUT **********
NM = size(inp.media,1);                     % 1381 INPUT NM
media.NM = NM;
media.TB = max(1,inp.boundary);             % 1387 TB=1, 1393 INPUT TB
media.T = inp.media(:,1)';                  % 1400 INPUT T(I),V(I)
media.V = inp.media(:,2)';
media.Ua = [inp.media(2:end,3)' 1e6];       % 1414, 1420 INPUT U(I)
media.H = inp.media(:,4)';                  % 1416, 1425 INPUT H(I)
media.NR = inp.radials(1);                  % 1369, 1406 INPUT NR
media.RR = inp.radials(2);                  % 1411 INPUT RR
if NM == 0, return, end                     % 1388

fprintf('NUMBER OF MEDIA: %d\n', NM)        % 1385
if NM > 1
    fprintf('TYPE OF BOUNDARY (1-LINEAR, 2-CIRCULAR): %d\n', media.TB)      % 1394
end
for I = 1:NM                                % 1396
    fprintf('MEDIA %d\n', I)                % 1397
    fprintf(' RELATIVE DIELECTRIC CONSTANT, CONDUCTIVITY: %g , %g\n', ...
        media.T(I), media.V(I))             % 1401
    if I == 1 && media.NR > 0
        fprintf(' NUMBER OF RADIAL WIRES IN GROUND SCREEN: %d\n', media.NR) % 1407
        fprintf(' RADIUS OF RADIAL WIRES: %g\n', media.RR)                  % 1412
    end
    if I < NM                               % 1421
        fprintf(' X OR R COORDINATE OF NEXT MEDIA INTERFACE: %g\n', media.Ua(I))
    end
    if I > 1, fprintf(' HEIGHT OF MEDIA: %g\n', media.H(I)), end            % 1426
end                                         % 1427 NEXT I
end
