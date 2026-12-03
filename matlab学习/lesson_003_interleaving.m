clear;
clc;
close all;


f = 5;          %信号频率为5
A = 1;
fs = 100;       %总采样率为100

t = 0:1/fs:0.4;
x = A*sin(2*pi*f*t);

%采样的索引
id0 = 1:2:length(t);
id1 = 2:2:length(t);


 stem(t(id0),x(id0),'b','filled');
 hold on;
 stem(t(id1),x(id1),'r','filled');

xlabel('时间（秒）');
ylabel('幅值');
title('两个通道轮流采样');
legend('通道0','通道1');
ylim([-1.2,1.2]);
grid on;

