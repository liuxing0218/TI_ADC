clear;
clc;
close all;

n1 = -8:4/3:8;
f1 = sinc(n1);
subplot(221);stem(n1,f1);hold on;t1 = -8:0.01:8;f2 = sinc(t1);plot(t1,f2);

F1 = fft(f1);
k1 = 0:12;
subplot(223);stem(k1,abs(F1));

