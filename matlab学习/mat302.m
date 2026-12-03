n = -4:8;
x1 = h_discrete(n+2) - h_discrete(n-4);
x2 = h_discrete(n) - h_discrete(n-5);
n1 = 0:20;
x3 = sin(n1*pi/5);
x4 = sin(n1*5);

subplot(1,4,1);stem(n,x1,"filled");xlabel('x1[n]');
subplot(1,4,2);stem(n,x2,"filled");xlabel('x2[n]');
subplot(1,4,3);stem(n1,x3,"filled");xlabel('x3[n]');
subplot(1,4,4);stem(n1,x4,"filled");xlabel('x4[n]');
