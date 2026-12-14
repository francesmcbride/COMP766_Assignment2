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
N = 512;
V = true(N, N, N); % Volume boolean init
V(2:end-1, 2:end-1, 2:end-1) = false; % Make hollow

idx = find(V); % all true (shell) values of V
[i,j,k] = ind2sub(size(V), idx);
pts = ([i, j, k]) - 0.5;
pc = pointCloud(pts);
pcshow(pc)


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