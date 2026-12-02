function k = plateShearK(p)
% PLATESHEARK  transverse-shear rule of the plate for shearStiffness: 5/6, 'equilibrium' or 'abaqus' (old GUI shearK).
% Module: gui (private)  |  used by: modelPlateInput, plateSig
k = p.eqShear; if strcmp(k,'k'), k = 5/6; end
end
