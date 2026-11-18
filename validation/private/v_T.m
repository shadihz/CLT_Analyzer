function [rows,ws] = v_T(rows)
% T. general quadrilateral plates and meshes that follow a circular hole (roadmap B2 / B3)
fx_ = fixture('A'); Ri = fx_.Ri;
fx_ = fixture('C'); Li = fx_.Li; a = fx_.a; b = fx_.b;
fx_ = fixture('PRE'); H = fx_.H;
mS = plateMesh(ssPlateInput(Ri,Li,a,b,16,16)); [XS,YS] = ndgrid(mS.xs,mS.ys); mQ = plateQuadMesh([XS(:) YS(:)],mS.nodes);
PS = ssPlateInput(Ri,Li,a,b,16,16); PS.press = [1 0 0 a b]; RsS = plateSolve(PS);
RqS = plateSolveQ(struct('mesh',mQ,'ABD',PS.ABD,'As',PS.As,'cons',PS.cons,'press',PS.press));
rows(end+1,:) = rec('T1 quad solver on a rectangular mesh equals plateSolve: max |w| difference / max |w|',0,max(abs(RqS.w - RsS.w(:)))/max(abs(RsS.w(:))),1e-9,'same element, same constraints');
rows(end+1,:) = rec('T2 quad solver: vertical equilibrium |loads + reactions|/|loads|',0,abs(RqS.sumLoad(3) + RqS.sumReact(3))/abs(RqS.sumLoad(3)),1e-10,'absolute');
rng(1); Xd = mQ.X; inQ = Xd(:,1) > 1e-9 & Xd(:,1) < a-1e-9 & Xd(:,2) > 1e-9 & Xd(:,2) < b-1e-9; Xd(inQ,:) = Xd(inQ,:) + 0.28*a/16*(2*rand(nnz(inQ),2) - 1);
mD = plateQuadMesh(Xd,mQ.quads); KD = plateQuadAssemble(struct('mesh',mD,'ABD',PS.ABD,'As',PS.As)); dIQ = reshape(5*(find(inQ)-1)' + (1:5)',[],1); kxq = 1e-3;
patchF = {@(x,y)[0 0 .5*kxq*x^2 -kxq*x 0],@(x,y)[0 0 kxq*x*y -kxq*y -kxq*x],@(x,y)[1e-3*x 2e-4*y 0 0 0]}; patchN = {'constant curvature','constant twist','constant membrane strain'};
for kq = 1:3
    UQ = zeros(5*mD.nn,1); for nq = 1:mD.nn, UQ(5*(nq-1) + (1:5)) = patchF{kq}(Xd(nq,1),Xd(nq,2)); end
    RQ = KD*UQ; rows(end+1,:) = rec(sprintf('T%d patch test on a distorted mesh: %s (interior residual / max force)',2+kq,patchN{kq}),0,max(abs(RQ(dIQ)))/max(abs(RQ)),1e-9,'MITC4 passes the patch tests'); %#ok<AGROW>
end
exQ = exampleLibrary(); eQ = exQ{1}; nQ = numel(eQ.ang); nmsQ = eQ.mats; if ischar(nmsQ), nmsQ = repmat({nmsQ},1,nQ); end
ttQ = eQ.t; if isscalar(ttQ), ttQ = repmat(ttQ,1,nQ); end
MQ = libraryMaterial(unique(nmsQ,'stable')); LQ = makeLaminate(MQ,nmsQ,eQ.ang,ttQ); RQl = cltAnalyze(MQ,LQ,zeros(6,1),0,H); AQ = 300; BQ = 200; qQ = 0.101325;
xyQ = [0 0 0 BQ; AQ 0 AQ BQ; 0 0 AQ 0; 0 BQ AQ BQ]; orQ = 'vvhh'; consQ = struct('x1',{},'y1',{},'x2',{},'y2',{},'dof',{},'row',{});
for kq = 1:4, consQ(end+1) = struct('x1',xyQ(kq,1),'y1',xyQ(kq,2),'x2',xyQ(kq,3),'y2',xyQ(kq,4),'dof',typeFlags('Fixed (all DOF)',orQ(kq)),'row',kq); end %#ok<AGROW>
mH = plateHoleMesh(AQ,BQ,150,100,100/3,48,32,24,1.5);
rows(end+1,:) = rec('T6 hole mesh: total element area against the plate minus the circle',AQ*BQ - pi*(100/3)^2,sum(mH.area),1e-4,'polygonal circle, error about 2e-5');
rows(end+1,:) = rec('T7 hole mesh: all elements valid and the smallest angle is at least 30 degrees (1 = yes)',1,double(mH.minJ > 0 && mH.minAngle >= 30),0,'mesh quality');
RhQ = plateSolveQ(struct('mesh',mH,'ABD',RQl.ABD,'As',shearStiffness(RQl,LQ,5/6),'cons',consQ,'press',[qQ 0 0 AQ BQ]));
rows(end+1,:) = rec('T8 clamped plate with a circular hole, 1 atm: max deflection against the independent Python model [mm]',86.1173,max(abs(RhQ.w)),1e-4,'devtools/fe_quad.py, same mesh');
rows(end+1,:) = rec('T9 the same against the converged limit of the exact-geometry mesh sequence (85.91 mm)',85.91,max(abs(RhQ.w)),0.003,'0.24 % discretisation error expected');
rows(end+1,:) = rec('T10 hole plate: vertical equilibrium |loads + reactions|/|loads|',0,abs(RhQ.sumLoad(3) + RhQ.sumReact(3))/abs(RhQ.sumLoad(3)),1e-10,'absolute');
ws = struct();
ws.AQ = AQ;
ws.BQ = BQ;
ws.LQ = LQ;
ws.RQl = RQl;
ws.RhQ = RhQ;
ws.consQ = consQ;
ws.qQ = qQ;
end
