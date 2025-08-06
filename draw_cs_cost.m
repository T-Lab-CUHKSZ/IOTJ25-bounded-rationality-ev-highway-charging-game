clc;
clear;
close all;

global_init();

%% init

global_init();

global arrival_rate_A1;
global arrival_rate_A2;

sim_length = size(arrival_rate_A2,2); % should be 24*4
max_arrival_rate_1 = max(arrival_rate_A2); % Entrance1 用 A2 的数据
max_arrival_rate_2 = max(arrival_rate_A1); % Entrance2 用 A1 的数据，车流量大
max_arrival_rate = max_arrival_rate_1 + max_arrival_rate_2; % 由于车流交汇，最大值先设为flow之和


%% generate CS

global eta;

CS1 = highway_charging_station(4,eta,2.3);
CS2 = highway_charging_station(4,eta,2.3);
CS3 = highway_charging_station(4,eta,2.3);
CS4 = highway_charging_station(6,eta,2.5);
CS5 = highway_charging_station(6,eta,2.5);

CSs = [CS1, CS2, CS3, CS4, CS5];

[~,num_CS] = size(CSs);

%% construct EVs

global seed;

global V_list;
global Ed_0;
global Ed_s;

risk_aversion = 1.5;

% gen flow 1
EV_flow_1(1:sim_length,1: max_arrival_rate) = EV(0,0,0,0,0,0,0,0);
for i=1:sim_length
    N = arrival_rate_A2(i);

    for j=1:N
        rng(seed+j+i);
        batt_volumn = randsample(V_list,1);
        lambda = risk_aversion;
        alpha = 1.2;
        d_0 = round(normrnd(Ed_0,50));
        d_s = round(normrnd(Ed_s,50)); % 取整
        soc_t = 1;
        soc = randi([20,100],1) / 100;
        entrance = 1;
        destination = randi(2); % 设置为 1:1
        if destination == 1
            destination = 1;
        else
            destination = 2;
        end
        EV_flow_1(i,j)=EV(batt_volumn,soc,lambda,alpha,d_0,d_s,entrance,destination,soc_t);
    end
end

% gen flow 2
EV_flow_2(1:sim_length,1: max_arrival_rate) = EV(0,0,0,0,0,0,0,0);
for i=1:sim_length
    N = arrival_rate_A1(i);

    for j=1:N
        rng(seed+j+i);
        batt_volumn = randsample(V_list,1);
        lambda = risk_aversion;
        alpha = 1.2;
        d_0 = round(normrnd(Ed_0,50));
        d_s = round(normrnd(Ed_s,50)); % 取整
        soc_t = 1;
        soc = randi([20,100],1) / 100;
        entrance = 2;
        destination = randi(3); % 设置为 1:2
        if destination == 1
            destination = 1;
        else
            destination = 2;
        end
        EV_flow_2(i,j)=EV(batt_volumn,soc,lambda,alpha,d_0,d_s,entrance,destination,soc_t);
    end
end

%% simulate multi stations
tic;
[~,~,~,~,charging_demand_true] = sim_mul_stations(EV_flow_1,EV_flow_2,CSs);
[~,~,~,~,charging_demand_residual] = sim_mul_stations(EV_flow_1,EV_flow_2,CSs,1);
[~,~,~,~,charging_demand_o_CPT] = sim_mul_stations(EV_flow_1,EV_flow_2,CSs,2);
[~,~,~,~,charging_demand_nra] = sim_mul_stations(EV_flow_1,EV_flow_2,CSs,3);
toc

% 改跑购电成本

global Pe;
cum_cost_proposed = zeros(num_CS,sim_length);
cum_cost_residual = zeros(num_CS,sim_length);
cum_cost_o_CPT = zeros(num_CS,sim_length);
cum_cost_nra = zeros(num_CS,sim_length);

for i=1:num_CS
    % for each CS
    % call predicted X
    [X_proposed,~] = cal_min_e_cost(CSs(i),Pe,charging_demand_true(i,:));
    [X_residual,~] = cal_min_e_cost(CSs(i),Pe,charging_demand_residual(i,:));
    [X_o_CPT,~] = cal_min_e_cost(CSs(i),Pe,charging_demand_o_CPT(i,:));
    [X_nra,~] = cal_min_e_cost(CSs(i),Pe,charging_demand_nra(i,:));

    % cal profit
    cum_cost_proposed(i,:) = cal_CS_profit(CSs(i),Pe,X_proposed,charging_demand_true(i,:));
    cum_cost_residual(i,:) = cal_CS_profit(CSs(i),Pe,X_residual,charging_demand_true(i,:));
    cum_cost_o_CPT(i,:) = cal_CS_profit(CSs(i),Pe,X_o_CPT,charging_demand_true(i,:));
    cum_cost_nra(i,:) = cal_CS_profit(CSs(i),Pe,X_nra,charging_demand_true(i,:));
end

global save_flag;
global path;
save_flag = 0 % !!!!!! 真的要覆盖之前的图片吗？？？？？？

if sim_length ~= 24*4
    error("Wrong here");
end
start_time = datenum('00:00:00');
end_time = datenum('23:59:59');
time = linspace(start_time,end_time,24*4);


% for i=1:num_CS
%     fig = figure(i);
%     plot(time, cum_cost_proposed(i,:),'linewidth',10,'Marker','o','LineStyle','-');
%     hold on;
%     plot(time, cum_cost_residual(i,:),'linewidth',10,'Marker','o','LineStyle','-');
%     plot(time, cum_cost_o_CPT(i,:),'linewidth',10,'Marker','o','LineStyle','-');
%     plot(time, cum_cost_nra(i,:),'linewidth',10,'Marker','o','LineStyle','-');
%     grid on;
%     datetick('x','HH:MM');
%     xlim([datenum('00:00:00'),datenum('23:59:59')]);
%     xlabel('Time of Day');
%     ylabel('Cumulative charging Cost (CNY)');
%     legend('Proposed','Residual','o-CPT','Nra','Location','northwest');
%     set(gca,'FontSize',55);
%     fig.WindowState = 'maximized';
% 
%     file_name = strcat('charging_cost_CS',num2str(i));
%     if save_flag == 1
%         saveas(fig, [path,'\figures\',file_name],'jpg');
%         saveas(fig, [path,'\figures\original\',file_name],'fig');
%     end
% end

bar_data = [cum_cost_proposed(:,sim_length),cum_cost_residual(:,sim_length),cum_cost_o_CPT(:,sim_length),cum_cost_nra(:,sim_length)];
fig = figure(1);
b = bar(bar_data,'EdgeColor','k','LineWidth',1);
grid on;
ylabel('Cumulative charging Cost (CNY)');
ylim([1000,4000]);

set(gca,'FontSize',55);
set(gca, 'xticklabels',{'CS 1', 'CS 2', 'CS 3', 'CS 4', 'CS 5'});
fig.WindowState = 'maximized';

hatchfill2(b(1),'cross','HatchAngle',45,'HatchDensity',40,'HatchColor','k');
hatchfill2(b(2),'single','HatchAngle',45,'HatchDensity',40,'HatchColor','k');
hatchfill2(b(3),'single','HatchAngle',0,'HatchDensity',40,'HatchColor','k');
hatchfill2(b(4),'single','HatchAngle',-45,'HatchDensity',40,'HatchColor','k');

legend_data = {'Proposed','Residual','o-CPT', 'Nra'};
%legend('Proposed','Residual','o-CPT','Nra','Location','north');

% 'Padding', [2, 2, 10],
[legend_h, object_h, plot_h, text_str] = legendflex(b, legend_data, 'Location', 'north','Anchor', {'n', 'n'});
hatchfill2(object_h(5), 'cross', 'HatchAngle', 45, 'HatchDensity', 40, 'HatchColor', 'k');
hatchfill2(object_h(6), 'single', 'HatchAngle', 45, 'HatchDensity', 40, 'HatchColor', 'k');
hatchfill2(object_h(7), 'single', 'HatchAngle', 0, 'HatchDensity', 40, 'HatchColor', 'k');
hatchfill2(object_h(8), 'single', 'HatchAngle', -45, 'HatchDensity', 40, 'HatchColor', 'k');


file_name = 'charging_cost_weekend';
if save_flag == 1
    saveas(fig, [path,'\figures\',file_name],'jpg');
    saveas(fig, [path,'\figures\original\',file_name],'fig');
end

function cum_cost = cal_CS_profit(CS,Pe,X,true_demand)
[~,T]=size(true_demand);
cum_cost = zeros(1,T);

for t=1:T
    %profit = true_demand(t)*CS.charging_price - X(t)*Pe(t);
    cost = X(t)*Pe(t);
    if CS.storage_level + X(t) + 1e-6 < true_demand(t) % 1e-6 小数比大小精度补全
        % 如果不够充, 惩罚1.2倍率+50每次
        energy_diff = true_demand(t) - (CS.storage_level + X(t));
        cost = cost + energy_diff*Pe(t)*1.2 + 50;
        CS.storage_level = 0;
    else
        CS.storage_level = CS.storage_level + X(t) - true_demand(t);
    end

    if t==1
        cum_cost(t) = cost;
    else
        cum_cost(t) = cum_cost(t-1) + cost;
    end

end
end

function [X,fval] = cal_min_e_cost(CS, Pe, demand)
% demand size 1*T
% Pe size 1*T
[~,T]=size(demand);

% 都换成T*1
Pe = Pe';
demand = demand';
A = Pe';

A_ineq = [tril(ones(T));-1*tril(ones(T))];
b_ineq = zeros(1,T);

lb = zeros(T,1);
ub = CS.storage_charging_power*ones(T,1);

for i=1:T
    b_ineq(i) = CS.storage_max + sum(demand(1:i-1)) - CS.storage_level;
    b_ineq(i+T) = - (sum(demand(1:i)) - CS.storage_level);
end

options = optimoptions('linprog', 'Display', 'none');
[X, fval, exitflag, output] = linprog(A, A_ineq, b_ineq, [], [], lb, ub, options);
if exitflag < 0
    disp("Error in linprog!");
    disp(output);
end

end

function profits = cal_profit_multi_day(CS,Pe,X,true_demand,time)

profits = zeros(1,time);
for t=1:time
    if t == 1
        profits(t) = cal_CS_profit(CS,Pe,X,true_demand);
    else
        profits(t) = profits(t-1) + cal_CS_profit(CS,Pe,X,true_demand);
    end
end

end