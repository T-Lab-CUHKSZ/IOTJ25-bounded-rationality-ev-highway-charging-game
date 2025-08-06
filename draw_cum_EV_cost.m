clc;
clear;

global_init();

%% init paramters
global seed;
global arrival_rate_A1;

sim_length = size(arrival_rate_A1,2);
max_arrival_rate = max(arrival_rate_A1);

%% generate CS

global eta;

dis = 200;
k = 8; 
P= 1.15;
CS = highway_charging_station(k,eta,P);

%% generate EVs

global V_list;
global Ed_0;
global Ed_s;

EVs(1:sim_length,1:max_arrival_rate) = EV(0,0,0,0,0,0,0,0);

for i=1:sim_length
    N = arrival_rate_A1(i);

    for j=1:N
        rng(seed+j+i);
        batt_volumn = randsample(V_list,1);
        lambda = 1.5;
        alpha = 1.5;
        d_0 = round(normrnd(Ed_0,50));
        d_s = round(normrnd(Ed_s,50)); % 取整
        soc_t = 1;
        % random among 10-90%
        % soc = randi([10,90],1) / 100;
        % random among soc_s and soc_d
        soc = dis * 1 / randi([d_s,d_0],1);
        entrance = 0;
        destination = 0;
        EVs(i,j)=EV(batt_volumn,soc,lambda,alpha,d_0,d_s,entrance,destination,soc_t);
        EVs(i,j).dis_next_cs = dis;
    end
end

%% simulate one station
tic;
[~,soc_hat_g_CPT,~,~,~,cum_cost_g_CPT] = sim_one_station(EVs,CS,0);
[~,soc_hat_residual,~,~,~,cum_cost_residual] = sim_one_station(EVs,CS,1);
[~,soc_hat_o_CPT,~,~,~,cum_cost_o_CPT] = sim_one_station(EVs,CS,2);
[~,soc_hat_nra,~,~,~,cum_cost_nra] = sim_one_station(EVs,CS,3);
toc

if sim_length ~= 24*4
    error("Wrong here");
end
start_time = datenum('00:00:00');
end_time = datenum('23:59:59');
time = linspace(start_time,end_time,24*4);

fig1 = figure(1);
plot(time,cum_cost_g_CPT,'linewidth',10,'Marker','+','LineStyle','-')
hold on;
plot(time,cum_cost_residual,'linewidth',10,'Marker','*','LineStyle','--');
plot(time,cum_cost_o_CPT,'linewidth',10,'Marker','.','LineStyle',':');
plot(time,cum_cost_nra,'linewidth',10,'Marker','.','LineStyle','-.');
legend("Proposed","Residual","o-CPT","Nra",'Location','northwest');
xlabel('Time of day');
ylabel('Cumulated Cost (CNY)');
%ylim([1,2e4]);
datetick('x','HH:MM');
grid on;
set(gca,'FontSize',55);
fig1.WindowState = 'maximized';

global save_flag;
global path;
save_flag = 0 % !!!!!! 真的要覆盖之前的图片吗？？？？？？

if save_flag == 1
    saveas(fig1, [path,'\figures\cum_cost'],'jpg');
    saveas(fig1, [path,'\figures\original\cum_cost'],'fig');
end

