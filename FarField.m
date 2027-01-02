function [Etheta,Ephi] = FarField(S,zenith,azimuth)
% Fjärrfältet multiplicerat med avståndet (volt, komplext, toppvärde), i fri
% rymd, över perfekt ledande jord eller över verklig jord.
%
% zenith    vinkel från z-axeln i grader, 90 = horisonten
% azimuth   vinkel från x-axeln mot y-axeln i grader
%           Lika stora matriser, eller ett tal. Svaret får samma storlek.
% Etheta    E(theta), vertikalt,   H1 + j*H2 i BASIC
% Ephi      E(phi),   horisontellt, X3 + j*X4 i BASIC
%
% Samma uppdelning som FarField.cpp, men alla riktningar räknas samtidigt.

g = S.geom;
W = S.freq.W;
if isscalar(zenith), zenith = zenith*ones(size(azimuth)); end
if isscalar(azimuth), azimuth = azimuth*ones(size(zenith)); end

U3 = azimuth*pi/180;                        % 694 U3=Q1*P0
V1 = -sin(U3);                              % 695
V2 = cos(U3);                               % 696
U4 = zenith*pi/180;                         % 700 U4=Q2*P0
R3 = cos(U4);                               % 701
T3 = -sin(U4);                              % 702
T1 = R3.*V2;                                % 703
T2 = -R3.*V1;                               % 704
R1 = -T3.*V2;                               % 705
R2 = T3.*V1;                                % 706

realGround = S.media.NM > 0;                % annars perfekt jord eller fri rymd

% X1 + j*X2, Y1 + j*Y2 och Z1 + j*Z2 i BASIC
X = zeros(size(zenith));                    % 707-712
Y = X;
Z = X;

% 713 REM ----- IMAGE LOOP
for K = 1:-2:S.G                            % 714 FOR K=1 TO G STEP -2
    for I = 1:g.N                           % 715 FOR I=1 TO N
        grounded = g.Cp(I,1) == -g.Cp(I,2);
        if K < 0 && grounded, continue, end     % 716, 717
        J = 2*g.Wp(I) - 1 + I;              % 718

        % Verklig jord: mediet i speglingspunkten bestämmer reflektion och höjd
        H = 0;
        if K < 0 && realGround              % 725, 726
            [RV,RH,H] = Reflection(S,g.Xa(J),g.Ya(J),g.Za(J),R3,T3,V1,V2);
        end

        % 728 S2=W*(X(J)*R1+Y(J)*R2+Z(J)*K*R3)
        % 796 S2=W*(X(J)*R1+Y(J)*R2-(Z(J)-2*H(J2))*R3)
        S2 = W*(g.Xa(J)*R1 + g.Ya(J)*R2 + (g.Za(J)*K + 2*H).*R3);
        wave = exp(1i*S2)*S.CurrX(I);       % 729-732, utan F3

        % 719 REM ----- FOR EACH END OF PULSE COMPUTE A CONTRIBUTION TO E-FIELD
        for F5 = 1:2                        % 720
            L = abs(g.Cp(I,F5));            % 721
            F3 = sign(g.Cp(I,F5))*W*g.Sa(L)/2;  % 722
            if grounded && F3 < 0, continue, end    % 723, 724
            B1 = F3*wave;                   % 731, 732
            if grounded                     % 733
                % 741 REM ----- GROUNDED ENDS
                Z = Z + 2*B1*g.CABG(L,3);   % 742, 743
            elseif K < 0 && realGround
                % 795 REM ----- COMPUTE CONTRIBUTION TO SUM
                W67 = B1.*RV;               % 801, 802
                D = g.CABG(L,1)*V1 + g.CABG(L,2)*V2;    % 803
                Z67 = D.*B1.*RH;            % 804, 805
                X = X - (g.CABG(L,1)*W67 + V1.*Z67);    % 806, 807
                Y = Y - (g.CABG(L,2)*W67 + V2.*Z67);    % 808, 809
                Z = Z + g.CABG(L,3)*W67;    % 810, 811
            else
                X = X + K*B1*g.CABG(L,1);   % 734, 735
                Y = Y + K*B1*g.CABG(L,2);   % 736, 737
                Z = Z + B1*g.CABG(L,3);     % 738, 739
            end
        end                                 % 812 NEXT F5
    end                                     % 813 NEXT I
end                                         % 814 NEXT K

Etheta = -1i*(X.*T1 + Y.*T2 + Z.*T3)*S.G0;  % 815, 816
Ephi = -1i*(X.*V1 + Y.*V2)*S.G0;            % 817, 818
end


function [RV,RH,H] = Reflection(S,X,Y,Z,R3,T3,V1,V2)
% RV    vertikal reflektionskoefficient, V8 + j*V9 i BASIC
% RH    horisontell minus vertikal,      H8 + j*H9 i BASIC
% H     markens höjd i speglingspunkten
% Manualen ekv. 45-56. Ekv. 48 och 54 är feltryckta där, BASIC är rätt.
m = S.media;

% 746 REM ----- BEGIN BY FINDING SPECULAR DISTANCE
T4 = 100000*ones(size(R3));                 % 747
k = R3 ~= 0;                                % 748
T4(k) = -Z*T3(k)./R3(k);                    % 749
B9 = T4.*V2 + X;                            % 750
if m.TB ~= 1                                % 751
    B9 = sqrt(B9.^2 + (Y - T4.*V1).^2);     % 752, 753
end

% 754 REM ----- SEARCH FOR THE CORRESPONDING MEDIUM
J2 = m.NM*ones(size(B9));                   % 755
for J1 = m.NM:-1:1                          % 756
    J2(B9 <= m.Ua(J1)) = J1;                % 757, 758
end                                         % 759 NEXT J1

% 760 REM ----- OBTAIN IMPEDANCE AT SPECULAR POINT
% 628 REM ----- FORM IMPEDANCE=1/SQR(DIELECTRIC CONSTANT)
Zg = 1./sqrt(complex(m.T,-m.V/(2*pi*S.freq.F*8.85e-6)));    % 626-632
Z45 = reshape(Zg(J2),size(J2));             % 761, 762
H = reshape(m.H(J2),size(J2));

% 763 REM ----- IF PRESENT INCLUDE GROUND SCREEN IMPEDANCE IN PARALLEL
if m.NR > 0                                 % 764
    k = J2 == 1;                            % 765
    R = B9(k) + m.NR*m.RR;                  % 766
    Z8 = 1i*S.freq.W*R.*log(R/(m.NR*m.RR))/m.NR;    % 767
    Z45(k) = Z45(k).*Z8./(Z45(k) + Z8);     % 768-774
end

% 775 REM ----- FORM SQR(1-Z^2*SIN^2)
W67 = sqrt(1 - Z45.^2.*T3.^2);              % 776-778
% 779 REM ----- VERTICAL REFLECTION COEFFICIENT
RV = (R3 - W67.*Z45)./(R3 + W67.*Z45);      % 780-786
% 787 REM ----- HORIZONTAL REFLECTION COEFFICIENT
RH = (W67 - R3.*Z45)./(W67 + R3.*Z45) - RV; % 788-794
end
