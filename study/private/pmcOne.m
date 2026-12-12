function y = pmcOne(P,M,L,H,F,rv,x,o)
% Module: study (private)  |  used by: plateMonteCarlo
% one sample through the plate: [max |w|, first-ply load factor, largest failure index, buckling factor, first frequency], NaN where
% not asked
[Mi,Li] = mcSampleModel(M,L,rv,x,false(1,numel(rv)));             % every material input, strengths included
s = 1; j = strcmp({rv.kind},'load'); if any(j), s = x(j); end
Ri = cltAnalyze(Mi,Li,zeros(6,1),0,H);
% shortcut: P.NM (hygrothermal resultants) stays that of the mean laminate; recompute it per sample when random moduli with H.on matter
Pi = pmcScale(P,s); Pi.ABD = Ri.ABD; Pi.As = shearStiffness(Ri,Li,o.kappa,plateSpan(P)); Pi.I = plateInertia(Ri,Li,Mi);
y = NaN(1,5);
if any(ismember({'w','fpf','fi'},o.out))
    Pi.analysis = 'static'; Res = o.solve(Pi); y(1) = max(abs(Res.w(:)));
    if any(ismember({'fpf','fi'},o.out))
        ff = plateFailureLoad(Res,plateRecover(Res,Ri,Li,F,Pi.NM),Ri,Li,F,Pi.NM); y(2) = ff.lambda; y(3) = ff.FIfull;
    end
end
if ismember('buckle',o.out), Pb = Pi; Pb.analysis = 'buckle'; Pb.stab = true; Pb.nmodes = 1; y(4) = o.solve(Pb).buck.lambda(1); end
if ismember('freq',o.out), Pm = Pi; Pm.analysis = 'modal'; Pm.nmodes = 1; y(5) = o.solve(Pm).modal.f(1); end
end
