function c = plateLinearityCheck(Res,h,restrained)
% PLATELINEARITYCHECK  is the small-deflection (linear) plate solution trustworthy? (accuracy policy: model-form error)
%   c = plateLinearityCheck(Res,h,restrained)   h = laminate thickness [mm]; only Res.w (nodal deflection) is used, so pass
%   the LINEAR result (or the nonlinear one, then c says how far the linear theory would have been off).
%   restrained  true (default) if any support holds the plate in its plane (u or v constrained), false if all supports leave
%               the in-plane motion free. Held edges build up membrane forces much earlier than free edges.
%   c.ratio  max |w| / h of the given result
%   c.over   estimated overestimate of the linear deflection [percent] (interpolated from the calibration table below)
%   c.level  0 ok (expected error <= 5 %), 1 caution (5 .. 25 %), 2 not valid (> 25 %);  c.limits  the ratio limits used
%   c.text   full message for the report ('' when ok);  c.short  one-line message for the status bar ('' when ok)
% CALIBRATION: computed with the geometrically nonlinear solver (von Karman, verified against the exact immovable-strip solution
% to 0.02 %) on isotropic rectangular plates, aspect ratios 1 and 1.5, simply supported, uniform pressure: overestimate of the
% LINEAR centre deflection against w_lin/h. Laminates with another bending / membrane stiffness ratio can deviate somewhat.
% Module: plate (public)  |  used by: <GUI>
if nargin < 3, restrained = true; end
wl = [0.05 0.1 0.2 0.3 0.5 1 2 4 8];                                     % w_lin / h
oHeld = [0.35 1.45 5.4 11.0 24.5 60.5 126 237 418];                      % in-plane edges held (u,v fixed), percent
oFree = [0.02 0.15 0.6 1.35 3.65 12.2 33 73 138];                        % in-plane edges free to move, percent
if restrained, tab = oHeld; lim = [0.2 0.5]; edge = 'The edges are held in-plane.';
else, tab = oFree; lim = [0.5 1.5]; edge = 'The edges can move in-plane, which delays the membrane effect.'; end
c.ratio = max(abs(Res.w(:)))/h; c.text = ''; c.short = ''; c.limits = lim;
c.over = exp(interp1(log(wl),log(tab),log(max(c.ratio,wl(1))),'linear','extrap'));
if c.ratio < wl(1), c.over = tab(1)*c.ratio/wl(1); end
if c.ratio <= lim(1)
    c.level = 0;
elseif c.ratio <= lim(2)
    c.level = 1;
    c.text = sprintf(['CAUTION: the linear solution has max |w| = %.2g x the thickness; the deflection is probably about %.0f %% too large ' ...
        '(membrane stiffening is ignored; calibration with the nonlinear solver). %s Use the large-deflection analysis (Analysis tab).'],c.ratio,c.over,edge);
    c.short = sprintf('caution: w/h = %.2g, linear deflection about %.0f %% too large',c.ratio,c.over);
else
    c.level = 2;
    c.text = sprintf(['NOT VALID: the linear solution has max |w| = %.3g x the thickness (%.3g mm); the deflection is probably about %.0f %% too large ' ...
        'and the stresses and failure indices are unreliable (membrane action is ignored; calibration with the nonlinear solver). %s ' ...
        'Use the large-deflection analysis (Analysis tab).'],c.ratio,max(abs(Res.w(:))),c.over,edge);
    c.short = sprintf('NOT VALID: w/h = %.3g, linear deflection about %.0f %% too large',c.ratio,c.over);
end
end
