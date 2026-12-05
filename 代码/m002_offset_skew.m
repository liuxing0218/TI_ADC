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



% 画频域
% k = 0:1:(N/2-1);
k = 0:1:(N-1);
f = k * (fs/N) * 10^(-6);
F = fft(y);
% F = F(1:N/2);
F = F(1:N);
F_dB = 20*log10(abs(F)+1e-5);   %每个频点加1e-5底噪(-100dB),频谱更容易观察
F_dB = F_dB - max(F_dB);
% 计算SNDR
power = F.^2;
% power_signal = power(M+1);
power_signal = power(M+1) + power(N-M+1);
power_noise = sum(power) - power_signal;
SNDR = 10*log10(power_signal/power_noise);
ENOB = (SNDR-1.76)/6.02;
fprintf("SNDR:%fdB\n",SNDR);
fprintf("ENOB:%f\n",ENOB);

plot(f,F_dB);xlabel("f(MHz)");ylabel("F(dB)");title(sprintf("offset-频谱( SNDR = %.2fdB,ENOB = %.2f )",SNDR,ENOB));xlim([-10,fs*10^(-6)+10]);hold on;
plot(fin*10^(-6),F_dB(M+1),"ro");text(fin*10^-6,F_dB(M+1)+4,sprintf("fin(%.2fMHz)",fin*10^(-6)),'Color','red');hold on;
plot(0,F_dB(0+1),"r^");text(0,F_dB(0+1)+4,sprintf("直流杂散"),'Color','red');hold on;
plot(fs/2*10^-6,F_dB(N/2+1),"r^");text(fs/2*10^-6,F_dB(N/2+1)+4,sprintf("skew(%.2fMHz)",fs/2*10^-6),'Color','red');hold on;
plot((N-M)*fs/N*10^-6,F_dB(N-M+1),'ro');text((N-M)*fs/N*10^-6,F_dB(N-M+1)+4,sprintf("fin镜像(%.2fMHz)",(N-M)*fs/N*10e-6),'Color','red');hold on;
h1 = xline(0,'--g',DisplayName="理论杂散位置");hold on;
h2 = xline(fs/2*10^-6,'--g',DisplayName="理论杂散位置");
legend(h1);





