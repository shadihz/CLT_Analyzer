function animWrite(file,frames,fps)
% ANIMWRITE  write animation frames (cell array of RGB images of one size, e.g. from getframe) to a .gif or .mp4 file (roadmap C3).
% Module: gui_helpers (public)  |  used by: <GUI>, validation
[~,~,e] = fileparts(file);
switch lower(e)
    case '.gif'
        [~,map] = rgb2ind(cat(1,frames{:}),256,'nodither');           % one palette for all frames: a GIF otherwise keeps the colours of frame 1 only
        for k = 1:numel(frames)
            A = rgb2ind(frames{k},map,'nodither');
            if k == 1, imwrite(A,map,file,'gif','LoopCount',Inf,'DelayTime',1/fps);
            else, imwrite(A,map,file,'gif','WriteMode','append','DelayTime',1/fps); end
        end
    case '.mp4'
        v = VideoWriter(file,'MPEG-4'); v.FrameRate = fps; open(v); closer = onCleanup(@() close(v));
        for k = 1:numel(frames)
            fr = frames{k}; writeVideo(v,fr(1:2*floor(end/2),1:2*floor(size(fr,2)/2),:));   % H.264 needs even sizes
        end
    otherwise
        error('animWrite:type','Use a file name ending in .gif or .mp4.');
end
end
