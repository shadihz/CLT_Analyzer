function active = plateActive(P,mesh,a,b)
% Module: plate (private)  |  used by: plateGeom
% active elements: a cutout removes every element whose centroid lies inside it
active = true(numel(mesh.xcE),1);
if ~isfield(P,'cut') || isempty(P.cut), return; end
xcE = mesh.xcE; ycE = mesh.ycE;
for r = 1:size(P.cut,1)
    cu = P.cut(r,:);                 % [1 x1 y1 x2 y2] rectangle  |  [2 xc yc r 0] circle
    if cu(1) == 1
        ins = xcE >= min(cu(2),cu(4)) & xcE <= max(cu(2),cu(4)) & ycE >= min(cu(3),cu(5)) & ycE <= max(cu(3),cu(5));
    elseif cu(1) == 3                % [3 xroot yroot alpha rho edge] V-notch, staircase flanks
        gn = plateNotchOutline(a,b,cu(2),cu(3),cu(4),cu(5),cu(6:end));
        ins = inpolygon(xcE,ycE,gn.poly(:,1),gn.poly(:,2));
    else
        ins = (xcE-cu(2)).^2 + (ycE-cu(3)).^2 <= cu(4)^2;
    end
    active = active & ~ins;
end
if ~any(active), error('The cutouts remove the whole plate.'); end
end
