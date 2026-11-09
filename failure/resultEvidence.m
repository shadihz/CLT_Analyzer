function ev = resultEvidence(R,L,ctx)
% RESULTEVIDENCE  how far each kind of result is backed by data, so that the reports can say when not to trust it.
%   ev = resultEvidence(R,L,ctx)  R, L from cltAnalyze / makeLaminate; ctx (all fields optional): plate true, a, b [mm], large true, nlshear true (plate with nonlinear in-plane shear, E9), notch [d s0 d0 a0 off] [mm, MPa, mm, mm, mm; off optional: distance of the hole centre from the centre line of the plate], contact [mm], biaxial true, rzt true (plate solved with the refined zigzag theory).
%   ev.level  cell array: 'TESTED' compared here with published tests, 'CHECKED' against theory only, 'NOT VALIDATED' no data behind it: do not rely on it, or outside the tested range.
%   ev.text   one line per item;  ev.nBad  number of NOT VALIDATED items;  ev.lines  report block.  Each rule states the range of the data in validation/benchmarks and runValidation.
% Module: failure (public)  |  used by: buildReport, <GUI>, validation
%   Rows by topic (failure/private): evPly, evUltimate, evPlate, evSandwich (evSandwichPlate), evNotch (plyBlock).
if nargin < 3, ctx = struct(); end
isRz = isfield(ctx,'rzt') && ctx.rzt;                     % plate solved with the refined zigzag theory (roadmap D5)
ic = find(R.Me.Ez(L.mat) > 0); isPl = isfield(ctx,'plate') && ctx.plate;
it = {'CHECKED','Laminate stiffness (CLT): closed forms; no test comparison needed for elastic constants of given plies.'};
[itP,isUD,notUD] = evPly(R,L);
it = [it; itP; {'NOT VALIDATED','First-ply failure of a LAMINATE is not its strength: on WWFE tubes the median was 7 to 20 times below final failure with residual stress, except thick +-55 tubes under external pressure. Do not read it as a laminate failure load.'}];
it = [it; evUltimate(R,L,isPl,notUD)];
if R.H.on, it(end+1,:) = {'NOT VALIDATED','Hygrothermal stress and property degradation: no test comparison found. In the +-55 tube check, adding residual stress moved first-ply failure further from the test.'}; end
if isPl, it = [it; evPlate(ctx,R.h,~isempty(ic),isRz)]; end
if ~isempty(ic), it = [it; evSandwich(R,L,ctx,ic,isPl,isRz)]; end
if isfield(ctx,'notch') && ~isempty(ctx.notch), it = [it; evNotch(L,ctx.notch,isUD,notUD)]; end
ev = evLines(it);
end
