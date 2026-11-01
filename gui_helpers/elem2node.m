function N = elem2node(v,nx,ny)
% Module: gui_helpers (public)  |  used by: <GUI>
% average the values of the (up to 4) elements around each node; NaN (removed elements) are ignored
V = reshape(v,nx,ny); M = double(~isnan(V)); V(isnan(V)) = 0; N = zeros(nx+1,ny+1); C = N;
N(1:nx,1:ny)     = N(1:nx,1:ny) + V;       C(1:nx,1:ny)     = C(1:nx,1:ny) + M;
N(2:nx+1,1:ny)   = N(2:nx+1,1:ny) + V;     C(2:nx+1,1:ny)   = C(2:nx+1,1:ny) + M;
N(1:nx,2:ny+1)   = N(1:nx,2:ny+1) + V;     C(1:nx,2:ny+1)   = C(1:nx,2:ny+1) + M;
N(2:nx+1,2:ny+1) = N(2:nx+1,2:ny+1) + V;   C(2:nx+1,2:ny+1) = C(2:nx+1,2:ny+1) + M;
N = N./C; N(C == 0) = NaN;
end
