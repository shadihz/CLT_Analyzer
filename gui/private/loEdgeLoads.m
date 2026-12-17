function d = loEdgeLoads(N)
% LOEDGELOADS  the laminate loads N (6 x 1, Nx Ny Nxy used) as edge line load rows of the plate table (roadmap X32b): tractions
% (-Nx, -Nxy) on x = 0, (Nx, Nxy) on x = a, (-Nxy, -Ny) on y = 0, (Nxy, Ny) on y = b.
% Module: gui (private)  |  used by: modelLayupFE
q = [-N(1) -N(3); N(1) N(3); -N(3) -N(2); N(3) N(2)]; e = {'Left','Right','Bottom','Top'}; d = cell(0,10);
for k = find(any(q,2))', d(end+1,:) = {true,'Edge line load (q [N/mm])',e{k},0,0,0,0,q(k,1),q(k,2),0}; end %#ok<AGROW>
end
