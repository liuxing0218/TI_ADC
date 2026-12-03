clear;
clc;
close all;

syms w t;
H = simplify(exp(-1i*w*2)*(heaviside(w+4)-heaviside(w-4)));
disp(['H(w):',char(H)]);
h = simplify(ifourier(H,w,t));
disp(['h(t):',char(h)]);
g = int(h); %对h积分
disp(['g(t):',char(g)]);

subplot(121);fplot(h);axis([-6,6,-0.3,1.4]);title('h(t)');grid on;
subplot(122);fplot(g);xlim([-6 6]);title('g(t)');grid on;
