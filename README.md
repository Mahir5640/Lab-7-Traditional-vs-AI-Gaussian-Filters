# Lab 7 — Traditional vs AI Gaussian Filters

**Mahir Foysol Chowdhury**  
Mathematical Algorithms (DSP) — Image Processing Labs

## 1. Gaussian noise

I used the grayscale `cameraman.tif` image as the clean reference
and added Gaussian noise with mean 0 and standard deviation 0.04.
The noise variance passed to `imnoise` was 0.0016. A fixed random
seed makes the noisy input reproducible. Every filter received
the same noisy image.

![Original image and Gaussian-noisy input](screenshots/01-gaussian-noise.png)

## 2. Traditional filters

I tested a 3×3 mean filter, a 3×3 median filter, a 3×3 Gaussian
filter with a standard deviation of 0.8 pixels, and a 5×5 adaptive
Wiener filter. Mean filtering gives equal weight to nearby pixels.
Gaussian filtering gives more weight to pixels near the center.
Median filtering takes the middle intensity in each neighborhood.
Wiener filtering adapts to local variance and uses the known
noise variance to determine how much smoothing to apply.

![Mean, Median, Gaussian, and Wiener results](screenshots/02-traditional-filters.png)

## 3. AI denoising with DnCNN

I applied MATLAB's pretrained DnCNN to the same noisy image.
DnCNN uses patterns learned during training to estimate the noise
in the input. Removing that estimate gives the denoised image.
I compared the result directly with the adaptive Wiener output.

![Noisy input, Wiener output, and DnCNN output](screenshots/03-wiener-vs-dncnn.png)

## 4. Image quality metrics

I measured each result against the clean reference. MSE measures
average squared pixel error. PSNR expresses the error relative to
the peak intensity and is reported in decibels. SSIM measures
similarity in local luminance, contrast, and structure. Lower MSE
and higher PSNR and SSIM indicate a closer match to the reference.
MSE and PSNR give the same ranking here because every comparison
uses the same peak intensity of 1.

[Measured results for every method](lab7_metrics.csv)

![MSE, PSNR, and SSIM comparison](screenshots/04-quality-metrics.png)

## 5. Observations and limitations

- Lowest MSE and highest PSNR: **[copy the method and values]**.
- Highest SSIM: **[copy the method and value]**.
- Visual observation: **[Compare Wiener and DnCNN around the tripod
  legs or the coat outline. Describe which result shows a clearer
  edge or a smoother background.]**

This comparison uses one image and one Gaussian noise level.
The ranking can change with the noise strength, filter settings,
or image content.
