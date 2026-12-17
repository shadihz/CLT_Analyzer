function [R,lam,c] = ddRealAt(M,mat,blk,n,plate,loads,F,opt)
% Module: study (private)  |  used by: ddReal
% worst first-ply ratio R (load case c) and buckling factor lam (D* = D - B A^-1 B; NaN without a plate) of the real stack: the
% block blk repeated n times (roadmap X34)
L = makeLaminate(M,mat,repmat(blk,1,n),opt.t); [R,c] = min(resultantRatio(M,L,loads',F)); lam = NaN;
if isempty(plate), return; end
Rc = cltAnalyze(M,L,zeros(6,1),0,defaultEnv()); D = Rc.D - Rc.B/Rc.A*Rc.B; lam = Inf;   % reduced bending stiffness (unsymmetric)
for k = opt.buckleCases, lam = min(lam,galerkinBuckling([D(1,1) D(1,2)+2*D(3,3) D(2,2)],plate.a,plate.b,loads(1:3,k)',opt.mn)); end
end
