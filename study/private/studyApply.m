function [Mk,Lk,ldk,Hk] = studyApply(M,L,loads,H,par,v)
% Module: study (private)  |  used by: paramStudy
% the model with the study parameter set to v: ply angles (each keeping its sign), thicknesses, a material property, a load
% component, or the service temperature / moisture (switches the environment on)
Mk = M; Lk = L; ldk = loads; Hk = H;
switch par.kind
    case 'angle', s = sign(L.th(par.plies)); s(s == 0) = 1; Lk.th(par.plies) = s*v;
    case 'thick', Lk.t(par.plies) = v;
    case 'mat',   Mk.(par.prop)(par.mat) = v;
    case 'load',  ldk(par.comp) = v;
    case 'T',     Hk.on = true; Hk.T = v;
    case 'M',     Hk.on = true; Hk.Mc = v; if isfield(Hk,'Mprof'), Hk = rmfield(Hk,'Mprof'); end   % a diffusion profile would override M
end
end
