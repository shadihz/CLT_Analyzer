function [rows,ws] = v_DG(rows)
% DG. design of experiments and response surfaces (roadmap X29, docs/plans/X29.md): design matrices, exact polynomial recovery, PRESS,
%   the closed-form interaction of a 0 degree ply, consistency with paramStudy, Montgomery 10th ed. Example 6.1 and Myers, Montgomery,
%   Anderson-Cook Table 6.3 (benchmarks/doe.source.txt), a smooth composite surface. Tolerances and seeds fixed before the first run.
m = matNames(); H = struct('on',false,'T',23,'Tsf',23,'Mc',0,'Tref',23,'degrade',false); M = libraryMaterial({m.T300});
D2 = doeDesign(3,'full2'); Y = [-1 -1 -1; 1 -1 -1; -1 1 -1; 1 1 -1; -1 -1 1; 1 -1 1; -1 1 1; 1 1 1];
Dc = doeDesign(3,'ccd',struct('alpha','rotatable','nc',2)); Db = doeDesign(3,'bbd',struct('nc',3)); D3 = doeDesign(2,'full3');
qx = @(X) [ones(size(X,1),1) X X(:,1).*X(:,2) X(:,1).*X(:,3) X(:,2).*X(:,3) X.^2]; Ci = inv(qx(Dc)'*qx(Dc));
P = [1 0 0; 0 1 0; 0 0 -1; 1 1 0; 1 1 1; -1 2 0.5]; P = 1.2*P./vecnorm(P,2,2); v = sum((qx(P)*Ci).*qx(P),2);
od = @(X) nnz(X'*X - diag(diag(X'*X)));
c1 = ~isequal(D2,Y) + (size(Dc,1) ~= 16) + (abs(max(Dc(:)) - 1.68179) > 1e-5) + od([ones(8,1) D2]) + od([ones(16,1) Dc]) + (size(Db,1) ~= 15) ...
    + ~all(sum(Db(1:12,:) == 0,2) == 1) + any(Db(13:15,:),'all') + (size(unique(D3,'rows'),1) ~= 9) + any(~ismember(D3,[-1 0 1]),'all');
nT = 'Statistics Toolbox not installed: its comparison SKIPPED';
if exist('ff2n','file') == 2 && exist('ccdesign','file') == 2 && exist('bbdesign','file') == 2
    c1 = c1 + ~isequal(sortrows(2*ff2n(3) - 1),sortrows(D2)) + (max(abs(sortrows(ccdesign(3,'type','circumscribed','center',2)) - sortrows(Dc)),[],'all') > 1e-12) ...
        + ~isequal(sortrows(bbdesign(3,'center',3)),sortrows(Db)); nT = 'equal to ff2n, ccdesign, bbdesign';
end
rows(end+1,:) = rec('DG1 design matrices: 2^3 in Yates order, rotatable CCD k = 3 (16 runs, alpha 1.68179), BBD k = 3 (15 runs, one zero per non-centre run), 3^2; orthogonal linear columns (count of differences + spread of the prediction variance on a sphere)',0, ...
    c1 + (max(v) - min(v))/max(v),1e-10,nT);
bt = [3 2 -1 0.5 1.5 -0.7 0.2 0.8 0 -0.4]'; f = @(X) qx(X)*bt;
Sc = rsFit(Dc,f(Dc),'quadratic'); Sb = rsFit(Db,f(Db),'quadratic'); Sf = rsFit(D2,f(D2),'interaction');
e2 = max([abs(Sc.b - bt); abs(Sb.b - bt); abs(Sf.b(2:7) - bt(2:7)); abs([Sc.R2 Sb.R2] - 1)']);
rows(end+1,:) = rec('DG2 exact recovery of a quadratic with interactions (ten terms) on the CCD and the BBD, the interaction model on 2^3 (largest coefficient error, R2 - 1)',0,e2,1e-10,strjoin(Sc.terms,' '));
rng(29); Dn = doeDesign(3,'ccd',struct('nc',3)); yn = f(Dn) + 0.3*randn(size(Dn,1),1); Sn = rsFit(Dn,yn,'quadratic'); X = Sn.X; e = zeros(size(yn));
for i = 1:numel(yn), k = true(size(yn)); k(i) = false; e(i) = yn(i) - X(i,:)*(X(k,:)\yn(k)); end
rows(end+1,:) = rec('DG3 predicted R2 from the hat matrix equals a leave-one-out refit loop (noisy CCD, seed 29) (difference)',0, ...
    abs(Sn.R2pred - (1 - sum(e.^2)/sum((yn - mean(yn)).^2))),1e-10,sprintf('R2pred %.6f',Sn.R2pred));
L1 = makeLaminate(M,1,0,1); F1 = defaultFail(1); Xt = M.Xt; ld = [1000;0;0;0;0;0];
fac = [struct('kind','mat','mat',1,'prop','Xt','comp',[],'plies',[],'lo',0.8*Xt,'hi',1.2*Xt) struct('kind','load','mat',[],'prop','','comp',1,'plies',[],'lo',800,'hi',1200)];
R4 = doeStudy(M,L1,ld,H,F1,fac,'full2',struct()); R4l = doeStudy(M,L1,ld,H,F1,fac,'full2',struct('log',true));
g = [0.8 1.2 0.8 1.2]*Xt./[800 800 1200 1200]; eT = [(g(2) + g(4) - g(1) - g(3))/2 (g(3) + g(4) - g(1) - g(2))/2 (g(1) + g(4) - g(2) - g(3))/2];
e4 = max(abs(R4.fit.effects(:)'./eT - 1)) + max(abs(R4l.fit.effects(:)' - [log(1.5) -log(1.5) 0]));
rows(end+1,:) = rec('DG4 0 deg ply (1 mm) under Nx, max stress: fpf = Xt h / Nx; 2^2 on Xt and Nx: effects A, B and the interaction AB from the closed-form corners; with opt.log the effects are ln 1.5, -ln 1.5, 0 (relative error + absolute log error)',0, ...
    e4,1e-9,sprintf('AB %.6g against %.6g',R4.fit.effects(3),eT(3)));
L5 = makeLaminate(M,1,[0 90 90 0],0.125); ld5 = [200;50;0;0;0;0]; tv = [0.1 0.15 0.2]; xv = [0.8 1 1.2]*Xt;
fac5 = [struct('kind','thick','mat',[],'prop','','comp',[],'plies',[2 3],'lo',0.1,'hi',0.2) fac(1)]; R5 = doeStudy(M,L5,ld5,H,F1,fac5,'full3',struct()); c5 = 0;
for j = 1:3
    Lj = L5; Lj.t([2 3]) = tv(j); Tj = paramStudy(M,Lj,ld5,H,F1,struct('kind','mat','mat',1,'prop','Xt'),xv);
    c5 = c5 + ~isequaln(R5.out(j:3:9,:),Tj{:,2:8});                 % full3: the first factor changes fastest
end
rows(end+1,:) = rec('DG5 [0/90]s, 3^2 on the 90 ply thickness and Xt: every run equals paramStudy over Xt on the laminate with that thickness set by hand (isequaln; count of differing thicknesses)',0,c5,0,'');
yM = [550 669 633 642 1037 749 1075 729 604 650 601 635 1052 868 1063 860]'; SM = rsFit([D2; D2],yM,'full');
e6 = max(abs(SM.effects(:)' - [-101.625 7.375 306.125 -24.875 -153.625 -2.125 5.625])) + max(abs([SM.R2 SM.R2adj SM.R2pred] - [0.9661 0.9364 0.8644]))/5e-5*1e-9 ...
    + any(isnan([SM.effects(:)' SM.R2 SM.R2adj SM.R2pred]));      % max skips NaN (found by the mutation lever)
rows(end+1,:) = rec('DG6 Montgomery 10th ed. Example 6.1 (plasma etch, 2^3, two replicates): effects of Table 6.5 (1e-9) and R2, R2adj, R2pred of Table 6.7 within 5e-5 (largest effect error + R2 error scaled so that 5e-5 counts 1e-9; 1 for a NaN, added after the mutation lever)',0, ...
    e6,1e-9,sprintf('%s; R2 %.4f %.4f %.4f',mat2str(SM.effects(:)',6),SM.R2,SM.R2adj,SM.R2pred));
Dm = [-1 -1; 1 -1; -1 1; 1 1; -1 0; 1 0; 0 -1; 0 1; 0 0; 0 0; 0 0]; ym = [52.3 5.3 46.7 44.2 58.5 33.5 32.8 49.2 49.3 50.2 51.6]'; Sm = rsFit(Dm,ym,'quadratic');
e7 = max([abs(Sm.b' - [50.27 -12.42 8.28 11.13 -4.11 -9.11])./[0.01 0.006*ones(1,5)] abs([Sm.R2 Sm.R2adj Sm.R2pred] - [0.9987 0.9973 0.9970])/5e-5]) ...
    + 2*any(isnan([Sm.b' Sm.R2 Sm.R2adj Sm.R2pred]));             % max skips NaN (found by the mutation lever)
rows(end+1,:) = rec('DG9 Myers, Montgomery, Anderson-Cook Table 6.3 (face-centred CCD k = 2, three centre runs): coefficients within 0.006, R2 0.9987, R2adj 0.9973, R2pred 0.9970 within 5e-5 (restated: printed R2adj 0.9873 contradicts its ANOVA; the intercept within 0.01, printed 50.27, least squares of the printed data 50.263; errors first summed, now the largest) (largest error / allowance)',0, ...
    e7,1,sprintf('b %s; R2 %.4f %.4f %.4f',mat2str(Sm.b',5),Sm.R2,Sm.R2adj,Sm.R2pred));
ok = 0; L7 = makeLaminate(M,1,[0 90 90 0],0.125);
ok = ok + isErr(@() rsFit(doeDesign(2,'full2'),(1:4)','quadratic'),'rsFit:rank') + isErr(@() doeDesign(2,'foo'),'doeDesign:type') + isErr(@() doeDesign(1,'full2'),'doeDesign:k');
ok = ok + isErr(@() doeStudy(M,L1,ld,H,F1,fac([1 1]),'full2',struct()),'doeStudy:factors');
fb = fac; fb(2).lo = 1200; ok = ok + isErr(@() doeStudy(M,L1,ld,H,F1,fb,'full2',struct()),'doeStudy:factors');
ft = [fac5(1) fac(2)]; ft(1).lo = 0.02; ok = ok + isErr(@() doeStudy(M,L7,ld5,H,F1,ft,'ccd',struct('alpha','rotatable')),'doeStudy:range');
ok = ok + isErr(@() doeStudy(M,L1,ld,H,F1,fac,'full2',struct('out','xyz')),'doeStudy:out');
rows(end+1,:) = rec('DG7 refused: fewer runs than model terms, unknown design, one factor, the same factor twice, lo >= hi, a rotatable axial point at a negative thickness, unknown output (count)',7,ok,0,'');
L8 = makeLaminate(M,1,[0 45 -45 90 90 -45 45 0],0.125); ld8 = [200;0;100;0;0;0]; F4 = defaultFail(4);
pa = struct('kind','angle','mat',[],'prop','','comp',[],'plies',[2 3 6 7],'lo',30,'hi',60); pt = struct('kind','thick','mat',[],'prop','','comp',[],'plies',[4 5],'lo',0.1,'hi',0.2);
R8 = doeStudy(M,L8,ld8,H,F4,[pa pt],'ccd',struct('alpha','rotatable','nc',1)); rng(29); U = 2*rand(20,2) - 1; e8 = 0;
for i = 1:20
    Li = L8; Li.t([4 5]) = 0.15 + 0.05*U(i,2); Ti = paramStudy(M,Li,ld8,H,F4,struct('kind','angle','plies',[2 3 6 7]),45 + 15*U(i,1));
    e8 = max(e8,abs(R8.fit.predict(U(i,:))/Ti.fpf - 1));
end
rows(end+1,:) = rec('DG8 [0/+-45/90]s T300/5208, Tsai-Wu, Nx = 200, Nxy = 100: the quadratic surface of fpf over the +-45 angle (30-60) and the 90 ply thickness (0.1-0.2) on the rotatable CCD predicts 20 random points within 5 % and R2pred > 0.95 (largest relative error; 1 if R2pred is lower)',0, ...
    max(e8,double(R8.fit.R2pred <= 0.95)),0.05,sprintf('R2pred %.4f',R8.fit.R2pred));
Dk = doeDesign(2,'ccd'); a = Dk(:,1) - 0.3; c = Dk(:,2) + 0.2; Sx = rsFit(Dk,-a.^2 - c.^2 - 0.5*a.*c,'quadratic'); Sr = rsFit(Dk,Dk(:,1).^2 + Dk(:,2),'quadratic');
S0 = rsFit(Dk,7*ones(size(Dk,1),1),'quadratic'); Ss = rsFit(Dk,Dk(:,1).^2 - Dk(:,2).^2,'quadratic');
e10 = max(abs(Sx.xs - [0.3 -0.2])) + ~strcmp(Sx.kind,'maximum') + ~(strcmp(Sr.kind,'none') && all(isnan(Sr.xs))) + ~all(isnan([S0.R2 S0.R2adj S0.R2pred])) + ~strcmp(Ss.kind,'saddle');
rows(end+1,:) = rec('DG10 stationary point of -a^2 - c^2 - a c / 2 (a = A - 0.3, c = B + 0.2) at (0.3, -0.2), a maximum; A^2 - B^2 a saddle; none on a ridge (A^2 + B); a constant response gives NaN R2 (added after the GUI check showed -Inf for an output the factors do not change; the a c term and the saddle after the mutation lever) (error + count)',0, ...
    e10,1e-12,sprintf('%s at %s',Sx.kind,mat2str(Sx.xs,6)));
S4 = rsFit(doeDesign(2,'full2'),[1;3;2;7],'interaction'); D6 = doeDesign(6,'ccd'); D5 = doeDesign(5,'bbd'); Da = doeDesign(2,'ccd',struct('alpha',1.5));
fn = rmfield(fac,'lo'); fp = fac5; fp(1).plies = [2 99];
c11 = ~isnan(S4.R2adj) + (size(D6,1) ~= 77) + (size(D5,1) ~= 41) + (max(Da(:)) ~= 1.5) + ~isequal(Sc.terms,{'Intercept','A','B','C','AB','AC','BC','A^2','B^2','C^2'}) ...
    + ~isequal(R5.runs.Properties.VariableNames(1:3),{'A','B','Ex'}) ...
    + ~isErr(@() doeDesign(2.5,'full2'),'doeDesign:k') + ~isErr(@() doeDesign(7,'ccd'),'doeDesign:k') + ~isErr(@() doeDesign(2,'bbd'),'doeDesign:k') ...
    + ~isErr(@() doeDesign(2,'ccd',struct('alpha',0)),'doeDesign:alpha') + ~isErr(@() doeStudy(M,L1,ld,H,F1,fn,'full2',struct()),'doeStudy:factors') ...
    + ~isErr(@() doeStudy(M,L5,ld5,H,F1,fp,'full2',struct()),'paramStudy:par');
rows(end+1,:) = rec('DG11 edges (added after the mutation lever): R2adj NaN without a residual degree of freedom, CCD k = 6 (77 runs), BBD k = 5 (41 runs), a numeric alpha, term names, run-table names; refused: k = 2.5, CCD k = 7, BBD k = 2, alpha 0, a factor without lo, ply 99 (count of failures)',0,c11,0,'');
ws = struct();
end
