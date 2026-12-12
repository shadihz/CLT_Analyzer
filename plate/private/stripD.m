function D = stripD(ABD)
% Module: plate (private)  |  used by: cylBendFSDT
% strip bending stiffness of an ABD: Schur complement of the strains (ex, gxy) in the rows / columns (ex, gxy, kx, kxy)
i = [1 3 4 6]; E = ABD(i,i); D = zeros(3); D([1 3],[1 3]) = E(3:4,3:4) - E(3:4,1:2)/E(1:2,1:2)*E(1:2,3:4);
end
