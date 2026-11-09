function [it,isUD,notUD] = evPly(R,L)
% Module: failure (private)  |  used by: resultEvidence
% evidence rows for the ply criteria; isUD per ply (nominal E2: hot plies must not count as unidirectional; stiff-matrix glass has
% E1/E2 under 3), notUD = a face ply is metal, fabric or mat (cores are not plies)
Me = R.Me;
isUD = Me.E1(L.mat) > 1.5*Me.E2(L.mat)./R.H.factor(L.mat);
notUD = any(~isUD(Me.Ez(L.mat) == 0));
if notUD, it = {'NOT VALIDATED','Ply criteria on metal, fabric or mat plies (E1 <= 1.5 E2): every test was on unidirectional plies. A metal needs its own yield criterion.'};
else, it = {'TESTED','Ply criteria on single plies: 69 World-Wide Failure Exercise tests, Tsai-Wu mean error 4 to 18 percent, but up to 34 percent too high on single points; other criteria are worse (max stress up to 61 percent).'}; end
end
