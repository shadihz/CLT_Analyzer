function [rows,stats,info] = importMaterialPDF(file,opt)
% IMPORTMATERIALPDF  materials from NCAMP statistical analysis reports and CMH-17 Volume 2 data tables (roadmap F4 stage C).
%   [rows,stats,info] = importMaterialPDF(file,opt)  file: the PDF (read with pdftotext -layout: poppler on the path or Calibre's
%   copy) or its layout text (.txt).
%   NCAMP: the 'Statistics and Basis Values' tables (Env columns; Mean, Stdev, No. Spec., B-basis or B-estimate) of the lamina
%   properties: F1tu (from LT, else from UNT0), E1t, F1cu, TT, TC and IPS strength (at 5 % strain) and modulus, SBS; nu12 (mean only)
%   from the lamina property summary. CMH-17 Vol. 2: the data tables (MATERIAL:, Temperature and Moisture columns; Mean, CV, B-value,
%   No. Specimens) of F1tu F1cu F2tu F2cu F12su E1t E2t G12s nu12t and SBS; environments 'T F/A' (ambient or dry) and 'T F/W'
%   (a moisture content); fluid soaks and other columns get their own names.
%   One material per environment, named 'name (env)' as importMaterialCSV; environments without all of E1 E2 G12 nu12 Xt Xc Yt Yc S
%   are left out (info.skipped). For each (material, environment, property) the first table wins (F1tu: LT before UNT0).
%   Where the 0.2 % offset and the 5 % strain shear strengths and G12 are given, the Ramberg-Osgood shear law K12, n12 through both
%   points (roadmap E8): (tau_0.2/K)^n = 0.002, (tau_5/K)^n = 0.05 - tau_5/G12.
%   opt.data 'measured' (default) or 'normalized' (where a table gives both); opt.material: text the material name must contain.
%   Outputs as importMaterialCSV (values in table units, SD = Stdev or CV x mean, n = specimens, source = document and table), plus
%   info.format ('NCAMP' | 'CMH-17') and info.B: table material, property, B (table units) as printed in the document.
% Module: materials (public)  |  used by: <GUI>, validation
if nargin < 2, opt = struct(); end
sel = 'measured'; if isfield(opt,'data') && ~isempty(opt.data), sel = lower(opt.data); end
mSel = ''; if isfield(opt,'material'), mSel = lower(opt.material); end
txt = pdfLayoutText(file); L = regexp(txt,'\r?\n','split')';
nu = char(957);                                               % Greek nu as printed in both documents
R = struct('mat',{},'env',{},'prop',{},'unit',{},'mean',{},'sd',{},'n',{},'B',{},'src',{},'pri',{});
num = '(?<=^|\s)-?\d+\.?\d*(?=\s|$)';                         % a number standing alone (not a footnote mark like (3))
isEnv = ~cellfun(@isempty,regexp(L,'^\s*Env(\s+[A-Z]{3})+\s*$','once'));
if any(isEnv)
    fmt = 'NCAMP'; ncamp();
elseif any(startsWith(strtrim(L),'MATERIAL:')) && any(contains(L,'Temperature ('))
    fmt = 'CMH-17'; cmh();
else
    error('importMaterialPDF:format','%s: no NCAMP statistics tables or CMH-17 data tables found.',file);
end
if isempty(R), error('importMaterialPDF:format','%s: no lamina property tables found.',file); end

% first table per (material, environment, property), lowest priority number first
key = strcat({R.mat},'|',{R.env},'|',{R.prop}); [~,o] = sort([R.pri]); R = R(o); key = key(o); [~,u] = unique(key,'stable'); R = R(sort(u));
[gq,~,iq] = unique(strcat({R.mat},'|',{R.env}),'stable');               % Ramberg-Osgood shear law through the 0.2 % offset and 5 % strain
for q = 1:numel(gq)                                                       % strengths (roadmap E8): (to/K)^n = 0.002, (t5/K)^n = 0.05 - t5/G
    rq = find(iq == q); pq = {R(rq).prop}; a = rq(strcmp(pq,'S02')); b = rq(strcmp(pq,'S5')); c = rq(strcmp(pq,'G12'));
    if isempty(a) || isempty(b) || isempty(c) || ~strcmp(R(c).unit,'Msi') || ~strcmp(R(a).unit,'ksi'), continue; end
    to = R(a).mean; t5 = R(b).mean; d5 = 0.05 - t5/(R(c).mean*1e3);
    if ~(d5 > 0.002 && t5 > to), continue; end
    nq = log(0.002/d5)/log(to/t5); if ~(nq > 1), continue; end
    sq = 'shear law through the 0.2 % offset and 5 % strain strengths'; s_ = rq(strcmp(pq,'S')); if ~isempty(s_), sq = [R(s_).src '; ' sq]; end
    add(R(a).mat,R(a).env,'K12','ksi',to/0.002^(1/nq),NaN,NaN,NaN,sq,1); add(R(a).mat,R(a).env,'n12','',nq,NaN,NaN,NaN,sq,1);
end
R = R(~ismember({R.prop},{'S5','S02'}));
need = {'E1','E2','G12','nu12','Xt','Xc','Yt','Yc','S'}; me = strcat({R.mat},'|',{R.env}); [grp,~,ig] = unique(me,'stable');
okG = arrayfun(@(g) all(ismember(need,{R(ig == g).prop})),1:numel(grp));
skipped = arrayfun(@(g) sprintf('%s (missing %s)',strrep(grp{g},'|',' '),strjoin(setdiff(need,{R(ig == g).prop},'stable'),' ')),find(~okG),'UniformOutput',false);
R = R(okG(ig));
if isempty(R), error('importMaterialPDF:missing','%s: no environment has all of E1 E2 G12 nu12 Xt Xc Yt Yc S: %s.',file,strjoin(skipped,'; ')); end

tmp = [tempname '.csv']; fid = fopen(tmp,'w'); cl = onCleanup(@() delete(tmp));
q = @(s) ['"' strrep(s,'"','""') '"']; f = @(x) strrep(sprintf('%.15g',x),'NaN','');
fprintf(fid,'material,environment,property,value,sd,n,unit,source\n');
for k = 1:numel(R)
    fprintf(fid,'%s,%s,%s,%.15g,%s,%s,%s,%s\n',q(R(k).mat),q(R(k).env),R(k).prop,R(k).mean,f(R(k).sd),f(R(k).n),R(k).unit,q(R(k).src));
end
fclose(fid);
[rows,stats,info] = importMaterialCSV(tmp);
info.format = fmt; info.skipped = strrep(skipped,'|',' ');
kB = find(~isnan([R.B])); fac = 1 + 5.894757*~cellfun(@isempty,{R(kB).unit});   % ksi -> MPa and Msi -> GPa: both 6.894757
info.B = table(strcat({R(kB).mat},' (',{R(kB).env},')')',{R(kB).prop}',([R(kB).B].*fac)','VariableNames',{'material','property','B'});

    function add(mat,env,prop,unit,mu,sd,n,B,src,pri)
        R(end+1) = struct('mat',mat,'env',env,'prop',prop,'unit',unit,'mean',mu,'sd',sd,'n',n,'B',B,'src',src,'pri',pri);
    end

    function [v,c] = numbers(s)
        [t,a,b] = regexp(s,num,'match','start','end'); v = str2double(t); c = (a + b)/2;
    end

    function ncamp()
        % NCAMP statistical analysis report (NCP-RP-...): one table per property, columns per environment, groups Normalized / As Measured
        t = regexp(txt,'Report No:\s*([^\r\n]*?)\s*\r?\n','tokens','once'); rid = 'NCAMP report'; if ~isempty(t), rid = t{1}; end
        t = regexp(txt,'Prepreg Material:\s*([^\r\n]*?)(\s{2,}|\r?\n)','tokens','once'); mat = 'NCAMP material'; if ~isempty(t), mat = strtrim(t{1}); end
        if ~isempty(mSel) && ~contains(lower(mat),mSel), return; end
        for e = find(isEnv)'
            [tk,a,b] = regexp(L{e},'[A-Z]{3}','match','start','end'); c = (a + b)/2; c = c(~strcmp(tk,'Env')); tk = tk(~strcmp(tk,'Env'));
            g = ones(1,numel(tk)); for k = 2:numel(tk), g(k) = g(k-1) + any(strcmp(tk(g(1:k-1) == g(k-1)),tk{k})); end   % a repeated environment starts a group
            ng = g(end); gn = repmat({''},1,ng);
            for k = e-1:-1:max(1,e-3)                                         % group names: the first line above with text
                s = strtrim(L{k}); if isempty(s), continue; end
                p = strtrim(regexp(s,'\s{2,}','split')); if numel(p) == ng, gn = p; end, break
            end
            cap = ''; last = min(numel(L),e + 45);
            for k = e+1:last
                if isEnv(k), last = k - 1; break; end
                t = regexp(L{k},'^\s*Table\s+(\d+-\d+):\s*(.*?)\s*$','tokens','once'); if ~isempty(t), cap = t; last = k - 1; break; end
            end
            if isempty(cap), continue; end
            cl_ = lower(cap{2}); pri = 1;
            if contains(cl_,'f1tu'), p = 'Xt'; if ~contains(cl_,' lt'), pri = 2; end
            elseif contains(cl_,'e1t'), p = 'E1';
            elseif contains(cl_,'f1cu'), p = 'Xc';
            elseif contains(cl_,'tt strength'), p = 'Yt';
            elseif contains(cl_,'tt modulus'), p = 'E2';
            elseif contains(cl_,'tc strength'), p = 'Yc';
            elseif contains(cl_,'ips strength'), p = 'S';
            elseif contains(cl_,'ips modulus'), p = 'G12';
            elseif contains(cl_,'sbs'), p = 'ILSS';
            else, continue
            end
            V = struct('mean',NaN(1,numel(tk)),'sd',NaN(1,numel(tk)),'n',NaN(1,numel(tk)),'B',NaN(1,numel(tk))); inMod = false;
            for k = e+1:last
                s = L{k}; if contains(s,'Mod CV Basis'), inMod = true; end
                lb = regexp(s,'^\s*(\S.*?)(?=\s{2,}|$)','tokens','once'); if isempty(lb), continue; end
                switch lower(strrep(lb{1},' ',''))
                    case 'mean', fd = 'mean'; case 'stdev', fd = 'sd'; case 'no.spec.', fd = 'n';
                    case {'b-basisvalue','b-estimate'}, if inMod, continue; end, fd = 'B';
                    otherwise, continue
                end
                [v,cv] = numbers(s);
                for i = 1:numel(v), [dm,j] = min(abs(c - cv(i))); if dm < 10 && isnan(V.(fd)(j)), V.(fd)(j) = v(i); end, end
            end
            kind = repmat({''},1,ng); kind(contains(lower(gn),'normal')) = {'normalized'}; kind(contains(lower(gn),'measured')) = {'measured'};
            ok = true(1,ng); if strcmp(p,'S'), ok = contains(gn,'5%'); end
            if any(ok & strcmp(kind,sel)), ok = ok & strcmp(kind,sel); elseif any(ok & strcmp(kind,'measured')), ok = ok & strcmp(kind,'measured'); end
            gi = find(ok,1); if isempty(gi), continue; end
            unit = 'ksi'; if any(strcmp(p,{'E1','E2','G12'})), unit = 'Msi'; end
            for j = find(g == gi & ~isnan(V.mean))
                add(mat,tk{j},p,unit,V.mean(j),V.sd(j),V.n(j),V.B(j),sprintf('%s Table %s (%s)',rid,cap{1},lower(gn{gi})),pri);
                if strcmp(p,'S'), add(mat,tk{j},'S5',unit,V.mean(j),NaN,NaN,NaN,'',pri); end   % both shear strengths: shear law (roadmap E8)
            end
            go = find(contains(gn,'0.2%'),1);
            if strcmp(p,'S') && ~isempty(go)
                for j = find(g == go & ~isnan(V.mean)), add(mat,tk{j},'S02',unit,V.mean(j),NaN,NaN,NaN,'',pri); end
            end
        end
        i0 = find(contains(L,'LAMINA MECHANICAL PROPERTY B-BASIS SUMMARY'),1); if isempty(i0), return; end   % nu12: summary means
        ie = find(~cellfun(@isempty,regexp(L(i0+1:min(end,i0+8)),'^\s*[A-Z]{3}(\s+[A-Z]{3})+\s*$','once')),1); if isempty(ie), return; end
        ev = regexp(L{i0+ie},'[A-Z]{3}','match');
        for k = i0+ie+1:min(numel(L),i0+ie+6)
            [~,a,b] = regexp(L{k},'Mean','match','start','end'); if numel(a) ~= numel(ev), continue; end
            cm = (a + b)/2;
            for r = k+1:min(numel(L),k+40)
                if isempty(regexp(L{r},['^\s*' nu '\s*12\s{2,}'],'once')), continue; end
                [v,cv] = numbers(L{r});
                for i = 1:numel(v), [dm,j] = min(abs(cm - cv(i))); if dm < 10, add(mat,ev{j},'nu12','',v(i),NaN,NaN,NaN,[rid ' lamina property summary'],1); end, end
                break
            end
            break
        end
    end

    function cmh()
        % CMH-17 Volume 2 data tables: MATERIAL: line, Temperature / Moisture columns, row labels Mean, CV(%), B-value, No. Specimens
        mi = [find(startsWith(strtrim(L),'MATERIAL:')); numel(L) + 1];
        mapS = {'f1tu','Xt',1;'f1cu','Xc',1;'f2tu','Yt',1;'f2cu','Yc',1;'f12su','S',1;'e1t','E1',1;'e2t','E2',1;'g12s','G12',1;[nu '12t'],'nu12',1;'sbs','ILSS',1; ...
            'e1c','E1',2;'e2c','E2',2;[nu '12c'],'nu12',2;'f12s5','S',2};    % compression moduli / Poisson, shear at 5 %: only where the first gives none
        for b = 1:numel(mi) - 1
            B_ = L(mi(b):mi(b+1)-1);
            t = regexp(B_{1},'MATERIAL:\s*(.*?)(\s{2,}|$)','tokens','once'); mat = strtrim(t{1});
            if contains(mat,'{') || (~isempty(mSel) && ~contains(lower(mat),mSel)), continue; end   % '{Fiber}': the format template
            t = regexp(B_{1},'Table\s+(\S+)','tokens','once'); tno = ''; if ~isempty(t), tno = t{1}; end
            it = find(startsWith(strtrim(B_),'Temperature ('),1); if isempty(it), continue; end
            o1 = strfind(B_{it},')'); [tv,ec] = numbers(B_{it}(o1(1)+1:end)); ec = ec + o1(1); ne = numel(tv); if ne == 0, continue; end
            cls = repmat({'?'},1,ne);
            if it < numel(B_) && startsWith(strtrim(B_{it+1}),'Moisture')
                s = B_{it+1}; o = strfind(s,')'); [mt,a,bb] = regexp(s(o(1)+1:end),'\S+','match','start','end'); mc = (a + bb)/2 + o(1);
                for i = 1:numel(mt)
                    [~,j] = min(abs(ec - mc(i)));
                    if any(strcmpi(mt{i},{'ambient','dry'})), cls{j} = 'A'; elseif ~isnan(str2double(mt{i})), cls{j} = 'W'; end
                end
            end
            if it + 2 <= numel(B_) && startsWith(strtrim(B_{it+2}),'Equilibrium')   % no moisture given, conditioned at T, %RH: wet
                s = B_{it+2}; o = strfind(s,'RH'); [ph,a,bb] = regexp(s(o(1)+2:end),'\S+( \S+)*','match','start','end'); pc = (a + bb)/2 + o(1) + 1;
                for i = 1:numel(ph), [~,j] = min(abs(ec - pc(i))); if strcmp(cls{j},'?') && contains(ph{i},'%'), cls{j} = 'W'; end, end
            end
            env = arrayfun(@(j) sprintf('%gF/%s',tv(j),cls{j}),1:ne,'UniformOutput',false);
            for j = find(strcmp(cls,'?')), env{j} = sprintf('%gF/column %d',tv(j),j); end
            sc = []; sk = {};                                                   % Normalized / Measured sub-columns
            for k = it+1:min(numel(B_),it+6)
                [w,a,bb] = regexp(B_{k},'(Normalized|Measured)','match','start','end'); if ~isempty(w), sc = (a + bb)/2; sk = lower(w); break; end
            end
            [~,ia] = regexp(B_,'^\s*(Mean)\s','match','start','once'); im = find(~cellfun(@isempty,ia)); if isempty(im), continue; end
            lc = strfind(B_{im(1)},'Mean'); lc = lc(1);                         % column where the row labels start
            sym = {}; V = []; fin = false;
            for k = im(1):numel(B_)
                s = B_{k};
                if ~isempty(regexp(s,'^\s{0,15}\(\d+\)\s+\S','once')) || contains(s,'Copyright'), fin = true; end
                [lb,la,le] = regexp(s,'(Mean|CV\(%\)|B-value|No\. Specimens)','match','start','end','once');
                if fin || (~isempty(lb) && strcmp(lb,'Mean') && k > im(1)), flush(); sym = {}; V = []; end
                if fin, break; end
                if isempty(lb), left = s(1:min(numel(s),lc - 1)); else, left = s(1:la-1); end   % row labels shift a few columns
                left = regexprep(left,['(?<=^|\s)([FEG' nu '])\s(\d)'],'$1$2');       % 'E 2t' printed with a space
                sym = [sym regexp(left,'\S+','match')]; %#ok<AGROW>
                if isempty(lb), continue; end
                if isempty(V), V = struct('mean',NaN(1,ne),'cv',NaN(1,ne),'n',NaN(1,ne),'B',NaN(1,ne)); end
                [v,cv] = numbers(s(le+1:end)); cv = cv + le;
                for i = 1:numel(v)
                    if ~isempty(sc)
                        [~,jj] = min(abs(sc - cv(i))); [~,j] = min(abs(ec - sc(jj))); keep = strcmp(lb,'No. Specimens') || strcmp(sk{jj},sel);
                    else
                        [~,j] = min(abs(ec - cv(i))); keep = true;
                    end
                    fd = 'mean'; switch lb, case 'CV(%)', fd = 'cv'; case 'B-value', fd = 'B'; case 'No. Specimens', fd = 'n'; end
                    if keep && isnan(V.(fd)(j)), V.(fd)(j) = v(i); end
                end
            end
            if ~fin, flush(); end                                               % the table's last property
        end
        function flush()
            if isempty(V) || all(isnan(V.mean)), return; end
            u = sym(~cellfun(@isempty,regexp(sym,'^\((ksi|Msi)\)$','once'))); unit = ''; if ~isempty(u), unit = u{1}(2:end-1); end
            mainS = sym(~cellfun(@isempty,regexp(sym,['^[FEG' nu ']\d'],'once'))); if isempty(mainS), return; end
            sy = regexprep(sym,'^s\(5%\)$','s5');                             % shear strength at 5 % strain
            sup = sy(~cellfun(@isempty,regexp(sy,'^[a-z]{1,4}5?$','once'))); nm = lower([mainS{1} sup{:}]);
            if any(strcmp(sym,'0.2%'))                                         % 0.2 % offset shear strength: only for the shear law (roadmap E8)
                if strcmp(nm,'f12s'), for jj = find(~isnan(V.mean)), add(mat,env{jj},'S02',unit,V.mean(jj),NaN,NaN,NaN,'',1); end, end
                return
            end
            if contains(nm,'sbs'), nm = 'sbs'; end
            j = find(strcmp(mapS(:,1),nm),1); if isempty(j), return; end
            for jj = find(~isnan(V.mean))
                add(mat,env{jj},mapS{j,2},unit,V.mean(jj),V.cv(jj)/100*V.mean(jj),V.n(jj),V.B(jj),sprintf('CMH-17-2H Table %s (%s)',tno,sel),mapS{j,3});
                if strcmp(nm,'f12s5'), add(mat,env{jj},'S5',unit,V.mean(jj),NaN,NaN,NaN,'',1); end
            end
        end
    end
end
