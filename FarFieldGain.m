function [vertical,horizontal,total] = FarFieldGain(S,zenith,azimuth)
% Antennvinsten i dBi. -999 betyder att fältet är noll.
% Vinklarna är som i FarField.

if ~(S.PWR > 0)                             % kontrolleras inte i MININEC3
    error('MININEC:input','Far field needs a total power greater than zero');
end
[Etheta,Ephi] = FarField(S,zenith,azimuth);
K9 = 0.016678/S.PWR;                        % 677 K9!=.016678/PWR
T1 = K9*abs(Etheta).^2;                     % 830
T2 = K9*abs(Ephi).^2;                       % 831
vertical = Decibel(T1);
horizontal = Decibel(T2);
total = Decibel(T1 + T2);                   % 832
end


function P = Decibel(T)
% 833 REM ----- CALCULATE VALUES IN DB
P = -999*ones(size(T));                     % 827-829
k = T > 1e-30;
P(k) = 4.343*log(T(k));                     % 834-836
end
