function m = modelExample(m,k)
% MODELEXAMPLE  model with example preset k of exampleLibrary: its materials are added to the project (kept if already there),
% its layers, loads and environment replace the model's (the old GUI's loadExample, without the controls).
% Module: gui (public)  |  used by: modelNew, guiShell (File > Load example), validation
exs = exampleLibrary(); e = exs{k}; n = numel(e.ang);
nms = e.mats; if ischar(nms), nms = repmat({nms},1,n); end
m = modelAddLibrary(m,unique(nms));
if numel(nms) ~= n, error('Example definition: material list length mismatch.'); end
tt = e.t; if isscalar(tt), tt = repmat(tt,1,n); end
m.layers = [nms(:) num2cell(e.ang(:)) num2cell(tt(:))];
m.loads = reshape(e.loads(1:6),6,1);
m.env.on = logical(e.env(1)); m.env.T = e.env(2); m.env.Tsf = e.env(3); m.env.Mc = e.env(4); m.env.degrade = logical(e.env(5));
end
