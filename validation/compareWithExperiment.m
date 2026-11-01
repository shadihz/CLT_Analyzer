function out = compareWithExperiment(dataFile,modelFcn,varargin)
% COMPAREWITHEXPERIMENT  model prediction versus measured data (CSV) with error metrics and a plot.
%   out = compareWithExperiment('data.csv',@(x) model(x),'XLabel','angle [deg]','YLabel','Ex [GPa]')
%   data.csv : numeric columns  x, y [, standard deviation]   (header lines are ignored)
%   modelFcn : handle that returns the predicted y for ONE x (scalar in, scalar out)
%   out      : rmse, mape [%], maxAbs, r2, bias, table of x / measured / predicted / residual (rows with y = 0 have no percentage error and are left out of mape)
p = inputParser;
addParameter(p,'XLabel','x'); addParameter(p,'YLabel','y'); addParameter(p,'Title','Model versus experiment');
parse(p,varargin{:});
T = readmatrix(dataFile);
if size(T,2) < 2, error('compareWithExperiment:format','The file needs at least two numeric columns (x, y).'); end
ok = isfinite(T(:,1)) & isfinite(T(:,2)); T = T(ok,:);
x = T(:,1); y = T(:,2); sd = []; if size(T,2) >= 3, sd = T(:,3); end
ym = arrayfun(modelFcn,x); res = y - ym;
out.rmse = sqrt(mean(res.^2)); out.maxAbs = max(abs(res)); out.bias = mean(res);
nz = y ~= 0; out.mape = 100*mean(abs(res(nz)./y(nz))); out.r2 = 1 - sum(res.^2)/sum((y - mean(y)).^2);
out.table = table(x,y,ym,res,'VariableNames',{'x','measured','predicted','residual'});
figure('Name',p.Results.Title,'NumberTitle','off'); hold on; grid on; box on;
xs = linspace(min(x),max(x),200); plot(xs,arrayfun(modelFcn,xs),'b-','LineWidth',1.8,'DisplayName','model');
if isempty(sd), plot(x,y,'ro','MarkerFaceColor','r','DisplayName','experiment');
else, errorbar(x,y,sd,'ro','MarkerFaceColor','r','DisplayName','experiment'); end
xlabel(p.Results.XLabel); ylabel(p.Results.YLabel); legend('Location','best');
title(sprintf('%s  (RMSE = %.3g, MAPE = %.1f %%, R^2 = %.3f)',p.Results.Title,out.rmse,out.mape,out.r2));
fprintf('RMSE %.4g | MAPE %.2f %% | max |error| %.4g | bias %.4g | R^2 %.4f\n',out.rmse,out.mape,out.maxAbs,out.bias,out.r2);
if any(~nz), fprintf('MAPE leaves out %d row(s) with measured value 0.\n',nnz(~nz)); end
end
