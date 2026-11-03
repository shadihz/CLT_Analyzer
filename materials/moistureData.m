function [D,Mm,src] = moistureData(names,TK,RH)
% MOISTUREDATA  through-thickness diffusivity D [mm^2/s] and saturation moisture Mm [%] of materials with published data (roadmap E5).
%   [D,Mm,src] = moistureData(names,TK,RH)   names: cell array; TK temperature [K]; RH relative humidity [%] (humid air).
%   NaN where no data is known. Graphite T-300 / Fiberite 1034 (name contains '1034'), Shen and Springer, J. Compos. Mater. 10 (1976)
%   2-20: Mm = 0.00014 RH^2 (Eq. 10); D = D22 = 2.6e-7 at 350 K and 1.13e-7 at 333 K (Examples 1, 2), Arrhenius between them
%   (extrapolated outside 333-350 K; Fig. 3 of the paper is a plot only).
% Module: materials (public)  |  used by: <GUI>, <validation>
names = cellstr(names); D = NaN(numel(names),1); Mm = D;
Ea = log(2.6e-7/1.13e-7)/(1/333 - 1/350);                % activation temperature [K] through the two printed values
for i = 1:numel(names)
    if contains(names{i},'1034'), D(i) = 2.6e-7*exp(-Ea*(1/TK - 1/350)); Mm(i) = 0.00014*RH^2; end
end
src = 'Shen, Springer 1976';
end
