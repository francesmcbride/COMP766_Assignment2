%% Import image
spiral = imread("spiralbinary.jpg");
figure(1)
imshow(spiral)
spiral_complement = imcomplement(spiral);

%% Euclidean distance array
% Areas inside outline = positive, outside = negative
psi_positive = bwdist(spiral);
psi_negative = bwdist(spiral_complement);

% bwdist returns single, construct full double psi w/ convention
psi = zeros(size(psi_positive));
psi(psi_positive == 0) = -psi_negative(psi_positive == 0);
psi(psi_negative == 0) = psi_positive(psi_negative == 0);
fig = figure(gcf().Number + 1);
imshow(psi)
title('Shortest Euclidean Distance to Curve Features')

% 2D Gaussian blurring (sigma = 1.0)
sigma = 1.0;
psi_blur = imgaussfilt(psi, sigma);
surf(psi_blur, 'FaceColor', 'interp','EdgeColor','none')
title('Shortest Euclidean Distance to Curve Features')

% Zero-crossings
zero_cross = zeros(size(psi_blur));
zero_cross(abs(psi_blur) < 0.3) = 1; % Correction for pixellation
figure(gcf().Number + 1)
imshow(zero_cross)
title('Euclidean Distance Functional Approx. Zero Crossings')

%%
% Simulation of Euclidean curve-shortening flow moving inwards
% Level set form of the flow
% Track zero-level set in time
dt = 0.1;


[psi, psi_blur, zero_cross] = distance_fcn(spiral);
 
[psi_x, psi_y] = gradient(psi_blur);
[psi_xx, psi_xy] = gradient(psi_x);
[psi_yx, psi_yy] = gradient(psi_y);
%grad_phi = gradient(phi);


grad_psi = (psi_x.^2 + psi_y.^2);
curv_num = (psi_xx.*(psi_y.^2) - 2.*psi_x.*psi_y.*psi_xy + psi_yy .* psi_x.^2);

% Container variable for all the frames of my movie:



%%
tic
t_end = 15000;


psi = psi_blur;

frames_gradient = zeros([size(psi_blur), floor(length(0:dt:t_end)/100)]);
dt = 1;
n = 1;
for i = 0:dt:t_end
    % Calculate gradients
    [psi_x, psi_y] = gradient(psi);
    [psi_xx, psi_xy] = gradient(psi_x);
    [psi_yx, psi_yy] = gradient(psi_y);
    normie = (psi_x.^2 + psi_y.^2).^(1/2) + eps;
    gradie = gradient(psi);
    kappa = divergence(psi_x./normie, psi_y./normie);

    psi_t = kappa .* normie;

    psi = psi + psi_t .* dt;
    zero_cross = zeros(size(psi));
    zero_cross(abs(psi) < 0.3) = 1; % Correction for pixellation

    % Do I update C in time? Or phi? In either case, how do I do that?
    % Update psi
    if mod(n+1, 10) == 0
        frames_gradient(:, :, n) = zero_cross;
        %imshow(zero_cross)
        %pause(0.1)
    end
    n = n + 1;
end

toc
%%
tic
t_end = 15000;
n = 1;
dt = 1;

frames_curvature = zeros([size(psi_blur), floor(length(0:dt:t_end)/100)]);
psi = psi_blur;
for i = 0:dt:t_end
    % Calculate gradients
    [psi_x, psi_y] = gradient(psi);
    [psi_xx, psi_xy] = gradient(psi_x);
    [~, psi_yy] = gradient(psi_y);

    kappa_num = (psi_xx .* psi_y.^2) - (2*psi_x.*psi_y.*psi_xy) + (psi_yy.*psi_x.^2);
    kappa_denom = (psi_x.^2 + psi_y.^2).^(3/2) + eps;
    kappa = kappa_num ./ kappa_denom;
    normie = sqrt(psi_x.^2 + psi_y.^2);

    psi_t = kappa .* normie;

    psi = psi + psi_t .* dt;
    zero_cross = zeros(size(psi));
    zero_cross(abs(psi) < 0.3) = 1; % Correction for pixellation

    % Do I update C in time? Or phi? In either case, how do I do that?
    % Update psi
    if mod(n+1, 10) == 0
        frames_curvature(:, :, n) = zero_cross;
        % imshow(zero_cross)
        % pause(0.1)
    end
    n = n + 1;
end

toc
%%

v0 = VideoWriter('curveflow_directgradient.mp4', 'MPEG-4');
v1 = VideoWriter('curveflow_curvaturegradient.mp4', 'MPEG-4');

open(v0)
open(v1)
i = 1;
for l = 1:size(frames_curvature, 3)
    if mod((l+1), 10) == 0
        img0 = frames_gradient(:,:,l);
        img1 = frames_curvature(:, :, l);
        writeVideo(v0, img0)
        writeVideo(v1, img1)
        
        if l < 10
            disp(l)
        end
        if i == 9
            img0 = frames_gradient(:,:,i);
            img1 = frames_curvature(:,:, i);
            imwrite(img0, 'directgradient_frame1.png')
            imwrite(img1, 'curvaturegradient_frame1.png')
        elseif i == 999
            img0 = frames_gradient(:,:,i);
            img1 = frames_curvature(:,:,i);
            imwrite(img0, 'directgradient_frame1000.png')
            imwrite(img1, 'curvaturegradient_frame1000.png')
        elseif i == 4999
            img0 = frames_gradient(:,:,i);
            img1 = frames_curvature(:,:,i);
            imwrite(img0, 'directgradient_frame5000.png')
            imwrite(img1, 'curvaturegradient_frame5000.png')
        elseif i == 9999
            img0 = frames_gradient(:,:,i);
            img1 = frames_curvature(:,:,i);
            imwrite(img0, 'directgradient_frame10k.png')
            imwrite(img1, 'curvaturegradient_frame10k.png')
        elseif i == 14999
            img0 = frames_gradient(:,:,i);
            img1 = frames_curvature(:,:,i);
            imwrite(img0, 'directgradient_frame15k.png')
            imwrite(img1, 'curvaturegradient_frame15k.png')
        end
    end

    i = i + 1;
end

close(v0)
close(v1)

%%

% Import bunny point cloud
point_cloud = pcread('bunny_0_points.ply');
pcshow(point_cloud)

%%

% Create a 3D binary image

test = zeros(512,512,512, 'uint8');

% Cube is going to be 64x64x64 voxels, centered in the middle of the frame
N = 64;
cube = ones(N, N, N, 'uint8') * 255;
cube(2:end-1, 2:end-1, 2:end-1) = 0;

x = -64/2:64/2;
y = x;
[X, Y] = meshgrid(x, y);
F = X.*exp(-X.^2-Y.^2);

scatter3(X, Y, Y)

%%
N = 64;
V = true(N, N, N); % Volume boolean init
V(2:end-1, 2:end-1, 2:end-1) = false; % Make hollow

idx = find(V); % all true (shell) values of V
[i,j,k] = ind2sub(size(V), idx);
pts = ([i, j, k]);
pc = pointCloud(pts);
pcshow(pc)

%%
l = 512;
offset = l/2 - N/2;
cube_space = zeros(l, l, l, 'uint8');

P = double(pc.Location);          % N x 3
idx = round(P + [offset, offset, offset]);             % for centers at 0.5..511.5 -> 1..512
% (for origin-centered clouds use: round(P + l/2 + 0.5))

ok = all(idx >= 1 & idx <= l, 2); % drop anything out of range
idx = idx(ok, :);

lin = sub2ind([l l l], idx(:,1), idx(:,2), idx(:,3));
cube_space(lin) = 255;
imshow3D(cube_space)

cube_space_complement = imcomplement(cube_space);
psi_positive_3d = bwdist(cube_space);
psi_negative_3d = bwdist(cube_space_complement);

%%
psi_3d = zeros(size(psi_positive_3d));
psi_3d(psi_positive_3d == 0) = -psi_negative_3d(psi_positive_3d == 0);
psi_3d(psi_negative_3d == 0) = psi_positive_3d(psi_negative_3d == 0);
sigma = 1.0;
psi_blur_3d = imgaussfilt(psi_3d, sigma);


%%
dt = 1; t_end = 10;
psi_3d = psi_blur_3d;
pts_frames = {};                       % store point lists, not volumes
for t = 0:dt:t_end
    [psi_x, psi_y, psi_z] = gradient(psi_3d);
    [psi_xx, psi_xy, psi_xz] = gradient(psi_x);
    [~,      psi_yy, psi_yz] = gradient(psi_y);
    [~,      ~,      psi_zz] = gradient(psi_z);

    g2  = psi_x.^2 + psi_y.^2 + psi_z.^2 + 1e-8;
    num = (psi_yy+psi_zz).*psi_x.^2 + (psi_xx+psi_zz).*psi_y.^2 ...
        + (psi_xx+psi_yy).*psi_z.^2 ...
        - 2*psi_x.*psi_y.*psi_xy - 2*psi_x.*psi_z.*psi_xz - 2*psi_y.*psi_z.*psi_yz;

    psi_3d = psi_3d + dt * num ./ g2;

    idx = find(abs(psi_3d) < 0.3);
    [a, b, c] = ind2sub(size(psi_3d), idx);
    pts_frames{end+1} = single([a b c]);
end
%%
for f = 1:numel(pts_frames)
    pcshow(pointCloud(pts_frames{f})); axis equal; view(3); drawnow; pause(0.5)
end

%%

% If a point in frames_curvature is nonzero, make that a point in the point
% cloud

curve_flow_cloud = zeros(size(frames_curvature));
for frame = 1:t_end+1
    idx = find(frames_curvature(:,:,:,frame) ~= 0);
    [i, j, k] = ind2sub(size(frames_curvature(:,:,:,frame)), idx);
    pts = ([i, j, k]);
    pc = pointCloud(pts);
    pcshow(pc)
    pause(1)
end



%%

% Create 512x512x512 cube
xc = 0;
yc = 0;
zc = 0;
L = 512;

X = [0 0 0 0 0 1; 1 0 1 1 1 1; 1 0 1 1 1 1; 0 0 0 0 0 1];
Y = [0 0 0 0 1 0; 0 1 0 0 1 1; 0 1 1 1 1 1; 0 0 1 1 1 0];
Z = [0 0 1 0 0 0; 0 0 1 0 0 0; 1 1 1 0 1 1; 1 1 1 0 1 1];
C='blue';                  % unicolor

X = L*(X-0.5) + xc;
Y = L*(Y-0.5) + yc;
Z = L*(Z-0.5) + zc; 
fill3(X,Y,Z,C);    % draw cube
axis equal

psi_positive = bwdist(spiral);
psi_negative = bwdist(spiral_complement);

%%
% Source: https://www.mathworks.com/help/images/ref/activecontour.html
mask = zeros(size(spiral));
mask(25:end-25, 25:end-25) = -1;
figure(4)
imshow(mask)
title('Initial Contour Location')

bw = activecontour(spiral, mask, 100);
figure(5)
imshow(bw)
title('Segmented Image, 100 Iterations')

bw = activecontour(spiral, mask, 10000);
figure(6)
imshow(bw)
title('Segmented Image, 10000 Iterations')