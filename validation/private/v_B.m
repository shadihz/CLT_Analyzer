function [rows,ws] = v_B(rows)
% B. failure criteria reproduce the strengths (FI = 1 for the strength load; worst of the 6 criteria)
fx_ = fixture('PRE'); F = fx_.F; H = fx_.H; M = fx_.M; nm = fx_.nm;
cases = {'UD [0] tension  Nx = Xt*h',0,[M.Xt 0 0 0 0 0]; 'UD [0] compression  Nx = -Xc*h',0,[-M.Xc 0 0 0 0 0]; ...
         'UD [90] tension  Nx = Yt*h',90,[M.Yt 0 0 0 0 0]; 'UD [90] compression  Nx = -Yc*h',90,[-M.Yc 0 0 0 0 0]; ...
         'UD [0] shear  Nxy = S*h',0,[0 0 M.S 0 0 0]};
for k = 1:size(cases,1)
    Rc = cltAnalyze(M,makeLaminate(M,nm,cases{k,2},1),cases{k,3}(:),0,H);
    fi = max(failAll(Rc,F).FI,[],1);
    rows(end+1,:) = rec(sprintf('B%d FI = 1 at the strength: %s',k,cases{k,1}),0,max(abs(fi-1)),1e-9,'max deviation over 6 criteria (absolute)'); %#ok<AGROW>
end
ws = struct();
ws.k = k;
end
