function [rows,ws] = v_DB(rows)
% DB. library sources (roadmap X68, docs/plans/X68.md): the WWFE-I row AS4/3501-6 from Soden, Hinton, Kaddour 1998 Table 1
%   (docs/1-s2.0-S0266353898000785-main.pdf) with the WWFE-III columns of Kaddour et al. 2013 Table 1; the '(typical)' rows marked.
%   DB4 (golden values unchanged) is the golden row of runSmokeTest in the same runAll. Tolerances fixed before the first run.
m = matNames(); lib = materialLibrary(''); row = @(n) find(strcmp(lib(:,2),n));
cT = [3:13 20]; vT = [126 11 6.6 0.28 1950 1480 48 200 79 -1 26 220];                 % Soden 1998 Table 1: E1 .. S, alpha1, alpha2, GIc
cK = [18 19 21 22 23]; vK = [48 79 650 6.6 3.618];                                       % Kaddour 2013 Table 1: Zt, ILSS = S13, GIIc, G13, G23
vD = [126 11 6.6 0.28 1950 1480 48 200 79 -0.9 27 0 0.6 200 1580 55 100 220 650 6.6 3.929 0 0 231 4.5 0.35 0.3 1.40150227876901 1];  % Daniel-Ishai row before X68
w = row(m.AS4W); d = row(m.AS4); ok = isscalar(w) && isscalar(d);
if ok
    e = max(abs([cell2mat(lib(w,cT)) - vT, cell2mat(lib(w,cK)) - vK, cell2mat(lib(d,[3:23 25:32])) - vD]));
    ok = isequal(lib(w,27:32),lib(d,27:32)) && strcmp(lib{w,1},lib{d,1});
else, e = Inf;
end
rows(end+1,:) = rec('DB1 library row AS4/3501-6 (WWFE-I) = Soden 1998 Table 1 (alpha -1 / 26) and Kaddour 2013 Table 1, shear law / Puck / beta / in-situ as the Daniel-Ishai row; the Daniel-Ishai row unchanged (max abs difference; Inf if missing)',0, ...
    e + ~ok,0,sprintf('rows %d, %d',w,d));
ty = contains(lib(:,2),'(typical)'); mk = startsWith(lib(:,24),'typical, unsourced');
rows(end+1,:) = rec('DB2 every (typical) library row and only those start their notes with "typical, unsourced" (count 15; 1 if the sets differ)',15, ...
    nnz(ty) + ~isequal(ty,mk),0,strjoin(lib(mk,2)',', '));
H = struct('on',false,'T',23,'Tsf',23,'Mc',0,'Tref',23,'degrade',false); ld = [100;0;0;0;0;0];
M = libraryMaterial({m.T700,m.AS4W}); L = makeLaminate(M,[1 2 2 1],[0 90 90 0],0.125); R = cltAnalyze(M,L,ld,0,H); R.cls = classifyLaminate(R,L); R.fail = failAll(R,defaultFail());
s1 = buildReport(R,L,M);
M2 = libraryMaterial({m.AS4,m.AS4W}); R2 = cltAnalyze(M2,L,ld,0,H); R2.cls = classifyLaminate(R2,L); R2.fail = failAll(R2,defaultFail()); s2 = buildReport(R2,L,M2);
ln = regexp(s1,'Library values without a traceable source: [^\n]*','match','once');
rows(end+1,:) = rec('DB3 laminate report: T700 (typical) with AS4/3501-6 (WWFE-I) names only T700 in the unsourced line; two sourced materials give no such line (1 if not)',0, ...
    ~(contains(ln,m.T700) && ~contains(ln,m.AS4W) && ~contains(s2,'without a traceable source')),0,ln);
ws = struct();
end
