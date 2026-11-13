function keep = modalKeep(fq)
% Module: plate (private)  |  used by: plateModal, quadModal
% indices of the elastic modes among the computed frequencies fq: above 0.01 Hz and above 1e-4 of the largest computed one, so a
% rigid-body mode whose round-off frequency exceeds 0.01 Hz on a small or strongly distorted model is still counted as rigid (X65)
keep = find(fq > max(0.01,1e-4*max(fq)));
end
