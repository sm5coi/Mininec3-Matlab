function g = GeometryInput(G,wires)
% g.N               antal pulser
% g.NW              antal trådar
% g.A(tråd)         radie
% g.Sa(tråd)        segmentlängd
% g.CABG(tråd,:)    riktningscosiner
% g.Na(tråd,1:2)    första och sista pulsen på tråden, 0 om pulser saknas
% g.Wp(puls)        tråden som pulsen tillhör
% g.Cp(puls,1:2)    tråd för pulsens två halvor, tecknet anger riktning
% g.J1a(tråd)       jord: -1 ände 1, 1 ände 2, 0 ingen
% g.J2a(tråd,1:2)   tråd som änden hör ihop med
% g.Xa, g.Ya, g.Za  brytpunkter

% 1150 REM ********** GEOMETRY INPUT **********
% 1151 REM ----- WHEN GEOMETRY IS CHANGED, ENVIRONMENT MUST BE CHECKED
% 1155 INPUT "NO. OF WIRES";NW
NW = size(wires,1);
ELM = zeros(2*NW,3);
J1a = zeros(1,NW);
J2a = zeros(NW,2);
% 1161 REM ----- INITIALIZE NUMBER OF PULSES TO ZERO
N = 0;
Cp = zeros(0,2);        % tomma om antennen saknar pulser
Wp = zeros(1,0);
for I = 1:NW
    S1 = wires(I,1);            % 1167 INPUT S1
    XYZ1 = wires(I,2:4);        % 1171 INPUT X1,Y1,Z1
    XYZ2 = wires(I,5:7);        % 1175 INPUT X2,Y2,Z2
    A(I) = wires(I,8);          % 1180 INPUT A(I)
    % 1182 REM ----- DETERMINE CONNECTIONS
    [ELM,I1,I2,J1a,J2a] = Connections(I,NW,G,XYZ1,XYZ2,A,S1,ELM,J1a,J2a);
    % 1189 REM ----- COMPUTE DIRECTION COSINES
    XYZ3 = XYZ2 - XYZ1;
    D = sqrt(XYZ3*XYZ3');
    CABG(I,:) = XYZ3/D;
    Sa(I) = D/S1;
    % 1198 REM ----- COMPUTE CONNECTIVITY DATA (PULSES N1 TO N)
    N1 = N + 1;
    Na(I,1) = N1;
    if (S1 == 1) && (I1 == 0), Na(I,1) = 0; end
    N = N1 + S1;
    if I1 == 0, N = N - 1; end
    if I2 == 0, N = N - 1; end
    Na(I,2) = N;
    if (S1 == 1) && (I2 == 0), Na(I,2) = 0; end
    if N >= N1
        for J = N1:N
            Cp(J,1) = I;
            Cp(J,2) = I;
            Wp(J) = I;
        end
        Cp(N1,1) = I1;
        Cp(N,2) = I2;
        % 1216 REM ----- COMPUTE COORDINATES OF BREAK POINTS
        I1 = N1 + 2*(I-1);
        I3 = I1;
        Xa(I1) = XYZ1(1);
        Ya(I1) = XYZ1(2);
        Za(I1) = XYZ1(3);
        if Cp(N1,1) ~= 0
            I2=abs(Cp(N1,1));
            F3=sign(Cp(N1,1))*Sa(I2);
            Xa(I1) = Xa(I1) - F3*CABG(I2,1);
            Ya(I1) = Ya(I1) - F3*CABG(I2,2);
            if Cp(N1,1)== -I, F3 = -F3; end
            Za(I1) = Za(I1) - F3*CABG(I2,3);
            I3 = I3 + 1;
        end
        I6 = N + 2*I;
        for I4 = I1+1:I6
            J = I4 - I3;
            Xa(I4) = XYZ1(1) + J*XYZ3(1)/S1;
            Ya(I4) = XYZ1(2) + J*XYZ3(2)/S1;
            Za(I4) = XYZ1(3) + J*XYZ3(3)/S1;
        end
        if Cp(N,2) ~= 0
            I2 = abs(Cp(N,2));
            F3 = sign(Cp(N,2))*Sa(I2);
            I3 = I6-1;
            Xa(I6) = Xa(I3) + F3*CABG(I2,1);
            Ya(I6) = Ya(I3) + F3*CABG(I2,2);
            if I == -Cp(N,2), F3 = -F3; end
            Za(I6) = Za(I3) + F3*CABG(I2,3);
        end
        continue;
    else % N < N1
        % 1246 REM ---- SINGLE SEGMEN 0 PULSE CASE
        I1 = N1 + 2*(I-1);
        Xa(I1)=XYZ1(1);
        Ya(I1)=XYZ1(2);
        Za(I1)=XYZ1(3);
        I1=I1+1;
        Xa(I1)=XYZ2(1);
        Ya(I1)=XYZ2(2);
        Za(I1)=XYZ2(3);
    end
end
% 1256 1291 ********** GEOMETRY OUTPUT **********
Cp = GeometryOutput(N,Wp,NW,Na,Xa,Ya,Za,A,Cp);

g = struct('N',N,'NW',NW,'A',A,'Sa',Sa,'CABG',CABG,'Na',Na,'Wp',Wp,'Cp',Cp, ...
    'J1a',J1a,'J2a',J2a,'Xa',Xa,'Ya',Ya,'Za',Za);
return
