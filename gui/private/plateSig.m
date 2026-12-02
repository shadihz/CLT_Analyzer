function sg = plateSig(m,P)
% PLATESIG  what a plate result depends on in the laminate: ABD, hygrothermal resultants, transverse-shear stiffness and the shear
% laws of option 7 (NaN as -1, 0 when off); a result is kept after a laminate change only when this is unchanged (old GUI
% Res.sig / plateSignature).
% Module: gui (private)  |  used by: plateStatic, plateEigen, plateKeep
s = shearLaws(m,m.res.M); if isempty(s), s = 0; end
s = s(:); s(isnan(s)) = -1;
sg = [P.ABD(:); P.NM(:); P.As(:); s];
end
