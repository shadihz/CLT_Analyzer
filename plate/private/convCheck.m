function convCheck(mult,nx0,ny0)
% Module: plate (private)  |  used by: plateConvergence
% three integer subdivision factors with a constant ratio; finest mesh at most 40000 elements
convMultCheck(mult,'plateConvergence');
if nx0*ny0*mult(3)^2 > 40000
    error('plateConvergence:size','The finest mesh would have %d elements (limit 40000). Use a coarser base mesh (about %d x %d at most).', ...
        nx0*ny0*mult(3)^2,floor(200/mult(3)),floor(200/mult(3)));
end
end
