function [CM,setOf] = loModes(loads,a,b,opt)
% Module: study (private)  |  used by: layupOptimise
% buckling mode coefficients of the simply supported a x b plate: lambda_mn = cm . [D11 D12+2D66 D22] for every compressed mode
% m, n <= opt.mn and load set (Nx, Ny); setOf = the load set of each row. Shear Nxy is not in these modes: for a set with shear,
% layupOptimise takes the Galerkin factor (galerkinBuckling), and such a set's modes stay valid upper bounds (a single mode has no shear term).
[mm,nn] = ndgrid(1:opt.mn,1:opt.mn); CM = zeros(0,3); setOf = zeros(0,1);
for s = 1:size(loads,2)
    den = (mm(:)/a).^2*(-loads(1,s)) + (nn(:)/b).^2*(-loads(2,s)); k = den > 0;
    CM = [CM; pi^2*[(mm(k)/a).^4, 2*(mm(k)/a).^2.*(nn(k)/b).^2, (nn(k)/b).^4]./den(k)]; %#ok<AGROW>
    setOf = [setOf; s*ones(nnz(k),1)]; %#ok<AGROW>
end
end
