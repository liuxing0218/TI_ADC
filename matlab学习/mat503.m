clear; clc;
fs = 2000;       % 采样率，必须大于2*501=1002，满足奈奎斯特
N = 4096;        % FFT点数
t = (0:N-1)/fs;
g = 1 + 0.6*sin(pi*t);
s = cos(500*t).*g;

Y = fft(s,N);
Y = fftshift(Y);
w = (-N/2:N/2-1)*2*pi*fs/N; % 角频率轴
amp = abs(Y)/N;

figure;
plot(w,amp);
xlim([490,510]); % 只看490~510 rad/s附近
xlabel('\omega (rad/s)'); ylabel('幅度');
title('AM信号频谱（数值FFT）');
grid on;


