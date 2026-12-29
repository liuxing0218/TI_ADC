% =========================================================================
% 双通道TI-ADC时序失配仿真
% 功能：过零检测法检测失配并校准
% 参考论文："F:\Desktop\毕业设计001\参考文献\
% A_background_timing-skew_calibration_technique_for_time-interleaved_analog-to-digital_converters.pdf"
% =========================================================================
clear; clc; close all;


% -------------------------------- 参数设置 --------------------------------
% 基本参数
W = 10;                                                                     % ADC位宽
fs = 1024 * 1e6 /  23;                                                      % 采样频率 (Hz)，这里是44.52MHz，固定下来
Ts = 1 / fs;
% 由论文知道，M/N约分后为a/b, 过零位置的间隔为2*Ts/a, 尽量让它小于校准步长
N = 1024*512;                                                               % 采样的点数，也是FFT点数
M = 103*512+1;                                                              % 采样的输入信号的周期数
fin = M * fs / N;                                                           % 输入信号频率 (Hz)，通过改变M和N来改变输入信号频率

% 失配参数
tau_percent = -1;
tau_err = (tau_percent / 100) * Ts;

% 校准参数
step = Ts / 4096;                    % 校准步长，约5.48ps
N_c = 512;                           % ACC1门限
N_calib = 10e7;                       % 校准使用的采样对数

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

% ------------------------------- 过零检测法 -------------------------------
rng(8);                                                                     % 设置随机种子
k_arr = 1:N_calib;                                                          % 每个k对应一对采样
q = 2 * randi([0, 1], size(k_arr)) - 1;                                     % q=1时直连，q=-1时交叉
zero_det = zeros(size(k_arr));
delay_code_arr = [0, zeros(size(k_arr))];
y_calib = zeros(1, 2*N_calib);
acc1 = 0;
for k = k_arr
    % 校准时偏
    tau2 = tau_err + delay_code_arr(k) * step;                              % 校准后的时偏
    % clock chopper
    if(q(k)==1)
        t1 = (k-1) * 2*Ts;
        t2 = Ts + tau2 + (k-1) * 2*Ts;
    else
        t2 = tau2 + (k-1) * 2*Ts;
        t1 = Ts + (k-1) * 2*Ts;
    end
    % 采样，量化
    ch1 = cos(2*pi*fin*t1);
    ch2 = cos(2*pi*fin*t2);
    code1 = round(ch1/LSB);
    code2 = round(ch2/LSB);
    code1 = min(max(min_code, code1), max_code);
    code2 = min(max(min_code, code2), max_code);
    ch1 = code1 * LSB;
    ch2 = code2 * LSB;
    % data chopper
    if(q(k)==1)
        y_calib([2*k - 1, 2*k]) = [ch1, ch2];
    else
        y_calib([2*k - 1, 2*k]) = [ch2, ch1];
    end

    % 计算时偏
    zero_det(k) = ch1 * ch2 < 0;
    acc1 = acc1 + q(k) * zero_det(k);                                       % 只累加当前这对样本的过零结果
    if(abs(acc1) > N_c)
        delay_code_arr(k+1) = delay_code_arr(k) - sign(acc1);               % 相当于论文中的acc2;
        acc1 = 0;  
    else
        delay_code_arr(k+1) = delay_code_arr(k); 
    end


end


% ---------------------------------- FFT ----------------------------------
Y = fft(y_tiadc);
Y_dB = 20*log10(max(abs(Y),1e-12) / abs(Y(M+1)));                           % 以基波归一化幅度谱

Y_calib = fft(y_calib(end-N+1:end));                                        % 取校准末尾的N点做FFT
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




% 下面的画图是包含校准算法的频谱图， 有校准算法时解除注释
% --------------------------------- 画图 ----------------------------------

% 1.画频谱图
clf;
% 坐标轴设置
f = (0:N/2)*fs/N*1e-6;                                                      % 横轴(MHz)
Y_dB = Y_dB(1:N/2+1);                                                       % 取fs/2频带内观察
Y_calib_dB = Y_calib_dB(1:N/2+1); 
% 找镜像位置
k_img = N/2-M+1;
f_img = f(N/2-M+1);
img_before = Y_dB(k_img);
img_after = Y_calib_dB(k_img);
suppression = img_before - img_after;
% 画频谱, 蓝色实线为补偿前，深灰虚线为补偿后
p1 = plot(f, Y_dB, '-', 'Color', 'b');
hold on;
p2 = plot(f, Y_calib_dB, "--", 'Color', 'r');
% 在同一个镜像频率处标出补偿前、后的幅度
xline(f_img, ':', 'Color', [0.55 0.55 0.55]);
plot(f_img, img_before, 'bo');
plot(f_img, img_after, 'ks');
text(f_img, img_before+3, sprintf('补偿前 %.2f dBc  ', img_before), ...
    'HorizontalAlignment', 'right');
text(f_img, img_after+3, sprintf('补偿后 %.2f dBc  ', img_after), ...
    'HorizontalAlignment', 'right');
title(sprintf("%d位%.2fMHz TI\\_ADC: " + ...
    "time\\_skew补偿前后频谱", ...
    W, fs*1e-6));
subtitle(sprintf('时偏 %.2f%% Ts  |  镜像 %.3f MHz  |  镜像降低 %.2f dB', ...
    tau_percent, f_img, suppression), 'Interpreter', 'none');

legend([p1, p2], ...
    {sprintf('补偿前：SNDR %.2f dB', SNDR), ...
     sprintf('补偿后：SNDR %.2f dB', SNDR_calib)}, ...
    'Location', 'northeast');

xlabel('频率 (MHz)');
ylabel('幅度 (dBc)');
xlim([0, fs/2e6]);
ylim([-120, 5]);
xticks(0:2.5:fs/2e6);
yticks(-120:20:0);
set(gca, 'FontSize', 12, 'GridAlpha', 0.15);
grid on;
hold off;

% 2.画直连和交叉两种情况的过零概率
p1 = mean(zero_det(q==1));
p2 = mean(zero_det(q==-1));
fprintf('直连 %.4f%%，交叉 %.4f%%，概率差 %+.4f 个百分点\n', ...
    100*p1, 100*p2, 100*(p1-p2));
fprintf('延迟码更新次数: %d，最终残余时偏: %+.2f ps\n', ...
    nnz(diff(delay_code_arr)), (tau_err + delay_code_arr(end)*step)*1e12);

% 3.画时偏估计的收敛曲线
figure;
% 提取延时码发生变化的位置
k_update = find(diff(delay_code_arr) ~= 0);
k_plot = [0, k_update, N_calib];

% 画时偏估计的收敛曲线
stairs(k_plot, -delay_code_arr(k_plot+1) * step / Ts * 100, ...
    'b-', 'LineWidth', 1.5);
hold on;
yline(tau_percent, 'k--');

title(sprintf("时偏估计曲线(fin= %.2fMHz, fs= %.2fMHz, tau\\_err= %.2f%%Ts)", fin*1e-6, fs*1e-6, tau_percent));
legend('估计时偏', '注入时偏', 'Location', 'best');
xlabel('采样对数 k');
ylabel('归一化时偏 (% T_s)');
xlim([0, N_calib]);
grid on;

hold off;


