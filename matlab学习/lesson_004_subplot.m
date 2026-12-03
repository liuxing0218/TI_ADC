clear;
clc;
close all;


f1 = @(x)sin(x);
f2 = @(x)cos(x);
f3 = @(x)h(x);
f4 = @(x)sin(x)./x;

subplot(2,2,1);
fplot(f1);
xlabel('x');
ylabel('sin(x)');
axis([-pi,pi,-1.2,1.2]);
title('图1')
grid on;


subplot(2,2,2);
fplot(f2);
xlabel('x');
ylabel('cos(x)');
axis([-pi,pi,-1.2,1.2]);
title('图2')
grid on;

subplot(2,2,3);
fplot(f3);
xlabel('x');
ylabel('h(x)');
axis([-pi,pi,-1.2,1.2]);
title('图3')
grid on;

subplot(2,2,4);
fplot(f4);
xlabel('x');
ylabel('Sa(x)');
axis([-10*pi,10*pi,-1.2,1.2]);
title('图4')
grid on;