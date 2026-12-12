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

offset1 = 0;          %失调失配量
offset2 = 0.002;            

gain1 = 1;         
gain2 = 1 + 0.002;     %增益失配量0.02

bw_fc1 = 5e6;          %通道1的截至频率
bw_fc2 = 5.1e6;          %通道2的截至频率

% 双通道采样序列
t1 = 0:2*Ts:(N-2)*Ts;
t2 = Ts:2*Ts:(N-1)*Ts;
const_y1 = cos(2*pi*fin*t1);
const_y2 = cos(2*pi*fin*t2);


while 1
    % 用户选择
    fprintf("---------------------------------------------------\n请输入序号:\n\t1 无失配\n\t2 offset失配\n\t3 gain失配\n\t4 带宽失配\n\t0 退出\n");
    val = input('请输入一个数字：');
    infoText = '';  % 每轮清空失配参数说明

    switch val
        % ------------------------------------无失配------------------------------------------
        case 1
            infoText = '无失配：两个通道参数相同';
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
            F_dB = 20*log10(abs(F)+1e-5);   %避免 log10(0)
            F_dB = F_dB - max(F_dB);
            % 计算SNDR
            % 完整双边谱计算功率
            P_all = abs(fft(y)).^2;
            
            % 正、负频率上的基波功率
            power_signal = P_all(M+1) + P_all(N-M+1);
            
            % 排除直流和基波，保留全部噪声、谐波及失配杂散
            P_all([1, M+1, N-M+1]) = 0;
            power_noise = sum(P_all);
            
            SNDR = 10*log10(power_signal/power_noise);
            ENOB = (SNDR-1.76)/6.02;
            fprintf("SNDR:%fdB\n",SNDR);
            fprintf("ENOB:%f\n",ENOB);
            
            clf;
            plot(f,F_dB,'b');
            title(sprintf("%d位%.2fMHzTI\\_ADC: none\\_skew-频谱(SNDR = %.2fdB, ENOB = %.2f)", W, fs*1e-6,SNDR, ENOB));
            % 显示范围
            xlim([0, fs/2*1e-6]);
            ylim([-120, 5]);
            
            % 刻度间隔
            xticks(0:2.5:fs/2*1e-6);  % 横轴每隔 2.5 MHz
            yticks(-120:20:0);         % 纵轴每隔 20 dB
            
            % 字体和网格
            set(gca, 'FontSize', 12, 'GridAlpha', 0.15);
            xlabel('频率 (MHz)');
            ylabel('幅度 (dBc)');
            hold on;

            plot(fin*10^(-6),F_dB(M+1),"ro");text(fin*10^-6,F_dB(M+1)+4,sprintf("f_{in} = (%.2f MHz, %.2f dBc)",fin*10^(-6), F_dB(M+1)),'Color','red');grid on;

        % ------------------------------------offset失配------------------------------------------
        case 2
            infoText = sprintf('offset1 = %.4f\noffset2 = %.4f\n失调差 = %.4f', ...
                offset1, offset2, offset2-offset1);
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
            F_dB = 20*log10(abs(F)+1e-5);   %避免 log10(0)
            F_dB = F_dB - max(F_dB);
            % 计算SNDR
            % 完整双边谱计算功率
            P_all = abs(fft(y)).^2;
            
            % 正、负频率上的基波功率
            power_signal = P_all(M+1) + P_all(N-M+1);
            
            % 排除直流和基波，保留全部噪声、谐波及失配杂散
            P_all([1, M+1, N-M+1]) = 0;
            power_noise = sum(P_all);
            
            SNDR = 10*log10(power_signal/power_noise);
            ENOB = (SNDR-1.76)/6.02;
            fprintf("SNDR:%fdB\n",SNDR);
            fprintf("ENOB:%f\n",ENOB);
            
            clf;
            plot(f,F_dB,'b');
            title(sprintf("%d位%.2fMHzTI\\_ADC: offset\\_skew-频谱( SNDR = %.2fdB, ENOB = %.2f )", W, fs*1e-6,SNDR, ENOB));
             % 显示范围
            xlim([0, fs*1e-6]);
            ylim([-120, 5]);
            
            % 刻度间隔
            xticks(0:2.5:fs*1e-6);  % 横轴每隔 2.5 MHz
            yticks(-120:20:0);         % 纵轴每隔 20 dB
            
            % 字体和网格
            set(gca, 'FontSize', 12, 'GridAlpha', 0.15);
            xlabel('频率 (MHz)');
            ylabel('幅度 (dBc)');
            hold on;
            plot(fin*10^(-6),F_dB(M+1),"ro");text(fin*10^-6,F_dB(M+1)+4,sprintf("f_{in}(%.2fMHz)",fin*10^(-6)),'Color','red');hold on;
            plot(0,F_dB(0+1),"r^");text(0,F_dB(0+1)+4,sprintf("直流杂散"),'Color','red');hold on;
            plot(fs/2*10^-6,F_dB(N/2+1),"r^");text(fs/2*10^-6,F_dB(N/2+1)+4,sprintf("skew(%.2fMHz)",fs/2*10^-6),'Color','red');hold on;
            plot((N-M)*fs/N*10^-6,F_dB(N-M+1),'ro');text((N-M)*fs/N*10^-6,F_dB(N-M+1)+4,sprintf("f_{in}镜像(%.2fMHz)",(N-M)*fs/N*1e-6),'Color','red');hold on;
            h1 = xline(0,'--',Color=[0.35 0.35 0.35],DisplayName=sprintf("理论杂散位置( %.2fMHz和%.2fMHz )",0,fs/2*10^-6));hold on;
            xline(fs/2*10^-6,'--',Color=[0.35 0.35 0.35],DisplayName="理论杂散位置");
            legend(h1);grid on;
        % ------------------------------------gain失配------------------------------------------
        case 3
            infoText = sprintf('gain1 = %.4f\ngain2 = %.4f\n相对增益失配 = %.2f%%', ...
                gain1, gain2, (gain2/gain1-1)*100);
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
            F_dB = 20*log10(abs(F)+1e-5);   %避免 log10(0)
            F_dB = F_dB - max(F_dB);
            % 计算SNDR
            P_all = abs(fft(y)).^2;
            
            % 正、负频率上的基波功率
            power_signal = P_all(M+1) + P_all(N-M+1);
            
            % 排除直流和基波，保留全部噪声、谐波及失配杂散
            P_all([1, M+1, N-M+1]) = 0;
            power_noise = sum(P_all);
            
            SNDR = 10*log10(power_signal/power_noise);
            ENOB = (SNDR-1.76)/6.02;
            fprintf("SNDR:%fdB\n",SNDR);
            fprintf("ENOB:%f\n",ENOB);
            
            clf;
            plot(f,F_dB,'b');
            title(sprintf("%d位%.2fMHzTI\\_ADC: gain\\_skew-频谱(SNDR = %.2fdB, ENOB = %.2f)", W, fs*1e-6,SNDR, ENOB));
             % 显示范围
            xlim([0, fs/2*1e-6]);
            ylim([-120, 5]);
            
            % 刻度间隔
            xticks(0:2.5:fs/2*1e-6);  % 横轴每隔 2.5 MHz
            yticks(-120:20:0);         % 纵轴每隔 20 dB
            
            % 字体和网格
            set(gca, 'FontSize', 12, 'GridAlpha', 0.15);
            xlabel('频率 (MHz)');
            ylabel('幅度 (dBc)');
            hold on;
            plot(fin*10^(-6),F_dB(M+1),"ro");text(fin*10^-6,F_dB(M+1)+4,sprintf("f_{in} = (%.2f MHz, %.2f dBc)",fin*10^(-6),F_dB(M+1)),'Color','red');hold on;
            plot((fs/2-fin)*10^-6,F_dB(N/2-M+1),"r^");text((fs/2-fin)*10^-6,F_dB(N/2-M+1)+4,sprintf("skew = (%.2f MHz, %.2f dBc)",(fs/2-fin)*10^-6,F_dB(N/2-M+1)),'Color','red','HorizontalAlignment','right');hold on;
            h = xline((fs/2-fin)*1e-6, "--", ...
                    Color=[0.35 0.35 0.35], ...
                    LineWidth=1,...
                    DisplayName="理论杂散位置");
            legend(h);

        % ------------------------------------带宽失配--------------------------------------------
        case 4
            infoText = sprintf(['通道1带宽 = %.2f MHz\n通道2带宽 = %.2f MHz\n' ...
                '带宽差 = %.2f MHz'], ...
                bw_fc1/1e6, bw_fc2/1e6, (bw_fc2-bw_fc1)/1e6);
            h1 = 1/(1+1j*fin/bw_fc1);   %一阶低通滤波
            h2 = 1/(1+1j*fin/bw_fc2);
            y1 = abs(h1)*cos(2*pi*fin*t1+angle(h1));
            y2 = abs(h2)*cos(2*pi*fin*t2+angle(h2));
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
            F_dB = 20*log10(abs(F)+1e-5);   %避免 log10(0)
            F_dB = F_dB - max(F_dB);
            % 计算SNDR
            P_all = abs(fft(y)).^2;
            
            % 正、负频率上的基波功率
            power_signal = P_all(M+1) + P_all(N-M+1);
            
            % 排除直流和基波，保留全部噪声、谐波及失配杂散
            P_all([1, M+1, N-M+1]) = 0;
            power_noise = sum(P_all);
            
            SNDR = 10*log10(power_signal/power_noise);
            ENOB = (SNDR-1.76)/6.02;
            fprintf("SNDR:%fdB\n",SNDR);
            fprintf("ENOB:%f\n",ENOB);
            
            clf;
            plot(f,F_dB,'b');title(sprintf("%d位%.2fMHz TI\\_ADC: bandwidth\\_skew-频谱(SNDR = %.2fdB, ENOB = %.2f)", W, fs*1e-6,SNDR, ENOB));
             % 显示范围
            xlim([0, fs/2*1e-6]);
            ylim([-120, 5]);
            
            % 刻度间隔
            xticks(0:2.5:fs/2*1e-6);  % 横轴每隔 2.5 MHz
            yticks(-120:20:0);         % 纵轴每隔 20 dB
            
            % 字体和网格
            set(gca, 'FontSize', 12, 'GridAlpha', 0.15);
            xlabel('频率 (MHz)');
            ylabel('幅度 (dBc)');
            hold on;

            plot(fin*10^(-6),F_dB(M+1),"ro");text(fin*10^-6,F_dB(M+1)+4,sprintf("f_{in} = (%.2f MHz, %.2f dBc)",fin*10^(-6),F_dB(M+1)),'Color','red');hold on;
            plot((fs/2-fin)*10^-6,F_dB(N/2-M+1),"r^");text((fs/2-fin)*10^-6,F_dB(N/2-M+1)+4,sprintf("skew = (%.2f MHz, %.2f dBc)",(fs/2-fin)*10^-6,F_dB(N/2-M+1)),'Color','red','HorizontalAlignment', 'right');hold on;
            h = xline((fs/2-fin)*1e-6, "--", ...
                    Color=[0.35 0.35 0.35], ...
                    LineWidth=1,...
                    DisplayName="理论杂散位置");
            legend(h);
            grid on;

        % ------------------------------------退出--------------------------------------------
        case 0
            break;

        % ------------------------------------无效输入------------------------------------------
        otherwise
            fprintf("无效输入!\n");
    end

    % 在主标题下方显示失配参数，避免遮挡绘图区内的频谱
    if ~isempty(infoText)
        subtitle(strrep(infoText, newline, '   |   '), ...
            'Interpreter', 'none', ...
            'FontSize', 11, ...
            'Color', [0.25 0.25 0.25]);
    end
end











