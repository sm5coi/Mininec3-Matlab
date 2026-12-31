function LoadsInput(N,inputLoads)

global Loads FLG

% 1454 REM ********** LOADS INPUT **********
Loads = inputLoads;                     % 1456 INPUT NL
NL = numel(Loads);
% 1461 IF NL<1 THEN 1492
if NL < 1
    FLG = 0;
    return
end

% 1472 IF LP(I)>N THEN PRINT "PULSE NUMBER EXCEEDS NUMBER OF PULSES..."
for I = 1:NL
    if Loads(I).pulse < 1 || Loads(I).pulse > N
        error('MININEC:input','Load pulse must be 1-%d',N);
    end
end

% 1460 PRINT #3,"NUMBER OF LOADS";NL
fprintf('\nNUMBER OF LOADS %d\n', NL)
% 1466 FOR I=1 TO NL
for I = 1:NL
    % 1473 PRINT #3,A$;": ";LP(I);",";LA(1,I,1);",";LA(2,I,1)
    fprintf('PULSE NO.,RESISTANCE,REACTANCE: %d , %g , %g\n', ...
        Loads(I).pulse, Loads(I).resistance, Loads(I).reactance)
    % 1491 NEXT I
end
% 1492 FLG=0
FLG = 0;
% 1493 RETURN
return
