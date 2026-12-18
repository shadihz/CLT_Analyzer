function results = runValidation(verbose,groups)
% RUNVALIDATION  benchmarks of the calculation modules against closed-form / textbook solutions (no GUI).
%   results = runValidation;        prints a PASS/FAIL table and returns it as a table (keep the output
%   variable, otherwise MATLAB prints the table a second time).
%   results = runValidation(verbose,groups)  only the named groups, e.g. {'BH'} or {'AT','BH'}: each group is a file
%   validation/private/v_<name>.m (shared helpers sit next to it); the values it takes from other groups come from
%   fixture(<name>), computed once (also when that group is not listed).
%   Run it after EVERY change of a module. Add your own rows (experimental or published data) in
%   validation/private/v_F.m ("F. your own data") - see validation/README_validation.md.
if nargin < 1, verbose = true; end
if nargin < 2 || isempty(groups), groups = {'A','B','C','C2','E','G','H','I','J','K','L','M','N','O','P','Q','R','S','T','U','V','W','X','Y','Z','AA','AB','AC','AD','AE','AF','AG','AH','AI','AJ','AK','AL','AM','AN','AO','AP','AQ','AR','AS','AT','AU','AV','AW','AX','AY','AZ','BA','BC','BD','BE','BF','BF8','BG','BH','BI','BJ','BK','BL','BM','BN','BO','BP','BQ','BR','BS','BT','BU','BV','BW','BX','BY','BZ','DA','DB','DD','DE','FV','DF','DG','DH','DI','DJ','DK','DL','DM','DN','DO','DP','DQ','DR','DS','DT','DU','DW','DX','DY','DZ','EA','EB','EC','ED','EE','EF','EG','EH','EI','EJ','EK','EL','EM','CS','DV','D','F'}; end
addpath(genpath(fileparts(fileparts(mfilename('fullpath')))));
fixture('reset'); rows = cell(0,7);
for g = cellstr(groups), [rows,ws] = feval(str2func(['v_' g{1}]),rows); fixture(g{1},ws); end
[rows,ev,rs] = v_DC(rows,nargin < 2 || isempty(groups));                % traceability columns (roadmap X69), always last
results = cell2table(rows,'VariableNames',{'Test','Expected','Got','Error','Tolerance','Pass','Note'});
results.Evidence = ev; results.Restated = rs;
if verbose
    fprintf('\n%-70s %12s %12s %9s %7s  %-20s %s\n','Test','Expected','Got','Error','Result','Evidence','Restated');
    for k = 1:size(rows,1)
        fprintf('%-70s %12.5g %12.5g %9.2e %7s  %-20s %d\n',rows{k,1},rows{k,2},rows{k,3},rows{k,4},ternary(rows{k,6},'PASS','FAIL'),ev{k},rs(k));
    end
    fprintf('\n%d of %d checks passed.\n',nnz([rows{:,6}]),size(rows,1));
end
end
