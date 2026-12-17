function ddRefuse(opt,loads,H)
% Module: study (private)  |  used by: ddOptions
% refusals of ddSearch: opt.real, moments without the real stack, grid step, zeros per block, environment
r = opt.real;
if ~ddRealOk(r), error('ddSearch:real','opt.real: 0 (homogenized), a number of blocks 1 to 64, or ''auto''.'); end
if isequal(r,0) && any(any(loads(4:6,:))), error('ddSearch:moments','Bending moments need the real stack (opt.real, roadmap X34): the homogenized search takes in-plane loads only.'); end
if ~all([opt.step > 0, opt.step <= 15]), error('ddSearch:step','The grid step must be above 0 and at most 15 deg.'); end
if ~all([opt.zeros >= 0, opt.zeros <= 8, opt.zeros == round(opt.zeros)]), error('ddSearch:zeros','The zero plies per block must be a whole number 0 to 8.'); end
if H.on, error('ddSearch:env','The DD search takes mechanical loads only: switch the hygrothermal environment off.'); end
end
