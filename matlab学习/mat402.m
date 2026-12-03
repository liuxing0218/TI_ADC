syms t;
f1 = sin(t)/t;
F1 = simplify(fourier(f1));
subplot(221);fplot(f1,[-10,10]);xlabel('t');title('sin(t)/t');
subplot(222);fplot(F1,[-2,2]);ylim([-0.5,3.5]);xlabel('\Omega');title('\pi[u(\Omega+1)-u(\Omega-1)]')

f2 = (heaviside(t+1)-heaviside(t-1))*pi;
F2 = simplify(fourier(f2));
subplot(223);fplot(f2,[-2,2]);xlabel('t');title('\pi[u(t+1)-u(t-1)]');
subplot(224);fplot(F2,[-10,10]);xlabel('\Omega');title('2*\piSa(\Omega)')


