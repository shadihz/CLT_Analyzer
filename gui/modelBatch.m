function r = modelBatch(files,m)
% MODELBATCH  batch run of saved model files (pure; plan W2b S7b, old GUI batchRun): each file is read into a copy of the model m
% (modelImportOld) and analysed; one row per file: file, input hash, Ex, Ey, Gxy, nuxy, h, largest failure index of its criterion,
% 'ok' or 'failed: <reason>'. r is a study result (kind 'Batch run') for Results > Studies; m itself is not changed.
% Module: gui (public)  |  used by: fileBatch, validation
d = cell(numel(files),9);
for k = 1:numel(files)
    [~,n,e] = fileparts(files{k});
    try
        M = loadModel(files{k}); mb = modelImportOld(m,M.inputs); [R,~,~,~,F] = modelLaminate(mb); fi = max(R.fail.FI,[],1);
        d(k,:) = {[n e],M.meta.hash,R.Ex,R.Ey,R.Gxy,R.nuxy,R.h,fi(F.crit),'ok'};
    catch ME
        d(k,:) = {[n e],'',NaN,NaN,NaN,NaN,NaN,NaN,['failed: ' ME.message]};
    end
end
c = {'file','inputHash','Ex','Ey','Gxy','nuxy','h','maxFI','status'};
r = struct('kind','Batch run','T',cell2table(d,'VariableNames',c),'data',{d},'colN',{c},'plot',[], ...
    'msg',sprintf('Batch run: %d model files, %d analysed (Export CSV on this page saves the table).',numel(files),nnz(strcmp(d(:,9),'ok'))));
end
