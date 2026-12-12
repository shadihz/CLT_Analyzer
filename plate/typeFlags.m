function f = typeFlags(type,orient)
% Module: plate (public)  |  used by: <GUI>
% DOF flags [u v w bx by] of a constraint type; orient: 'h' edge along x, 'v' along y, 'p' point (any other value: as a point);
% an unknown type (Free, Custom) holds nothing. Table: type, flags on an 'h' edge, on a 'v' edge, at a point.
T = {'Simply supported (hard)',   [0 0 1 1 0],[0 0 1 0 1],[0 0 1 0 0];
     'Pinned / soft SS (w only)', [0 0 1 0 0],[0 0 1 0 0],[0 0 1 0 0];
     'Clamped',                   [0 0 1 1 1],[0 0 1 1 1],[0 0 1 1 1];
     'Fixed (all DOF)',           [1 1 1 1 1],[1 1 1 1 1],[1 1 1 1 1];
     'Symmetry plane',            [0 1 0 0 1],[1 0 0 1 0],[0 0 0 0 0];
     'Roller (in-plane normal)',  [0 1 0 0 0],[1 0 0 0 0],[0 0 0 0 0];
     'In-plane fixed (u,v)',      [1 1 0 0 0],[1 1 0 0 0],[1 1 0 0 0];
     'Rigid edge (prescribed u, v)',[1 1 0 0 0],[1 1 0 0 0],[1 1 0 0 0];   % moved by the plate's rigidDisp (X96)
     'Rigid edge (normal only)',  [0 1 0 0 0],[1 0 0 0 0],[0 0 0 0 0];     % a platen that lets the edge slide (X100)
     'Rigid rail (free rotation)',[1 1 0 0 0],[1 1 0 0 0],[1 1 0 0 0]};    % u, v of the rail's pin; the rail rotates (X98)
j = 3 - isequal(orient,'h')*2 - isequal(orient,'v'); k = strcmp(T(:,1),type);
f = false(1,5); if any(k), f = logical(T{k,j + 1}); end
end
