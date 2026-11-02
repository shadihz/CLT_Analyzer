function results = runGuiTest(verbose)
% RUNGUITEST  scripted test of the real GUI: table reading, solver dispatch and result text for the plate tab. Needs a display, so it is separate from runSmokeTest.
%   results = runGuiTest(verbose)  opens CLT_Laminate_Analyzer, drives its controls, closes only its own window. Table: Test, Pass, Detail.
% Module: validation (public)
if nargin < 1, verbose = true; end
old = findall(0,'Type','figure'); CLT_Laminate_Analyzer(); drawnow;
fig = setdiff(findall(0,'Type','figure'),old); assert(isscalar(fig),'runGuiTest: expected one new window.'); closer = onCleanup(@() delete(fig));
rows = cell(0,3);
rows(end+1,:) = check('G1 start-up analysis succeeds',startsWithLabel(fig,'Analysis OK'),'status label');
solve(fig); rows(end+1,:) = check('G2 plate without a cutout solves',startsWithLabel(fig,'Solved'),'standard mesh');
rows(end+1,:) = check('G2b plate report and status give the reliability advisory',hasText(fig,'HOW FAR TO TRUST THESE RESULTS') && startsWithLabel(fig,'Solved') && labelHas(fig,'NOT VALIDATED'),'advisory');
dd = findall(fig,'Type','uidropdown'); pre = dd(arrayfun(@(x) any(strcmp(x.Items,'V-notch at the left edge')),dd));
cbs = findall(fig,'Type','uicheckbox'); cbMap = cbs(arrayfun(@(x) contains(x.Text,'Exact mesh'),cbs));
pick(pre,5); setBox(cbMap,true); solve(fig);
rows(end+1,:) = check('G3 V-notch preset on the exact mesh solves',startsWithLabel(fig,'Solved') && hasText(fig,'with a V-notch'),'solver dispatch');
rows(end+1,:) = check('G4 mesh label follows the notch (768 elements on the default numbers)',startsWithLabel(fig,'Mapped mesh: 768 elements'),'label');
setBox(cbMap,false); solve(fig);
rows(end+1,:) = check('G5 V-notch on the standard mesh solves and is flagged',startsWithLabel(fig,'Solved') && hasText(fig,'V-notch root at'),'accuracy report');
pick(pre,3); setBox(cbMap,true); solve(fig);
rows(end+1,:) = check('G6 circular hole on the exact mesh solves',startsWithLabel(fig,'Solved') && hasText(fig,'with a circular hole'),'solver dispatch');
tbs = findall(fig,'Type','uitable'); tc = tbs(arrayfun(@(x) numel(x.ColumnName) == 6 && strcmp(x.ColumnName{2},'Shape'),tbs));
tc.Data = {true,'V-notch left',180,100,30,2}; solve(fig);
rows(end+1,:) = check('G7 deep notch with a chosen edge reaches the solver',startsWithLabel(fig,'Solved') && hasText(fig,'root at 180, 100'),'table reading');
tc.Data = {true,'V-notch left',180,100,60,2}; solve(fig);
rows(end+1,:) = check('G8 notch that does not fit shows the solver message',startsWithLabel(fig,'Warning: The notch mouth'),'error path');
ex = dd(arrayfun(@(x) any(startsWith(x.Items,'Load example')),dd)); ids = find(contains(ex.Items,'Sandwich |')); pick(ex,ex.ItemsData(ids(1))); tc.Data = cell(0,6); setBox(cbMap,false); solve(fig);
rows(end+1,:) = check('G9 sandwich example solves and reports the sandwich modes',startsWithLabel(fig,'Solved') && hasText(fig,'SANDWICH FAILURE MODES') && hasText(fig,'Face wrinkling'),'core material from the library');
pick(pre,3); setBox(cbMap,true); eds = findall(fig,'Type','uinumericeditfield'); e0 = eds(arrayfun(@(x) any(contains(string(x.Tooltip),'Unnotched laminate strength')),eds)); e0.Value = 500; e0.ValueChangedFcn(e0,[]); box2 = cbs(arrayfun(@(x) contains(x.Text,'equilibrium shear'),cbs)); setBox(box2,true); solve(fig);
rows(end+1,:) = check('G10 notched strength line and equilibrium shear option work',startsWithLabel(fig,'Solved') && hasText(fig,'NOTCHED STRENGTH along x'),'plate report');
results = cell2table(rows,'VariableNames',{'Test','Pass','Detail'});
if verbose
    for k = 1:size(rows,1), fprintf('%-75s %s\n',rows{k,1},ternary(rows{k,2},'PASS','FAIL')); end
    fprintf('%d of %d GUI checks passed.\n',nnz(results.Pass),height(results));
end
end

function row = check(name,ok,detail)
row = {name,logical(ok),detail};
end

function solve(fig)
bt = findall(fig,'Type','uibutton'); s = bt(strcmp({bt.Text},'SOLVE PLATE')); s.ButtonPushedFcn(s,[]); drawnow;
end

function pick(dd,value)
dd.Value = value; dd.ValueChangedFcn(dd,[]); drawnow;
end

function setBox(cb,value)
cb.Value = value; cb.ValueChangedFcn(cb,[]); drawnow;
end

function tf = startsWithLabel(fig,txt)
lb = findall(fig,'Type','uilabel'); tf = any(arrayfun(@(x) any(startsWith(string(x.Text),txt)),lb));
end

function tf = hasText(fig,txt)
ta = findall(fig,'Type','uitextarea'); tf = any(arrayfun(@(x) any(contains(string(x.Value),txt)),ta));
end

function tf = labelHas(fig,txt)
lb = findall(fig,'Type','uilabel'); tf = any(arrayfun(@(x) any(contains(string(x.Text),txt)),lb));
end
