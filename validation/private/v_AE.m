function [rows,ws] = v_AE(rows)
% AE. notched strength (roadmap E1). Whitney and Nuismer criteria as defined by Wallner et al., ICAS 2018; tests: Tragangoon et al., Rev. Compos. Mater. Avancés 2017, Tables 1 and 3: fabric laminate, width 50 mm
fx_ = fixture('A'); Ri = fx_.Ri;
fx_ = fixture('C'); Li = fx_.Li;
fx_ = fixture('PRE'); H = fx_.H;
MT = isotropicMaterial('T',20.65,0.07,1); MT.E2 = 22.14; MT.G12 = 2.96; LT = makeLaminate(MT,'T',0,2); RT = cltAnalyze(MT,LT,zeros(6,1),0,H); s0T = 447.65; dT = [3 6.8 10]; meaT = [270.91 192.28 177.44];
d0T = fzero(@(x) notchedStrength(RT,s0T,6.8,50,x,1).PSC - 192.28,[0.05 20]); a0T = fzero(@(x) notchedStrength(RT,s0T,6.8,50,1,x).ASC - 192.28,[0.05 40]);
for kT = [1 3]
    nT = notchedStrength(RT,s0T,dT(kT),50,d0T,a0T);
    rows(end+1,:) = rec(sprintf('AE1 open-hole test, d = %g mm: point stress with d0 fitted at d = 6.8 mm [MPa]',dT(kT)),meaT(kT),nT.PSC,0.15,sprintf('d0 = %.2f mm; measured data',d0T)); %#ok<AGROW>
    rows(end+1,:) = rec(sprintf('AE2 open-hole test, d = %g mm: average stress with a0 fitted at d = 6.8 mm [MPa]',dT(kT)),meaT(kT),nT.ASC,0.15,sprintf('a0 = %.2f mm; measured data',a0T)); %#ok<AGROW>
end
rows(end+1,:) = rec('AE3 very small hole: strength tends to the unnotched strength (fraction)',1,notchedStrength(Ri,100,1e-3,Inf,1,4).PSC/100,1e-3,'limit of the criteria');
rows(end+1,:) = rec('AE4 very large hole: strength tends to s0/Kt (isotropic Kt = 3)',100/3,notchedStrength(Ri,100,1e5,Inf,1,4).PSC,1e-3,'limit of the criteria');
xA = 1 + linspace(0,1,2001)*0.8; sgA = 0.5*(2 + (1./xA).^2 + 3*(1./xA).^4 - 2*(5*(1./xA).^6 - 7*(1./xA).^8));
rows(end+1,:) = rec('AE5 average-stress formula equals the numerical mean of the stress polynomial (Kt = 5, a0 = 0.8 R)',1/(trapz(xA,sgA)/0.8),notchedStrength(struct('Ex',1,'Ey',1,'Gxy',1/(16 - 2*(1 - 0.3)),'nuxy',0.3),1,2,Inf,1,0.8).ASC,1e-5,'check of the closed form');
mHT = plateHoleMesh(800,800,400,400,10,64,64,64,6); [PHT,qHT] = edgeTensionInput(Ri,Li,800,800,mHT); PHT.cut = [2 400 400 10 0]; PHT.map = [64 64 64 6]; RsHT = plateSolveHole(PHT); RcHT = plateRecover(RsHT,Ri,Li,defaultFail(),zeros(6,1));
xT = 400 + 15; eT = hypot(RcHT.xc - 400,RcHT.yc - 400); [~,iT] = min(hypot(RcHT.xc - 400,RcHT.yc - xT)); xiT = 10/eT(iT);
rows(end+1,:) = rec('AE6 isotropic plate: FE stress at 1.5 R on the line across the hole equals the polynomial used by the criteria',0.5*(2 + xiT^2 + 3*xiT^4),RcHT.Nx(iT)/qHT,0.03,'field ahead of the hole');
ws = struct();
end
