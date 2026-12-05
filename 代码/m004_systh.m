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

gain1 = 1;         
gain2 = 1 + 0.002;     %失配量0.02

% 双通道采样序列
t1 = 0:2*Ts:(N-2)*Ts;
t2 = Ts:2*Ts:(N-1)*Ts;
const_y1 = cos(2*pi*fin*t1);
const_y2 = cos(2*pi*fin*t2);


while 1
    % 用户选择
    fprintf("---------------------------------------------------\n请输入序号:\n\t1 无失配\n\t2 offset失配\n\t3 gain失配\n\t0 退出\n");
    val = input('请输入一个数字：');

    switch val
        % ------------------------------------无失配------------------------------------------
        case 1
            %添加失配
            y1 = const_y1;
            y2 = const_y2;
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
            k = 0:1:(N/2-1);
            f = k * (fs/N) * 10^(-6);
            F = fft(y);
            F = F(1:N/2);
            % F = F(1:N);
            F_dB = 20*log10(abs(F)+1e-5);   %每个频点加1e-5底噪(-100dB),频谱更容易观察
            F_dB = F_dB - max(F_dB);
            % 计算SNDR
            power = F.^2;
            power_signal = power(M+1);
            power_noise = sum(power) - power_signal;
            SNDR = 10*log10(power_signal/power_noise);
            ENOB = (SNDR-1.76)/6.02;
            fprintf("SNDR:%fdB\n",SNDR);
            fprintf("ENOB:%f\n",ENOB);
            
            clf;
            plot(f,F_dB,'b');xlabel("f(MHz)");ylabel("F(dBFS)");title(sprintf("无失配\\_频谱( fs = %.2fMHz, SNDR = %.2fdB, ENOB = %.2f )",fs*1e-6,SNDR,ENOB));xlim([-1,fs/2*10^(-6)+1]);ylim([-150,10]);hold on;
            plot(fin*10^(-6),F_dB(M+1),"ro");text(fin*10^-6,F_dB(M+1)+4,sprintf("f_{in}(%.2fMHz)",fin*10^(-6)),'Color','red');

        % ------------------------------------offset失配------------------------------------------
        case 2
            %添加失配
            y1 = const_y1 + offset1;
            y2 = const_y2 + offset2;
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
            % 画频域(这里画N个点来看fs/2杂散)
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
            
            clf;
            plot(f,F_dB,'b');xlabel("f(MHz)");ylabel("F(dBFS)");title(sprintf("offset\\_skew-频谱( fs=%.2fMHz, SNDR = %.2fdB, ENOB = %.2f )",fs*1e-6,SNDR,ENOB));xlim([-1,fs*10^(-6)+1]);ylim([-120,10]);hold on;
            plot(fin*10^(-6),F_dB(M+1),"ro");text(fin*10^-6,F_dB(M+1)+4,sprintf("f_{in}(%.2fMHz)",fin*10^(-6)),'Color','red');hold on;
            plot(0,F_dB(0+1),"r^");text(0,F_dB(0+1)+4,sprintf("直流杂散"),'Color','red');hold on;
            plot(fs/2*10^-6,F_dB(N/2+1),"r^");text(fs/2*10^-6,F_dB(N/2+1)+4,sprintf("skew(%.2fMHz)",fs/2*10^-6),'Color','red');hold on;
            plot((N-M)*fs/N*10^-6,F_dB(N-M+1),'ro');text((N-M)*fs/N*10^-6,F_dB(N-M+1)+4,sprintf("f_{in}镜像(%.2fMHz)",(N-M)*fs/N*1e-6),'Color','red');hold on;
            h1 = xline(0,'--g',DisplayName=sprintf("理论杂散位置( %.2fMHZ和%.2fMHz )",0,fs/2*10^-6));hold on;
            xline(fs/2*10^-6,'--g',DisplayName="理论杂散位置");
            legend(h1);
        % ------------------------------------gain失配------------------------------------------
        case 3
            %添加失配
            y1 = const_y1 *gain1;
            y2 = const_y2 *gain2;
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
            k = 0:1:(N/2-1);
            f = k * (fs/N) * 10^(-6);
            F = fft(y);
            F = F(1:N/2);
            F_dB = 20*log10(abs(F)+1e-5);   %每个频点加1e-5底噪(-100dB),频谱更容易观察
            F_dB = F_dB - max(F_dB);
            % 计算SNDR
            power = F.^2;
            power_signal = power(M+1);
            power_noise = sum(power) - power_signal;
            SNDR = 10*log10(power_signal/power_noise);
            ENOB = (SNDR-1.76)/6.02;
            fprintf("SNDR:%fdB\n",SNDR);
            fprintf("ENOB:%f\n",ENOB);
            
            clf;
            plot(f,F_dB,'b');xlabel("f(MHz)");ylabel("F(dBFS)");title(sprintf("gain\\_skew-频谱( fs=%.2fMHz, SNDR = %.2fdB, ENOB = %.2f )",fs*1e-6,SNDR,ENOB));xlim([-1,fs/2*10^(-6)+1]);ylim([-150,10]);hold on;
            plot(fin*10^(-6),F_dB(M+1),"ro");text(fin*10^-6,F_dB(M+1)+4,sprintf("f_{in}(%.2fMHz)",fin*10^(-6)),'Color','red');hold on;
            plot((fs/2-fin)*10^-6,F_dB(N/2-M+1),"r^");text((fs/2-fin)*10^-6,F_dB(N/2-M+1)+4,sprintf("skew(%.2fMHz)",(fs/2-fin)*10^-6),'Color','red');hold on;
            h2 = xline((fs/2-fin)*10^-6,'--g',DisplayName=sprintf("理论杂散位置( %.2fMHz )",(fs/2-fin)*10^-6));hold on;
            legend(h2);
        % ------------------------------------退出--------------------------------------------
        case 0
            break;

        % ------------------------------------无效输入------------------------------------------
        otherwise
            fprintf("无效输入!\n");
    end
end











