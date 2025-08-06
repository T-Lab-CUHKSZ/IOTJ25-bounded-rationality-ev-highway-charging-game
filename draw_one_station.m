clc;
clear;

global_init();

%% init paramters
global seed;

%arrival_rate = [7,8,3,4,2,6,8,7,8,9,7,5,8,10,10,0,0,2,1,0,0,0,0,0,0,0,0,0,0,0];

global arrival_rate_A1;
arrival_rate = arrival_rate_A1;
sim_length = size(arrival_rate,2);
max_arrival_rate = max(arrival_rate);

%% generate CS

global eta;

dis = 200;
k = 16; 
P=1.15;
CS = highway_charging_station(k,eta,P);

%% generate EVs

global V_list;
global Ed_0;
global Ed_s;

EVs(1:sim_length,1:max_arrival_rate) = EV(0,0,0,0,0,0,0,0);

for i=1:sim_length
    N = arrival_rate(i);

    for j=1:N
        rng(seed+j+i);
        batt_volumn = randsample(V_list,1);
        lambda = 0; % 先跑无range anxiety 情况
        alpha = 1.5;
        d_0 = round(normrnd(Ed_0,50));
        d_s = round(normrnd(Ed_s,50)); % 取整
        % random among 10-90%
        % soc = randi([10,90],1) / 100;
        % random among soc_s and soc_d
        soc = dis * 1 / randi([d_s,3*d_0],1); % 2024/4/6 confusing about this 3
        EVs(i,j)=EV(batt_volumn,soc,lambda,alpha,d_0,d_s,1,1);
        EVs(i,j).dis_next_cs = 200;
    end
end

%% simulate one station
tic;
[EV_out_no,soc_hat_no,queuing_num_no,average_queuing_time_no,charging_demand_no] = sim_one_station(EVs,CS);
toc
% change risk aversion

risk_aversion_1 = 1.5;

for i=1:sim_length
    N = arrival_rate(i);

    for j=1:N
        EVs(i,j).lambda = risk_aversion_1;
    end
end


[EV_out1,soc_hat_1,queuing_num_1,average_queuing_time_1,charging_demand_1] = sim_one_station(EVs,CS);

% change risk aversion

risk_aversion_2 = 3.5;

for i=1:sim_length
    N = arrival_rate(i);

    for j=1:N
        EVs(i,j).lambda = risk_aversion_2;
    end
end

[EV_out2,soc_hat_2,queuing_num_2,average_queuing_time_2,charging_demand_2] = sim_one_station(EVs,CS);

%plot(1:sim_length,queuing_num_1,1:sim_length,queuing_num_2);

% 跑24*4的真实数据
if sim_length ~= 24*4
    error("Wrong here");
end
start_time = datenum('00:00:00');
end_time = datenum('23:59:59');
time = linspace(start_time,end_time,24*4);


fig1 = figure(1);
plot(time,queuing_num_1,'linewidth',10,'Marker','o','LineStyle','-');
hold on;
plot(time,queuing_num_2,'linewidth',10,'Marker','o','LineStyle','-.');
plot(time,queuing_num_no,'linewidth',10,'Marker','+','LineStyle',':');
datetick('x','HH:MM');
xlabel('Time of Day');
ylabel('The Number of Queuing EVs');
grid on;
legend('\lambda=1.5','\lambda=3.5','Nra','Location','northwest');
set(gca,'FontSize',55);
fig1.WindowState = 'maximized';

fig2 = figure(2);
plot(time,charging_demand_1,'linewidth',10,'Marker','o','LineStyle','-');
hold on;
plot(time,charging_demand_2,'linewidth',10,'Marker','o','LineStyle','-.');
plot(time,charging_demand_no,'linewidth',10,'Marker','+','LineStyle',':');
datetick('x','HH:MM');
xlim([datenum('11:00:00'),datenum('20:00:00')]);
%ylim()
xlabel('Time of Day');
ylabel('Charging Demand (kWh)');
grid on;
legend('\lambda=1.5','\lambda=3.5','Nra','Location','north');
set(gca,'FontSize',55);
fig2.WindowState = 'maximized';

fig3 = figure(3);
plot(time,average_queuing_time_1,'linewidth',10,'Marker','o','LineStyle','-');
hold on;
plot(time,average_queuing_time_2,'linewidth',10,'Marker','o','LineStyle','-.');
plot(time,average_queuing_time_no,'linewidth',10,'Marker','+','LineStyle',':');
datetick('x','HH:MM');
xlabel('Time of Day');
ylabel('Queuing Time (h)');
grid on;
legend('\lambda=1.5','\lambda=3.5','Nra','Location','northwest');
set(gca,'FontSize',55);
fig3.WindowState = 'maximized';

global save_flag;
global path;
save_flag = 0 % !!!!!! 真的要覆盖之前的图片吗？？？？？？

if save_flag == 1
    saveas(fig1, [path,'\figures\queuing_num'],'jpg');
    saveas(fig1, [path,'\figures\original\queuing_num'],'fig');
    saveas(fig2, [path,'\figures\charging_demand'],'jpg');
    saveas(fig2, [path,'\figures\original\charging_demand'],'fig');
    saveas(fig3, [path,'\figures\average_queuing_time'],'jpg');
    saveas(fig3, [path,'\figures\original\average_queuing_time'],'fig');
end
