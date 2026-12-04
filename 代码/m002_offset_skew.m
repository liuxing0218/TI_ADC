clear;
clc;
close all;

% 参数设置
W = 10;               %ADC位宽
fin = 1e6;            %输入信号频率1MHz
M = 23;               %采样周期数
N = 1024;             %N点FFT
fs = N * fin / M;     %44.5MHz
Ts = 1 / fs;

offset1 = 0;          %失配量
offset2 = 0.002;

% 双通道采样序列
t1 = 0:2*Ts:(N-2)*Ts;
t2 = Ts:2*Ts:(N-1)*Ts;
y1 = cos(2*pi*fin*t1);
y2 = cos(2*pi*fin*t2);

%--------------添加失配-------------------
y1 = y1 + offset1;
y2 = y2 + offset2;

% 量化序列
LSB = 2/2^W;
y1 = round(y1/LSB)*LSB;
y2 = round(y2/LSB)*LSB;

% 合并序列
y = zeros(1,N);
for i = 1:N/2
    y(2*i-1) = y1(i);
    y(2*i) = y2(i);
end    

% % 画时域
% n = 0:1:(N-1);
% subplot(211);plot(n,y);xlabel("n");ylabel("y");title("合并后的序列");
% 画频域
% k = 0:1:(N/2-1);
k = 0:1:(N-1);
F = fft(y);
% F = F(1:N/2);
F = F(1:N);
F_dB = 20*log10(abs(F)+1e-5);   %每个频点加1e-5底噪(-100dB),频谱更容易观察
F_dB = F_dB - max(F_dB);
plot(k,F_dB);xlabel("k");ylabel("F(dB)");title("offset-频谱");xlim([-20,N+100]);


% 计算SNDR
power = F.^2;
% power_signal = power(M+1);
power_signal = power(M+1) + power(N-M+1);
power_noise = sum(power) - power_signal;
SNDR = 10*log10(power_signal/power_noise);
ENOB = (SNDR-1.76)/6.02;
fprintf("SNDR:%fdB\n",SNDR);
fprintf("ENOB:%f\n",ENOB);


