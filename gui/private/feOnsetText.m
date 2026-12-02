function L = feOnsetText(O)
% FEONSETTEXT  report lines of the edge delamination onset (freeEdgeDelam result O; roadmap X55). Column vector of lines.
% Module: gui (private)  |  used by: lamFreeEdgeDraw
L = {'EDGE DELAMINATION ONSET (O''Brien 1982, strain energy release rate; the interface is chosen from the free-edge stresses):'};
if isnan(O.epsC), L{end+1} = ['  ' O.why '.']; L = L(:); return; end
L{end+1} = sprintf(['  interface(s) %s: largest averaged sz between unlike plies (and its mirror in a symmetric laminate); ' ...
    'Gc = %.4g J/m2, the smaller GIc of the two plies.'],strjoin(arrayfun(@num2str,O.ifc,'UniformOutput',false),' and '),1e3*O.Gc);
L{end+1} = sprintf('  onset strain %.4g (laminate stress %.4g MPa): at %.3g x the applied Nx.',O.epsC,O.sigC,O.factor);
L{end+1} = ['  ESTIMATE: curing stresses not in G, one Gc for every mode mix (ROADMAP X55). CHECKED: the chosen interfaces are ' ...
    'O''Brien''s and Kim and Soni''s (rows AW21-AW23); onset within 25 % of Kim and Soni (AW15).'];
L = L(:);
end
