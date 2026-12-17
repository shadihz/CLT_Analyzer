function [rows,ws] = v_EK(rows)
% EK. moments as loads, unsymmetric stacks and the real DD stack in the layup search (roadmap X34, plan docs/plans/X34.md):
%   ddSearch opt.real (the [+-Phi/+-Psi]_nT stack itself, B included, moments allowed, buckling with D* = D - B A^-1 B).
ws = struct(); M = libraryMaterial('T300/5208 carbon/epoxy'); F = defaultFail(4);
S = 100*[1 0 0; -1 0 0; 0 0 1; 1 .5 0; 1 0 .5; 0 .5 1; 0 1 0];                 % Minak slide 30 loads, 100 MPa average stress
rows = ek1(rows,M,F,S); rows = ek2(rows,M,F); rows = ek3(rows,M,F,S);
N = [100 0 0 20 0 0; 0 50 30 0 -10 5]';                                         % two load cases with moments (N/mm, N mm/mm)
rows = ek4(rows,M,F,N); rows = ek6(rows,M,F,N); rows = ek7(rows,M,F,N); rows = ek9(rows,M,F); rows = ek10(rows,M,F,N);
end

function rows = ek4(rows,M,F,N)
% EK4 stackSearch evaluator = cltAnalyze + failAll (4 single plies of 0, 45, -45, 90: all 256 stacks, the best 10 checked);
% EK5 symmetric 16-ply stacks of 0_2, +-45, 90_2 with moments: exhaustive search = brute force through cltAnalyze + failAll
O = stackSearch(M,1,[],N,F,struct('plies',4,'single',true)); e = 0;
for k = 1:size(O.designs,1), e = max(e,abs(O.R(k)/ekFpf(M,F,O.designs(k,:),N) - 1)); end
rows(end+1,:) = rec('EK4 stackSearch evaluator (full ABD, ply surfaces, stacked failCalc) = cltAnalyze + failAll, single-ply 4-ply stacks under Nx + Mx and Ny + Nxy + My + Mxy (max relative difference)',0,e,1e-10,'X34');
Os = stackSearch(M,1,[],N,F,struct('plies',16)); st = [0 0; 45 -45; 90 90]; [i1,i2,i3,i4] = ndgrid(1:3); v = zeros(81,1);
for k = 1:81, h = reshape(st([i1(k) i2(k) i3(k) i4(k)],:)',1,[]); v(k) = ekFpf(M,F,[h fliplr(h)],N); end
rows(end+1,:) = rec('EK5 stackSearch with moments, symmetric 16-ply stacks: the exhaustive optimum equals the best of all 81 by cltAnalyze + failAll (relative difference)',0, ...
    abs(Os.obj(1)/max(v) - 1) + ~Os.proven,1e-10,sprintf('X34; best %s, ratio %.4f',mat2str(Os.designs(1,:)),Os.obj(1)));
end

function rows = ek6(rows,M,F,N)
% EK6 single-ply stacks, 6 plies (4096): exhaustive optimum = brute force; the balanced optimum has as many -45 as +45, not better
O = stackSearch(M,1,[],N,F,struct('plies',6,'single',true)); Ob = stackSearch(M,1,[],N,F,struct('plies',6,'single',true,'balanced',true));
a = [0 45 -45 90]; c = (0:4095)'; G = zeros(4096,6); for j = 6:-1:1, G(:,j) = mod(c,4) + 1; c = floor(c/4); end
v = zeros(4096,1); for k = 1:4096, v(k) = ekFpf(M,F,a(G(k,:)),N); end
d = Ob.designs(1,:); ok = sum(d == 45) == sum(d == -45) && Ob.obj(1) <= O.obj(1);
rows(end+1,:) = rec('EK6 stackSearch single plies (6 plies, all 4096 stacks of 0, 45, -45, 90): exhaustive optimum = brute force; the balanced optimum is balanced and not above it (relative difference + 1 if not)',0, ...
    abs(O.obj(1)/max(v) - 1) + ~ok,1e-10,sprintf('X34; best %s %.4f, balanced %s %.4f',mat2str(O.designs(1,:)),O.obj(1),mat2str(d),Ob.obj(1)));
end

function rows = ek7(rows,M,F,N)
% EK7 the genetic algorithm reaches the proven optimum: single plies, 8 plies (65 536) and symmetric 24-ply stacks (729), every
% restart; EK8 12 single plies (16.8 million stacks, genetic only): at least the proven symmetric 12-ply optimum, 3 runs agree
c = {struct('plies',8,'single',true),struct('plies',24)}; e = 0; ag = zeros(1,2);
for k = 1:2
    x = stackSearch(M,1,[],N,F,c{k}); g = c{k}; g.exactMax = 0; y = stackSearch(M,1,[],N,F,g);
    e = max(e,abs(y.obj(1)/x.obj(1) - 1)); ag(k) = y.agree;
end
rows(end+1,:) = rec('EK7 stackSearch genetic algorithm = the exhaustive (proven) optimum: 8 single plies and symmetric 24-ply stacks, all 5 restarts (relative difference + restarts missing it)',0, ...
    e + sum(5 - ag),1e-10,sprintf('X34; restarts at the optimum %s of 5',mat2str(ag)));
s = stackSearch(M,1,[],N,F,struct('plies',12)); y = stackSearch(M,1,[],N,F,struct('plies',12,'single',true));
rows(end+1,:) = rec('EK8 stackSearch genetic algorithm, 12 single plies (16.8 million stacks): not below the proven symmetric 12-ply optimum (a subset), at least 3 restarts agree (1 = both)',1, ...
    double(y.obj(1) >= s.obj(1) - 1e-12 && y.agree >= 3),0,sprintf('X34; genetic %.4f (%d of %d runs agree, %d evaluations), symmetric proven %.4f; runs %s',y.obj(1),y.agree,numel(y.runs),y.evaluated,s.obj(1),mat2str(y.runs',5)));
end

function rows = ek9(rows,M,F)
% EK9 buckling with D* = D - B A^-1 B (Whitney 1987 ch. 5) against the FE plate (full ABD, B included) for antisymmetric
% [0/90]2T and [45/-45]2T square plates (200 mm, 1 mm) in uniaxial compression: within 10 % (an approximation, the coupling at
% the edges is not in D*)
q = {[0 90 0 90 0 90 0 90],[45 -45 45 -45 45 -45 45 -45]}; e = zeros(1,2); pl = struct('a',200,'b',200); N = [-1 0 0 0 0 0]';
for k = 1:2
    a = unique(q{k}); O = stackSearch(M,1,pl,N,F,struct('plies',8,'single',true,'angles',a,'objective','buckling','top',256));
    j = find(ismember(O.designs,q{k},'rows'),1); if isempty(j), e(k) = Inf; continue; end
    L = makeLaminate(M,1,q{k},0.125); R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv()); P = ssPlateInput(R,L,200,200,24,24);
    P.lines = [1 0 0 1 0 0; 2 0 0 -1 0 0]; P.analysis = 'buckle'; P.nmodes = 1; e(k) = O.lam(j)/plateSolve(P).buck.lambda(1) - 1;
end
rows(end+1,:) = rec('EK9 stackSearch buckling with D* = D - B A^-1 B against the FE plate with full coupling: antisymmetric [0/90]2T and [45/-45]2T squares within 10 % (max |relative difference|)',0, ...
    max(abs(e)),0.10,sprintf('Whitney 1987 ch. 5 (reduced bending stiffness); D* / FE - 1: %s %%',mat2str(round(1000*e)/10)));
end

function rows = ek10(rows,M,F,N)
% EK10 refusals
bad = {struct('plies',0),struct('plies',10),struct('objective','stiffness'),struct('objective','buckling')};
id = {'stackSearch:plies','stackSearch:plies','stackSearch:objective','stackSearch:plate'}; ok = 0;
for k = 1:4, try, stackSearch(M,1,[],N,F,bad{k}); catch e, ok = ok + strcmp(e.identifier,id{k}); end, end
rows(end+1,:) = rec('EK10 stackSearch refusals: plies 0, 10 symmetric (not a multiple of 4), the stiffness objective, buckling without a plate (count)',4,ok,0,'X34');
end

function r = ekFpf(M,F,ang,N)
L = makeLaminate(M,1,ang,0.125); r = Inf;
for j = 1:size(N,2), Fa = failAll(cltAnalyze(M,L,N(:,j),0,defaultEnv()),F); r = min(r,min(Fa.SR(:,F.crit))); end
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
