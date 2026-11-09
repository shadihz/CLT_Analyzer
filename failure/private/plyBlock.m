function blk = plyBlock(L,isUD)
% Module: failure (private)  |  used by: evNotch
% thickest block of adjacent plies with the same angle [mm]; 0 when no ply is unidirectional (fabric plies are not blocks)
ang = L.th; blk = 0; cur = L.t(1);
for k = 2:numel(L.t)
    if ang(k) == ang(k-1), cur = cur + L.t(k); else, blk = max(blk,cur); cur = L.t(k); end
end
blk = max(blk,cur);
if ~any(isUD), blk = 0; end
end
