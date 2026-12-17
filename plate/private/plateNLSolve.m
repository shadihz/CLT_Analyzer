function [Uf,info,fintFull] = plateNLSolve(Kc,Ff,free,nd,mesh,ABD,As,act,edof,opt)
% Module: plate (private)  |  used by: plateSolve
% Geometrically nonlinear static solution: load stepping (lambda = 0 ... 1 of the full load) with Newton-Raphson iterations
% and the consistent tangent of plateNLAssemble. Kc = constant part of the reduced matrix that is not element stiffness
% (weak in-plane springs and constraint penalties); Ff = reduced load vector; free = free DOF numbers.
% opt.steps load steps (default 10), opt.tol relative residual tolerance (1e-6), opt.maxit iterations per step (30),
% opt.power schedule exponent (default 2): lambda_k = (k/steps)^power, i.e. small steps first (the response is soft and strongly
% nonlinear at low load, and a fine start lets the first-ply failure load be interpolated instead of extrapolated).
% A step that does not converge is bisected (its target is replaced by the midpoint): nlLoadPath.
% opt.path = 'arc' (roadmap X91): arc-length path control instead (nlArcPath), which passes load maxima; refused with a prescribed
% displacement (opt.U0, X96: displacement control passes them already). Returns the reduced solution Uf, the history info (lambda,
% wmax, iter, centroid strains e6hist and displacements Uhist of every step; path, full = full load reached, limit = first maximum
% [lambda step], empty without one) and the internal force vector at the solution. opt.branch = 'detect' / 'switch' (roadmap X102):
% critical points (crit, phi) and branch switching on the arc-length path (switched): nlBranchInit, nlBranch.
opt = nlDefaults(opt);
[asmF,strF] = nlAssembler(mesh,opt);                                 % 4-node, quadrilateral (mesh.pre) or with nonlinear shear (opt.sec)
[U0,fr] = nlPrescribed(opt,nd,free,@(U) asmF(U,mesh,ABD,As,act,edof));   % prescribed displacement (X96, scaled with lambda), its residual scale
fl = 0; if isfield(opt,'branch') && isequal(opt.branch,'switch'), fl = 0.01*norm(Ff); end   % X102: a switched path crosses lambda = 0 under load
c = struct('res',@(Ut,lam) nlResidual(Ut,lam,U0,free,Kc,Ff,@(U) asmF(U,mesh,ABD,As,act,edof)),'conv',@(R,lam) norm(R) <= opt.tol*max([norm(lam*Ff) lam*fr eps fl]), ...
    'str',@(U) strF(edofU(U,edof),mesh),'Ff',Ff,'opt',opt);
info = struct('lambda',0,'wmax',0,'iter',0,'steps',0,'converged',false,'maxIter',0,'path','load','full',true,'limit',[]);
info.e6hist = {}; info.Uhist = {};                      % centroid strains and full displacement vector of every converged load step
if isfield(opt,'path') && strcmp(opt.path,'arc')
    if any(U0), error('plateSolve:arcPrescribed','The arc-length path is not available with a prescribed (rigid edge) displacement: the prescribed displacement already passes load maxima. Use load control (path ''load'').'); end
    [Uf,info] = nlArcPath(c,info);
else
    [Uf,info] = nlLoadPath(c,info);
end
U = info.lambda(end)*U0; U(free) = Uf; [fi,~] = asmF(U,mesh,ABD,As,act,edof); fintFull = fi;
info.converged = true; info.maxIter = max(info.iter);
end
