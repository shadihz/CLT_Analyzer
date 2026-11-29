function ok = runAll(withGui)
% RUNALL  one command for every check: runValidation, checkDependencies, runSmokeTest, runBenchmarks, runGuiTest, runGuiTestV3. About 6 minutes.
%   ok = runAll        everything;  ok = runAll(false)  without the GUI test (no display). Prints one summary line per check and every failure; ok = all passed.
% Module: validation (public)
if nargin < 1, withGui = true; end
addpath(genpath(fileparts(fileparts(mfilename('fullpath')))));
ok = checkDependencies();
rv = runValidation(false); ok = report('runValidation',rv,'Test') && ok;
[ty,~,j] = unique(rv.Evidence); n = accumarray(j,1);                    % traceability (roadmap X69, row DC4)
fprintf('  evidence: %s; restated %d\n',strjoin(strcat(ty,{' '},string(n))',', '),nnz(rv.Restated == 1));
ok = report('runSmokeTest',runSmokeTest(),'Name') && ok;
ok = report('runBenchmarks',runBenchmarks(false),'id') && ok;
if withGui, ok = report('runGuiTest',runGuiTest(false),'Test') && ok; ok = report('runGuiTestV3',runGuiTestV3(false),'Test') && ok; end   % old GUI, new workflow GUI (plan W2b)
if ok, fprintf('\nALL CHECKS PASSED\n'); else, fprintf('\nSOME CHECKS FAILED\n'); end
end

function ok = report(name,tbl,label)
ok = all(tbl.Pass); fprintf('%-15s %d of %d\n',name,nnz(tbl.Pass),height(tbl));
bad = find(~tbl.Pass); for k = transpose(bad), fprintf('  FAIL %s\n',tbl.(label){k}); end
end
