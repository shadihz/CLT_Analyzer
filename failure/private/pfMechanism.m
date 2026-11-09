function tf = pfMechanism(Mi,Lp,loads,H,state,C)
% Module: failure (private)  |  used by: progressiveFailure
% ultimate: every ply broken, or no fibre path left (softening the discounted plies by 10 makes the path more than 3 times softer)
Ms = Mi; c_ = state > 0; b_ = state == 2; Ms.E2(c_) = Mi.E2(c_)/10; Ms.G12(c_) = Mi.G12(c_)/10; Ms.E1(b_) = Mi.E1(b_)/10;
Rs = cltAnalyze(Ms,Lp,loads,0,H);
tf = all(state == 2) || (loads'*Rs.abd*loads)/C > 3;
end
