function ro = shearLaws(m,M)
% SHEARLAWS  Ramberg-Osgood [K n] per material when nonlinear in-plane shear (option 7) is on ([] when off); K = 0: linear (NaN row)
% (old GUI shearLaws).
% Module: gui (private)  |  used by: modelReport, modelPlateInput, plateSig, plate texts
ro = []; if ~m.nlShear, return; end
ro = [M.K12 M.n12]; ro(ro(:,1) <= 0,:) = NaN;
end
