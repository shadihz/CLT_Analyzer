function r = pdfRecord(mat,env,prop,unit,mu,sd,n,B,src,pri)
% Module: materials (private)  |  used by: importMaterialPDF and its parsers
% one property value read from a table document; no input: the empty record list
if nargin == 0
    r = struct('mat',{},'env',{},'prop',{},'unit',{},'mean',{},'sd',{},'n',{},'B',{},'src',{},'pri',{}); return
end
r = struct('mat',mat,'env',env,'prop',prop,'unit',unit,'mean',mu,'sd',sd,'n',n,'B',B,'src',src,'pri',pri);
end
