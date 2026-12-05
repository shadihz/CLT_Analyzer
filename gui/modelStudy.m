function r = modelStudy(m)
% MODELSTUDY  the study of m.study on the analysed model (pure; plan W2b S5, old GUI runStudy / studyDispatch): r.kind, r.T (table for
% Export CSV), r.data and r.colN (the shown table), r.msg (status line), r.plot (what the drawing needs). Errors carry the reason.
% Module: gui (public)  |  used by: studyRun, validation
s = m.study; L = studyLists();
if strcmp(s.kind,'Basis values (batches, environments)'), r = studyPooled(s);
elseif strcmp(s.kind,'Basis values from test data'), r = studyBasis(s);
else
    if isempty(m.res.R), error('run the laminate analysis first (step 1).'); end
    opt = struct(); opt.ro = shearLaws(m,m.res.M); oName = L.outs{1}{strcmp(L.outs{2},s.out)};
    switch s.kind
        case 'Parameter sweep',             r = studySweep(m,opt,oName);
        case 'Sensitivity (one at a time)', r = studySens(m,opt,oName);
        otherwise
            if ~startsWith(s.kind,'Design of experiments'), error('%s comes in slice S5b.',s.kind); end
            r = studyDoe(m,opt,oName);
    end
end
r.kind = s.kind;
end
