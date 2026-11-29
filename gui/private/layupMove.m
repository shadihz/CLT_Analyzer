function [dl,sel] = layupMove(dl,sel,d)
% LAYUPMOVE  move the one selected layer row by d (-1 up, +1 down); nothing at the ends; the selection follows the row.
% Module: gui (private)  |  used by: layupEdit
if ~isscalar(sel), error('Select exactly one layer row.'); end
r2 = sel + d;
if r2 >= 1 && r2 <= size(dl,1), dl([sel r2],:) = dl([r2 sel],:); sel = r2; end
end
