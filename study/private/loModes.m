function CM = loModes(loads,a,b,opt)
% Module: study (private)  |  used by: layupOptimise
% buckling mode coefficients of the simply supported a x b plate: lambda_mn = cm . [D11 D12+2D66 D22] for every compressed mode
% m, n <= opt.mn and load set (Nx, Ny; shear with compression is refused for a buckling search)
[mm,nn] = ndgrid(1:opt.mn,1:opt.mn); CM = zeros(0,3);
for s = 1:size(loads,2)
    den = (mm(:)/a).^2*(-loads(1,s)) + (nn(:)/b).^2*(-loads(2,s)); k = den > 0;
    CM = [CM; pi^2*[(mm(k)/a).^4, 2*(mm(k)/a).^2.*(nn(k)/b).^2, (nn(k)/b).^4]./den(k)]; %#ok<AGROW>
end
if any(loads(3,:) ~= 0) && ~isempty(CM) && ~strcmp(opt.objective,'failure') && isempty(opt.designs)
    error('layupOptimise:input','Shear Nxy with compression: the buckling formula covers Nx and Ny only; use the failure objective.');
end
end
