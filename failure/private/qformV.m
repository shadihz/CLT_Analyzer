function q = qformV(Pd,u,v)
% Module: failure (private)  |  used by: fcTsaiWu, fcTsaiHill, fcHashin, branchSRV
% u' P v for every row; P = [P11 P12 0; P12 P22 0; 0 0 P66] given per row as Pd = [P11 P12 P22 P66] (rows x 4 or 1 x 4)
q = Pd(:,1).*u(:,1).*v(:,1) + Pd(:,2).*(u(:,1).*v(:,2) + u(:,2).*v(:,1)) + Pd(:,3).*u(:,2).*v(:,2) + Pd(:,4).*u(:,3).*v(:,3);
end
