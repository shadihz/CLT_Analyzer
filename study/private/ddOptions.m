function opt = ddOptions(opt,loads,H)
% Module: study (private)  |  used by: ddSearch
% defaults and refusals of ddSearch
d = struct('step',1,'zeros',0,'t',0.125,'sf',1,'buckleCases',1:size(loads,2),'mn',6,'refine',true);
for f = fieldnames(d)', if ~isfield(opt,f{1}), opt.(f{1}) = d.(f{1}); end, end
if any(any(loads(4:6,:))), error('ddSearch:moments','Bending moments are not part of the DD search (homogenized in-plane strength; roadmap X34).'); end
if ~(opt.step > 0 && opt.step <= 15), error('ddSearch:step','The grid step must be above 0 and at most 15 deg.'); end
if ~(opt.zeros >= 0 && opt.zeros <= 8 && opt.zeros == round(opt.zeros)), error('ddSearch:zeros','The zero plies per block must be a whole number 0 to 8.'); end
if H.on, error('ddSearch:env','The DD search takes mechanical loads only: switch the hygrothermal environment off.'); end
end
