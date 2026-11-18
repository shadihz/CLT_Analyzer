function [rows,ws] = v_Y(rows)
% Y. stress concentration at holes, edge value by plateRimStress (roadmap A3). Sources: Heywood / Lekhnitskii / Tan formulas as given by
fx_ = fixture('A'); Ri = fx_.Ri;
fx_ = fixture('C'); Li = fx_.Li;
fx_ = fixture('PRE'); H = fx_.H;
%    Deghboudj, Satha, Boukhedena, U.P.B. Sci. Bull. D 78(4) 2016, eqs 2-5; Kirsch infinite plate Kt = 3
ktI = [holeKt(Ri,Li,800,800,10,[32 32 64 6]) holeKt(Ri,Li,800,800,10,[64 64 128 6])];
rows(end+1,:) = rec('Y1 isotropic plate, d/W = 1/40: Kt close to Kirsch 3 (+ small finite-width term from Heywood)',(2 + (1 - 1/40)^3)/(1 - 1/40),ktI(2),0.02,'Heywood gross-section');
rows(end+1,:) = rec('Y2 isotropic Kt: change under mesh doubling below 1 %',0,abs(ktI(2)/ktI(1) - 1),0.01,'convergence');
for dW = [0.2 0.3 0.5]
    rows(end+1,:) = rec(sprintf('Y3 isotropic finite width d/W = %.1f: Kt gross equals Heywood',dW),(2 + (1 - dW)^3)/(1 - dW),holeKt(Ri,Li,400,100,dW*50,[64 16 32 3]),0.025,'Heywood, Deghboudj eq 5'); %#ok<AGROW>
end
MoY = isotropicMaterial('orthoY',140,0.3,0); MoY.E2 = 10; MoY.G12 = 5; MoY.G13 = 5; MoY.G23 = 4; LcY = makeLaminate(MoY,{'orthoY','orthoY','orthoY','orthoY'},[0 90 90 0],0.5); RcY = cltAnalyze(MoY,LcY,zeros(6,1),0,H);
KlY = 1 + sqrt(2*(sqrt(RcY.Ex/RcY.Ey) - RcY.nuxy) + RcY.Ex/RcY.Gxy);
rows(end+1,:) = rec('Y4 cross-ply [0/90]s, large plate: Kt equals Lekhnitskii',KlY,holeKt(RcY,LcY,800,800,10,[32 32 64 6]),0.03,'Lekhnitskii, Deghboudj eq 4');
LoY = makeLaminate(MoY,'orthoY',0,2); RoY = cltAnalyze(MoY,LoY,zeros(6,1),0,H); KlU = 1 + sqrt(2*(sqrt(140/10) - 0.3) + 140/5);
rows(end+1,:) = rec('Y5 unidirectional 0 deg, large plate: Kt equals Lekhnitskii',KlU,holeKt(RoY,LoY,800,800,10,[64 64 64 6]),0.04,'steepest gradient, slowest convergence');
ws = struct();
ws.MoY = MoY;
end
