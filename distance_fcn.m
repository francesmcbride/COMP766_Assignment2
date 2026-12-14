function [psi,psi_blur, zero_cross] = distance_fcn(image)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
arguments (Input)
    image
end

arguments (Output)
    psi
    psi_blur
    zero_cross
end

image_complement = imcomplement(image);
psi_pos = bwdist(image);
psi_neg = bwdist(image_complement);

% bwdist returns single, construct full double psi w/ convention
psi = zeros(size(psi_pos));
psi(psi_pos == 0) = -psi_neg(psi_pos == 0);
psi(psi_neg == 0) = psi_pos(psi_neg == 0);

% 2D Gaussian blurring (sigma = 1.0)
sigma = 1.0;
psi_blur = imgaussfilt(psi, sigma);

% Zero-crossings
zero_cross = zeros(size(psi_blur));
zero_cross(abs(psi_blur) < 0.3) = 1; % Correction for pixellation

end