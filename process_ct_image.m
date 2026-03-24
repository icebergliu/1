% 数字图像处理：拉普拉斯细节增强 + 梯度边缘增强 + 灰度动态范围扩展
% 说明：
% 1) 使用拉普拉斯算子突出细节；
% 2) 使用梯度幅值增强边缘；
% 3) 使用灰度变换（imadjust）扩大动态范围；
% 4) 输出并保存处理后的新图像。

clc; clear; close all;

% 输入图像路径（Windows 路径）
inputPath = 'C:\Users\依\OneDrive\文档\大学学习\数字图像处理\图片\1774271738913-1 lateral-head-CT-256-levels.tif';

% 若在 MATLAB 中字符串里使用单反斜杠也通常可行，这里使用双反斜杠更稳妥
I = imread(inputPath);

% 若不是灰度图，先转为灰度图
if ndims(I) == 3
    I = rgb2gray(I);
end

% 转为 double 并归一化到 [0,1]，便于后续计算
I0 = im2double(I);

%% 1) 拉普拉斯细节增强
% alpha 越大，细节增强通常越明显（可根据效果微调 0.2~1.0）
alpha = 0.5;
lapKernel = fspecial('laplacian', alpha);
L = imfilter(I0, lapKernel, 'replicate');

% 经典锐化形式：g = f - ∇²f
I_lap = I0 - L;
I_lap = mat2gray(I_lap);

%% 2) 梯度边缘增强（Sobel）
Gx = imfilter(I_lap, fspecial('sobel')' / 8, 'replicate');
Gy = imfilter(I_lap, fspecial('sobel')  / 8, 'replicate');
Gmag = hypot(Gx, Gy);
Gmag = mat2gray(Gmag);

% 将梯度信息叠加到拉普拉斯增强结果中
k = 0.8; % 边缘增强系数，可调
I_edge = I_lap + k * Gmag;
I_edge = mat2gray(I_edge);

%% 3) 灰度变换扩大动态范围
% 将图像 1%~99% 分位映射到 [0,1]，提升对比度并尽量抑制极端值影响
lowHigh = stretchlim(I_edge, [0.01 0.99]);
I_out = imadjust(I_edge, lowHigh, [0 1], 1.0);

%% 4) 输出与保存
% 输出文件与输入文件放在同目录，文件名增加后缀
[inFolder, inName, ~] = fileparts(inputPath);
outputPath = fullfile(inFolder, [inName '_enhanced.png']);

imwrite(I_out, outputPath);

% 可视化结果
figure('Name', '处理结果', 'Color', 'w');
subplot(2,2,1); imshow(I0, []); title('原图');
subplot(2,2,2); imshow(I_lap, []); title('拉普拉斯细节增强');
subplot(2,2,3); imshow(I_edge, []); title('梯度边缘增强');
subplot(2,2,4); imshow(I_out, []); title('灰度动态范围扩展后');

fprintf('处理完成，输出图像已保存到：\n%s\n', outputPath);
