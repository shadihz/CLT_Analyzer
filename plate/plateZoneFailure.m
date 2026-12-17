function ff = plateZoneFailure(Res,M,Ls,F)
% PLATEZONEFAILURE  first-ply load factor of every element of a plate with laminate zones (roadmap X33 stage B, ply drops):
%   ff = plateZoneFailure(Res,M,Ls,F)  Res of plateSolve with P.zones (Res.zone: zone id and resultants per element); Ls: cell of
%   laminate structs (makeLaminate), Ls{1} the plate's laminate and Ls{k+1} zone k's; F failure settings (criterion F.crit 1-5).
%   Element-centroid resultants with the element's own laminate (resultantRatio); the ply recovery (plateRecover) takes one
%   laminate and does not apply to zoned plates.
% Module: plate (public)  |  used by: <GUI>, validation
if ~isfield(Res,'zone'), error('plateZoneFailure:zones','The plate result has no laminate zones.'); end
z = Res.zone; ff = nan(numel(z.id),1);
for k = unique(z.id)'
    e = z.id == k; ff(e) = resultantRatio(M,Ls{k+1},z.N(e,:),F);
end
end
