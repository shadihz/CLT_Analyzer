function [fa,off] = unitFactor(c,u)
% Module: materials (private)  |  used by: importMaterialCSV
% factor (and offset, temperatures) from the unit u to the material table unit of the property class c
u = lower(strrep(strtrim(u),' ','')); fa = 1; off = 0; k = 6.894757;
if isempty(u) || any(strcmp(u,{'-','none'})), return; end
switch c
    case 'mod',  t = {'gpa',1; 'mpa',1e-3; 'pa',1e-9; 'psi',k*1e-6; 'ksi',k*1e-3; 'msi',k};
    case 'str',  t = {'mpa',1; 'gpa',1e3; 'pa',1e-6; 'psi',k*1e-3; 'ksi',k; 'msi',k*1e3};
    case 'cte',  t = {'1e-6/k',1; '1e-6/c',1; 'ppm/k',1; 'ppm/c',1; '/k',1e6; '1/k',1e6; '1e-6/f',1.8; 'ppm/f',1.8; '/f',1.8e6; '1/f',1.8e6};
    case 'temp', t = {'c',1; 'degc',1; 'f',1/1.8; 'degf',1/1.8; 'k',1};
    case 'dens', t = {'kg/m3',1; 'g/cm3',1e3; 'lb/in3',27679.9; 'lb/ft3',16.0185};
    case 'ener', t = {'j/m2',1; 'kj/m2',1e3; 'n/mm',1e3; 'in-lb/in2',175.1268; 'lb/in',175.1268};
    case 'len',  t = {'mm',1; 'in',25.4};
    otherwise,   t = {'-',1};
end
i = find(strcmp(t(:,1),u),1); if isempty(i), error('importMaterialCSV:unit','Unknown unit ''%s'' for this property.',u); end
fa = t{i,2};
if strcmp(c,'temp') && any(strcmp(u,{'f','degf'})), off = -32/1.8; elseif strcmp(c,'temp') && strcmp(u,'k'), off = -273.15; end
end
