function D = doeDesign(k,type,opt)
% DOEDESIGN  coded design matrix of a designed experiment (roadmap X29): rows = runs, columns = factors, levels -1 0 +1 or +-alpha.
%   D = doeDesign(k,type,opt)  type
%     'full2' 2^k in Yates order (the first factor changes fastest)
%     'full3' 3^k, levels -1 0 1 (the first factor fastest; k <= 6)
%     'ccd'   central composite (Box, Wilson 1951): the 2^k corners, 2k axial points (-alpha, +alpha for each factor in turn) and opt.nc
%             centre runs (default 1); opt.alpha 'face' (1, default), 'rotatable' ((2^k)^(1/4)) or a number; k <= 6
%     'bbd'   Box-Behnken 1960 (k = 3..5): every pair of factors at +-1 with the others at 0, plus opt.nc centre runs (default 1)
% Module: study (public)  |  used by: doeStudy, <GUI>, validation
%   Steps (study/private): doeDesignCheck, fullGrid, ccdAlpha, bbdDesign.
if nargin < 3, opt = struct(); end
doeDesignCheck(k,type);
nc = 1; if isfield(opt,'nc'), nc = opt.nc; end
switch type
    case 'full2', D = fullGrid(k,[-1 1]);
    case 'full3', D = fullGrid(k,[-1 0 1]);
    case 'ccd',   D = [fullGrid(k,[-1 1]); kron(eye(k),[-1; 1])*ccdAlpha(k,opt); zeros(nc,k)];
    case 'bbd',   D = [bbdDesign(k); zeros(nc,k)];
    otherwise, error('doeDesign:type','Unknown design ''%s'' (full2, full3, ccd, bbd).',type);
end
end
