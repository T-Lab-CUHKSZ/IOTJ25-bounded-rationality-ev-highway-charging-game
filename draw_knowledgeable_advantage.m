clc;
clear;

Not used!

global_init();

global Ed_0;
global Ed_s;

alpha = 1.5;
lambda = 3.5;

%% assume uniform distributed among [-50,+50]
EV1 = EV(100,1,lambda,alpha,Ed_0,Ed_s-175,1);

EV2 = EV(80,1,lambda,alpha,Ed_0-75,Ed_s+75,1);
EV3 = EV(60,1,lambda,alpha,Ed_0-50,Ed_s+50,1);
EV4 = EV(60,1,lambda,alpha,Ed_0-25,Ed_s+25,1);
EV5 = EV(40,1,lambda,alpha,Ed_0+25,Ed_s-25,1);
EV6 = EV(40,1,lambda,alpha,Ed_0+50,Ed_s-50,1);
EV7 = EV(80,1,lambda,alpha,Ed_0,Ed_s,1);

EVs = [EV1, EV2, EV3, EV4, EV5, EV6, EV7];

EVs = [EVs,EVs];

k = 2;
d = 120;

CS = highway_charging_station(k,80,1.15,d);

congestion = 1+k;
for i=1:congestion
    CS = CS.add_new_queuing_EVs(EV1);
end



k_start = 2;
k_end = 5;

it_length = (k_end - k_start) / 1 + 1;

cx_bar_data = zeros(it_length,3);
soc_hat_bar_data = zeros(it_length,3);

for i=1:it_length
    CS.num_charging_pile = k_start + i - 1;

    [decision_points_normal,~]=solve_decision_points_normal(EVs,CS);
    [decision_points_k,~,E_cx_list,soc_hat_opt]=solve_decision_points_knowledgeable(EVs,CS);

    cx_bar_data(i,:) = E_cx_list;
    soc_hat_bar_data(i,:) = [decision_points_normal(1),decision_points_k(1),soc_hat_opt];
end

fig1 = figure(1);
bar(cx_bar_data);
xlabel('The Number of Charging Piles');
ylabel('The Expected Queuing EVs Number');
grid on;
legend('Normal Drivers','Knowledgeable Drivers','Real Expectation','Location','southeast');
set(gca,'FontSize',55);
set(gca, 'GridAlpha', 1);
set(gca, 'GridLineStyle', ':');
fig1.WindowState = 'maximized';

fig2 = figure(2);
bar(k_start:k_end,soc_hat_bar_data);
xlabel('The Number of Charging Piles');
ylabel('Charging Decision Point');
ylim([0.4,0.5]);
grid on;
legend('Normal Drivers','Knowledgeable Drivers','Optimal','Location','southeast');
set(gca,'FontSize',45);
set(gca, 'GridAlpha', 1);
set(gca, 'GridLineStyle', ':');
set(gca, 'YTick', 0.4:0.02:0.5);
%set(gca, 'YMinorGrid','on');
fig2.WindowState = 'maximized';

global path;

save_flag = 0 % !!!!!! 真的要覆盖之前的图片吗？？？？？？

if save_flag == 1
    saveas(fig1, [path,'\figures\k_ad_e_cx'],'jpg');
    saveas(fig1, [path,'\figures\original\k_ad_e_cx'],'fig');
    saveas(fig2, [path,'\figures\k_ad_e_cx'],'jpg');
    saveas(fig2, [path,'\figures\original\k_ad_e_cx'],'fig');
end
