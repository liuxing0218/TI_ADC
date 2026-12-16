% =========================================================================
% 双通道TI-ADC时序失配仿真
% 功能：正弦输入 + 失配注入 + 频谱分析
% 另外加入了论文"Calibration of sample-time error in a two-channel 
% time-interleaved analogto-digital converter.pdf"的校准和检测方法。
% =========================================================================
clear; clc; close all;

%% 参数设置
W = 10;                                                                     % ADC位宽
fs = 1024 * 1e6 /  23;                                                      % 采样频率 (Hz)，这里是44.52MHz
N = 1024;                                                                   % 采样的点数，也是FFT点数
M = 23;                                                                     % 采样的输入信号的周期数
fin = M * fs / N;                                                           % 输入信号频率 (Hz)

Ts = 1 / fs;

tau_percent = 1;                                                            % 时偏占 Ts 的 1%
tau_err = (tau_percent / 100) * Ts;                                         % 转换为秒

% ------------------------- 采样 -------------------------
t1 = 0:2*Ts:(N-2)*Ts;
t2 = Ts:2*Ts:(N-1)*Ts; 
t2_err = t2 + tau_err;                                                     % 注入时序失配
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

% % ------------------------- 失配校准 -------------------------
% % 1.通道上采样
% ch1_upsam = zeros(1,N);                 
% ch2_upsam = zeros(1,N);
% ch1_upsam(1:2:end) = ch1;               
% ch2_upsam(2:2:end) = ch2;
% % 2.设计补偿滤波器H(z)和窗函数
% % 滤波器的单位脉冲响应: h[n]=-\frac{\sin\left(\pi\frac{\Delta
% % t}{T}\right)}{\pi\left(n-\frac{\Delta t}{T}\right)};
% d = tau_err / Ts;
% D = 14;
% n = -D:D;                                                                   % 29抽头实现FIR
% win = 0.5 + 0.5*cos(pi*n/D);                                                % Hann窗
% if(d==0)
%     h = double(n == 0);
% else
%     h = -sin(pi*d)./(pi*(n-d)).*win ;
% end
% % 3. 滤波器作用
% % 把滤波器的输入信号复制一段，预热滤波器
% ch2_calib = filter(h, 1, [ch2_upsam, ch2_upsam]);                           % 这里的filter把h延迟了D个Ts(因为把h[-14]当成了h[0])
% ch1_delay = filter([zeros(1,D), 1], 1, [ch1_upsam, ch1_upsam]);             % 这里加上了z^(-D),相同的D个Ts的延迟
% y_calib = ch1_delay(N+1:2*N) + ch2_calib(N+1:2*N);
% 
% % ------------------------- 时偏校准 -------------------------
% det_input = y_tiadc;
% det_input = [det_input, det_input];                                         % 输入信号复制一段预热滤波器
% idx = 0:numel(det_input)-1;
% 
% % 1.预滤波
% det_pre = filter([1, 0, 1], 1, det_input);
% 
% % 2.斩波*(-1^n)
% det_chopped = det_pre .* (-1).^idx;
% 
% % 3.三抽头近似Hilbert(z^-1-z), 加一拍延迟变成因果滤波器(z^-2-1)
% det_hilbert = filter([-1, 0, 1], 1, det_chopped);
% det_ref = filter([0, 1], 1, det_pre);                                       % 给参考支路加相同延迟
% 
% % 4.相乘获取检测误差
% det_err = det_ref .* det_hilbert;
% det_mean = mean(det_err(N+1:2*N));
% 
% fprintf('时偏检测均值 = %+.6e\n', det_mean);

% ------------------------- 时序失配检测加校准 -------------------------
% 
% 1.通道上采样
y1 = zeros(1,N);
y2 = zeros(1,N);
y1(1:2:end) = ch1;
y2(2:2:end) = ch2;

% 2.迭代进行检测加校准
n_updates = 60;
d_arr = zeros(1, n_updates+1);  % 60 次更新对应初值和 60 个新估计值
err_arr = zeros(1, n_updates+1);  % 保存每个估计值对应的检测均值
D = 14;
n = -D:D;                                                                   % 29抽头滤波器
win = 0.5 + 0.5*cos(pi*n/D);
step = 2;                                                                   % 分块更新步长
for iter = 1:n_updates+1
    d_hat = d_arr(iter);                                                    
    % 进行补偿(首次用0补偿)
    if(d_hat == 0)
        h = double(n == 0);
    else
        h = -sin(pi*d_hat) ./ (pi*(n-d_hat)) .* win;                        % 补偿滤波器
    end

    y2_filtered = filter(h, 1, [y2, y2]);                                   % 每轮都用原始采样重新补偿
    y1_delay = filter([zeros(1, D), 1], 1, [y1, y1]);                       % 对通道一添加和通道二相同的延迟，每轮不变

    y_calib = y2_filtered(N+1:2*N) + y1_delay(N+1:2*N);

    % 检测时偏
    det_input = y_calib;
    det_input = [det_input, det_input];
    idx = 0:2*N-1;

    det_pre = filter([1, 0, 1], 1, det_input);                              % 预滤波
    det_chopped = det_pre .* (-1) .^ idx;                                   % 斩波
    det_hilbert = filter([-1, 0, 1], 1, det_chopped);                       % 三抽头hilbert近似, 有一个单位延迟
    det_ref = filter([0, 1], 1, det_pre);                                   % 增加相同的延迟

    det_mean = mean(det_ref(N+1:2*N).*det_hilbert(N+1:2*N));                                  % 误差平均值
    err_arr(iter) = det_mean;

    % 更新时偏
    if(iter<=n_updates)
        d_arr(iter+1) = d_arr(iter) - step * det_mean;
    end

end    


% ------------------------- FFT -------------------------
Y = fft(y_tiadc);
Y_dB = 20*log10(max(abs(Y),1e-12) / abs(Y(M+1)));                           % 以基波归一化幅度谱

Y_calib = fft(y_calib);
Y_calib_dB = 20*log10(max(abs(Y_calib),1e-12) / abs(Y_calib(M+1)));

% ------------------------- 计算指标 -------------------------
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

% ------------------------- 画图 -------------------------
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


figure;
plot(0:n_updates, 100*d_arr, 'b-', 'LineWidth', 1.5);
hold on;
yline(tau_percent, 'k--');
xlabel('更新次数');
ylabel('归一化时偏 (% T_s)');
legend('估计时偏', '注入时偏', 'Location', 'best');
grid on;

