function csvCheck(v,name,sch)
% Module: materials (private)  |  used by: csvMaterial
% refuses a material without the required properties, with a non-positive required modulus or strength, or an impossible nu12
P = {sch.prop}; req = [sch.required]; ix = @(p) strcmp(P,p);
miss = P(req & isnan(v));
if ~isempty(miss), error('importMaterialCSV:missing','%s: missing %s (needed: %s).',name,strjoin(miss,', '),strjoin(P(req),' ')); end
if any(v(req & ~ix('nu12')) <= 0), error('importMaterialCSV:value','%s: moduli and strengths must be positive.',name); end
nu = v(ix('nu12')); lim = sqrt(v(ix('E1'))/v(ix('E2')));
if ~(nu >= 0 && nu < lim), error('importMaterialCSV:value','%s: nu12 = %g is outside 0 ... sqrt(E1/E2) = %.3g.',name,nu,lim); end
end
