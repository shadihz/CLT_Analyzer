function K = holeKt(R,L,a,b,r,map)
% gross-section stress concentration factor at the edge of a central hole under tension along x
m = plateHoleMesh(a,b,a/2,b/2,r,map(1),map(2),map(3),map(4)); [P,q] = edgeTensionInput(R,L,a,b,m); P.cut = [2 a/2 b/2 r 0]; P.map = map;
Res = plateSolveHole(P); K = max(plateRimStress(Res,plateRecover(Res,R,L,defaultFail(),zeros(6,1))))/q;
end
