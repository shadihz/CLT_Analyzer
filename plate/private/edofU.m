function Ue = edofU(U,edof)
% Module: plate (private)  |  used by: every reader of element displacements
% element displacement rows Ue (E x 20 or E x 45) of the vector U; reshape because one element (a 1 x n index into the column U) would
% otherwise give a column (roadmap X78)
Ue = reshape(U(edof),size(edof));
end
