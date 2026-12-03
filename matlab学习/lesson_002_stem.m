clear;
clc;
close all;

fs = 100;  
f = 5;      %信号频率为5Hz，每秒振动5次
A = 1;      %信号振幅为1

t = 0:1/fs:0.4;
x = A*sin(2*pi*f*t);

stem(t,x);  %点加竖线来表示离散信号
xlabel('时间(s)');
ylabel('幅值');
title('正弦函数采样点');
ylim([-1.2,1.2]);
grid on;