% =========================================================================
% 双通道TI-ADC时序失配仿真
% 功能：正弦输入 + 失配注入 + 频谱分析
% =========================================================================
clear; clc; close all;

% -------------------------------- 参数设置 --------------------------------
% 基本参数
W = 10;                                                                     % ADC位宽
fs = 1024 * 1e6 /  23;                                                      % 采样频率 (Hz)，这里是44.52MHz，固定下来
Ts = 1 / fs;
N = 1024;                                                                   % 采样的点数，也是FFT点数
M = 23;                                                                     % 采样的输入信号的周期数
fin = M * fs / N;                                                           % 输入信号频率 (Hz)，通过改变M和N来改变输入信号频率
% 失配参数
tau_percent = 1;                                                            % 时偏占 Ts 的 1%
tau_err = (tau_percent / 100) * Ts;                                         % 转换为秒                                      % 转换为秒

% ---------------------------------- 采样 ---------------------------------
t1 = 0:2*Ts:(N-2)*Ts;
t2 = Ts:2*Ts:(N-1)*Ts; 
t2_err = t2 + tau_err;                                                      % 注入时序失配
% ch1：无偏差，ch2：带时序偏差
ch1 = cos(2*pi*fin*t1);
ch2 = cos(2*pi*fin*t2_err);

% ------------------------------- 量化 & 拼接 ------------------------------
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

% ------------------------------- 添加校准算法 -----------------------------
% 本代码未加校准算法
y_calib = y_tiadc;

% ---------------------------------- FFT ----------------------------------
Y = fft(y_tiadc);
Y_dB = 20*log10(max(abs(Y),1e-12) / abs(Y(M+1)));                           % 以基波归一化幅度谱

Y_calib = fft(y_calib);
Y_calib_dB = 20*log10(max(abs(Y_calib),1e-12) / abs(Y_calib(M+1)));

% -------------------------------- 计算指标 --------------------------------
P_all = abs(Y).^2;
P_signal = P_all(M+1) + P_all(N-M+1);
P_all([1, M+1, N-M+1]) = 0;                                                 % 排除直流和基波
P_noise = sum(P_all);                                                       % 保留全部噪声、谐波及失配杂散

P_calib_all = abs(Y_calib).^2;
P_calib_signal = P_calib_all(M+1) + P_calib_all(N-M+1);
P_calib_all([1, M+1, N-M+1]) = 0;
P_calib_noise  = sum(P_calib_all);

SNDR = 10 * log10(P_signal/P_noise);
SFDR = 10 * log10(P_signal/(2*max(P_all)));
ENOB = (SNDR-1.76) / 6.02;

fprintf("===================================\n")
fprintf("未校准镜像幅度: %.2fdBc\n", Y_dB(N/2-M+1));
fprintf("未校准SNDR: %fdB\n",SNDR);
fprintf("未校准SFDR: %fdB\n",SFDR);
fprintf("未校准ENOB: %f\n",ENOB);

SNDR_calib = 10 * log10(P_calib_signal/P_calib_noise);
SFDR_calib = 10 * log10(P_calib_signal/(2*max(P_calib_all)));
ENOB_calib = (SNDR_calib-1.76) / 6.02;
fprintf("===================================\n")
fprintf("校准后镜像幅度: %.2fdBc\n", Y_calib_dB(N/2-M+1));
fprintf("校准后SNDR:%fdB\n",SNDR_calib);
fprintf("校准后SFDR:%fdB\n",SFDR_calib);
fprintf("校准后ENOB:%f\n",ENOB_calib);

% 下面的画图是无校准算法的频谱图， 有校准部分删除掉
% --------------------------------- 画图 ----------------------------------
% 坐标轴设置
clf;
f = (0:N/2-1)*fs/N;
Y_dB = Y_dB(1:N/2);                                                         % 取fs/2频带内观察

% 画频谱
plot(f*1e-6, Y_dB, 'b');
hold on;

% 标注特殊频率分量
plot(fin*1e-6, Y_dB(M+1), 'ro');                                            % 基波分量
text(fin*1e-6, Y_dB(M+1)+4, ...
    sprintf("f_{in} = (%.2f MHz, %.2f dBc)", ...
    fin*1e-6, Y_dB(M+1)), "Color", "red");
plot((fs/2-fin)*1e-6, Y_dB(N/2-M+1), 'r^');                                 % 杂散分量
text((fs/2-fin)*1e-6, Y_dB(N/2-M+1)+4, ...
    sprintf("skew = (%.2f MHz, %.2f dBc)", ...
    (fs/2-fin)*1e-6, Y_dB(N/2-M+1)), ...
    "Color", "red",'HorizontalAlignment', 'right');
h = xline((fs/2-fin)*1e-6, "--", ...
        Color=[0.35 0.35 0.35], ...
        LineWidth=1,...
        DisplayName="理论杂散位置");

% 格式设置
set(gca, 'FontSize', 12, 'GridAlpha', 0.15);
title(sprintf( ...
    "%d位%.2fMHz TI\\_ADC: time\\_skew-频谱(SNDR = %.2fdB, ENOB = %.2f)", ...
    W, fs*1e-6,SNDR, ENOB));
subtitle(sprintf( ...
    "通道1时序失配 = 0 ps  |   通道2时序失配(%.2f%%Ts) = %.2f ps" , ...
    tau_percent, tau_err/1e-12), 'Interpreter', 'none');
legend(h);
% 显示范围
xlim([0, fs/2/1e6]);
ylim([-120, 5]);            
% 刻度间隔
xticks(0:2.5:fs/2/1e6);                                                     % 横轴每隔 2.5 MHz
yticks(-120:20:0);                                                          % 纵轴每隔 20 dB
% 字体和网格
xlabel('频率 (MHz)');
ylabel('幅度 (dBc)');
grid on;

% 结束画图
hold off;


% 下面的画图是包含校准算法的频谱图， 有校准算法时解除注释
% % --------------------------------- 画图 ----------------------------------
% % 1.画频谱图
% clf;
% % 坐标轴设置
% f = (0:N/2)*fs/N*1e-6;                                                      % 横轴(MHz)
% Y_dB = Y_dB(1:N/2+1);                                                       % 取fs/2频带内观察
% Y_calib_dB = Y_calib_dB(1:N/2+1); 
% 
% % 找镜像位置
% k_img = N/2-M+1;
% f_img = f(N/2-M+1);
% img_before = Y_dB(k_img);
% img_after = Y_calib_dB(k_img);
% suppression = img_before - img_after;
% 
% % 画频谱, 蓝色实线为补偿前，深灰虚线为补偿后
% p1 = plot(f, Y_dB, '-', 'Color', 'b');
% hold on;
% p2 = plot(f, Y_calib_dB, "--", 'Color', 'r');
% 
% % 在同一个镜像频率处标出补偿前、后的幅度
% xline(f_img, ':', 'Color', [0.55 0.55 0.55]);
% plot(f_img, img_before, 'bo');
% plot(f_img, img_after, 'ks');
% text(f_img, img_before+3, sprintf('补偿前 %.2f dBc  ', img_before), ...
%     'HorizontalAlignment', 'right');
% text(f_img, img_after+3, sprintf('补偿后 %.2f dBc  ', img_after), ...
%     'HorizontalAlignment', 'right');
% 
% 
% title(sprintf("%d位%.2fMHz TI\\_ADC: " + ...
%     "time\\_skew补偿前后频谱", ...
%     W, fs*1e-6));
% subtitle(sprintf('时偏 %.2f%% Ts  |  镜像 %.3f MHz  |  镜像降低 %.2f dB', ...
%     tau_percent, f_img, suppression), 'Interpreter', 'none');
% 
% legend([p1, p2], ...
%     {sprintf('补偿前：SNDR %.2f dB', SNDR), ...
%      sprintf('补偿后：SNDR %.2f dB', SNDR_calib)}, ...
%     'Location', 'northeast');
% 
% xlabel('频率 (MHz)');
% ylabel('幅度 (dBc)');
% xlim([0, fs/2e6]);
% ylim([-120, 5]);
% xticks(0:2.5:fs/2e6);
% yticks(-120:20:0);
% set(gca, 'FontSize', 12, 'GridAlpha', 0.15);
% grid on;
% hold off;                      
