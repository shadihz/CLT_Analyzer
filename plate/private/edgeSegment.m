function [e_,i1,i2] = edgeSegment(ed,k,nx,ny)
% Module: plate (private)  |  used by: edgeLoads
% segment k of edge ed (1 L, 2 R, 3 B, 4 T): the element next to it and its two end nodes
switch ed
    case 1, e_ = 1 + (k-1)*nx;  i1 = 1 + (k-1)*(nx+1);  i2 = 1 + k*(nx+1);
    case 2, e_ = nx + (k-1)*nx; i1 = k*(nx+1);          i2 = (k+1)*(nx+1);
    case 3, e_ = k;             i1 = k;                 i2 = k+1;
    otherwise, e_ = k + (ny-1)*nx; i1 = k + ny*(nx+1);  i2 = k + 1 + ny*(nx+1);
end
end
