function [rows,ws] = v_EH(rows)
% EH. double-double search in the product (roadmap X33 stage A, plan docs/plans/X33.md): study/ddSearch (map of [+-Phi/+-Psi] or
%   [0_k/+-Phi/+-Psi], strength at one block, buckling, plies, Pareto front, continuous refinement), study/ddEquivalent,
%   study/firstPlyRatio. References: Minak DD slides 12 and 32, LamSearch DD v1.0 section 8 (as group EG).
ws = struct(); M = libraryMaterial('T300/5208 carbon/epoxy'); F = defaultFail(4);
S = 50*[1 0 0; -1 0 0; 0 0 1; 1 .5 0; 1 0 .5; 0 .5 1; 0 1 0];                 % slide 30 loads at 100 MPa on 4 plies (N/mm)
D = ddSearch(M,1,[],ehLoads(S),defaultEnv(),F,struct('step',2.5,'refine',false));
rows(end+1,:) = rec('EH1 ddSearch, seven loads of Minak slide 32 on a 2.5 deg grid: best DD [+-27.5/+-60], R4 2.074 (|R4 - 2.074|, 1 if the laminate differs)',0, ...
    abs(D.best.R - 2.074) + ~isequal(D.best.ang,[27.5 60]),5e-4,sprintf('Minak DD slide 32; ours [+-%g/+-%g] %.4f',D.best.ang,D.best.R));
N = lamSearchCases(); Ls = ddSearch(M,1,[],ehLoads(N),defaultEnv(),F,struct('step',1,'refine',true));
rows(end+1,:) = rec('EH2 ddSearch, LamSearch DD worked example (49 load cases, 1 deg grid): strongest DD [+-0/+-51], R4 0.6238 (|R4 - 0.6238|, 1 if the laminate differs)',0, ...
    abs(Ls.best.R - 0.6238) + ~isequal(Ls.best.ang,[0 51]),1e-4,sprintf('LamSearch DD v1.0 section 8 (0.624); ours [+-%g/+-%g] %.5f',Ls.best.ang,Ls.best.R));
pl = struct('a',500,'b',150); B = ddSearch(M,1,pl,ehLoads(N),defaultEnv(),F,struct('step',5,'sf',1.5,'buckleCases',1:5,'refine',false));
rows(end+1,:) = rec('EH3 ddSearch with buckling (500 x 150 mm, the five main cases, SF 1.5, 5 deg grid): thinnest DD [+-40/+-65], 24 plies (1 = both)',1, ...
    double(isequal(B.thin.ang,[40 65]) && B.thin.plies == 24),0,sprintf('LamSearch DD v1.0 section 8; ours [+-%g/+-%g] %d plies (%.2f)',B.thin.ang,B.thin.plies,B.thin.n));
rows = eh4(rows,M,F,N,Ls); rows = eh5(rows,B); rows = eh6(rows,M); rows = eh7(rows,M,F,S); rows = eh8(rows,M,F);
end

function rows = eh8(rows,M,F)
% EH8 paretoFront with ties, one comparison at a time. EH9 refinement on the Phi = Psi diagonal
% (tension Nx: the best DD is an angle ply [+-Phi/+-Phi]) and to step/100 (no neighbour 0.05 or 0.1 deg away is better)
f1 = paretoFront([1 1]',[2 1]'); f2 = paretoFront([2 1]',[1 1]'); f3 = paretoFront([2 2]',[1 1]');
rows(end+1,:) = rec('EH8 paretoFront with ties: (1,2) dominates (1,1) (equal R), (2,1) dominates (1,1) (equal L), equal points (2,1) (2,1) both stay (1 = all)',1, ...
    double(isequal(f1',1) && isequal(f2',1) && isequal(f3',[1 2])),0,'roadmap X33 (mutation lever)');
D = ddSearch(M,1,[],[100 0 0 0 0 0]',defaultEnv(),F,struct('step',5)); a = D.refined.ang; r = -Inf;
for dp = -0.1:0.05:0.1, for dq = -0.1:0.05:0.1, b = sort(max(a + [dp dq],0)); r = max(r,min(firstPlyRatio(M,1,[b(1) -b(1) b(2) -b(2)],[1 1 1 1]/4,[100 0 0 0 0 0]',F,0.5))); end, end
rows(end+1,:) = rec('EH9 ddSearch refinement, tension Nx (5 deg grid): the refined DD lies on the Phi = Psi diagonal and no neighbour at step/100 (0.05 deg) beats it (relative excess of the best neighbour, + 1 if off the diagonal)',0, ...
    max(0,r/D.refined.R - 1) + (abs(a(1) - a(2)) > 1e-9),1e-12,sprintf('refined [+-%.2f/+-%.2f] %.5f; grid best [+-%g/+-%g] %.5f',a,D.refined.R,D.best.ang,D.best.R));
end

function rows = eh4(rows,M,F,N,Ls)
% EH4 continuous refinement: not below the grid optimum, and equal to the best of a 0.1 deg grid around it
g = Ls.best.ang; [p,q] = meshgrid(g(1) + (-1:0.1:1),g(2) + (-1:0.1:1)); r = -Inf;
for k = 1:numel(p)
    a = min(sort(abs([p(k) q(k)])),90); r = max(r,min(firstPlyRatio(M,1,[a(1) -a(1) a(2) -a(2)],[1 1 1 1]/4,ehLoads(N),F,0.5)));
end
ok = Ls.refined.R >= Ls.best.R - 1e-12;
rows(end+1,:) = rec('EH4 ddSearch continuous refinement (LamSearch example): R4 not below the grid optimum and equal to the best of a 0.1 deg grid within +-1 deg (|difference|, 1 if below the grid)',0, ...
    abs(Ls.refined.R - r) + ~ok,1e-3,sprintf('refined [+-%.2f/+-%.2f] %.5f, 0.1 deg grid %.5f, 1 deg grid %.5f',Ls.refined.ang,Ls.refined.R,r,Ls.best.R));
end

function rows = eh5(rows,B)
% EH5 Pareto front of strength and buckling: no front point dominated by any map point; it holds the strongest and the stiffest DD
R = B.map(:,3); L = B.map(:,4); f = B.pareto; bad = 0;
for k = f(:)', bad = bad + any(R >= R(k) & L >= L(k) & (R > R(k) | L > L(k))); end
[~,iR] = max(R); [~,iL] = max(L); ok = ismember(iR,f) && ismember(iL,f);
rows(end+1,:) = rec('EH5 ddSearch Pareto front (strength R4, buckling lambda4): dominated front points + 1 if the strongest or the stiffest DD is missing',0,bad + ~ok,0,sprintf('%d front points of %d',numel(f),numel(R)));
end

function rows = eh6(rows,M)
% EH6 extended family [0_k/+-Phi/+-Psi]: Minak slide 12, "[0_2/+-0/+-60] matches exactly" the hard quad [0_5/+-45/90]
a = ddEquivalent(0.5,0.5,2); b = ddEquivalent(0.5,0.5,0); c = ddEquivalent(0.4,0.2,1);
e = norm(ehA(M,[0 c(1) -c(1) c(2) -c(2)],[1 1 1 1 1]/5) - ehA(M,[0 45 -45 90],[0.5 0.2 0.2 0.1]))/1e3;
ok = max(abs(a - [0 60])) < 1e-9 && isempty(b) && e < 1e-9;
rows(end+1,:) = rec('EH6 ddEquivalent extended family: [0_5/+-45/90] = [0_2/+-0/+-60] (Minak slide 12), no plain DD; 50/40/10 = [0/+-Phi/+-Psi] with equal A* (1 = all)',1,double(ok),0, ...
    sprintf('Minak DD slide 12; 50/40/10 -> [0/+-%.2f/+-%.2f]',c));
end

function rows = eh7(rows,M,F,S)
% EH7 refusals: moments in the loads (X34), grid step out of range, zeros out of range
L = ehLoads(S); L(4,1) = 5; bad = {{L,struct()},{ehLoads(S),struct('step',0)},{ehLoads(S),struct('step',30)},{ehLoads(S),struct('zeros',-1)}};
id = {'ddSearch:moments','ddSearch:step','ddSearch:step','ddSearch:zeros'}; ok = 0;
for k = 1:4
    try, ddSearch(M,1,[],bad{k}{1},defaultEnv(),F,bad{k}{2}); catch e, ok = ok + strcmp(e.identifier,id{k}); end
end
rows(end+1,:) = rec('EH7 ddSearch refusals: moments (X34), grid step 0 and 30 deg, negative zeros (count refused with the right id)',4,ok,0,'roadmap X33');
end

function L = ehLoads(N)
L = [N zeros(size(N,1),3)]';                                                   % 6 x K, one column per load case
end

function A = ehA(M,ang,fr)
R = cltAnalyze(M,makeLaminate(M,1,[ang fliplr(ang)],[fr fliplr(fr)]/2),zeros(6,1),0,defaultEnv()); A = R.A;
end
