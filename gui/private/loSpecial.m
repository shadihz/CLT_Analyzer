function r = loSpecial(m,F)
% LOSPECIAL  the layup optimisations outside the exact quad search: double-double objectives (X33), moments or single plies
% (X34), each re-ranked on the plate model when asked (X32b); [] for the quad search of layupOptimise.
% Module: gui (private)  |  used by: modelLayupOpt
s = m.lo; r = [];
if startsWith(s.obj,'dd'), r = loDD(m,F); elseif s.single || any(m.loads(4:6)), r = loStack(m,F); end
if ~isempty(r) && s.feOn, r = loRerank(m,r); end
end
