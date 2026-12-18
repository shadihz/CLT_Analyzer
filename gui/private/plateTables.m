function f = plateTables(tag)
% PLATETABLES  the m.plate field of a plate table (Tag); with no argument the list {tag, field}.
% Module: gui (private)  |  used by: plateTableEdit, plateView, plateAction
T = {'v3PlCons','constraints';'v3PlCuts','cutouts';'v3PlPts','pointLoads';'v3PlDist','distLoads';'v3PlOutline','outline';'v3PlZones','zones';'v3PlMass','masses'};
if nargin == 0, f = T; else, f = T{strcmp(T(:,1),tag),2}; end
end
