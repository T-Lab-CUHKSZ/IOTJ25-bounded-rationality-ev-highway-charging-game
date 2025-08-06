clc;
clear;

%% init

global_init();

%% generate CS

global eta;

CS1 = highway_charging_station(4,eta,1.15,55);
CS2 = highway_charging_station(4,eta,1.15,73);
CS3 = highway_charging_station(4,eta,1.15,61);
CS4 = highway_charging_station(4,eta,1.15,32);
CS5 = highway_charging_station(4,eta,1.15,51);
CS6 = highway_charging_station(4,eta,1.15,106);
CS7 = highway_charging_station(6,eta,1.26,86);
CS8 = highway_charging_station(4,eta,1.26,65);
CS9 = highway_charging_station(18,eta,2.5,39);
CS10 = highway_charging_station(4,eta,1.26,75);

CSs = [CS1,CS2,CS3,CS4,CS5,CS6,CS7,CS8,CS9,CS10];

[~,num_CS] = size(CSs);

%% construct EVs

global seed;

global V_list;
global Ed_0;
global Ed_s;

global arrival_rate;

%arrival_rate = [7,3,5,4,2,6,8,7,8,9,7,5,8,10,4,8,6,2,1,0];

sim_length = size(arrival_rate,2);
max_arrival_rate = max(arrival_rate);

EVs(1:sim_length,1:max_arrival_rate) = EV(0,0,0,0,0,0,0);


for i=1:sim_length
    N = arrival_rate(i);

    for j=1:N
        rng(seed+j+i);
        batt_volumn = randsample(V_list,1);
        lambda = 0;
        alpha = 1.2;
        d_0 = round(normrnd(Ed_0,50));
        d_s = round(normrnd(Ed_s,50)); % 取整
        soc_t = 1;
        %random among 10-90%
        soc = randi([10,90],1) / 100;
        % random among soc_s and soc_d
        %soc = dis * 1 / randi([d_s,d_0],1);
        EVs(i,j)=EV(batt_volumn,soc,lambda,alpha,d_0,d_s,soc_t);
    end
end

%% simulate multi stations
tic;
[~,~,queuing_num_1,average_queuing_time_1] = sim_mul_stations(EVs,CSs);

toc

risk_aversion = 2.0;

for i=1:sim_length
    N = arrival_rate(i);

    for j=1:N
        EVs(i,j).lambda = risk_aversion;
    end
end

[~,~,queuing_num_2,average_queuing_time_2] = sim_mul_stations(EVs,CSs);

for i=1:num_CS
    figure(i);

    plot(1:sim_length,queuing_num_1(i,:),'linewidth',10,'Marker','o','LineStyle','-');
    hold on;
    plot(1:sim_length,queuing_num_2(i,:),'linewidth',10,'Marker','o','LineStyle','-');
    %plot(1:sim_length,arrival_rate,'linewidth',10,'Marker','+','LineStyle',':');
    xlabel('Arrival time (x5min)');
    ylabel('The Number of Queuing EVs');
    grid on;
    xlim([1 sim_length]);
    legend('\lambda=1.2','\lambda=3.5');
    set(gca,'FontSize',55);
end
