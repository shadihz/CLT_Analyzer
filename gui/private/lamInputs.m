function [Mt,Lt] = lamInputs(dm,dl)
% LAMINPUTS  material and layer structs (struct units) from the model's material table dm and layer table dl (old GUI readInputs).
% Module: gui (private)  |  used by: modelLaminate
if isempty(dm), error('Define at least one material.'); end
if isempty(dl), error('Define at least one layer.'); end
matSch = materialSchema(); col = @(j) cell2mat(dm(:,j));
Mt.name = dm(:,1);
if numel(unique(Mt.name)) ~= numel(Mt.name), error('Material names must be unique.'); end
for jS = 1:numel(matSch), Mt.(matSch(jS).prop) = col(jS + 1)*matSch(jS).toStruct; end   % table units -> struct units (materialSchema)
checkMatRanges(Mt);
n = size(dl,1);
Lt.mat = zeros(n,1);
Lt = layerMaterials(Lt,Mt,dl,n);
Lt.th = cell2mat(dl(:,2)); Lt.t = cell2mat(dl(:,3));
if numel(Lt.th) ~= n || numel(Lt.t) ~= n || any(~isfinite([Lt.th;Lt.t])) || any(Lt.t <= 0)
    error('Angles must be numeric and thicknesses positive.');
end
end
