function convMultCheck(mult,name)
% Module: plate (private)  |  used by: convCheck, plateHoleConvergence
% the factors of a convergence study: three integers >= 1 with a constant ratio (error identifier name:mult)
if numel(mult) ~= 3 || any(mult ~= round(mult)) || any(mult < 1) || abs(mult(2)/mult(1) - mult(3)/mult(2)) > 1e-12
    error([name ':mult'],'mult must be three integers with a constant ratio, for example [1 2 4].');
end
end
