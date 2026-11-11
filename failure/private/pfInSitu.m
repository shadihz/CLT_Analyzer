function Mp = pfInSitu(M,L,Mp,opt)
% Module: failure (private)  |  used by: progressiveFailure, puckDamage
% with opt.insitu = true the per-ply rows Mp get the in-situ Yt and S of inSituStrength (opt.beta: its shear nonlinearity, default 0)
if ~(isfield(opt,'insitu') && opt.insitu), return; end
be = 0; if isfield(opt,'beta'), be = opt.beta; end
O = inSituStrength(M,L,be); Mp.Yt = O.Yt; Mp.S = O.S;
end
