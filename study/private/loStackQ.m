function Q = loStackQ(ev,st)
% Module: study (private)  |  used by: layupOptimise
% per unit bending weight: [Q11 Q12+2Q66 Q22] of each 2-ply stack (environment included)
t = ev.t; Q = zeros(size(st,1),3);
for c = 1:size(st,1), Rc = cltAnalyze(ev.M,makeLaminate(ev.M,[ev.mat ev.mat],st(c,:),t),zeros(6,1),0,ev.H); Q(c,:) = 12/(2*t)^3*[Rc.D(1,1) Rc.D(1,2) + 2*Rc.D(3,3) Rc.D(2,2)]; end
end
