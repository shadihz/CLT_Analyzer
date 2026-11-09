function ok = loOuterOk(stk,k,opt)
% Module: study (private)  |  used by: loStackRules
% outer45 rule: the outermost stack (k = 1) must be +-45
ok = ~(opt.outer45 && k == 1 && ~ismember(stk,[45 -45; -45 45],'rows'));
end
