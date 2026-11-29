function [rw,st,inf_] = matImportRead(fp,ext)
% MATIMPORTREAD  read a CSV, or an NCAMP / CMH-17 table document (PDF or its layout text); a failure raises 'Import failed: ...'
% (old GUI importRead).
% Module: gui (private)  |  used by: matImport
try
    if strcmpi(ext,'.pdf'), [rw,st,inf_] = importMaterialPDF(fp); else, [rw,st,inf_] = importMaterialCSV(fp); end
catch ME
    if strcmpi(ext,'.pdf'), error('Import failed: %s',ME.message); end
    try                                                              % a .txt may be the layout text of a table document
        [rw,st,inf_] = importMaterialPDF(fp);
    catch ME2
        if ~strcmp(ME2.identifier,'importMaterialPDF:format'), ME = ME2; end
        error('Import failed: %s',ME.message);
    end
end
if ~isfield(inf_,'B'), inf_.B = []; inf_.format = 'CSV'; inf_.skipped = {}; end   % CSV: no document B-basis
end
