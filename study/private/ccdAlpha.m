function a = ccdAlpha(k,opt)
% Module: study (private)  |  used by: doeDesign
% axial distance of a central composite design: opt.alpha 'face' (1, default), 'rotatable' ((2^k)^(1/4)) or a positive number
a = 1; if ~isfield(opt,'alpha'), return; end
if isnumeric(opt.alpha) && isscalar(opt.alpha) && opt.alpha > 0, a = opt.alpha; return; end
switch opt.alpha
    case 'face'
    case 'rotatable', a = 2^(k/4);
    otherwise, error('doeDesign:alpha','opt.alpha must be ''face'', ''rotatable'' or a positive number.');
end
end
