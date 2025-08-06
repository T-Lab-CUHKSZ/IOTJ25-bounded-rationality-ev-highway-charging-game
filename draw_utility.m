clc;
clear;

global_init();

%% generate CS

global eta;

k = 2;
P=1.15;
CS = highway_charging_station(k,eta,P);


%% generate EVs

global Ed_0;
global Ed_s;

% EV 1 的 soc 遍历，剩下的随机生成
alpha = 1.5;
lambda = 2.0;
EV1 = EV(80,1,lambda,alpha,Ed_0,Ed_s,1);

EV2 = EV1;
EV3 = EV1;


EV4 = EV1;
EV5 = EV1;

EVs = [EV1, EV2, EV3, EV4, EV5];

% 10 EV models
 EVs = [EVs,EVs];

global seed;
global Ed_s;
global Ed_0;

for i=2:5
    rng(seed+i);
    EVs(i).soc = dis * 1 / randi([Ed_s,Ed_0],1);
end

EVs = [EVs,EVs,EVs,EVs];

%% add EVs to queue

congestion = 2+k; % 排队车辆2辆
for i=1:congestion
    CS.add_new_queuing_EVs(EV2);
end

%% EV1 thresholds

soc_s = CS.dis_next_server / EVs(1).d_s;
soc_d = CS.dis_next_server / EVs(1).d_0;

%% solve decision point for EV 1
%tic;

% constant
decision_point_c = (soc_s + soc_d) / 2;

% g-CPT
decision_point_g_CPT = cal_soc_hat(size(EVs,2),EVs(1),CS);
soc_hat = decision_point_g_CPT;

% o-CPT
decision_points_o_CPT = solve_decision_points_o_CPT(EVs, CS);
decision_point_o_CPT = decision_points_o_CPT(1); %EV1

%toc


soc=soc_d:0.001:soc_s;
cost_th = zeros(1,size(soc,2));
cost_o_CPT = zeros(1,size(soc,2));
cost_g_CPT = zeros(1,size(soc,2));

for i=1:size(soc,2)
    EVs(1).soc = soc(i);
    if soc(i) <= decision_point_c % charge
        cost_th(i)=cal_EV_cost(EVs(1),CS,1,size(EVs,2),soc_hat);
    else
        cost_th(i)=cal_EV_cost(EVs(1),CS,0,size(EVs,2),soc_hat);
    end

    if soc(i) <= decision_point_o_CPT
        cost_o_CPT(i)=cal_EV_cost(EVs(1),CS,1,size(EVs,2),soc_hat);
    else
        cost_o_CPT(i)=cal_EV_cost(EVs(1),CS,0,size(EVs,2),soc_hat);
    end

    if soc(i) <= decision_point_g_CPT % charge
        cost_g_CPT(i)=cal_EV_cost(EVs(1),CS,1,size(EVs,2),soc_hat);
    else
        cost_g_CPT(i)=cal_EV_cost(EVs(1),CS,0,size(EVs,2),soc_hat);
    end
end

fig1 = figure(1);
plot(100*soc,cost_g_CPT,'linewidth',10,'Marker','+','LineStyle','-')
hold on;
plot(100*soc,cost_th,'linewidth',10,'Marker','*','LineStyle','--');
plot(100*soc,cost_o_CPT,'linewidth',10,'Marker','.','LineStyle',':')
legend("Proposed","Residual","o-CPT");
xlabel('SoC');
ylabel('Cost (CNY)');
xlim(100*[0.41,0.46]); % 扩大到100%
xtickformat('percentage');
grid on;
set(gca,'FontSize',55);
fig1.WindowState = 'maximized';



global save_flag;
global path;
save_flag = 0 % !!!!!! 真的要覆盖之前的图片吗？？？？？？

if save_flag == 1
    saveas(fig1, [path,'\figures\utility_20EVs'],'jpg');
    saveas(fig1, [path,'\figures\original\utility_20EVs'],'fig');
end

