function libShearFit(fig,lib)
% LIBSHEARFIT  Fit shear law... of the library window: Ramberg-Osgood K, n of the selected project material from a pasted shear
% curve (gamma tau) or a +-45 tension test (sx ex ey, ASTM D3518); into the model, a plot of the fit, then analyse.
% Module: gui (private)  |  used by: libFormPanel
m = getappdata(fig,'model'); nm = get(findall(lib,'Tag','libList'),'Value'); k = find(strcmp(m.mats(:,1),nm),1);
if isempty(k) || ~strcmp(getappdata(lib,'scope'),'project'), error('Fit shear law: select a material of the project first.'); end
aw = inputdlg({'Strain unit: - or %','Data, one point per line: gamma tau [MPa], or sx [MPa] ex ey of a [+-45]s tension test (ASTM D3518)'}, ...
    ['Fit shear law: ' nm],[1 40; 12 70],{'-',''});
if isempty(aw), return; end
sch = materialSchema(); j = @(p) find(strcmp({sch.prop},p)) + 1;
dt = shearPoints(aw{1},aw{2}); G = m.mats{k,j('G12')}*1e3; [ro,in] = fitShearLaw(dt,G);
m.mats(k,[j('K12') j('n12')]) = {ro(1),ro(2)}; setappdata(fig,'model',m);
shearFitPlot(dt,G,ro,nm);
libList(fig,lib,nm); refreshLaminate(fig);
setStatus(fig,sprintf('Shear law of %s: K = %.1f MPa, n = %.2f (%s, %d points, RMS %.2f MPa, largest error %.2f MPa); used when nonlinear in-plane shear is on.', ...
    nm,ro,in.method,in.N,in.rms,in.maxErr),'ok');
end
