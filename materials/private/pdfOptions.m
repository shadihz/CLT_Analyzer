function [sel,mSel] = pdfOptions(opt)
% Module: materials (private)  |  used by: importMaterialPDF
% opt.data ('measured' when missing or empty) and opt.material ('' when missing), lower case
sel = 'measured'; if isfield(opt,'data') && ~isempty(opt.data), sel = lower(opt.data); end
mSel = ''; if isfield(opt,'material'), mSel = lower(opt.material); end
end
