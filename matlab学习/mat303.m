clear;
clc;
close all;

n1 = 0:15;
x = n1.*(h_discrete(n1)-h_discrete(n1-16));

n2 = 0:11;
h = (0.8.^n2).*(h_discrete(n2)-h_discrete(n2-12));

y = conv(x,h);




subplot(2,2,1); stem(n1,x,"filled");
subplot(2,2,2); stem(n2,h,"filled");


subplot(2,2,3); stem((0:length(y)-1),y,"filled");
p = get(gca,'position');p(3) = 2.4*p(3);set(gca,'position',p);



