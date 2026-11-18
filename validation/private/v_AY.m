function [rows,ws] = v_AY(rows)
% AY. report export to Word / PDF with the model fingerprint (roadmap F1)
fx_ = fixture('A'); s = fx_.s;
fx_ = fixture('AK'); FK = fx_.FK;
fx_ = fixture('AL'); LL = fx_.LL; ML = fx_.ML; RL = fx_.RL;
fx_ = fixture('G'); in = fx_.in;
RY = RL; RY.cls = classifyLaminate(RY,LL); RY.fail = failAll(RY,FK); sY = cellstr(splitlines(string(buildReport(RY,LL,ML))));
mY = struct('inputs',in); mY.meta = modelMeta(in); fpY = {['Input hash (SHA-256): ' mY.meta.hash]; 'Note: AY fixture'};
nrm = @(s) strtrim(regexprep(char(strjoin(string(s),' ')),'\s+',' ')); hdY = startsWith(strtrim(sY),{'---','==='});
fgY = figure('Visible','off'); axY = [subplot(1,2,1,'Parent',fgY) subplot(1,2,2,'Parent',fgY)]; plot(axY(1),1:3); title(axY(1),'first plot'); bar(axY(2),[2 1]); title(axY(2),'second plot');
dY = tempname; mkdir(dY); fY = fullfile(dY,{'r.docx','r.pdf','r.txt'});
for kY = 1:3, exportReportDoc(fY{kY},sY,fpY,axY); end
close(fgY); tD = nrm(extractFileText(fY{1})); tP = nrm(extractFileText(fY{2}));
rows(end+1,:) = rec('AY1 the Word report carries the input fingerprint, and it equals the SHA-256 of the inputs (1 = yes)',1,double(contains(tD,mY.meta.hash) && strcmp(mY.meta.hash,modelHash(in))),0,'');
okY = cellfun(@(s) contains(tD,nrm(s)),sY(~hdY)); okH = cellfun(@(s) contains(tD,nrm(regexprep(s,'^[\s=-]+|[\s=-]+$',''))),sY(hdY));
rows(end+1,:) = rec('AY2 every line of the report text is in the Word report, every section line as a heading (missing lines)',0,nnz(~okY) + nnz(~okH),0,'whitespace normalised');
zY = unzip(fY{1},fullfile(dY,'x')); rows(end+1,:) = rec('AY3 one picture per plot in the Word report, with its title as caption (1 = yes)',1,double(nnz(contains(zY,[filesep 'media' filesep])) == 2 && contains(tD,'first plot') && contains(tD,'second plot')),0,'');
fid = fopen(fY{2},'r'); hP = fread(fid,4,'*char')'; fclose(fid);
rows(end+1,:) = rec('AY4 the PDF report is a PDF with the fingerprint and every section heading (1 = yes)',1,double(strcmp(hP,'%PDF') && contains(tP,mY.meta.hash) && all(okH)),0,'');
rows(end+1,:) = rec('AY5 the text report is unchanged: the report lines only (1 = yes)',1,double(strcmp(fileread(fY{3}),[strjoin(sY,newline) newline])),0,'as before F1');
gotY = ''; try, exportReportDoc(fullfile(dY,'r.odt'),sY,fpY,[]); catch ME, gotY = ME.identifier; end
rows(end+1,:) = rec('AY6 an unknown file type is refused (1 = yes)',1,double(strcmp(gotY,'exportReportDoc:format')),0,gotY);
rows(end+1,:) = rec('AY7 the model metadata holds the program version and the input hash (1 = yes)',1,double(strcmp(mY.meta.version,appVersion()) && strcmp(mY.meta.hash,modelHash(in))),0,mY.meta.version);
rmdir(dY,'s');
ws = struct();
end
