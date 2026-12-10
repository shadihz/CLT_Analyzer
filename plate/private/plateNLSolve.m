function [Uf,info,fintFull] = plateNLSolve(Kc,Ff,free,nd,mesh,ABD,As,act,edof,opt)
% Module: plate (private)  |  used by: plateSolve
% Geometrically nonlinear static solution: load stepping (lambda = 0 ... 1 of the full load) with Newton-Raphson iterations
% and the consistent tangent of plateNLAssemble. Kc = constant part of the reduced matrix that is not element stiffness
% (weak in-plane springs and constraint penalties); Ff = reduced load vector; free = free DOF numbers.
% opt.steps load steps (default 10), opt.tol relative residual tolerance (1e-6), opt.maxit iterations per step (30),
% opt.power schedule exponent (default 2): lambda_k = (k/steps)^power, i.e. small steps first (the response is soft and strongly
% nonlinear at low load, and a fine start lets the first-ply failure load be interpolated instead of extrapolated).
% A step that does not converge is bisected (its target is replaced by the midpoint). Returns the reduced solution Uf, the
% history info (lambda, wmax, iter, centroid strains e6hist and displacements Uhist of every step) and the internal force vector at the solution.
if ~isfield(opt,'steps') || isempty(opt.steps), opt.steps = 10; end
if ~isfield(opt,'tol') || isempty(opt.tol), opt.tol = 1e-6; end
if ~isfield(opt,'maxit') || isempty(opt.maxit), opt.maxit = 30; end
if ~isfield(opt,'power') || isempty(opt.power), opt.power = 2; end
[asmF,strF] = nlAssembler(mesh,opt);                                 % 4-node, quadrilateral (mesh.pre) or with nonlinear shear (opt.sec)
[U0,fr] = nlPrescribed(opt,nd,free,@(U) asmF(U,mesh,ABD,As,act,edof));   % prescribed displacement (X96, scaled with lambda), its residual scale
U = zeros(nd,1); Uf = zeros(numel(free),1); lam = 0; lamList = ((1:opt.steps)/opt.steps).^opt.power; k = 1;
info = struct('lambda',0,'wmax',0,'iter',0,'steps',0,'converged',false,'maxIter',0);
info.e6hist = {}; info.Uhist = {};                      % centroid strains and full displacement vector of every converged load step
while lam < 1 - 1e-12
    lamN = lamList(k); Ut = Uf; ok = false;
    for it = 1:opt.maxit
        U = lamN*U0; U(free) = Ut; [fi,KT] = asmF(U,mesh,ABD,As,act,edof);
        R = lamN*Ff - Kc*Ut - fi(free);
        if norm(R) <= opt.tol*max([norm(lamN*Ff) lamN*fr eps]), ok = true; break; end
        dU = (KT(free,free) + Kc)\R;
        if any(~isfinite(dU)), break; end
        Ut = Ut + dU;
    end
    if ok
        Uf = Ut; lam = lamN; k = k + 1; info.steps = info.steps + 1;
        info.e6hist{end+1} = strF(edofU(U,edof),mesh); info.Uhist{end+1} = U;   % U holds the converged iterate (set at the start of the last iteration)
        info.lambda(end+1) = lam; info.iter(end+1) = it - 1; info.wmax(end+1) = max(abs(U(3:5:end)));
    else
        if lamN - lam < 1e-4
            error(['The nonlinear solution did not converge (load factor %.3g of the full load). The load may be too large for ' ...
                'the model (snap-through or buckling) - reduce the load or increase the number of load steps.'],lam);
        end
        lamList = [lamList(1:k-1), (lam + lamN)/2, lamList(k:end)]; lastwarn('');   % bisect: try the midpoint first; a warning of the discarded trial must not reach the singular checks (X44)
    end
end
U = U0; U(free) = Uf; [fi,~] = asmF(U,mesh,ABD,As,act,edof); fintFull = fi;
info.converged = true; info.maxIter = max(info.iter);
end
