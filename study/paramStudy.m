function T = paramStudy(M,L,loads,H,F,par,values,opt)
% PARAMSTUDY  vary one input over a list of values (roadmap F2 stage A); everything else as given.
%   T = paramStudy(M,L,loads,H,F,par,values,opt)  par.kind:
%     'angle' plies par.plies get the angle value, each keeping its sign (a +-45 group becomes +-value)
%     'thick' plies par.plies get the thickness value [mm]
%     'mat'   property par.prop (e.g. 'E1', 'Xt') of material row par.mat
%     'load'  load component par.comp (1..6 = Nx Ny Nxy Mx My Mxy)
%     'T', 'M' service temperature [C] or moisture [%] (switches the environment on)
%   opt is passed to progressiveFailure (e.g. opt.ro, nonlinear shear). T: table value, Ex, Ey, Gxy, nuxy, fpf, ult, firstPly
%   (fpf and ult are load factors on the loads, firstPly the first ply to fail).
% Module: study (public)  |  used by: <GUI>, validation
if nargin < 8, opt = struct(); end
n = numel(L.t); bad = @(msg) error('paramStudy:par',msg);
if ~isstruct(par) || ~isfield(par,'kind'), bad('par.kind is missing.'); end
if isempty(values) || ~isnumeric(values), bad('No values to study.'); end
switch par.kind
    case {'angle','thick'}
        if ~isfield(par,'plies') || isempty(par.plies) || any(par.plies ~= round(par.plies)) || any(par.plies < 1 | par.plies > n)
            bad(sprintf('Plies must be numbers 1 to %d.',n));
        end
    case 'mat'
        if ~isfield(par,'mat') || ~isscalar(par.mat) || par.mat < 1 || par.mat > numel(M.name), bad(sprintf('Material row must be 1 to %d.',numel(M.name))); end
        if ~isfield(par,'prop') || ~isfield(M,par.prop) || ~isnumeric(M.(par.prop)) || numel(M.(par.prop)) ~= numel(M.name), bad('Unknown material property.'); end
    case 'load'
        if ~isfield(par,'comp') || ~ismember(par.comp,1:6), bad('Load component must be 1 to 6 (Nx Ny Nxy Mx My Mxy).'); end
    case {'T','M'}
    otherwise, bad(sprintf('Unknown study parameter ''%s''.',par.kind));
end
values = values(:); out = zeros(numel(values),7);
for k = 1:numel(values)
    Mk = M; Lk = L; ldk = loads; Hk = H; v = values(k);
    switch par.kind
        case 'angle', s = sign(L.th(par.plies)); s(s == 0) = 1; Lk.th(par.plies) = s*v;
        case 'thick', Lk.t(par.plies) = v;
        case 'mat',   Mk.(par.prop)(par.mat) = v;
        case 'load',  ldk(par.comp) = v;
        case 'T',     Hk.on = true; Hk.T = v;
        case 'M',     Hk.on = true; Hk.Mc = v; if isfield(Hk,'Mprof'), Hk = rmfield(Hk,'Mprof'); end   % a diffusion profile would override M
    end
    out(k,:) = studyCase(Mk,Lk,ldk,Hk,F,opt);
end
T = array2table([values out],'VariableNames',{'value','Ex','Ey','Gxy','nuxy','fpf','ult','firstPly'});
end
