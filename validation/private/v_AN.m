function [rows,ws] = v_AN(rows)
% AN. result viewer (roadmap C5): node / element query, worst elements, clipping mask
fx_ = fixture('AL'); LL = fx_.LL; PL = fx_.PL; RL = fx_.RL; RecL = fx_.RecL; ResL = fx_.ResL;
xN = ResL.X(3,4); yN = ResL.Y(3,4); QN = plateQuery(ResL,RecL,xN + 1e-3,yN - 1e-3); jN = sub2ind(size(ResL.X),3,4);
eN = 10; QE = plateQuery(ResL,RecL,RecL.xc(eN),RecL.yc(eN));
rows(end+1,:) = rec('AN1 query near a node: that node and its w (max error) [mm]',0,double(QN.node ~= jN) + abs(QN.w - ResL.w(jN)),1e-15,'nearest active node');
rows(end+1,:) = rec('AN2 query at an element centre: that element and its values (max error)',0,double(QE.elem ~= eN) + max(abs([QE.Nx - RecL.Nx(eN), QE.FImax - RecL.FImax(eN), QE.SRmin - RecL.SRmin(eN)])),1e-15,'same rule as the probe');
PH = PL; PH.cut = [2 50 40 15 0 0]; PH.map = [8 8 4 1.5]; PH.pts = zeros(0,7); PH.lines = zeros(0,6); PH.ipatch = zeros(0,6); PH.NM = zeros(6,1); PH.stab = true;
ResH = plateSolveHole(PH); RecH = plateRecover(ResH,RL,LL,defaultFail(4),zeros(6,1)); QH = plateQuery(ResH,RecH,50,40); QO = plateQuery(ResH,RecH,99,79);
rows(end+1,:) = rec('AN3 a click in the hole gives no element, a click on material one, on a mapped mesh (1 = yes)',1,double(QH.elem == 0 && QO.elem > 0 && QO.node > 0),0,'four-sided elements');
[iW,vW] = plateWorst([3; NaN; 7; 1; 7],'max',10); [iS,vS] = plateWorst([3; NaN; 0.5; 2],'min',2);
rows(end+1,:) = rec('AN4 worst elements: largest first (smallest for SR), NaN left out, N larger than the list handled (1 = yes)',1,double(isequal(vW(:)',[7 7 3 1]) && all(ismember(iW(1:2),[3 5])) && isequal(iS(:)',[3 4]) && isequal(vS(:)',[0.5 2])),0,'');
mK = plateClipMask(ResL,[1 50]); SK = plateSolid(ResL,RL,struct('cut',[1 50]));
rows(end+1,:) = rec('AN5 the clipping mask is the one plateSolid uses (1 = yes)',1,double(isequal(unique(SK.node(SK.F(~SK.wall,:))),unique(ResL.nodes(mK,:)))),0,'one cut rule');
rows(end+1,:) = rec('AN6 no cut keeps every active element (1 = yes)',1,double(all(plateClipMask(ResL,[]))) * double(isequal(plateClipMask(ResH,[]),logical(ResH.active(:)))),0,'');
ws = struct();
end
