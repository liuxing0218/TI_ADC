n = 0:50;
x = 4*sin(n*pi/5);

a = [2 -3 2];b=[1 1];
y = filter(b,a,x);
subplot(2,1,1);stem(n,x,"filled");xlabel('x[n]');
subplot(2,1,2);stem(n,y,"filled");xlabel('y[n]');

