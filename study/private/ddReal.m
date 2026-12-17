function row = ddReal(M,mat,ang,plate,loads,F,opt)
% Module: study (private)  |  used by: ddPoint
% one DD as the real stack [0_k/+-Phi/+-Psi]_nT (roadmap X34): full ABD (B included), the loads with their moments, buckling with
% D* = D - B A^-1 B; opt.real = n blocks, or 'auto': from the homogenized estimate up, block by block (at most 64), until the
% worst first-ply ratio and the buckling factor reach opt.sf. row = [Phi Psi R lambda plies case]
b = 4 + opt.zeros; blk = [zeros(1,opt.zeros) ang(1) -ang(1) ang(2) -ang(2)];
if ischar(opt.real)
    o = opt; o.real = 0; h = ddPoint(M,mat,ang,plate,[loads(1:3,:); zeros(3,size(loads,2))],F,o);   % in-plane estimate
    n = max(1,ceil(h(5)/b - 1e-9));
    [R,lam,c] = ddRealAt(M,mat,blk,n,plate,loads,F,opt);
    while (R < opt.sf || lam < opt.sf) && n < 64, n = n + 1; [R,lam,c] = ddRealAt(M,mat,blk,n,plate,loads,F,opt); end
else
    n = opt.real; [R,lam,c] = ddRealAt(M,mat,blk,n,plate,loads,F,opt);
end
row = [ang R lam n*b c];
end

