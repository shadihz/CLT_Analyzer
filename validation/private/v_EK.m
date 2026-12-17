function [rows,ws] = v_EK(rows)
% EK. moments as loads, unsymmetric stacks and the real DD stack in the layup search (roadmap X34, plan docs/plans/X34.md):
%   ddSearch opt.real (the [+-Phi/+-Psi]_nT stack itself, B included, moments allowed, buckling with D* = D - B A^-1 B).
ws = struct(); M = libraryMaterial('T300/5208 carbon/epoxy'); F = defaultFail(4);
S = 100*[1 0 0; -1 0 0; 0 0 1; 1 .5 0; 1 0 .5; 0 .5 1; 0 1 0];                 % Minak slide 30 loads, 100 MPa average stress
rows = ek1(rows,M,F,S); rows = ek2(rows,M,F); rows = ek3(rows,M,F,S);
end

function rows = ek1(rows,M,F,S)
% EK1 ddSearch opt.real = 8 at [+-27.5/+-60]: the free 32-ply stack under the seven loads (4 mm) = EG16's 1.8045
D = ddSearch(M,1,[],ekL(S*4),defaultEnv(),F,struct('step',2.5,'real',8,'refine',false)); k = D.map(:,1) == 27.5 & D.map(:,2) == 60;
L = makeLaminate(M,1,repmat([27.5 -27.5 60 -60],1,8),0.125); r = min(resultantRatio(M,L,[S*4 zeros(7,3)],F));
rows(end+1,:) = rec('EK1 ddSearch real stack (opt.real = 8): [+-27.5/+-60]_8T under Minak''s seven loads gives the free-stack ratio of EG16, 13 % below the homogenized 2.074 (relative difference)',0, ...
    abs(D.map(k,3)/r - 1),1e-12,sprintf('X34; real %.4f (homogenized 2.074); best real stack [+-%g/+-%g]_8T %.4f',D.map(k,3),D.best.ang,D.best.R));
end

function rows = ek2(rows,M,F)
% EK2 moments with the real stack: a map point = cltAnalyze + failAll of the same stack (Nx 200, Mx 50 N mm/mm; Nxy 100, My -30)
N = [200 0 0 50 0 0; 0 0 100 0 -30 0]'; D = ddSearch(M,1,[],N,defaultEnv(),F,struct('step',15,'real',4,'refine',false));
k = find(D.map(:,1) == 30 & D.map(:,2) == 75); L = makeLaminate(M,1,repmat([30 -30 75 -75],1,4),0.125); r = Inf;
for j = 1:2, Fa = failAll(cltAnalyze(M,L,N(:,j),0,defaultEnv()),F); r = min(r,min(Fa.SR(:,4))); end
rows(end+1,:) = rec('EK2 ddSearch real stack with moments ([+-30/+-75]_4T, Nx + Mx and Nxy + My): the map value equals cltAnalyze + failAll of the stack (relative difference)',0, ...
    abs(D.map(k,3)/r - 1),1e-10,'X34');
end

function rows = ek3(rows,M,F,S)
% EK3 'auto' plies (SF 1.5): the real stack needs at least the homogenized blocks, more when thin, at most one block more when thick
f = [0.5 8]; nh = zeros(1,2); nr = nh;
for j = 1:2
    L = ekL(S*0.5*f(j)); h = ddSearch(M,1,[],L,defaultEnv(),F,struct('step',5,'sf',1.5,'refine',false));
    k = h.map(:,1) == 25 & h.map(:,2) == 60; nh(j) = 4*ceil(h.map(k,5)/4 - 1e-9);
    r = ddSearch(M,1,[],L,defaultEnv(),F,struct('step',5,'sf',1.5,'real','auto','refine',false)); nr(j) = r.map(k,5);
end
rows(end+1,:) = rec('EK3 ddSearch real = auto, [+-25/+-60], seven loads x 0.5 and x 8 (SF 1.5): real plies >= homogenized, more when thin, at most one block more when thick (1 = all)',1, ...
    double(all(nr >= nh) && nr(1) > nh(1) && nr(2) - nh(2) <= 4),0,sprintf('X34; plies homogenized %s, real %s',mat2str(nh),mat2str(nr)));
end

function L = ekL(N)
L = [N zeros(size(N,1),3)]';
end
