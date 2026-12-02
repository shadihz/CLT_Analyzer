function o = ptFailWarn(c,fm)
% PTFAILWARN  the laminate fails below the applied load: the full-load picture is hypothetical (old GUI ptFailWarn).
% Module: gui (private)  |  used by: modelPlateText
o = {};
if fm >= 1 && ~isempty(c.ff) && isfinite(c.ff.lambda)
    o{end+1} = sprintf('  *** THE LAMINATE FAILS at %.0f %% of the applied load. The deformed shape and the stresses shown for the full load are HYPOTHETICAL (an intact elastic laminate); after the first ply fails the real plate behaves differently (progressive damage is not modelled). ***',100*c.ff.lambda);
end
end
