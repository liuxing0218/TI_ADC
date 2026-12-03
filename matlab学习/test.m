clear;
clc;
close all;

fs = 1000;                  % 采样率，Hz
L = 1000;                   % 实际采样点数
n = 0:L-1;
t = n/fs;

M = 65536;                  % 补零后的 FFT 点数
input_freqs = [100, 100.5];  % 相干采样与非相干采样

figure;

for p = 1:2
    fin = input_freqs(p);
    x = sin(2*pi*fin*t);

    % 原始 L 点 DFT
    % 频率间隔为 fs/L = 1 Hz
    X = fft(x, L);
    f1 = (0:L/2)*fs/L;
    a1 = abs(X(1:L/2+1));

    % 补零 FFT
    % 更密集地观察同一段有限序列的频谱
    % 不增加实际采样数据，不提高真实频率分辨能力
    Xdense = fft(x, M);
    f2 = (0:M/2)*fs/M;
    a2 = abs(Xdense(1:M/2+1));

    subplot(2, 1, p);

    plot(f2, a2, 'b-', 'LineWidth', 1.5);
    hold on;

    plot(f1, a1, 'ro', ...
        'MarkerSize', 6, ...
        'LineWidth', 1.2);

    xlim([95 106]);
    ylim([0 530]);
    grid on;

    xlabel('频率（Hz）');
    ylabel('频谱幅值 |X|');

    title(sprintf( ...
        '输入频率 %.1f Hz，实际记录 %d 点', fin, L));

    legend( ...
        '补零 FFT：密集观察频谱', ...
        '原始 1000 点 DFT', ...
        'Location', 'northeast');
end