function [rows,ws] = v_G(rows)
% G. model files (save / load / input fingerprint)
in.materials = {'mat',1.5,[1 2 3]}; in.layers = {'mat',45,0.125; 'mat',-45,0.125}; in.loads = [100 0 0 0 0 0];
mdl = struct('inputs',in,'results',struct('lam',struct('Ex',1234.5,'maxFI',[0.1 0.2])),'notes','round-trip test');
tmp = [tempname '.mat']; mdl = saveModel(tmp,mdl); back = loadModel(tmp); delete(tmp);
rows(end+1,:) = rec('G1 save/load round trip keeps every input',1,double(isequaln(mdl.inputs,back.inputs)),0,'inputs identical');
rows(end+1,:) = rec('G2 input hash is stable after loading',1,double(strcmp(modelHash(back.inputs),mdl.meta.hash)),0,'SHA-256 of the inputs');
in2 = in; in2.loads(1) = 100.001;
rows(end+1,:) = rec('G3 hash changes when one input changes',1,double(~strcmp(modelHash(in2),mdl.meta.hash)),0,'');
r2 = mdl.results; r2.lam.Ex = r2.lam.Ex*1.01;
rows(end+1,:) = rec('G4 compareResults detects a 1 % change',0.01,compareResults(mdl.results,r2),1e-9,'relative deviation');
ws = struct();
ws.in = in;
end
