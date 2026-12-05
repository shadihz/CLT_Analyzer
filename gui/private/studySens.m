function r = studySens(m,opt,oName,~)
% STUDYSENS  one-at-a-time sensitivity of result oName to every input (step delta %; old GUI stSensitivity): tornado data, table.
% Module: gui (private)  |  used by: modelStudy
s = m.study; e = m.res;
T = sensitivity(e.M,e.L,e.R.loads,e.H,e.F,s.delta/100,opt); [~,i] = sort(abs(T.(s.out)),'descend');
r = struct('T',T,'data',{[T.input num2cell(T{:,2:end})]},'colN',{T.Properties.VariableNames},'msg',sprintf('Study: sensitivity of %s to %d inputs.',oName,height(T)), ...
    'plot',struct('v',T.(s.out)(i),'lab',{T.input(i)},'oName',oName,'delta',s.delta));
end
