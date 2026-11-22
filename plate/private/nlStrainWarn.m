function warn = nlStrainWarn(warn,e6c,green)
% Module: plate (private)  |  used by: plateStaticResult, quadResultNL
% range check of a large-deflection result (roadmap X83): the von Karman model keeps the in-plane strains linear, so it adds a warning
% when the largest principal membrane strain at an element centre (e6c, with the von Karman term) exceeds 2 % (Hu 1995 Fig. 5 softens
% beyond it, benchmarks/x83.source.txt); none with finite membrane strain (green true, X86)
c = (e6c(:,1) + e6c(:,2))/2; r = hypot((e6c(:,1) - e6c(:,2))/2,e6c(:,3)/2); em = max(abs([c + r; c - r]));
if em > 0.02 && ~green
    warn{end+1} = sprintf(['Large deflection: the largest membrane strain is %.1f %% (element centre), above the 2 %% small-strain range ' ...
        'of the von Karman model; switch on finite membrane strain (P.nlin.green, GUI check box) for this range.'],100*em);
end
end
