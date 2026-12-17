function [info,bs,Ut,lt,prev,n] = nlCritical(c,info,bs,step,Uf,lam,Ut,lt,prev,n)
% Module: plate (private)  |  used by: nlBranch
% a critical point between the converged states (Uf, lam) and (Ut, lt), where the inertia of K changed (roadmap X102; Wriggers, Wagner,
% Miehe 1988): 10 bisections of the step fraction on the inertia (nlBracket); the critical state is the bracket end before the change
% (within 1 / 1024 of the step; interpolating the lowest eigenvalue mu changed nothing the tests see: mutation, X102). The eigenvector phi decides the type: bifurcation (2) when |phi' Ff| < 1e-2 |phi| |Ff| (group EF:
% bifurcations 3e-8 ... 1.6e-3, limit points 0.16 ... 0.89), else limit point (1). Row [lambda step type mu
% |phi' Ff| / (|phi| |Ff|)] in info.crit. With 'switch' a bifurcation starts the other branch (nlSwitch); n = inertia at (Ut, lt)
Sa = nlBracket(c,step,bs.neg,{Uf,lam},{Ut,lt});
[Uc,lc] = Sa{:}; [mu,phi,K] = nlLowest(c,Uc,lc); g = abs(phi'*c.Ff)/(norm(phi)*norm(c.Ff)); ty = 1 + (g < 1e-2);
info.crit(end+1,:) = [lc info.steps ty mu g];
if ty == 2 && isempty(info.phi), [~,~,info.phi] = c.res(phi,0); end   % full vector: the free part phi, prescribed part 0 at lambda 0
if ty == 2 && bs.mode == 2, [info,bs,Ut,lt,prev,n] = nlSwitch(c,info,bs,{Uc,lc,phi,K\c.Ff},Ut,lt,prev,n); end
end
