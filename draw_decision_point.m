% settings:
% symmetric N-players, change risk_aversion, calculate the decision point 

clc;
clear;
close all;

global_init();




global Ed_0;
global Ed_s;
global eta;
global arrival_rate_A1;

alpha = 2;
%%
EV1 = EV(80,1,0,alpha,Ed_0,Ed_s,0,0,1);

EV2 = EV1;
EV3 = EV1;
EV4 = EV1;
EV5 = EV1;

EVs = [EV1, EV2, EV3, EV4, EV5];

% t = 45;
% N = arrival_rate_A1(t);
% 
% global V_list;
% global seed;
% for j=1:N
%     rng(seed+j);
%     batt_volumn = randsample(V_list,1);
%     lambda = 0; % 后面会赋值
%     alpha = 1.5;
%     d_0 = round(normrnd(Ed_0,50));
%     d_s = round(normrnd(Ed_s,50)); % 取整
%     soc_t = 1;
%     soc = randi([20,100],1) / 100;
%     entrance = 1;
%     destination = 0;
%     EVs(j)=EV(batt_volumn,soc,lambda,alpha,d_0,d_s,entrance,destination,soc_t);
% end


k = 4;
d = 200;

for i=1:size(EVs,2)
    EVs(i).dis_next_cs = d;
end

% simulate CS 1
%CS = highway_charging_station(k,80,1.15);
CS = highway_charging_station(k,eta,1.15);

congestion = 2+k;
for i=1:congestion
    CS.add_new_queuing_EVs(EVs(1));
end

N = size(EVs,2);

%% change parameter lambda

lambdas=0:0.05:5;

soc_h=zeros(1,size(lambdas,2));
%soc_h_o_CPT = zeros(1,size(lambdas,2));

for i=1:size(lambdas,2)
    for j=1:size(EVs,2)
        EVs(j).lambda = lambdas(i);
    end
    %soc_h(i)=cal_soc_hat(soc_d,soc_s);
    [decision_points,~]=solve_decision_points(EVs,CS);
    soc_h(i)=decision_points(1);
    %soc_h_o_CPT(i) = cal_soc_hat_o_CPT(N,EVs(1),CS);
end

soc_d = d / Ed_0;
soc_s = d / Ed_s;

% benchmarks 
soc_h_th = (soc_d + soc_s) / 2  * ones(1,size(lambdas,2));
soc_h_nra = soc_d * ones(1,size(lambdas,2));

%% output

% area figure

figure_y1=soc_h;
figure_Y1=zeros(size(lambdas,2),2);
for i=1:size(lambdas,2)
    figure_Y1(i,:)=[soc_h(i),1-soc_h(i)];
end

fig1 = figure(1);
a = area(lambdas,figure_Y1,'LineStyle',"-",'LineWidth',3);
a(1).FaceColor='#fef6d2';
a(2).FaceColor='#d6f0d3';
xlim([1,5]);
ylim([0.3,0.5]);
xtext=xlabel('$\lambda$');
ytext = ylabel('$\widehat{soc} (\%)$');
set(xtext, 'Interpreter', 'latex');
set(ytext, 'Interpreter', 'latex');
legend({'Charge','Not Charge'},'Location','northwest');
grid on;
set(gca,'FontSize',55);
fig1.WindowState = 'maximized';

figure_y2=soc_h_nra;
figure_Y2=zeros(size(lambdas,2),2);
for i=1:size(lambdas,2)
    figure_Y2(i,:)=[soc_h_nra(i),1-soc_h_nra(i)];
end

fig2 = figure(2);
a = area(lambdas,figure_Y2,'LineStyle',"-",'LineWidth',3);
a(1).FaceColor='#fef6d2';
a(2).FaceColor='#d6f0d3';
xlim([0,5]);
ylim([0.3,0.5]);
xtext=xlabel('$\lambda$');
ytext = ylabel('$\widehat{soc} (\%)$');
set(xtext, 'Interpreter', 'latex');
set(ytext, 'Interpreter', 'latex');
legend({'Charge','Not Charge'},'Location','northwest');
grid on;
set(gca,'FontSize',55);
fig2.WindowState = 'maximized';

global save_flag;
global path;
save_flag = 0 % !!!!!! 真的要覆盖之前的图片吗？？？？？？

if save_flag == 1
    saveas(fig1, [path,'\figures\charging_decision_point'],'jpg');
    saveas(fig1, [path,'\figures\original\charging_decision_point'],'fig');
    saveas(fig2, [path,'\figures\charging_decision_point_nra'],'jpg');
    saveas(fig2, [path,'\figures\original\charging_decision_point_nra'],'fig');
end

%% line figures


% fig1 = figure(1);
% plot(lambdas,100*soc_h,'linewidth',10,'Marker','o','LineStyle','-');
% hold on;
% plot(lambdas,100*soc_h_o_CPT,'linewidth',10,'Marker','+','LineStyle','--')
% plot(lambdas,100*soc_h_th,'linewidth',10,'Marker','*','LineStyle',':')
% plot(lambdas,100*soc_h_nra,'linewidth',10,'Marker','.','LineStyle','-.')
% legend("Proposed","o-CPT","Residual","Nra",'Location','east');
% xtext=xlabel('$\lambda$');
% ytext = ylabel('$\widehat{soc} (\%)$');
% set(xtext, 'Interpreter', 'latex');
% set(ytext, 'Interpreter', 'latex');
% ylim(100*[0.33,0.45]);
% grid on;
% set(gca,'FontSize',55);
% fig1.WindowState = 'maximized';
% 
% global save_flag;
% global path;
% save_flag = 0 % !!!!!! 真的要覆盖之前的图片吗？？？？？？
% 
% if save_flag == 1
%     saveas(fig1, [path,'\figures\soc_hat'],'jpg');
%     saveas(fig1, [path,'\figures\original\soc_hat'],'fig');
% end




