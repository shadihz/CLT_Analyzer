function xs = meshGrade(att,L,n,ratio)
% Module: plate (private)  |  used by: plateMeshAdvice
% n + 1 node lines on 0..L graded toward the attractor intervals att (size grows linearly with the distance, ratio x the smallest a
% quarter length away); uniform without attractors
if isempty(att), xs = linspace(0,L,n + 1); return; end
x = linspace(0,L,4001); xm = (x(1:end-1) + x(2:end))/2;
d = min(max(att(:,1) - xm,0) + max(xm - att(:,2),0),[],1);          % distance to the nearest interval
xs = equiLines(x,1./min(1 + (ratio - 1)*d/(0.25*L),ratio),n);
end
