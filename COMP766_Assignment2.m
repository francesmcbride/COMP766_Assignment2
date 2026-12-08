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