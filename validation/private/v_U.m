function [rows,ws] = v_U(rows)
% U. stresses, strains and failure indices on quadrilateral meshes (roadmap B3 stage S2)
fx_ = fixture('A'); Ri = fx_.Ri;
fx_ = fixture('C'); Li = fx_.Li; a = fx_.a; b = fx_.b;
fx_ = fixture('T'); LQ = fx_.LQ; RQl = fx_.RQl; RhQ = fx_.RhQ;
FU = defaultFail(); PU = ssPlateInput(Ri,Li,a,b,16,16); PU.press = [1 0 0 a b]; mU = plateMesh(PU); [XU,YU] = ndgrid(mU.xs,mU.ys); mUq = plateQuadMesh([XU(:) YU(:)],mU.nodes);
RsU = plateSolve(PU); RqU = plateSolveQ(struct('mesh',mUq,'ABD',PU.ABD,'As',PU.As,'cons',PU.cons,'press',PU.press));
PU = ssPlateInput(RQl,LQ,a,b,16,16); PU.press = [0.2 0 0 a b]; mU = plateMesh(PU); [XU,YU] = ndgrid(mU.xs,mU.ys); mUq = plateQuadMesh([XU(:) YU(:)],mU.nodes);   % start-up laminate (8 plies)
RsU = plateSolve(PU); RqU = plateSolveQ(struct('mesh',mUq,'ABD',PU.ABD,'As',PU.As,'cons',PU.cons,'press',PU.press));
RecS = plateRecover(RsU,RQl,LQ,FU,zeros(6,1)); RecQ = plateRecover(RqU,RQl,LQ,FU,zeros(6,1));
rows(end+1,:) = rec('U1 quad recovery: ply stresses sigma_x equal the structured recovery (max difference / max)',0,max(abs(RecQ.sgx(:) - RecS.sgx(:)))/max(abs(RecS.sgx(:))),1e-8,'same element, same strains');
rows(end+1,:) = rec('U2 quad recovery: ply-axis strains equal the structured recovery (max difference / max)',0,max(abs(RecQ.ep1(:) - RecS.ep1(:)))/max(abs(RecS.ep1(:))),1e-8,'strain report basis');
rows(end+1,:) = rec('U3 quad recovery: maximum failure index equals the structured recovery',max(RecS.FImax),max(RecQ.FImax),1e-8,'same criterion');
rows(end+1,:) = rec('U4 quad recovery: interlaminar shear tau_xz close to the structured recovery (relative 2-norm)',0,norm(RecQ.txz(:) - RecS.txz(:))/norm(RecS.txz(:)),0.08,'different derivative stencil (least squares over vertex neighbours)');
RecH = plateRecover(RhQ,RQl,LQ,FU,zeros(6,1));
PU.NM = [40 15 5 300 120 20]'; PU.press = zeros(0,5); RsN = plateSolve(PU); RqN = plateSolveQ(struct('mesh',mUq,'ABD',PU.ABD,'As',PU.As,'cons',PU.cons,'NM',PU.NM));
rows(end+1,:) = rec('U6 quad solver with hygrothermal resultants equals plateSolve: max |w| difference / max |w|',0,max(abs(RqN.w - RsN.w(:)))/max(abs(RsN.w(:))),1e-9,'load = int B''*NM dA');
RecN = plateRecover(RqN,RQl,LQ,FU,PU.NM); RecNs = plateRecover(RsN,RQl,LQ,FU,PU.NM);
rows(end+1,:) = rec('U7 hygrothermal recovery on the quad mesh equals the structured recovery (max FI)',max(RecNs.FImax),max(RecN.FImax),1e-8,'stress = Qbar*(strain - free strain)');
rows(end+1,:) = rec('U5 quad recovery on the hole mesh: all values finite (1 = yes)',1,double(all(isfinite(RecH.FImax)) && all(isfinite(RecH.txz(:))) && all(isfinite(RecH.sg1(:)))),0,'no NaN from the gradient operator');
ws = struct();
ws.FU = FU;
end
