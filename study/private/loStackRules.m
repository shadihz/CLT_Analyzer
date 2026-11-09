function [okc,la,ru] = loStackRules(stk,k,lastA,run,opt)
% Module: study (private)  |  used by: layupOptimise
% can the 2-ply stack stk go at position k after a run of run plies of angle lastA? outer45, no090 and contig checked incrementally;
% la, ru = the last angle and run after it
la = lastA; ru = run; okc = loOuterOk(stk,k,opt);
if ~okc, return; end
for p = 1:2
    g = stk(p);
    if opt.no090 && isequal(sort([la g]),[0 90]), okc = false; return; end   % a 0 deg ply touching a 90 deg ply
    if g == la, ru = ru + 1; else, ru = 1; end
    if opt.contig > 0 && ru > opt.contig, okc = false; return; end
    la = g;
end
end
