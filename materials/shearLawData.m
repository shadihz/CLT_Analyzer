function [ro,src] = shearLawData(names)
% SHEARLAWDATA  Ramberg-Osgood shear law [K n] of materials with a measured in-plane shear curve (roadmap E3).
%   [ro,src] = shearLawData(names)   names: cell array of material names; ro: numel(names) x 2, [NaN NaN] where no curve is known.
%   Fits (least squares on the stress, initial modulus G12 of Table 1 fixed) to Soden, Hinton, Kaddour, Compos. Sci. Technol. 58 (1998)
%   1011-1022, Tables 4-7: AS4/3501-6, T300/BSL914C, E-glass/MY750, E-glass/LY556; data in validation/benchmarks/soden1998_shear.csv.
%   A name matches when it contains the key ('3501', '914', 'MY750', 'LY556').
% Module: materials (public)  |  used by: <GUI>, <validation>
key = {'3501','914','MY750','LY556'}; fit = [231.00 4.50; 135.19 7.00; 126.33 6.73; 129.12 6.53];
names = cellstr(names); ro = NaN(numel(names),2);
for i = 1:numel(names)
    k = find(cellfun(@(c) contains(names{i},c),key),1);
    if ~isempty(k), ro(i,:) = fit(k,:); end
end
src = 'Soden, Hinton, Kaddour 1998, Tables 4-7';
end
