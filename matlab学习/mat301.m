%分析离散时间信号和系统
n = 0:15;
x1 = 0.6.^n;
x2 = (-0.6).^n;
x3 = 1.2.^n;
x4 = (-1.2).^n;

subplot(1,4,1);stem(n,x1,"filled");xlabel('a=0.6');
subplot(1,4,2);stem(n,x2,"filled");xlabel('a=-0.6');
subplot(1,4,3);stem(n,x3,"filled");xlabel('a=1.2');
subplot(1,4,4);stem(n,x4,"filled");xlabel('a=-1.2');





