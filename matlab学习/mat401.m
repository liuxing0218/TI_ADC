clear;
clc;
close all;

n = -10:10;

n1 = -10:-1;
ft1 = sin(0.2*n1*pi)./(n1*pi);

n2 = 1:10;
ft2 = sin(0.2*n2*pi)./(n2*pi);

ft = [ft1,0.2,ft2];

fn = abs(ft);
phase = angle(ft);

subplot(2,2,1);stem(n,fn);title('幅度谱');
subplot(2,2,2);stem(n,phase);title('相位谱');

w1 = 0.4*pi;

syms t;
s1 = 0.2;
s2 = 0.2;
for k1 = 1:5
    s1 = s1 + 2*sin(k1*0.2*pi)*cos(w1*k1*t)./(pi*k1);
end

for k2 = 1:10
   s2 = s2 +  2*sin(k2*0.2*pi)*cos(w1*k2*t)./(pi*k2);
end

subplot(2,2,3);fplot(s1);title('5次谐波叠加');

subplot(2,2,4);fplot(s2);title('10次谐波叠加');