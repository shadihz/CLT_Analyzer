function v = loScore(objective,lb,lfv,si)
% Module: study (private)  |  used by: layupOptimise, loCountBounds, loEvaluate
% objective value from the buckling factor lb, failure factor lfv and stiffness index si
switch objective
    case 'buckling', v = lb;
    case 'failure', v = lfv;
    case 'stiffness', v = si; if lb < 1 || lfv < 1, v = -Inf; end             % stiffest design that neither fails nor buckles
    otherwise, v = min(lb,lfv);
end
end
