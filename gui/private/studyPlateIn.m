function P = studyPlateIn(m)
% STUDYPLATEIN  the input of the solved plate as a static analysis, for the plate studies (old GUI S.Pin); refused before a plate
% solve (the plate result is dropped at every plate or laminate change, so it belongs to the current inputs).
% Module: gui (private)  |  used by: studyPlateMC, studyRel
pr = m.res.plate;
if isempty(pr) || ~isfield(pr,'P') || isempty(pr.P), error('solve the plate first (Analysis > Plate).'); end
P = pr.P; P.analysis = 'static';
end
