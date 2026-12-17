function [rows,ws] = v_EJ(rows)
% EJ. layup optimisation re-ranked on the FE plate model (roadmap X32b, plan docs/plans/X32b.md): the closed-form search keeps K + 1
%   designs, the best K are solved on the plate of Analysis > Plate (its supports, cutouts, laminate zones and mesh) with the
%   laminate loads as uniform edge loads (gui/modelLayupFE), and re-ranked (study/feRerank); r.fe of modelLayupOpt.
ws = struct();
rows = ej1(rows); rows = ej2(rows); rows = ej3(rows); rows = ej4(rows); rows = ej5(rows); rows = ej6(rows);
end

function rows = ej6(rows)
% EJ6 feRerank with a stand-in evaluator: order and rank, the next closed-form value and the bound (also when the FE best equals it),
% the objective chosen, K larger than the candidates, refusals
s = {1,2,3,4}; v = [1 5; 3 2; 2 2; 4 4]; f = @(x) v(x,:);
R1 = feRerank(s,3,f,'buckling',[9 8 7 6]); R2 = feRerank(s,4,f,'failure',[5 4 3 2]); R3 = feRerank(s,2,f,'both',[3 2 1.5]);
R4 = feRerank(s,9,f,'both',[1 1 1 1]); R5 = feRerank(s,2,f,'both',[3 2 2]);
ok = isequal(R1.order(:)',[2 3 1]) && isequal(R1.rank(:)',[3 1 2]) && R1.cfNext == 6 && ~R1.bounded && R2.order(1) == 1 && isnan(R2.cfNext) ...
    && ~R2.bounded && isequal(R3.obj(:)',[1 2]) && R3.bounded && isequal(R3.fe,v(1:2,:)) && numel(R4.obj) == 4 && R5.bounded;
e = 0; try, feRerank(s,0,f,'both',1); catch x, e = e + strcmp(x.identifier,'feRerank:K'); end
try, feRerank(s,1.5,f,'both',1); catch x, e = e + strcmp(x.identifier,'feRerank:K'); end
try, feRerank(s,1,f,'stiffness',1); catch x, e = e + strcmp(x.identifier,'feRerank:objective'); end
rows(end+1,:) = rec('EJ6 feRerank: order, rank, next closed-form value and bound (also at equality), objectives, K above the candidates, three refusals (1 = all)',1,double(ok && e == 3),0,'roadmap X32b (mutation lever)');
end

function rows = ej1(rows)
% EJ1 [+-45] square in shear, simply supported, no hole (40 x 40 mesh, classical shear): the antisymmetric [(45/-45)8] of X32a's
% measurement within 1.5 % of the closed form (Galerkin, D16 = D26 = 0), the symmetric [(+-45)4]s of the optimiser's design space
% more than 10 % below it (its D16, D26 are large); converged (64 x 64: 0.2266 and 0.1986 against Galerkin 0.2283)
m = ejModel(500,500,{},[0 0 100]); m.plate.ny = 40; s = repmat([45 -45],1,4); M = libraryMaterial('T300/5208 carbon/epoxy');
R = cltAnalyze(M,makeLaminate(M,1,[s fliplr(s)],0.125),zeros(6,1),0,defaultEnv()); g = galerkinBuckling([R.D(1,1) R.D(1,2)+2*R.D(3,3) R.D(2,2)],500,500,[0 0 100],20);
fa = modelLayupFE(m,repmat([45 -45],1,8)); fs = modelLayupFE(m,[s fliplr(s)]); da = fa(1)/g - 1; ds = fs(1)/g - 1;
rows(end+1,:) = rec('EJ1 FE against the closed form in shear (500 mm square, SS): antisymmetric [(45/-45)8] within 1.5 % (X32a), symmetric [(+-45)4]s more than 10 % below (D16, D26) (1 if either fails)',0, ...
    double(~(abs(da) < 0.015 && ds < -0.10)),0,sprintf('finding of plan X32b: Galerkin %.4g, FE antisymmetric %.4g (%.1f %%), symmetric %.4g (%.1f %%)',g,fa(1),100*da,fs(1),100*ds));
end

function rows = ej2(rows)
% EJ2 two stages = brute force: all 81 symmetric 16-ply stacks of 0_2, +-45, 90_2 on a 500 x 300 plate with a central hole (r 50)
% under Nx = -100, Nxy = 50 N/mm: with K = 81 the re-ranked best equals the FE best of all 81; the note gives the closed-form rank
% of the FE optimum (the K needed) and what K = 10 finds
m = ejModel(500,300,{true,'Circle',250,150,50,0},[-100 0 50]); m.lo.obj = 'buckling'; m.lo.plies = '16'; m.lo.contig = 0; r10 = modelLayupOpt(m);   % rules off: the search and the brute force see the same 81 designs
m.lo.feK = 81; r = modelLayupOpt(m); st = [0 0; 45 -45; 90 90]; [i1,i2,i3,i4] = ndgrid(1:3); v = zeros(81,1);
for k = 1:81, h = reshape(st([i1(k) i2(k) i3(k) i4(k)],:)',1,[]); f = modelLayupFE(m,[h fliplr(h)]); v(k) = f(1); end
rows(end+1,:) = rec('EJ2 FE re-ranking of all designs (K = 81) with a central hole: its best equals the FE optimum of all 81 symmetric 16-ply stacks of 0_2, +-45, 90_2 (relative difference)',0, ...
    abs(max(r.fe.obj)/max(v) - 1),1e-12,sprintf('finding of plan X32b: the FE optimum %.4g is closed-form rank %d (K needed); K = 10 finds %.4g (%.1f %% lower)', ...
    max(v),r.fe.order(1),max(r10.fe.obj),100*(max(r10.fe.obj)/max(v) - 1)));
end

function rows = ej3(rows)
% EJ3 clamped plate: no closed-form bound; each FE value equals modelLayupFE of the same layup; the simply supported plate without
% hole gets the bound check
m = ejModel(400,250,{},[-80 -20 0]);
for k = 1:size(m.plate.constraints,1), m.plate.constraints{k,2} = 'Clamped'; m.plate.constraints(k,8:12) = num2cell(logical(typeFlags('Clamped','p'))); end
m.lo.obj = 'buckling'; m.lo.plies = '16'; r = modelLayupOpt(m); k = r.fe.order(1); f = modelLayupFE(m,r.full(k,:));
s = ejModel(400,250,{},[-80 -20 0]); s.lo.obj = 'buckling'; s.lo.plies = '16'; s = modelLayupOpt(s);
rows(end+1,:) = rec('EJ3 FE re-ranking on a clamped plate: FE value = modelLayupFE of the same layup, no bound; the simply supported plate without hole gets the bound check (relative difference + flags)',0, ...
    abs(r.fe.fe(k,1)/f(1) - 1) + r.fe.boundable + ~s.fe.boundable,1e-10,sprintf('clamped: FE best is closed-form rank %d (FE %.4g, closed form %.4g)',k,r.fe.fe(k,1),r.fe.cf(k)));
end

function rows = ej4(rows)
% EJ4 double-double candidates (strongest, homogenized closed form) with a central hole: FE first-ply factors below the closed form
m = ejModel(500,300,{true,'Circle',250,150,40,0},[-200 -50 30]); m.lo.obj = 'ddStrength'; r = modelLayupOpt(m);
q = r.fe.fe(:,2)./r.fe.cf;
rows(end+1,:) = rec('EJ4 FE re-ranking of double-double candidates with a central hole: every FE first-ply factor below the closed-form (homogenized, no hole) one (count not below)',0, ...
    sum(q >= 1),0,sprintf('FE / closed form %.3f to %.3f; FE best [+-%g/+-%g]',min(q),max(q),r.full(r.fe.order(1),[1 3])));
end

function rows = ej5(rows)
% EJ5 refusals: K < 1, the stiffness objective (not a load factor)
m = ejModel(300,200,{},[-50 0 0]); ok = 0; ids = {'feRerank:K','feRerank:objective'};
for c = 1:2
    mm = m; if c == 1, mm.lo.feK = 0; else, mm.lo.obj = 'stiffness'; end
    try, modelLayupOpt(mm); catch e, ok = ok + strcmp(e.identifier,ids{c}); end
end
rows(end+1,:) = rec('EJ5 FE re-ranking refusals: K < 1 and the stiffness objective (count refused with the right id)',2,ok,0,'roadmap X32b');
end

function m = ejModel(a,b,cut,N)
% GUI model: T300/5208 [0/90]s, the plate a x b simply supported (w only on the four edges), cutouts cut, laminate loads
% N = [Nx Ny Nxy] (N/mm), FE re-ranking on with K = 10
m = ddPlate([0 90 90 0],0.125,cut); m.plate.a = a; m.plate.b = b; m.plate.nx = 40; m.plate.ny = 24; m.plate.distLoads = cell(0,10);
C = @(ty,rg,xy,f) [{true,ty,rg} num2cell(xy) num2cell(logical(f))]; w = [0 0 1 0 0];
m.plate.constraints = [C('Pinned / soft SS (w only)','Left edge (x=0)',[0 0 0 b],w); C('Pinned / soft SS (w only)','Right edge (x=a)',[a 0 a b],w); ...
    C('Pinned / soft SS (w only)','Bottom edge (y=0)',[0 0 a 0],w); C('Pinned / soft SS (w only)','Top edge (y=b)',[0 b a b],w)];
if ~isempty(cut), m.plate.cutouts = {true,'Circle',a/2,b/2,cut{5},0}; end
m.loads = [N 0 0 0]'; m.lo.feOn = true; m.lo.feK = 10; m.lo.t = 0.125; m.lo.sf = 1;
end
