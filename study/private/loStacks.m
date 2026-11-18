function st = loStacks(opt)
% Module: study (private)  |  used by: loOptions
% balanced 2-ply stacks of the layup optimisation: opt.stacks, or from opt.angles (0_2, 90_2, +-theta); refuses an unbalanced stack
if ~isempty(opt.angles)
    ua = unique(abs(opt.angles(:)))'; opt.stacks = [ua' ua'.*(1 - 2*~ismember(ua,[0 90]))'];
end
st = opt.stacks; if size(st,2) ~= 2 || any(st(:,1) ~= -st(:,2) & ~(st(:,1) == st(:,2) & ismember(st(:,1),[0 90]))), error('layupOptimise:input','Each stack must be balanced: [0 0], [90 90] or [theta -theta].'); end
end
