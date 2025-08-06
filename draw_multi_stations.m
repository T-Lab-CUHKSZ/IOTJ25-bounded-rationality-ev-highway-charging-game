clc;
clear;
close all;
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

risk_aversion = 0; % 模拟no risk aversion 场景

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
[EV_out_up_no,EV_out_down_no,queuing_num_no,average_queuing_time_no,charging_demand_no] = sim_mul_stations(EV_flow_1,EV_flow_2,CSs);
toc

risk_aversion = 1.5;

for i=1:sim_length
    N = arrival_rate_A2(i);
    for j=1:N
        EV_flow_1(i,j).lambda = risk_aversion;
    end
end
for i=1:sim_length
    N = arrival_rate_A1(i);
    for j=1:N
        EV_flow_2(i,j).lambda = risk_aversion;
    end
end


[EV_out_up_low,EV_out_down_low,queuing_num_low,average_queuing_time_low,charging_demand_low] = sim_mul_stations(EV_flow_1,EV_flow_2,CSs);

risk_aversion = 3.5;

for i=1:sim_length
    N = arrival_rate_A2(i);
    for j=1:N
        EV_flow_1(i,j).lambda = risk_aversion;
    end
end
for i=1:sim_length
    N = arrival_rate_A1(i);
    for j=1:N
        EV_flow_2(i,j).lambda = risk_aversion;
    end
end

% 跑24*4的真实数据
if sim_length ~= 24*4
    error("Wrong here");
end
start_time = datenum('00:00:00');
end_time = datenum('23:59:59');
time = linspace(start_time,end_time,24*4);

[EV_out_up_high,EV_out_down_high,queuing_num_high,average_queuing_time_high,charging_demand_high] = sim_mul_stations(EV_flow_1,EV_flow_2,CSs);

%% output
global path;
global save_flag;
save_flag = 0; %% !!This will overwrite the existing files!!

%% queuing num
for i=1:num_CS
    fig = figure(i);
    plot(time,queuing_num_no(i,:),'linewidth',10,'Marker','+','LineStyle',':');
    hold on;
    plot(time,queuing_num_low(i,:),'linewidth',10,'Marker','o','LineStyle','-');
    plot(time,queuing_num_high(i,:),'linewidth',10,'Marker','o','LineStyle','-.');
    grid on;
    datetick('x','HH:MM');
    xlim([datenum('00:00:00'),datenum('23:00:00')]);
    xlabel('Time of Day');
    ylabel('The Number of Queuing EVs');
    legend('\lambda=0','\lambda=1.5','\lambda=3.5');
    set(gca,'FontSize',55);
    fig.WindowState = 'maximized';

    file_name = strcat('queuing_num_CS',num2str(i));
    if save_flag == 1
        saveas(fig, [path,'\figures\',file_name],'jpg');
        saveas(fig, [path,'\figures\original\',file_name],'fig');
    end
end

%% average queuing time
for i=1:num_CS
    fig = figure(i+num_CS);
    plot(time,average_queuing_time_no(i,:),'linewidth',10,'Marker','+','LineStyle',':');
    hold on;
    plot(time,average_queuing_time_low(i,:),'linewidth',10,'Marker','o','LineStyle','-');
    plot(time,average_queuing_time_high(i,:),'linewidth',10,'Marker','o','LineStyle','-.');
    grid on;
    datetick('x','HH:MM');
    xlim([datenum('00:00:00'),datenum('23:00:00')]);
    xlabel('Time of Day');
    ylabel('Average Queuing Time (h)');
    legend('\lambda=0','\lambda=1.5','\lambda=3.5');
    set(gca,'FontSize',55);
    fig.WindowState = 'maximized';

    file_name = strcat('average_queuing_time_CS',num2str(i));
    if save_flag == 1
        saveas(fig, [path,'\figures\',file_name],'jpg');
        saveas(fig, [path,'\figures\original\',file_name],'fig');
    end
end

%% charging demand
for i=1:num_CS
    fig = figure(i+num_CS*2);
    plot(time,charging_demand_no(i,:),'linewidth',10,'Marker','+','LineStyle',':');
    hold on;
    plot(time,charging_demand_low(i,:),'linewidth',10,'Marker','o','LineStyle','-');
    plot(time,charging_demand_high(i,:),'linewidth',10,'Marker','o','LineStyle','-.');
    grid on;
    datetick('x','HH:MM');
    xlim([datenum('00:00:00'),datenum('23:00:00')]);
    xlabel('Time of Day');
    ylabel('Charging Demand (kWh)');
    legend('\lambda=0','\lambda=1.5','\lambda=3.5');
    set(gca,'FontSize',55);
    fig.WindowState = 'maximized';

    file_name = strcat('charging_demand_CS',num2str(i));
    if save_flag == 1
        saveas(fig, [path,'\figures\',file_name],'jpg');
        saveas(fig, [path,'\figures\original\',file_name],'fig');
    end
end

%% output
%time4 = linspace(start_time,end_time,24);

departure_up_no = zeros(1,sim_length);
departure_up_low = zeros(1,sim_length);
departure_up_high = zeros(1,sim_length);
for t=1:sim_length
    departure_up_no(t) = get_non_zero_element(EV_out_up_no(t,:));
    departure_up_low(t) = get_non_zero_element(EV_out_up_low(t,:));
    departure_up_high(t) = get_non_zero_element(EV_out_up_high(t,:));
end

% size 1*96, bar size 96*3
fig = figure(1+num_CS*3);
%plot(time,departure_up_no,'linewidth',10,'Marker','+','LineStyle','-','Color','#0072BD');
bar(0:23,sum(reshape(departure_up_no,4,[])),'FaceColor','#0072BD');
grid on;
%datetick('x','HH:MM');
%xlim([datenum('00:00:00'),datenum('23:00:00')]);
xlim([0-0.5,23+0.5]);
ylim([0,40]);
xlabel('Time of Day (h)');
ylabel('Departure');
set(gca,'FontSize',55);
fig.WindowState = 'maximized';

file_name = 'Departure_A2_no';
if save_flag == 1
    saveas(fig, [path,'\figures\',file_name],'jpg');
    saveas(fig, [path,'\figures\original\',file_name],'fig');
end

fig = figure(2+num_CS*3);
%plot(time,departure_up_low,'linewidth',10,'Marker','o','LineStyle','-','Color','#D95319');
bar(0:23,sum(reshape(departure_up_low,4,[])),'FaceColor','#D95319');
grid on;
%datetick('x','HH:MM');
%xlim([datenum('00:00:00'),datenum('23:00:00')]);
xlim([0-0.5,23+0.5]);
ylim([0,40]);
xlabel('Time of Day (h)');
ylabel('Departure');
set(gca,'FontSize',55);
fig.WindowState = 'maximized';

file_name = 'Departure_A2_low';
if save_flag == 1
    saveas(fig, [path,'\figures\',file_name],'jpg');
    saveas(fig, [path,'\figures\original\',file_name],'fig');
end

fig = figure(3+num_CS*3);
%plot(time,departure_up_high,'linewidth',10,'Marker','o','LineStyle','-','Color','#EDB120');
bar(0:23,sum(reshape(departure_up_high,4,[])),'FaceColor','#EDB120');
grid on;
%datetick('x','HH:MM');
%xlim([datenum('00:00:00'),datenum('23:00:00')]);
xlim([0-0.5,23+0.5]);
ylim([0,40]);
xlabel('Time of Day (h)');
ylabel('Departure');
set(gca,'FontSize',55);
fig.WindowState = 'maximized';

file_name = 'Departure_A2_high';
if save_flag == 1
    saveas(fig, [path,'\figures\',file_name],'jpg');
    saveas(fig, [path,'\figures\original\',file_name],'fig');
end

departure_down_no = zeros(1,sim_length);
departure_down_low = zeros(1,sim_length);
departure_down_high = zeros(1,sim_length);
for t=1:sim_length
    departure_down_no(t) = get_non_zero_element(EV_out_down_no(t,:));
    departure_down_low(t) = get_non_zero_element(EV_out_down_low(t,:));
    departure_down_high(t) = get_non_zero_element(EV_out_down_high(t,:));
end

fig = figure(1+3+num_CS*3);
%plot(time,departure_down_no,'linewidth',10,'Marker','+','LineStyle','-','Color','#0072BD');
bar(0:23,sum(reshape(departure_down_no,4,[])),'FaceColor','#0072BD');
grid on;
%datetick('x','HH:MM');
%xlim([datenum('00:00:00'),datenum('23:00:00')]);
xlim([0-0.5,23+0.5]);
ylim([0,40]);
xlabel('Time of Day (h)');
ylabel('Departure');
set(gca,'FontSize',55);
fig.WindowState = 'maximized';

file_name = 'Departure_A1_no';
if save_flag == 1
    saveas(fig, [path,'\figures\',file_name],'jpg');
    saveas(fig, [path,'\figures\original\',file_name],'fig');
end

fig = figure(2+3+num_CS*3);
%plot(time,departure_down_low,'linewidth',10,'Marker','o','LineStyle','-','Color','#D95319');
bar(0:23,sum(reshape(departure_down_low,4,[])),'FaceColor','#D95319');
grid on;
%datetick('x','HH:MM');
%xlim([datenum('00:00:00'),datenum('23:00:00')]);
xlim([0-0.5,23+0.5]);
ylim([0,40]);
xlabel('Time of Day (h)');
ylabel('Departure');
set(gca,'FontSize',55);
fig.WindowState = 'maximized';

file_name = 'Departure_A1_low';
if save_flag == 1
    saveas(fig, [path,'\figures\',file_name],'jpg');
    saveas(fig, [path,'\figures\original\',file_name],'fig');
end


fig = figure(3+3+num_CS*3);
%plot(time,departure_down_high,'linewidth',10,'Marker','o','LineStyle','-','Color','#EDB120');
bar(0:23,sum(reshape(departure_down_high,4,[])),'FaceColor','#EDB120');
grid on;
%datetick('x','HH:MM');
%xlim([datenum('00:00:00'),datenum('23:00:00')]);
xlim([0-0.5,23+0.5]);
ylim([0,40]);
xlabel('Time of Day (h)');
ylabel('Departure');
set(gca,'FontSize',55);
fig.WindowState = 'maximized';

file_name = 'Departure_A1_high';
if save_flag == 1
    saveas(fig, [path,'\figures\',file_name],'jpg');
    saveas(fig, [path,'\figures\original\',file_name],'fig');
end
