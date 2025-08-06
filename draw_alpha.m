clear;
clc;

x=0:1:100;
y2=x;
y3=x.^0.8;
y1=x.^1.2;

plot(x,y1,x,y2,x,y3,'linewidth',6);
xlim([0,100]);
ylim([0,100]);
legend({'α>1','α=1','α<1'});
grid on;
set(gca,'FontSize',40);
set(gca,'xtick',[],'xticklabel',[]);
set(gca,'ytick',[],'yticklabel',[]);
%plot(x,y1);