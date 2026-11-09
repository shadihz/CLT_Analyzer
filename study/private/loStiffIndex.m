function si = loStiffIndex(ev,th)
% Module: study (private)  |  used by: loCountBounds, loEvaluate
% stiffness index: strain energy of the smeared quasi-isotropic laminate of the same thickness / this one, min over the load sets
t = ev.t; hT = numel(th)*t; Rl = cltAnalyze(ev.M,makeLaminate(ev.M,ev.mat*ones(1,numel(th)),th,t),zeros(6,1),0,ev.H);
Rq = cltAnalyze(ev.M,makeLaminate(ev.M,ev.mat*ones(1,4),[0 45 -45 90],hT/4),zeros(6,1),0,ev.H); si = Inf;
for s2 = 1:size(ev.loads,2)
    Nv = ev.loads(1:3,s2); if ~any(Nv), continue; end
    si = min(si,(Nv'*(Rq.A\Nv))/(Nv'*(Rl.A\Nv)));                              % U = N' inv(A) N / 2 (symmetric laminate, in-plane loads)
end
end
