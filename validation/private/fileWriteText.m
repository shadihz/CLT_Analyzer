function fileWriteText(f,txt)
% writes a text file (test fixtures)
fid = fopen(f,'w'); fprintf(fid,'%s',txt); fclose(fid);
end
