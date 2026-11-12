function L = adaptReport(ad,how,note)
% Module: plate (private)  |  used by: plateMeshAdapt, plateMeshAdaptQ
% report lines of an adaptive mesh run: heading with the target and the outcome, one line per round, then the note
L = {sprintf('ADAPTIVE MESH (error target %g %% in the energy norm, %s; linear static rounds): %s',100*ad.target,how,ad.msg)};
for k = 1:numel(ad.eta)
    dims = ''; if ad.ny(k) > 1, dims = sprintf('%d x %d = ',ad.nx(k),ad.ny(k)); end
    L{end+1} = sprintf('  round %d: %s%d elements, %d DOF, max |w| = %.5g mm, strain energy %.5g N.mm, estimated error %.2f %%', ...
        k,dims,ad.nel(k),ad.dof(k),ad.wmax(k),ad.W(k),100*ad.eta(k)); %#ok<AGROW>
end
L{end+1} = note;
end
