function stackRefuse(opt,plate,loads)
% Module: study (private)  |  used by: stackOptions
% refusals of stackSearch (roadmap X34): plies, objective, plate for buckling, load rows
n = opt.plies; okN = all([n >= 2, n <= 200, n == round(n), opt.single || ~mod(n,4)]);
if ~okN, error('stackSearch:plies','Plies: a whole number 2 to 200; a multiple of 4 for symmetric 2-ply stacks.'); end
if ~any(strcmp(opt.objective,{'failure','buckling','both'})), error('stackSearch:objective','Objective: failure, buckling or both.'); end
if ~strcmp(opt.objective,'failure') && isempty(plate), error('stackSearch:plate','The buckling objectives need the plate (a, b).'); end
if size(loads,1) ~= 6, error('stackSearch:loads','Loads: 6 rows (Nx Ny Nxy Mx My Mxy), one column per load case.'); end
end
