function n = adaptCount(n,nelF,eta,target,maxEl)
% Module: plate (private)  |  used by: plateMeshAdapt, adaptMeshQ
% new element counts per direction of a structured mesh: growth eta / target (error ~ size), 1.2 to 2 per direction; when the element
% count nelF(n) would pass maxEl, the counts are cut back to it (the caller sees no growth when the limit is already reached)
g = min(max(eta/target,1.2),2); n0 = n; n = ceil(n0*g);
if nelF(n) > maxEl, n = floor(n0*sqrt(maxEl/nelF(n0))); end
end
