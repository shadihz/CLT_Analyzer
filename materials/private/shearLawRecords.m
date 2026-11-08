function R = shearLawRecords(R)
% Module: materials (private)  |  used by: importMaterialPDF
% Ramberg-Osgood shear law K12, n12 per material and environment through the 0.2 % offset (S02) and 5 % strain (S5) shear strengths
% (roadmap E8); S02 and S5 are then removed
[gq,~,iq] = unique(strcat({R.mat},'|',{R.env}),'stable');
for q = 1:numel(gq), R = [R shearLawOne(R(iq == q))]; end %#ok<AGROW>
R = R(~ismember({R.prop},{'S5','S02'}));
end
