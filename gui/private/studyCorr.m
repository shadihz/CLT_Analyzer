function C = studyCorr(t,n)
% STUDYCORR  correlation matrix of the n random inputs from the text 'row row rho; ...' ([] = independent inputs; old GUI
% corrFromText). A wrong triple is an error; rho itself is checked by monteCarlo / reliability.
% Module: gui (private)  |  used by: studyMC, studyPlateMC, studyRel
C = []; if isempty(strtrim(t)), return; end
C = eye(n);
for p = strsplit(t,';')
    if isempty(strtrim(p{1})), continue; end
    v = str2double(strsplit(strtrim(p{1})));
    if numel(v) ~= 3 || any(isnan(v)) || any(v(1:2) ~= round(v(1:2)) | v(1:2) < 1 | v(1:2) > n) || v(1) == v(2)
        error('Wrong correlation pairs: write ''row row rho'' triples separated by ; (rows 1 to %d of the random input table).',n);
    end
    C(v(1),v(2)) = v(3); C(v(2),v(1)) = v(3);
end
end
