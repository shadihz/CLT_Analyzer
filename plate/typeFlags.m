function f = typeFlags(type,orient)
% Module: plate (public)  |  used by: <GUI>
% DOF flags [u v w bx by] of a constraint type; orient: 'h' edge along x, 'v' along y, 'p' point
f = false(1,5);
switch type
    case 'Simply supported (hard)'
        f(3) = true;
        if orient == 'h', f(4) = true; elseif orient == 'v', f(5) = true; end
    case 'Pinned / soft SS (w only)'
        f(3) = true;
    case 'Clamped'
        f(3:5) = true;
    case 'Fixed (all DOF)'
        f(:) = true;
    case 'Symmetry plane'
        if orient == 'v', f([1 4]) = true; elseif orient == 'h', f([2 5]) = true; end
    case 'Roller (in-plane normal)'
        if orient == 'v', f(1) = true; elseif orient == 'h', f(2) = true; end
    case {'In-plane fixed (u,v)','Rigid edge (prescribed u, v)'}   % the rigid edge moves u, v by the plate's rigidDisp (X96)
        f([1 2]) = true;
end
end
