function [FI,SR,mode,FIm] = failCalc(sM,sH,eM,eH,mrow,Me,F,crit)
% Module: failure (public)  |  used by: <GUI>, failAll, failEnvelope, plateRecover
% Plane-stress first-ply failure for every ply surface (rows).
%   sM,eM : stress / mechanical strain in ply axes caused by the MECHANICAL load
%   sH,eH : stress / stress-producing strain caused by hygrothermal load (kept fixed)
%   FI    : failure index at actual state (>= 1 -> failed)
%   SR    : factor on the mechanical load at which the criterion is reached
%           (0 = already failed by hygrothermal load alone, Inf = no mechanical load)
FIm = [];
% round-off mechanical stress / strain (e.g. the mid-plane of a symmetric laminate under pure bending) counts as zero:
% otherwise SR = allowable / 1e-14 = 1e16 instead of Inf (independent check 2026-11-13, row CS4)
sM = sM.*~(abs(sM) <= 1e-12*max([abs(sM(:)); 0])); eM = eM.*~(abs(eM) <= 1e-12*max([abs(eM(:)); 0]));
if crit == 6                         % mechanism-based criterion (scenarios)
    [FI,SR,mode,FIm] = failMech(sM,sH,eM,eH,mrow,Me,F); return
end
nr = size(sM,1); FI = zeros(nr,1); SR = FI; mode = cell(nr,1);
for r = 1:nr
    i = mrow(r);
    Xt = Me.Xt(i); Xc = Me.Xc(i); Yt = Me.Yt(i); Yc = Me.Yc(i); Ss = Me.S(i);
    sm = sM(r,:)'; sh = sH(r,:)'; s = sm + sh;
    switch crit
        case 1   % maximum stress
            [FI(r),SR(r),mode{r}] = maxLimit(sm,sh,[Xt Yt Ss],[Xc Yc Ss]);
        case 2   % maximum strain
            E1 = Me.E1(i)*1e3; E2 = Me.E2(i)*1e3; G12 = Me.G12(i)*1e3;      % GPa -> MPa (strengths are in MPa)
            [FI(r),SR(r),mode{r}] = maxLimit(eM(r,:)',eH(r,:)',[Xt/E1 Yt/E2 Ss/G12],[Xc/E1 Yc/E2 Ss/G12]);
        case 3   % Tsai-Hill
            X = Xt; if s(1) < 0, X = Xc; end
            Y = Yt; if s(2) < 0, Y = Yc; end
            P = [1/X^2, -1/(2*X^2), 0; -1/(2*X^2), 1/Y^2, 0; 0, 0, 1/Ss^2];
            FI(r) = s'*P*s; mode{r} = 'Combined (Tsai-Hill)'; SR(r) = inf;
            for sg1 = [1 -1]
                for sg2 = [1 -1]
                    X = Xt; if sg1 < 0, X = Xc; end
                    Y = Yt; if sg2 < 0, Y = Yc; end
                    P = [1/X^2, -1/(2*X^2), 0; -1/(2*X^2), 1/Y^2, 0; 0, 0, 1/Ss^2];
                    SR(r) = min(SR(r),branchSR(P,zeros(3,1),sm,sh,[sg1 sg2]));
                end
            end
        case 4   % Tsai-Wu
            F1 = 1/Xt - 1/Xc; F2 = 1/Yt - 1/Yc;
            F11 = 1/(Xt*Xc); F22 = 1/(Yt*Yc); F66 = 1/Ss^2; F12 = F.f12*sqrt(F11*F22);
            P = [F11, F12, 0; F12, F22, 0; 0, 0, F66]; p = [F1; F2; 0];
            FI(r) = s'*P*s + p'*s; SR(r) = qf(P,p,sm,sh); mode{r} = 'Combined (Tsai-Wu)';
        case 5   % Hashin (2-D); transverse shear strength S23 = Yc/(2 tan 53 deg) (fracture plane 53 deg, as LaRC03): an assumption, not an input
            S23 = Yc/(2*tand(53));                           % transverse shear strength estimate
            Pft = diag([1/Xt^2, 0, 1/Ss^2]); Pfc = diag([1/Xc^2, 0, 0]); Pmt = diag([0, 1/Yt^2, 1/Ss^2]); Pmc = diag([0, 1/(2*S23)^2, 1/Ss^2]);
            p0 = zeros(3,1); pmc = [0; ((Yc/(2*S23))^2 - 1)/Yc; 0];
            if s(1) >= 0, f1 = s'*Pft*s; mf = 'Fibre tension'; else, f1 = s'*Pfc*s; mf = 'Fibre compression'; end
            if s(2) >= 0, f2 = s'*Pmt*s; mm = 'Matrix tension'; else, f2 = s'*Pmc*s + pmc'*s; mm = 'Matrix compression'; end
            FI(r) = max(f1,f2);
            if f1 >= f2, mode{r} = mf; else, mode{r} = mm; end
            SR(r) = min([branchSR(Pft,p0,sm,sh,[1 0]), branchSR(Pfc,p0,sm,sh,[-1 0]), branchSR(Pmt,p0,sm,sh,[0 1]), branchSR(Pmc,pmc,sm,sh,[0 -1])]);
        case 7   % Puck: fibre fracture and the action-plane inter-fibre criterion (roadmap X56); maximum stress without p+ / p-
            [FI(r),SR(r),mode{r}] = puckPly(sm,sh,[Xt Xc Yt Yc Ss],Me,i);
    end
end
end
