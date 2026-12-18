function P = deadInTrans(P,Fw)
% Module: plate (private)  |  used by: plateSolve, plateSolveQ
% the weight Fw (roadmap X105; zeros without gravity) handed to a transient analysis as its dead load P.trans.Fw
if isfield(P,'analysis') && strcmp(P.analysis,'transient'), P.trans.Fw = Fw; end
end
