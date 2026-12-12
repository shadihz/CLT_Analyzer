function [vals,nl,note] = plvAnimPlan(pr,isMode,n)
% PLVANIMPLAN  frame values of the animation: mode factors, times (transient), load steps (large deflection) or a linear ramp;
% nl = the frames are stored states (old GUI animPlan); nl = 2: the frames are step numbers (arc-length path, X91).
% Module: gui (private)  |  used by: plvAnim
note = '';
if isMode
    Fr = plateAnimFrames(ternary(strcmp(pr.eig.kind,'modal'),'mode','grow'),n); vals = Fr.f; nl = false;
elseif isfield(pr.Res,'trans')
    vals = linspace(0,pr.Res.trans.ts(end),n); nl = true; note = sprintf(' (time 0 to %.3g s)',pr.Res.trans.ts(end));
elseif isfield(pr.Res,'nl') && isfield(pr.Res.nl,'Uhist')
    Fr = plateAnimFrames('steps',n,pr.Res.nl.lambda); vals = Fr.lam; nl = true;
    if isfield(pr.Res.nl,'path') && strcmp(pr.Res.nl.path,'arc')   % the load may fall on this path (X91): frames are steps
        vals = unique(round(linspace(0,pr.Res.nl.steps,n))); nl = 2; note = sprintf(' (arc-length path: steps 0 to %d)',pr.Res.nl.steps);
    end
else
    Fr = plateAnimFrames('grow',n); vals = Fr.f; nl = false;
    if isfield(pr.Res,'nl'), note = ' (no stored load steps in this result: linear ramp; solve again for the real steps)'; end
end
end
