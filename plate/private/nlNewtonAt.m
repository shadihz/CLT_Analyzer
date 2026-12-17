function [Ut,lt,ok] = nlNewtonAt(c,Uf,lt)
% Module: plate (private)  |  used by: nlLoadPath
% Newton at the load factor lt from Uf, with the outputs of an arc-length step (state, load factor, ok) for nlCritical (roadmap X102)
[Ut,ok] = nlNewton(c,Uf,lt);
end
