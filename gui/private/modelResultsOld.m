function r = modelResultsOld(m)
% MODELRESULTSOLD  the key numbers saved with a model file to prove reproducibility (old GUI collectResults): laminate Ex, Ey, Gxy, nuxy,
% h and the largest failure index of each criterion; plate max |w| and the largest failure index when a plate result exists.
% Module: gui (private)  |  used by: fileSave, fileOpen
r = struct('lam',[],'plate',[]); R = m.res.R; pr = m.res.plate;
if ~isempty(R), r.lam = struct('Ex',R.Ex,'Ey',R.Ey,'Gxy',R.Gxy,'nuxy',R.nuxy,'h',R.h,'maxFI',max(R.fail.FI,[],1)); end
if ~isempty(pr) && isfield(pr,'Res') && ~isempty(pr.Res) && ~isempty(pr.Rec), r.plate = struct('wmax',max(abs(pr.Res.w(:))),'FImax',max(pr.Rec.FImax)); end
end
