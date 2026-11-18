function [rows,ws] = v_X(rows)
% X. V-notches (roadmap B7). Sources: Williams, J. Appl. Mech. 19 (1952) 526-528, symmetric eigenvalue equation sin(lam*w) + lam*sin(w) = 0, w = material angle
fx_ = fixture('A'); Ri = fx_.Ri;
fx_ = fixture('C'); Li = fx_.Li;
gX = plateNotchOutline(400,400,40,200,60,0); fracX = polyarea(gX.poly(:,1),gX.poly(:,2));
rows(end+1,:) = rec('X1 V-notch outline: removed area equals depth^2*tan(alpha/2) for a sharp notch',40^2*tand(30),fracX,1e-12,'closed form');
PX = ssPlateInput(Ri,Li,400,400,100,100); PX.cut = [3 40 200 60 0]; PX.press = [0.001 0 0 400 400]; RsX = plateSolve(PX);
rows(end+1,:) = rec('X2 masked V-notch: removed element area within 5 % of the notch area on a 4 mm grid',fracX,(160000/1e4)*nnz(~RsX.active),0.05,'staircase, indicative');
sgX = plateSingularities(PX,RsX);
rows(end+1,:) = rec('X3 masked V-notch: reported as one notch entry, no staircase corners listed',1,numel(sgX),0,'accuracy report');
mX = plateNotchMesh(800,400,400,8,60,1,24,24,48,5); gX1 = plateNotchOutline(800,400,400,8,60,1); thX = deg2rad(120);
aX = (gX1.M2(1) - 400 + gX1.tg2(1) - 400)*gX1.tg2(2) + (thX - sin(thX))/2;    % trapezoid from the mouth to the tangent chord + circular segment of the root
rows(end+1,:) = rec('X4 conforming notch mesh: mesh area equals plate minus exact notch area',800*400 - aX,sum(mX.area),1e-6,'flanks exact, root faceted');
PXn = edgeTensionInput(Ri,Li,800,400,mX); PXn.cut = [3 400 8 60 1]; PXn.map = [24 24 48 5]; RnX = plateSolveHole(PXn);
rows(end+1,:) = rec('X5 notched plate in tension: equilibrium |Fx + Rx|/|Fx|',0,abs(RnX.sumLoad(1) + RnX.sumReact(1))/abs(RnX.sumLoad(1)),1e-9,'absolute');
RcX = plateRecover(RnX,Ri,Li,defaultFail(),zeros(6,1));
rows(end+1,:) = rec('X6 notched plate in tension: peak stress lies at the notch root (distance < 1 root radius) (1 = yes)',1,double(notchPeakAtRoot(RnX,RcX,[400 8],1)),0,'edge extrapolation');
for alX = [90 120]
    mX = plateNotchMesh(800,400,400,8,alX,0.02,48,24,96,9); PXn = edgeTensionInput(Ri,Li,800,400,mX); PXn.cut = [3 400 8 alX 0.02]; PXn.map = [48 24 96 9];
    RnX = plateSolveHole(PXn); RcX = plateRecover(RnX,Ri,Li,defaultFail(),zeros(6,1));
    wX = 2*pi - deg2rad(alX); lamX = fzero(@(l) sin(l*wX) + l*sin(wX),[0.45 0.75]);
    eX = floor((mX.nth - 1)/2)*mX.nr + (1:mX.nr)'; rX = mX.yc(eX) - 8; okX = rX > 0.16 & rX < 1.2; pX = polyfit(log(rX(okX)),log(RcX.Nx(eX(okX))),1);
    rows(end+1,:) = rec(sprintf('X7 %d deg notch, near-sharp root: stress exponent ahead of the tip equals the Williams exponent lambda - 1',alX),lamX - 1,pX(1),0.02,'Williams 1952 eigenvalue equation'); %#ok<AGROW>
end
ws = struct();
end
