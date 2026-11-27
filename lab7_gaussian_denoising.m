%% Lab 7: Traditional vs AI Gaussian Denoising
close all; clear; clc;

lab7Folder = fileparts(mfilename('fullpath'));
outputDir = fullfile(lab7Folder, 'screenshots');
if ~isfolder(outputDir)
    mkdir(outputDir);
end

%% 1) Load the reference image and add Gaussian noise
rng(42);
originalImage = im2double(imread('cameraman.tif'));
noiseSigma = 0.04;
noiseVariance = noiseSigma^2;
noisyImage = imnoise(originalImage, 'gaussian', 0, noiseVariance);

fig = figure('Position', [100 100 850 420]);
subplot(1,2,1); imshow(originalImage, [0 1]); title('Original');
subplot(1,2,2); imshow(noisyImage, [0 1]); title('Gaussian noise, sigma = 0.04');
exportgraphics(fig, fullfile(outputDir, '01-gaussian-noise.png'));

%% 2) Apply traditional filters to the same noisy image
meanKernel = fspecial('average', [3 3]);
meanFiltered = imfilter(noisyImage, meanKernel, 'symmetric');
medianFiltered = medfilt2(noisyImage, [3 3], 'symmetric');
gaussianFiltered = imgaussfilt(noisyImage, 0.8, ...
    'FilterSize', 3, 'Padding', 'symmetric');
wienerFiltered = wiener2(noisyImage, [5 5], noiseVariance);

fig = figure('Position', [100 100 900 700]);
subplot(2,2,1); imshow(meanFiltered, [0 1]); title('Mean, 3-by-3');
subplot(2,2,2); imshow(medianFiltered, [0 1]); title('Median, 3-by-3');
subplot(2,2,3); imshow(gaussianFiltered, [0 1]); title('Gaussian blur, 3-by-3');
subplot(2,2,4); imshow(wienerFiltered, [0 1]); title('Adaptive Wiener, 5-by-5');
exportgraphics(fig, fullfile(outputDir, '02-traditional-filters.png'));

%% 3) Compare adaptive Wiener filtering with pretrained DnCNN
methods = {'Noisy'; 'Mean'; 'Median'; 'Gaussian'; 'Wiener'};
outputs = {noisyImage; meanFiltered; medianFiltered; ...
           gaussianFiltered; wienerFiltered};

fig = figure('Position', [100 100 1150 420]);
subplot(1,3,1); imshow(noisyImage, [0 1]); title('Noisy input');
subplot(1,3,2); imshow(wienerFiltered, [0 1]); title('Wiener');
subplot(1,3,3);

try
    net = denoisingNetwork('DnCNN');
    aiFiltered = denoiseImage(noisyImage, net);
    methods{end+1, 1} = 'DnCNN';
    outputs{end+1, 1} = aiFiltered;
    imshow(aiFiltered, [0 1]);
    title('Pretrained DnCNN');
catch aiError
    axis off;
    text(0.5, 0.5, 'DnCNN did not run', 'HorizontalAlignment', 'center');
    warning('Lab7:DnCNNFailed', 'DnCNN error: %s', aiError.message);
end

exportgraphics(fig, fullfile(outputDir, '03-wiener-vs-dncnn.png'));

%% 4) Measure MSE, PSNR, and SSIM against the clean reference
numMethods = numel(methods);
mseValues = zeros(numMethods, 1);
psnrValues = zeros(numMethods, 1);
ssimValues = zeros(numMethods, 1);

for k = 1:numMethods
    mseValues(k) = immse(outputs{k}, originalImage);
    psnrValues(k) = psnr(outputs{k}, originalImage, 1);
    ssimValues(k) = ssim(outputs{k}, originalImage, 'DynamicRange', 1);
end

results = table(methods, mseValues, psnrValues, ssimValues, ...
    'VariableNames', {'Method', 'MSE', 'PSNR_dB', 'SSIM'});
disp(results);
writetable(results, fullfile(lab7Folder, 'lab7_metrics.csv'));

[~, bestMSE] = min(mseValues);
[~, bestPSNR] = max(psnrValues);
[~, bestSSIM] = max(ssimValues);

fprintf('Lowest MSE:   %s (%.6f)\n', methods{bestMSE}, mseValues(bestMSE));
fprintf('Highest PSNR: %s (%.2f dB)\n', methods{bestPSNR}, psnrValues(bestPSNR));
fprintf('Highest SSIM: %s (%.4f)\n', methods{bestSSIM}, ssimValues(bestSSIM));

fig = figure('Position', [100 100 1250 440]);
subplot(1,3,1);
bar(mseValues);
xticks(1:numMethods); xticklabels(methods); xtickangle(30);
ylabel('MSE'); title('Lower MSE is better'); grid on;

subplot(1,3,2);
bar(psnrValues);
xticks(1:numMethods); xticklabels(methods); xtickangle(30);
ylabel('PSNR (dB)'); title('Higher PSNR is better'); grid on;

subplot(1,3,3);
bar(ssimValues);
xticks(1:numMethods); xticklabels(methods); xtickangle(30);
ylim([0 1]); ylabel('SSIM'); title('Higher SSIM is better'); grid on;

exportgraphics(fig, fullfile(outputDir, '04-quality-metrics.png'));

%% 5) Visual observations go in README.md
fprintf('Figures saved to %s\n', outputDir);