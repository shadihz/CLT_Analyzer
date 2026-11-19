function K = dkKam()
% Kam et al. 1996 Tables 1 and 6-9 (benchmarks/kam1996.source.txt): Q-1115 material M, half lay-ups lk, a/h, measured first-ply failure
% loads meas [N] (Kam and Sher), Kam's linear kL and nonlinear kN loads [N] (rows lay-ups, columns maximum stress, maximum strain,
% Tsai-Hill, Tsai-Wu). Module: validation (private)  |  used by: v_DK, v_DM
m = matNames(); K.M = libraryMaterial({m.T300});
v = {'E1',142.5;'E2',9.79;'G12',4.72;'G13',4.72;'G23',1.192;'nu12',0.27;'Xt',2193.5;'Xc',2457.0;'Yt',41.3;'Yc',206.8;'S',78.78};
for k = 1:size(v,1), K.M.(v{k,1}) = v{k,2}; end
K.lk = {[0 0 90 90],[0 90 0 90],[0 0 90],[0 90]}; K.ah = [80.645 80.645 105.26 152.67]; K.meas = [253.60 317.74 157.34 158.08];
K.kL = [229.11 267.55 224.19 238.60; 290.12 355.47 280.81 304.13; 108.26 122.86 107.06 112.77; 64.94 76.04 64.03 68.30];
K.kN = [267.08 330.91 257.35 280.44; 337.26 443.07 320.64 356.23; 147.61 185.31 144.42 157.78; 150.00 220.35 144.06 166.40];
end
