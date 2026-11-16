function P = pmcScale(P,s)
% Module: study (private)  |  used by: pmcOne, pmcFast
% all mechanical loads of a plate input times s: pressure, in-plane patches, edge line loads, point loads (P.NM unchanged)
P.press(:,1) = s*P.press(:,1);
if isfield(P,'ipatch'), P.ipatch(:,1:2) = s*P.ipatch(:,1:2); end
if isfield(P,'lines'), P.lines(:,4:6) = s*P.lines(:,4:6); end
if isfield(P,'pts'), P.pts(:,3:7) = s*P.pts(:,3:7); end
end
