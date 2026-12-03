%初始化三命令
clear;  
clc;
close all; 


%基础参数设置
fs = 1000;  %采样率1000Hz，每秒采样1000个点
f = 5;      %信号频率为5Hz，每秒振动5次
A = 1;      %信号振幅为1

t = 0:1/fs:1;
x = A*sin(2*pi*f*t);

plot(t,x);
xlabel('时间(s)');
ylabel('幅值');
title('我的第一段正弦波');
grid on;


