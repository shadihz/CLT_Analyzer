function [rows,ws] = v_PRE(rows)
% shared start values (environment, failure settings, T300/5208)
addpath(genpath(fileparts(fileparts(fileparts(mfilename('fullpath'))))));
H = defaultEnv(); F = defaultFail();
M = libraryMaterial('T300/5208 carbon/epoxy'); nm = M.name{1};
E1 = M.E1*1e3; E2 = M.E2*1e3; G12 = M.G12*1e3; n12 = M.nu12;
ws = struct();
ws.E1 = E1;
ws.E2 = E2;
ws.F = F;
ws.G12 = G12;
ws.H = H;
ws.M = M;
ws.n12 = n12;
ws.nm = nm;
end
