function info = nlRecord(info,c,U,lam,iter)
% Module: plate (private)  |  used by: nlLoadPath, nlArcPath
% stores a converged step of the large-deflection solve: centroid strains, full displacement vector, load factor, iterations, max |w|
info.steps = info.steps + 1;
info.e6hist{end+1} = c.str(U); info.Uhist{end+1} = U;
info.lambda(end+1) = lam; info.iter(end+1) = iter; info.wmax(end+1) = max(abs(U(3:5:end)));
end
