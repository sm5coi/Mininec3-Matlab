function F = NearField(S,kind,x,y,z,power)
% Närfältet i en eller flera punkter, i fri rymd eller över perfekt ledande
% jord. Komplexa toppvärden.
%
%   S = MainProgram('MININEC_L.INP');
%   E = NearField(S,'E',0.5,0,0:0.1:1);         V/m
%   H = NearField(S,'H',0.5,0,0:0.1:1);         A/m
%   E = NearField(S,'E',0.5,0,1,100);           vid 100 W i stället för S.PWR
%
% x, y, z   punkter i meter, lika många av varje eller ett tal
% F         en rad per punkt, kolumnerna är x-, y- och z-komponenten
%
% Verklig jord (medium) påverkar inte närfältet, det är som i MININEC3.
% Manualen avsnitt 2.5 och 3.4: räkna med god noggrannhet först på mer än
% en segmentlängds avstånd från tråden.

if nargin < 6, power = S.PWR; end
if ~(S.PWR > 0)                             % kontrolleras inte i MININEC3
    error('MININEC:input','Near field needs a total power greater than zero');
end
if ~any(strcmp(kind,{'E','H'}))             % 881
    error('MININEC:input','Near field must be E or H');
end
n = max([numel(x) numel(y) numel(z)]);
R0 = zeros(n,3);
R0(:,1) = x(:);
R0(:,2) = y(:);
R0(:,3) = z(:);
if S.G < 0 && any(R0(:,3) < 0)              % kontrolleras inte i MININEC3
    error('MININEC:input','Near field: Z cannot be negative');
end
if ~(power > 0), power = S.PWR; end         % 908

S.CSd = 'N';                                % 154 IF C$="N" THEN 165
F = zeros(n,3);
for m = 1:n
    if kind == 'E'
        F(m,:) = ElectricField(S,R0(m,:));
    else
        F(m,:) = MagneticField(S,R0(m,:));
    end
end
F = F*sqrt(power/S.PWR);                    % 910 F1=SQR(O2/PWR)
end


function E = ElectricField(S,R0)
g = S.geom;
S0 = S.freq.S0;
E = zeros(1,3);
% 943 REM ----- LOOP OVER THREE VECTOR COMPONENTS
for I = 1:3                                 % 944
    T = zeros(1,3);                         % 949-951 T5, T6, T7
    T(I) = 2*S0;                            % 952-954
    % 967 REM ----- LOOP OVER SOURCE SEGMENTS
    for J = 1:g.N                           % 968 FOR J=1 TO N
        J1 = abs(g.Cp(J,1));                % 969
        J2 = abs(g.Cp(J,2));                % 970
        U56 = 0;                            % 977, 978 U5 + j*U6
        % 979 REM ----- IMAGE LOOP
        for K = 1:-2:S.G                    % 980 FOR K=1 TO G STEP -2
            if K < 0 && g.Cp(J,1) == -g.Cp(J,2), continue, end      % 981, 982
            A = VectorPotential(S,J,K,R0);  % 983-1008
            D12 = (A*T')*S.freq.W2;         % 1011, 1012 D1 + j*D2
            P2 = 2*g.Wp(J) + J - 1;
            % 1013 REM ----- COMPUTE PSI(.5,J,J+1)
            U12 = Psi(S,J,K,R0+.5*T/2,P2,P2+1,J2);                  % 1014-1020
            % 1021 REM ----- COMPUTE PSI(-.5,J,J+1)
            U12 = (Psi(S,J,K,R0-.5*T/2,P2,P2+1,J2) - U12)/g.Sa(J2); % 1022-1025
            % 1026 REM ----- COMPUTE PSI(.5,J-1,J)
            U34 = Psi(S,J,K,R0+.5*T/2,P2-1,P2,J1);                  % 1027-1033
            % 1034 REM ----- COMPUTE PSI(-.5,J-1,J)
            T12 = Psi(S,J,K,R0-.5*T/2,P2-1,P2,J1);                  % 1035, 1036
            % 1037 REM ----- GRADIENT OF SCALAR POTENTIAL
            U56 = (U12 + (U34 - T12)/g.Sa(J1) + D12)*K + U56;       % 1038, 1039
        end                                 % 1048 NEXT K
        E(I) = E(I) + U56*S.CurrX(J);       % 1050, 1051 U7 + j*U8
    end                                     % 1052 NEXT J
end                                         % 1097 NEXT I
E = -1i*S.freq.M*E/S0;                      % 1075, 1077
end


function H = MagneticField(S,R0)
g = S.geom;
S0 = S.freq.S0;
% D(I,:) = skillnaden i vektorpotential längs den virtuella dipolen i led I,
% K!(:,2) - K!(:,1) i BASIC
D = zeros(3,3);                             % 958-961
for I = 1:3                                 % 944
    for J8 = [-1 1]                         % 963, 1055
        R = R0;
        R(I) = R0(I) + J8*S0/2;             % 964-966
        for J = 1:g.N                       % 968 FOR J=1 TO N
            for K = 1:-2:S.G                % 980 FOR K=1 TO G STEP -2
                if K < 0 && g.Cp(J,1) == -g.Cp(J,2), continue, end  % 981, 982
                % 1041 REM ----- COMPONENTS OF VECTOR POTENTIAL A
                D(I,:) = D(I,:) + J8*K*S.CurrX(J)*VectorPotential(S,J,K,R);  % 1042-1047
            end                             % 1048 NEXT K
        end                                 % 1052 NEXT J
    end                                     % 1057
end                                         % 1097 NEXT I
% 1054 REM ----- DIFFERENCES OF VECTOR POTENTIAL A
H = [D(2,3)-D(3,2), D(3,1)-D(1,3), D(1,2)-D(2,1)];  % 1059-1072
H = H/S0/4/pi;                              % 911
end


function A = VectorPotential(S,J,K,R0)
% X3 + j*X5, Y3 + j*Y5 och Z3 + j*Z5 i BASIC
g = S.geom;
J1 = abs(g.Cp(J,1));                        % 969
J2 = abs(g.Cp(J,2));                        % 970
F4 = sign(g.Cp(J,1));                       % 973
F5 = sign(g.Cp(J,2));                       % 974
F6 = 1;                                     % 975
F7 = 1;                                     % 976
if g.Cp(J,1) == -g.Cp(J,2)                  % 981
    F6 = F4;                                % 984
    F7 = F5;                                % 985
end
% 971, 972, 988: den senaste av J1 och J2 är alltid pulsens egen tråd
P2 = 2*g.Wp(J) + J - 1;
% 986 REM ----- COMPUTE PSI(0,J,J+.5)
U = F5*Psi(S,J,K,R0,P2,P2+.5,J2);           % 987-993
% 994 REM ----- COMPUTE PSI(0,J-.5,J)
V = F4*Psi(S,J,K,R0,P2-.5,P2,J1);           % 995-1000
A = U*g.CABG(J2,:) + V*g.CABG(J1,:);        % 1002, 1003, 1006, 1007
A(3) = (F7*U*g.CABG(J2,3) + F6*V*g.CABG(J1,3))*K;   % 1004, 1008
end


function T12 = Psi(S,J,K,R,P2,P3,P4)
% 54 REM ***** PSI(P1,P2,P3) = T1 + J * T2 **********
% 55 REM ----- ENTRIES REQUIRED FOR NEAR FIELD CALCULATION
% R är punkten (X1,Y1,Z1) eller (X0,Y0,Z0) i BASIC. BASIC räknar punkten minus
% tråden, RelativeVectors tråden minus punkten. Integralen beror bara på avståndet.
[X2,Y2,Z2,V1,V2,V3] = RelativeVectors(S.geom,K,P2,P3,R(1),R(2),R(3));   % 56-82
[T1,T2] = IntegratePsi(S,J,J,K,X2,Y2,Z2,V1,V2,V3,P2,P3,P4,0);           % 83
T12 = complex(T1,T2);
end
