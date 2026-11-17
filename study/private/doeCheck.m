function doeCheck(fac,M,n,x)
% Module: study (private)  |  used by: doeStudy
% refuse factors that do not fit the model (studyParCheck), a factor given twice, lo >= hi, and design points (x, physical) that turn a
% positive thickness or material property negative or zero (axial points of a rotatable CCD lie outside lo..hi)
key = cell(1,numel(fac));
for f = 1:numel(fac)
    studyParCheck(fac(f),M,n);
    if ~(fac(f).lo < fac(f).hi), error('doeStudy:factors','Factor %d: lo (%g) must be below hi (%g).',f,fac(f).lo,fac(f).hi); end
    if any(strcmp(fac(f).kind,{'thick','mat'})) && fac(f).lo > 0 && min(x(:,f)) <= 0
        error('doeStudy:range','Factor %d reaches %g at a design point: narrow lo..hi or use a face-centred design.',f,min(x(:,f)));
    end
    key{f} = sprintf('%s|%s|%s|%s|%s',fac(f).kind,mat2str(fac(f).plies),mat2str(fac(f).mat),fac(f).prop,mat2str(fac(f).comp));
end
if numel(unique(key)) < numel(key), error('doeStudy:factors','The same input is given twice as a factor.'); end
end
