function [rows,ws] = v_AL(rows)
% AL. real thickness view (roadmap C2): solid built from the plate result, ply fields through the thickness
fx_ = fixture('PRE'); H = fx_.H;
ML = libraryMaterial('T300/5208 carbon/epoxy'); LL = makeLaminate(ML,ML.name{1},[0 90 90 0],0.25); RL = cltAnalyze(ML,LL,zeros(6,1),0,H);
PL = ssPlateInput(RL,LL,100,80,8,6); PL.press = [0.01 0 0 100 80]; ResL = plateSolve(PL); RecL = plateRecover(ResL,RL,LL,defaultFail(4),zeros(6,1));
SL = plateSolid(ResL,RL,struct('exag',10,'scale',0));
rows(end+1,:) = rec('AL1 the solid is exag x h thick without displacement [mm]',10*RL.h,max(SL.V(:,3)) - min(SL.V(:,3)),1e-12,'geometry');
rows(end+1,:) = rec('AL2 one wall per ply along every free edge (count)',numel(LL.t)*size(plateBoundary(ResL),1),nnz(SL.wall),0,'outline only, no inner faces');
SC = plateSolid(ResL,RL,struct('exag',1,'scale',0,'cut',[1 50]));
rows(end+1,:) = rec('AL3 a cut at x = 50 keeps only material at x <= 50 (1 = yes)',1,double(all(SC.V(unique(SC.F(:)),1) <= 50 + 1e-9) && any(SC.wall)),0,'section cut');
SD = plateSolid(ResL,RL,struct('exag',1,'scale',1)); nL = numel(LL.t); iC = sub2ind(size(ResL.X),[4 5],[4 4]);   % two nodes around the centre on y = 40
iT = find(ismember(SD.node,iC) & SD.z == max(SD.z)); eTop = (diff(SD.V(iT,1)) - diff(ResL.X(iC)))/diff(ResL.X(iC)); [~,eC] = min(hypot(RecL.xc - mean(ResL.X(iC)),RecL.yc - 40));
rows(end+1,:) = rec('AL4 the drawn top surface stretches with the sign of the recovered top stress (1 = yes)',1,double(sign(eTop) == sign(RecL.sgx(eC,2*nL)) && eTop ~= 0),0,'u(z) = u + z beta_x');
zL = RL.z; mid = (zL(2) + zL(3))/2;
rows(end+1,:) = rec('AL5 ply stress at z: surface values at the ply faces, linear in between (max error) [MPa]',0,max(abs([plateFieldAtZ(RecL,RL,15,zL(2)) - RecL.sgx(:,3); plateFieldAtZ(RecL,RL,15,mid) - (RecL.sgx(:,3) + RecL.sgx(:,4))/2; plateFieldAtZ(RecL,RL,15,zL(end)) - RecL.sgx(:,2*nL)])),1e-12,'stress is linear through a ply');
rows(end+1,:) = rec('AL7 every wall corner belongs to the ply of its wall, so a stress jump between plies shows (1 = yes)',1,double(isfield(SL,'plyV') && all(all(SL.plyV(SL.F(SL.wall,:)) == SL.ply(SL.wall)))),0,'own corners per ply');
rows(end+1,:) = rec('AL8 with the ply given, the value at its top face is the top value of that ply (max error) [MPa]',0,max(abs(plateFieldAtZ(RecL,RL,15,zL(3),2) - RecL.sgx(:,4))),1e-12,'interface belongs to both plies');
SZ = plateSolid(ResL,RL,struct('zDraw',[0 1 3 6 10]));
rows(end+1,:) = rec('AL9 drawn depths can be set per interface (sandwich: core drawn thinner) (max error) [mm]',0,max(abs(uniquetol(SZ.V(:,3)) - [0 1 3 6 10]')),1e-12,'zDraw replaces exag x z');
gotL = ''; try, plateFieldAtZ(RecL,RL,15,zL(end) + 0.1); catch eL, gotL = eL.identifier; end
rows(end+1,:) = rec('AL6 a depth outside the laminate is refused (1 = yes)',1,double(strcmp(gotL,'plateFieldAtZ:z')),0,'');
jW = sub2ind(size(ResL.X),4,4); s9 = 7; S9 = plateSolid(ResL,RL,struct('exag',1,'scale',s9)); S0 = plateSolid(ResL,RL,struct('exag',1,'scale',0)); i9 = find(S9.node == jW);
rows(end+1,:) = rec(['AL10 every ply face at a node, bottom of ply 1 to top of the last ply, is displaced by scale x w in z (the layers bend together; ' ...
    'user report W2b S4b: the drawing is right, the view hid it) (max error / scale x |w|)'],0,max(abs(S9.V(i9,3) - S0.V(i9,3) - s9*ResL.w(jW)))/max(s9*abs(ResL.w(jW)),eps),1e-12,sprintf('%d ply faces at the node',numel(i9)));
ws = struct();
ws.LL = LL;
ws.ML = ML;
ws.PL = PL;
ws.RL = RL;
ws.RecL = RecL;
ws.ResL = ResL;
end
