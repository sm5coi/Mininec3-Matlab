function [Etheta,Ephi] = FarField(S,zenith,azimuth)
% Fjärrfältet multiplicerat med avståndet (volt, komplext, toppvärde), i fri
% rymd eller över perfekt ledande jord.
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

        % 728 S2=W*(X(J)*R1+Y(J)*R2+Z(J)*K*R3)
        S2 = W*(g.Xa(J)*R1 + g.Ya(J)*R2 + g.Za(J)*K*R3);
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
