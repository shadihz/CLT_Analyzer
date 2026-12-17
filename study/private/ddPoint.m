function row = ddPoint(M,mat,ang,plate,loads,F,opt)
% Module: study (private)  |  used by: ddSearch, ddRefine
% one DD [0_k/+-ang(1)/+-ang(2)] at one block: [Phi Psi R lambda n case] (see ddSearch); the real stack with opt.real (X34)
if ~isequal(opt.real,0), row = ddReal(M,mat,ang,plate,loads,F,opt); return; end
b = 4 + opt.zeros; h = b*opt.t;
[r,A] = firstPlyRatio(M,mat,[0 ang(1) -ang(1) ang(2) -ang(2)],[opt.zeros 1 1 1 1]/b,loads,F,h); [R,c] = min(r); lam = NaN;
if ~isempty(plate)
    D = A*h^2/12; lam = Inf;
    for k = opt.buckleCases, lam = min(lam,galerkinBuckling([D(1,1) D(1,2)+2*D(3,3) D(2,2)],plate.a,plate.b,loads(1:3,k)',opt.mn)); end
end
row = [ang R lam max(b*opt.sf/R,b*(opt.sf/lam)^(1/3)) c];
end
