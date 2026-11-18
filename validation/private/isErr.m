function ok = isErr(fn,id)
% 1 when fn throws the error id (group DG)
ok = 0; try, fn(); catch ME, ok = strcmp(ME.identifier,id); end
end
