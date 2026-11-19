function T = fcShearStrength(Me,mrow,nc)
% Module: failure (private)  |  used by: failCalc
% transverse shear strengths [R S13] per row when the stresses have nc = 5 columns (roadmap X77): tau23 against ILSS (as R), tau13
% against S; no columns for nc = 3 (plane stress)
T = zeros(numel(mrow),0);
if nc == 5, T = reshape([Me.ILSS(mrow) Me.S(mrow)],numel(mrow),2); end
end
