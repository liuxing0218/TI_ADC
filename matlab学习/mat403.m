clear;
clc;
close all;

syms t w;
f1 = 3*exp(-(t/2)^2);
F1 = simplify(fourier(f1,t,w));

disp([char(f1),' 的傅里叶变换是：',char(F1)]);

IF1 = simplify(ifourier(F1,w,t));
disp([char(F1),' 的傅里叶逆变换是：',char(IF1)]);
