function PrintCurrents(S)

global NW Na G BSd J1a cForm dForm
persistent CurrX

Rub1 = 'PULSE         REAL          IMAGINARY     MAGNITUDE     PHASE\n';
Rub2 = ...
    ' NO.          (AMPS)        (AMPS)        (AMPS)        (DEGREES)\n';

cForm = '  %c           % 12.6E % 12.6E % 12.6E % 9.5f\n';
dForm = '%3d           % 12.6E % 12.6E % 12.6E % 9.5f\n';

% 496 REM ********** PRINT CURRENTS **********
CurrX = ImpedanceMatrixCalculation(S,CurrX);
Ss = 'N';
fprintf('\n%s CURRENT DATA %s\n', BSd, BSd);
for K = 1:NW  % 501 FOR K=1 TO NW (to 555)
    %*** A ***
    if ~(Ss == 'Y')
        fprintf('\nWIRE NO.  %d\n', K);
        fprintf(Rub1);
        fprintf(Rub2);
    end
    N1 = Na(K,1);
    N2 = Na(K,2);
    I = N1;
    C = WireOf(I,1);
    if (N1 == 0) && (N2 == 0), C = K; end
    %*** A ***
    if ~(G == 1)  % 512 IF G=1 THEN 515  %*** ~B ***
        if (J1a(K) == -1) && (N1 > N2), N2 = N1; end %*** C ***
    end
    if ~(J1a(K) == -1) || (G == 1) %*** ~D or B ***
        %*** E..I ***
        %*** E ***
        Ep = 1;
        [IJu, Is] = SortJunctionCurrents(Ep, I, C, K, CurrX);
        PrintOutS(cForm, Is, IJu);
        if ~(N1 == 0) %*** ~F ***
            if ~(C == K) %*** ~G ***
                if (Is == 'J'), N1 = N1 + 1; end %*** H ***
            end
            for I = N1:N2-1 %*** I ***
                PrintOutD(dForm, I, CurrX(I));
            end
        end
    else %*** E..I ***
        for I = N1:N2-1 %*** I ***
            PrintOutD(dForm, I, CurrX(I));
        end
    end
    
    I = N2;
    C = WireOf(I,2);
    if ((N1 == 0) && (N2 == 0)), C = K; end
    
    if (G == 1) || ~(J1a(K) == 1) %*** K or ~L ***
        Ep = 2;
        [IJu, Is] = SortJunctionCurrents(Ep, I, C, K, CurrX);
        if ((N1 == 0) && (N2 == 0)) || (N1 > N2) %*** N or O ****
            PrintOutS(cForm,Is,IJu); %*** T ***
        else
            if (C == K) %*** P ***
                fAlfa_2(K,N2,CurrX(N2),IJu,Is)
            else
                if (Is == 'J') %*** Q ***
                    PrintOutS(cForm,Is,IJu);
                else
                    fAlfa_2(K,N2,CurrX(N2),IJu,Is)
                end
            end
        end
    elseif (J1a(K) == 1) %*** L ***
        fAlfa_2(K,N2,CurrX(N2),IJu,Is)   %*** beta, R,S,T ***
    end
end % 555 NEXT K
return


function PrintOutD(format, i, Cx)

fprintf(format, i, real(Cx), imag(Cx), abs(Cx), angle(Cx)*180/pi);
return

function PrintOutS(format, s, Cx)

fprintf(format, s, real(Cx), imag(Cx), abs(Cx), angle(Cx)*180/pi);
return


function fAlfa_2(K,N2,Cx,IJu,Is)

global J1a dForm cForm

PrintOutD(dForm, N2, Cx)
if ~(J1a(K) == 1)
    PrintOutS(cForm, Is, IJu);
end
return


function [IJu,Is] = SortJunctionCurrents(Ep, I, C, K, Cx)

global NW Na

Is = 'E';
IJu = complex(0,0);
if ~((C == K) || (C == 0))
    Is = 'J';
    IJu = Cx(I);
end
for J = 1:NW
    if (J == K), continue, end
    L1 = Na(J,1);
    L2 = Na(J,2);
    if (Ep == 2)
        CO = WireOf(L2,2);
        CT = WireOf(L1,1);
        L3 = L2;
        L4 = L1;
    else
        CO = WireOf(L1,1);
        CT = WireOf(L2,2);
        L3 = L1;
        L4 = L2;
    end
    if (CO == -K)
        IJu = IJu - Cx(L3);
        Is = 'J';
    end
    if ~(CT == K)
        continue
    else
        IJu = IJu + Cx(L4);
        Is = 'J';
    end
end
return


function C = WireOf(I,side)
% C%(I,side). En tråd med ett segment och en fri ände har pulsnummer 0 i Na.
% I BASIC är C%(0,side) = 0, men i Matlab börjar index på 1.

global Cp

C = 0;
if I > 0, C = Cp(I,side); end
return
