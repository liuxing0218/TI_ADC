% =========================================================================
% 双通道TI-ADC时序失配仿真
% 功能：正弦输入 + 失配注入 + 频谱分析
% =========================================================================
clear; clc; close all;

%% 参数设置
W = 10;                                 % ADC位宽
fs = 1024 * 1e6 /  23;                  % 采样频率 (Hz)，这里是44.52MHz
N = 1024;                               % 采样的点数，也是FFT点数
M = 23;                                 % 采样的输入信号的周期数
fin = M * fs / N;                       % 输入信号频率 (Hz)

Ts = 1 / fs;

tau_percent = 1;                        % 时偏占 Ts 的 1%
tau_err = (tau_percent / 100) * Ts;     % 转换为秒

% ------------------------- 采样 -------------------------
t1 = 0:2*Ts:(N-2)*Ts;
t2 = Ts:2*Ts:(N-1)*Ts; 
t2_err = t2 + tau_err;                  % 注入时序失配
% ch1：无偏差，ch2：带时序偏差
ch1 = cos(2*pi*fin*t1);
ch2 = cos(2*pi*fin*t2_err);

% ------------------------- 量化 & 拼接 -------------------------
LSB = 2 / 2^W;
min_code = -2^(W-1);
max_code = 2^(W-1) - 1;
code1 = round(ch1/LSB);
code2 = round(ch2/LSB);
code1 = min(max(min_code, code1), max_code);
code2 = min(max(min_code, code2), max_code);
ch1 = code1 * LSB;
ch2 = code2 * LSB;
y_tiadc = zeros(1,N);
y_tiadc(1:2:end) = ch1;
y_tiadc(2:2:end) = ch2;

% ------------------------- FFT -------------------------
Y = fft(y_tiadc);
Y_dB = 20*log10(max(abs(Y),1e-12) / abs(Y(M+1)));       % 以基波归一化幅度谱

% ------------------------- 计算指标 -------------------------
P_all = abs(Y).^2;
P_signal = P_all(M+1) + P_all(N-M+1);
P_all([1, M+1, N-M+1]) = 0;             % 排除直流和基波
P_noise = sum(P_all);                   % 保留全部噪声、谐波及失配杂散

SNDR = 10 * log10(P_signal/P_noise);
SFDR = 10 * log10(P_signal/(2*max(P_all)));
ENOB = (SNDR-1.76) / 6.02;
fprintf("SNDR:%fdB\n",SNDR);
fprintf("SFDR:%fdB\n",SFDR);
fprintf("ENOB:%f\n",ENOB);

% ------------------------- 画图 -------------------------
clf;
infoText = sprintf("通道1时序失配 = 0 ps  |   通道2时序失配(%.2f%%Ts) = %.2f ps" ,tau_percent, tau_err/1e-12);           % 子标题字符串
f = (0:N/2-1)*fs/N;
Y_dB = Y_dB(1:N/2);                     % 取fs/2频带内观察

% 画频谱
plot(f*1e-6, Y_dB, 'b');
title(sprintf("%d位%.2fMHz TI\\_ADC: time\\_skew-频谱(SNDR = %.2fdB, ENOB = %.2f)", W, fs*1e-6,SNDR, ENOB));
% 显示范围
xlim([0, fs/2/1e6]);
ylim([-120, 5]);            
% 刻度间隔
xticks(0:2.5:fs/2/1e6);                 % 横轴每隔 2.5 MHz
yticks(-120:20:0);                      % 纵轴每隔 20 dB
% 字体和网格
set(gca, 'FontSize', 12, 'GridAlpha', 0.15);
xlabel('频率 (MHz)');
ylabel('幅度 (dBc)');


% 标注特殊频率分量
hold on;
plot(fin*1e-6, Y_dB(M+1), 'ro');        % 基波分量
text(fin*1e-6, Y_dB(M+1)+4, sprintf("f_{in} = (%.2f MHz, %.2f dBc)", fin*1e-6, Y_dB(M+1)), "Color", "red");
hold on;
plot((fs/2-fin)*1e-6, Y_dB(N/2-M+1), 'r^'); % 杂散分量
text((fs/2-fin)*1e-6, Y_dB(N/2-M+1)+4, sprintf("skew = (%.2f MHz, %.2f dBc)", (fs/2-fin)*1e-6, Y_dB(N/2-M+1)), "Color", "red",'HorizontalAlignment', 'right');
hold on;
h = xline((fs/2-fin)*1e-6, "--", ...
        Color=[0.35 0.35 0.35], ...
        LineWidth=1,...
        DisplayName="理论杂散位置");
legend(h);
% 在主标题下方显示失配参数，避免遮挡绘图区内的频谱
if ~isempty(infoText)
    subtitle(infoText, ...
        'Interpreter', 'none', ...
        'FontSize', 11, ...
        'Color', [0.25 0.25 0.25]);
end
