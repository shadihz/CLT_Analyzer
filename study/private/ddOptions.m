function opt = ddOptions(opt,loads,H)
% Module: study (private)  |  used by: ddSearch
% defaults and refusals of ddSearch
d = struct('step',1,'zeros',0,'t',0.125,'sf',1,'buckleCases',1:size(loads,2),'mn',6,'refine',true,'real',0);
for f = fieldnames(d)', if ~isfield(opt,f{1}), opt.(f{1}) = d.(f{1}); end, end
if ~(isequal(opt.real,'auto') || (isnumeric(opt.real) && isscalar(opt.real) && opt.real >= 0 && opt.real <= 64 && opt.real == round(opt.real)))
    error('ddSearch:real','opt.real: 0 (homogenized), a number of blocks 1 to 64, or ''auto''.');
end
if isequal(opt.real,0) && any(any(loads(4:6,:))), error('ddSearch:moments','Bending moments need the real stack (opt.real, roadmap X34): the homogenized search takes in-plane loads only.'); end
if ~(opt.step > 0 && opt.step <= 15), error('ddSearch:step','The grid step must be above 0 and at most 15 deg.'); end
if ~(opt.zeros >= 0 && opt.zeros <= 8 && opt.zeros == round(opt.zeros)), error('ddSearch:zeros','The zero plies per block must be a whole number 0 to 8.'); end
if H.on, error('ddSearch:env','The DD search takes mechanical loads only: switch the hygrothermal environment off.'); end
end
