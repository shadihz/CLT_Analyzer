function [rows,ws] = v_K(rows)
% K. deformed-shape helpers (roadmap C1)
fx_ = fixture('C'); a = fx_.a; b = fx_.b;
fx_ = fixture('H'); ResH = fx_.ResH;
fx_ = fixture('J'); ResJ = fx_.ResJ;
rows(end+1,:) = rec('K1 boundary edges of a 16 x 16 plate without cutout',64,size(plateBoundary(ResJ),1),0,'2(nx+ny)');
actH = reshape(logical(ResH.active(:)),ResH.nx,ResH.ny);
nEdgeH = sum(actH(:,1)) + sum(actH(:,end)) + sum(actH(1,:)) + sum(actH(end,:)) + nnz(xor(actH(1:end-1,:),actH(2:end,:))) + nnz(xor(actH(:,1:end-1),actH(:,2:end)));
rows(end+1,:) = rec('K2 boundary edges of the plate with a circular hole',nEdgeH,size(plateBoundary(ResH),1),0,'outer edges + active/removed transitions (independent count)');
rows(end+1,:) = rec('K3 automatic deformation scale: largest displacement = 10 % of the longer side',0.1*max(a,b)/max(abs(ResJ.w(:))),plateDeformScale(ResJ,0),1e-9,'closed form');
rows(end+1,:) = rec('K4 explicit deformation scale is used as given',5,plateDeformScale(ResJ,5),0,'exact');
ws = struct();
end
