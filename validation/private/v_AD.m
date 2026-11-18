function [rows,ws] = v_AD(rows)
% AD. equilibrium shear stiffness as an option for ordinary laminates; point-load indentation on a sandwich plate
fx_ = fixture('AC'); TS = fx_.TS;
fx_ = fixture('PRE'); H = fx_.H;
Mq = isotropicMaterial('q',250,0.25,1); Mq.E2 = 10; Mq.G12 = 5; Mq.G13 = 5; Mq.G23 = 2; Lq = makeLaminate(Mq,{'q','q','q'},[0 90 0],1/3); Rq = cltAnalyze(Mq,Lq,zeros(6,1),0,H);
Cfq = inv([1/25 -0.01 -0.01; -0.01 1 -0.25; -0.01 -0.25 1]); layq = [struct('t',1/3,'C',Cfq,'G44',0.2,'G55',0.5,'G66',0.5), struct('t',1/3,'C',Cfq([2 1 3],[2 1 3]),'G44',0.5,'G55',0.2,'G66',0.5), struct('t',1/3,'C',Cfq,'G44',0.2,'G55',0.5,'G66',0.5)];
for Sq = [4 10 20]
    aq = Sq; Pq = ssPlateInput(Rq,Lq,aq,aq,40,40); dq = aq/40; [Xq,Yq] = ndgrid(dq*(1:39),dq*(1:39)); Pq.pts = [Xq(:) Yq(:) zeros(numel(Xq),2) 1e-3*sin(pi*Xq(:)/aq).*sin(pi*Yq(:)/aq)*dq^2 zeros(numel(Xq),2)];
    Pq2 = Pq; Pq2.As = shearStiffness(Rq,Lq,'equilibrium'); wq = max(abs(plateSolve(Pq).w(:))); wq2 = max(abs(plateSolve(Pq2).w(:))); wx = paganoExact(layq,Sq,1).w(0)*1e-3/1e4;
    rows(end+1,:) = rec(sprintf('AD1 [0/90/0] a/h = %d: equilibrium shear stiffness is closer to the 3-D deflection than 5/6 (1 = yes)',Sq),1,double(abs(wq2/wx - 1) < abs(wq/wx - 1)),0,sprintf('error %.1f %% against %.1f %% with 5/6',100*(wq2/wx - 1),100*(wq/wx - 1))); %#ok<AGROW>
end
rows(end+1,:) = rec('AD2 the default stays 5/6: stiffness of an ordinary laminate unchanged',1,[1 0]*shearStiffness(Rq,Lq,5/6)*[1;0]/(5/6*(5e3*2/3 + 2e3/3)),1e-12,'existing results keep their values');
kF4 = find(strcmp(TS.specimen,'F4')); MfF = isotropicMaterial('fF',30,0.18,1); McF = isotropicMaterial('cF',0.12,0.3,1); McF.G12 = 0.044; McF.G13 = 0.044; McF.G23 = 0.044; McF.Ez = 0.12; McF.Xc = 1.45; McF.S = 1.6;
MF4 = twoMaterials(MfF,McF); LF4 = makeLaminate(MF4,{'fF','cF','fF'},[0 0 0],[TS.tf(kF4) TS.c(kF4) TS.tf(kF4)]); RF4 = cltAnalyze(MF4,LF4,zeros(6,1),0,H);
PF4 = ssPlateInput(RF4,LF4,400,35,40,4); PF4.cons = PF4.cons(1:2); PF4.cons(1).dof = [1 1 1 0 1]; PF4.cons(2).dof = [0 1 1 0 1]; PF4.pts = [200*ones(5,1) transpose(0:35/4:35) zeros(5,2) TS.observed_N(kF4)*[1;2;2;2;1]/8 zeros(5,2)];
sF4 = plateSandwich(plateRecover(plateSolve(PF4),RF4,LF4,defaultFail(1),zeros(6,1)),RF4,LF4,0,TS.observed_N(kF4),35,400);
rows(end+1,:) = rec('AD3 plate report, beam F4 at its measured failure load on a 35 mm contact: indentation index equals 1',1,sF4.FI(strcmp(sF4.name,'Indentation (point load)')),0.06,'Steeves and Fleck 2004: published ratio 0.96');
ws = struct();
ws.Lq = Lq;
ws.Rq = Rq;
end
