function CurrX = ImpedanceMatrixCalculation(S,CurrX)

global G FLG P1 P2
global I J F4 F5 F6 F7 F8 ZR ZI

g = S.geom;

% 195 REM ********** IMPEDANCE MATRIX CALCULATION **********
if FLG == 1                             % 196 IF FLG=1 THEN 428
    [CurrX] = MatSolve(S,Z);
    SourceData(S,CurrX);
    return
end
if FLG == 2                             % 197 IF FLG=2 THEN 477
    SourceData(S,CurrX);
    return
end
% 203 REM ----- ZERO IMPEDANCE MATRIX
ZR = zeros(g.N,g.N);
ZI = zeros(g.N,g.N);

% 210 REM ----- COMPUTE ROW I OF MATRIX (OBSERVATION LOOP)
for I =1:g.N % 211 FOR I=1 TO N  (to 336)
    I1 = abs(g.Cp(I,1));                % 212 I1=ABS(C%(I,1))
    I2 = abs(g.Cp(I,2));                % 213 I2=ABS(C%(I,2))
    % Sa = segment length
    F4 = sign(g.Cp(I,1))*g.Sa(I1);      % 214 F4=SGN(C%(I,1))*S(I1)
    F5 = sign(g.Cp(I,2))*g.Sa(I2);      % 215 F5=SGN(C%(I,2))*S(I2)

    % 216 REM ----- R(M + 1/2) - R(M - 1/2) HAS COMPONENTS (T5,T6,T7)
    % CABG = Direction Cosines
    T5 = F4*g.CABG(I1,1) + F5*g.CABG(I2,1); % 217 T5=F4*CA(I1)+F5*CA(I2)
    T6 = F4*g.CABG(I1,2) + F5*g.CABG(I2,2); % 218 T6=F4*CB(I1)+F5*CB(I2)
    T7 = F4*g.CABG(I1,3) + F5*g.CABG(I2,3); % 219 T7=F4*CG(I1)+F5*CG(I2)
    if g.Cp(I,1) == -g.Cp(I,2)          % 220
        T7 = g.Sa(I1)*(g.CABG(I1,3) + g.CABG(I2,3));
    end

    % 221 REM ----- COMPUTE COLUMN J OF ROW I (SOURCE LOOP)
    for J = 1:g.N % 222 FOR J=1 TO N (to 333)

        J1 = abs(g.Cp(J,1));            % 223 J1=ABS(C%(J,1))
        J2 = abs(g.Cp(J,2));            % 224 J2=ABS(C%(J,2))
        F4 = sign(g.Cp(J,1));           % 225 F4=SGN(C%(J,1))
        F5 = sign(g.Cp(J,2));           % 226 F5=SGN(C%(J,2))
        F6 = 1;                         % 227 F6=1
        F7 = 1;                         % 228 F7=1

        % 229 REM ----- IMAGE LOOP
        for K = 1:-2:G                  % 230
            if ~(g.Cp(J,1) ~= -g.Cp(J,2)) % 231
                if K < 0, continue, end % 232 IF K<0 THEN 332
                F6 = F4;                % 233 F6=F4
                F7 = F5;                % 234 F7=F5
            end
            F8 = 0;                     % 235 F8=0
            if K < 0                    % 236 IF K<0 THEN 248
                Beta_247_315(S,I,J,K,J1,J2,T5,T6,T7) % *******************
            else
                % 237 REM ----- SET FLAG TO AVOID REDUNANT CALCULATIONS
                L238 = I1 ~= I2;
                L239 = (g.CABG(I1,1) + g.CABG(I1,2)) == 0;
                L240 = g.Cp(I,1) ~= g.Cp(I,2);
                L241 = J1 ~= J2;
                L242 = (g.CABG(J1,1) + g.CABG(J1,2)) == 0;
                L243 = g.Cp(J,1) ~= g.Cp(J,2);
                % Tested with http://electronics-course.com/boolean-algebra
                if ((L239 || ~L240) && (L242 || ~L243) && ~L238 && ~L241 )
                    if I1 == J1, F8 = 1; end  %244 IF I1=J1 THEN F8=1
                    if I == J, F8 = 2; end %245 IF I=J THEN F8=2
                end

                if ZR(I,J) == 0         % 246 IF ZR(I,J)<>0 THEN 317
                    Beta_247_315(S,I,J,K,J1,J2,T5,T6,T7)  % *******************
                end
            end

            % 316 REM ----- AVOID REDUNANT CALCULATIONS
            if J < I, continue, end     % 317 IF J<I THEN 332
            if F8 == 0, continue, end   % 318 IF F8=0 THEN 332
            ZR(J,I) = ZR(I,J);          % 319 ZR(J,I)=ZR(I,J)
            ZI(J,I) = ZI(I,J);          % 320 ZI(J,I)=ZI(I,J)

            % 321 REM ----- SEGMENTS ON SAME WIRE SAME DISTANCE APART HAVE SAME Z
            P1 = J + 1;                 % 322 P1=J+1
            if P1 > g.N, continue, end  % 323 IF P1>N THEN 332
            if g.Cp(P1,1) ~= g.Cp(P1,2), continue, end % 324
            if ~(g.Cp(P1,2) == g.Cp(J,2)) % 325 IF C%(P1,2)=C%(J,2) THEN 328
                if g.Cp(P1,2) ~= -g.Cp(J,2), continue, end % 326
                if (g.CABG(J2,1) + g.CABG(J2,2)) ~= 0, continue, end % 327
            end
            P2 = I + 1;                 % 328 P2=I+1
            if P2 > g.N, continue, end  % 329 IF P2>N THEN 332
            ZR(P2,P1) = ZR(I,J);        % 330 ZR(P2,P1)=ZR(I,J)
            ZI(P2,P1) = ZI(I,J);        % 331 ZI(P2,P1)=ZI(I,J)
        end                             % 332 NEXT K
    end  % 333 NEXT J
end  % 336 NEXT I

AdditionOfLoads(S);                     % 342-374

Z = complex(ZR,ZI);

[CurrX] = MatSolve(S,Z);

SourceData(S,CurrX);

return  % 495 RETURN