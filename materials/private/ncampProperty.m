function [p,pri] = ncampProperty(caption)
% Module: materials (private)  |  used by: ncampTable
% material-table property of an NCAMP statistics table caption ('' = a table not used); F1tu from UNT0 ranks after F1tu from LT
c = lower(caption); pri = 1; p = '';
keys = {'f1tu','Xt';'e1t','E1';'f1cu','Xc';'tt strength','Yt';'tt modulus','E2';'tc strength','Yc';'ips strength','S';'ips modulus','G12';'sbs','ILSS'};
k = find(cellfun(@(s) contains(c,s),keys(:,1)),1); if isempty(k), return; end
p = keys{k,2}; if strcmp(p,'Xt') && ~contains(c,' lt'), pri = 2; end
end
