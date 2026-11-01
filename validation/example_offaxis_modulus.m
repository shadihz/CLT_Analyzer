function out = example_offaxis_modulus(dataFile,matName)
% EXAMPLE_OFFAXIS_MODULUS  how to hook YOUR experimental data to the model (off-axis tension test).
%   out = example_offaxis_modulus('my_offaxis.csv')           columns: fibre angle [deg], Ex [GPa] [, sd]
%   out = example_offaxis_modulus('my_offaxis.csv','AS4/3501-6 carbon/epoxy')
%   Without a file only the model curve is plotted. Copy this file and replace the model function to
%   compare other quantities (strength of a layup, strain at a load, deflection, frequency ...).
if nargin < 2, matName = 'T300/5208 carbon/epoxy'; end
M = libraryMaterial(matName);
model = @(theta) offaxisEx(M,theta);
if nargin < 1 || ~isfile(dataFile)
    th = 0:2:90; figure; plot(th,arrayfun(model,th),'b-','LineWidth',1.8); grid on;
    xlabel('fibre angle [deg]'); ylabel('E_x [GPa]'); title(['Off-axis modulus - ' matName]);
    disp('No data file given: model curve only.'); out = []; return
end
out = compareWithExperiment(dataFile,model,'XLabel','fibre angle [deg]','YLabel','E_x [GPa]', ...
    'Title',['Off-axis modulus - ' matName]);
end

function E = offaxisEx(M,theta)
L = makeLaminate(M,M.name{1},theta,1);
R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv());
E = R.Ex/1e3;
end
