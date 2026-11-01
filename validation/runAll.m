function ok = runAll(withGui)
% RUNALL  one command for every check: runValidation, checkDependencies, runSmokeTest, runBenchmarks, runGuiTest. About 6 minutes.
%   ok = runAll        everything;  ok = runAll(false)  without the GUI test (no display). Prints one summary line per check and every failure; ok = all passed.
% Module: validation (public)
if nargin < 1, withGui = true; end
addpath(genpath(fileparts(fileparts(mfilename('fullpath')))));
ok = checkDependencies();
ok = report('runValidation',runValidation(false),'Test') && ok;
ok = report('runSmokeTest',runSmokeTest(),'Name') && ok;
ok = report('runBenchmarks',runBenchmarks(false),'id') && ok;
if withGui, ok = report('runGuiTest',runGuiTest(false),'Test') && ok; end
if ok, fprintf('\nALL CHECKS PASSED\n'); else, fprintf('\nSOME CHECKS FAILED\n'); end
end

function ok = report(name,tbl,label)
ok = all(tbl.Pass); fprintf('%-15s %d of %d\n',name,nnz(tbl.Pass),height(tbl));
bad = find(~tbl.Pass); for k = transpose(bad), fprintf('  FAIL %s\n',tbl.(label){k}); end
end
