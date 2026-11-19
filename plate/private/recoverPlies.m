function [Rec,FI,SR,MG] = recoverPlies(Rec,Res,R,L,F,NM,e6,zeta,Zf,sx,gs)
% Module: plate (private)  |  used by: plateRecover, q9PointFail
% ply stresses and strains (x-y and ply axes) at the bottom and top of every ply, failure index FI and strength ratio SR of the
% criterion F.crit, governing mechanism MG of the mechanism-based criterion (crit 6); gs (optional, rows x 2): transverse shear strains
% [gamma_xz gamma_yz], then criteria 1-5 and 7 get tau23, tau13 (1-4 use them; roadmap X77, plyTShear)
if nargin < 11, gs = []; end
n = numel(L.t); E = size(e6,1); n2 = 2*n; rz = ~isempty(zeta);
eHTp = freeStrain(R,NM);
Rec.sg1 = zeros(E,n2); Rec.sg2 = Rec.sg1; Rec.st12 = Rec.sg1;
Rec.sgx = Rec.sg1; Rec.sgy = Rec.sg1; Rec.stxy = Rec.sg1; FI = Rec.sg1; SR = Rec.sg1; MG = Rec.sg1;
Rec.ep1 = Rec.sg1; Rec.ep2 = Rec.sg1; Rec.gp12 = Rec.sg1;           % ply-axis strains (fibre, transverse, shear)
for k = 1:n
    c = cosd(R.th(k)); s = sind(R.th(k));
    Tk  = [c^2, s^2, 2*c*s; s^2, c^2, -2*c*s; -c*s, c*s, c^2-s^2];
    Tek = [c^2, s^2, c*s; s^2, c^2, -c*s; -2*c*s, 2*c*s, c^2-s^2];
    F2 = F;
    if F.crit == 6 && F.mech.geo, F2.mech.leVec = geomLe(Rec.xc,Rec.yc,Res.a,Res.b,R.th(k)); end
    for j = 1:2
        r = 2*(k-1)+j; zz = R.z(k+j-1);
        em  = e6(:,1:3) + zz*e6(:,4:6) - eHTp(:,r)';   % stress-producing strain (x-y)
        if rz, fx_ = Zf(k+j-1,1); fy_ = Zf(k+j-1,2); em = em + zeta*[fx_ 0 0; 0 fy_ 0; 0 0 fx_; 0 0 fy_]; end   % + Phi(z) zeta
        sxy = em*R.Qb(:,:,k)'; if ~isempty(sx), sxy = sxy + (sx.ratio(:,k) - 1).*(em*sx.Dq(:,:,k)); end   % secant Qbar of this ply in each element
        s12 = sxy*Tk'; e12 = em*Tek';
        Rec.sgx(:,r) = sxy(:,1); Rec.sgy(:,r) = sxy(:,2); Rec.stxy(:,r) = sxy(:,3);
        Rec.sg1(:,r) = s12(:,1); Rec.sg2(:,r) = s12(:,2); Rec.st12(:,r) = s12(:,3);
        Rec.ep1(:,r) = e12(:,1); Rec.ep2(:,r) = e12(:,2); Rec.gp12(:,r) = e12(:,3);
        mr = R.mrow(r)*ones(E,1);                       % = L.mat(k), or the ply's own row with in-situ strengths (X56)
        if F.crit == 6
            [FI(:,r),SR(:,r),~,fim] = failMech(s12,zeros(E,3),e12,zeros(E,3),mr,R.Me,F2);
            [~,MG(:,r)] = max(fim,[],2);
        else
            [s12,e12] = plyTShear(s12,e12,gs,R.Me,mr,c,s);                % unchanged when gs is empty
            [FI(:,r),SR(:,r)] = failCalc(s12,zeros(size(s12)),e12,zeros(size(e12)),mr,R.Me,F,F.crit);
        end
    end
end
end
