function ref = plateGroupRef(code,Res,Rec)
% Module: gui_helpers (public)  |  used by: <GUI>
% largest magnitude among the fields that share units with field "code" (0 when the recovery Rec is needed and empty)
G = {1:3,'Res',{'w','u','v'}; 4:5,'Res',{'bx','by'}; 6:8,'Rec',{'Nx','Ny','Nxy'}; 9:11,'Rec',{'Mx','My','Mxy'}; ...
     12:17,'Rec',{'sg1','sg2','st12','sgx','sgy','stxy'}; 24:26,'Rec',{'txz','tyz','sz'}};
ref = 0; g = find(cellfun(@(c) any(c == code),G(:,1)),1);
if isempty(g), return; end
if strcmp(G{g,2},'Res'), src = Res; elseif isempty(Rec), return; else, src = Rec; end
ref = max(cellfun(@(f) max([0; abs(src.(f)(:))]),G{g,3}));
end
