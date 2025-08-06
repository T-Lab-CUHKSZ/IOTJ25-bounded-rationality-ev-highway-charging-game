function [EV_out_up,EV_out_down,queuing_num,average_queuing_time,charging_demand] = sim_mul_stations(EV_flow_up,EV_flow_down,CSs,method)
%对多站情况进行模拟
%   input: EV_flow_up: flow 1每15分钟来的EV数量, size sim_length *
%                                                    max_arrival_rate
%          EV_flow_down: flow 2每15分钟来的EV数量, size sim_length *
%                                                      max_arrival_rate
%          CSs: 全部充电站信息, size 1 * num_CS
%          method: 0 proposed, 1 Residual, 2 o-CPT, 3 Nra
%   output: EV_out_up: exit 1 EV flow, size sim_length * (max_arrival_rate
%                                           + max_charging_pile)
%           EV_out_down: exit 2 EV flow, size sim_length * (max_arrival_rate
%                                             + max_charging_pile)
%           queuing_num:    queuing number in each station, size CS_num * sim_length
%           average_queuing_time:   average queuing time for EV inside EV
%                                   queue, size CS_num * sim_length
%           charging_demand:    the charging demand at each CS, size CS_num
%                               * sim_length

%           暂不输出soc_hat


if nargin == 3
    method = 0;
end

[sim_length, max_arrival_rate_1] = size(EV_flow_up);
[~, max_arrival_rate_2] = size(EV_flow_down);

if max_arrival_rate_1 == max_arrival_rate_2
    max_arrival_rate = max_arrival_rate_1;
else
    error("Different size! %d,%d", max_arrival_rate_1, max_arrival_rate_2);
end

[~,num_CS] = size(CSs);

max_charger_num = -1;
% 计算CS max_charger_num
for i=1:num_CS
    if max_charger_num > CSs(i).num_charging_pile
        max_charger_num = CSs(i).num_charging_pile;
    end
end

soc_hat = zeros(num_CS,sim_length,max_arrival_rate + max_charger_num);
queuing_num = zeros(num_CS,sim_length);
average_queuing_time = zeros(num_CS,sim_length);
charging_demand = zeros(num_CS,sim_length);
EV_out(1:num_CS,1:sim_length,1:(max_arrival_rate_1+max_charger_num)) = EV(0,0,0,0,0,0,0,0);


global dis_matrix;

%% Entrance 1 to CS 1

for t = 1:sim_length
    N=get_non_zero_element(EV_flow_up(t,:));
    for i=1:N
        EV_flow_up(t,i).soc = EV_flow_up(t,i).soc - dis_matrix(1,1) / EV_flow_up(t,i).d_0;
        EV_flow_up(t,i).position = 1;
        % change dis_next_station
        if EV_flow_up(t,i).destination == 1
            EV_flow_up(t,i).dis_next_cs = dis_matrix(3,4);
        elseif EV_flow_up(t,i).destination == 2
            EV_flow_up(t,i).dis_next_cs = dis_matrix(3,5);
        else
            error("Wrong destination in EV(%d,%d)!",t,i);
        end
    end
end

%% CS 1
CS = CSs(1);
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_up(t,:));
    % step1: cal soc_hat
    switch method
        case 0
            [soc_hat(1,t,1:N),CS] = solve_decision_points_traffic(EV_flow_up(t,1:N),CS);
        case 1
            [soc_hat(1,t,1:N),CS] = solve_decision_points_residual(EV_flow_up(t,1:N),CS);
        case 2
            [soc_hat(1,t,1:N),CS] = solve_decision_points_o_CPT(EV_flow_up(t,1:N),CS);
        case 3
            [soc_hat(1,t,1:N),CS] = solve_decision_points_nra(EV_flow_up(t,1:N),CS);
    end

    % step2: past time
    [CS,EV_finish_charging] = CS.past_time(15/60); % 15 min pre time slot
    % step3: construct EV_out
    % EV_out 包括没充电的EV和充好电的EV
    [~,num_EV_out] = size(EV_finish_charging);
    EV_out(1,t,1:num_EV_out) = EV_finish_charging;
    % step4: 更新统计数据
    for j=1:N
        if (EV_flow_up(t,j).position ~= 1)
            error("Wrong EV %d at CS 1!", EV_flow_up(t,j).position);
        end
        if (EV_flow_up(t,j).soc > soc_hat(1,t,j))
            num_EV_out = num_EV_out + 1;
            EV_out(1,t,num_EV_out) = EV_flow_up(t,j);
        else
            charging_demand(1,t) = charging_demand(1,t) + EV_flow_up(t,j).batt_volumn * (EV_flow_up(t,j).soc_t - EV_flow_up(t,j).soc);
        end
    end
    % step5: output
    queuing_num(1,t)=CS.get_num_queuing_EVs();
    average_queuing_time(1,t) = CS.get_avg_queuing_time();
end

EV_flow_up = EV_out(1,1:sim_length,1:(max_arrival_rate_1+max_charger_num));
EV_flow_up = reshape(EV_flow_up,[sim_length,max_arrival_rate+max_charger_num]);

%% Entrance 2 to CS 2

for t = 1:sim_length
    N=get_non_zero_element(EV_flow_down(t,:));
    for i=1:N
        EV_flow_down(t,i).soc = EV_flow_down(t,i).soc - dis_matrix(2,2) / EV_flow_down(t,i).d_0;
        EV_flow_down(t,i).position = 2;
        % change dis_next_station
        if EV_flow_down(t,i).destination == 1
            EV_flow_down(t,i).dis_next_cs = dis_matrix(4,3);
        elseif EV_flow_down(t,i).destination == 2
            EV_flow_down(t,i).dis_next_cs = dis_matrix(4,5);
        else
            error("Wrong destination in EV(%d,%d)!",t,i);
        end
    end
end

%% CS 2
CS = CSs(2);
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_down(t,:));
    % step1: cal soc_hat

    switch method
        case 0
            [soc_hat(2,t,1:N),CS] = solve_decision_points_traffic(EV_flow_down(t,1:N),CS);
        case 1
            [soc_hat(2,t,1:N),CS] = solve_decision_points_residual(EV_flow_down(t,1:N),CS);
        case 2
            [soc_hat(2,t,1:N),CS] = solve_decision_points_o_CPT(EV_flow_down(t,1:N),CS);
        case 3
            [soc_hat(2,t,1:N),CS] = solve_decision_points_nra(EV_flow_down(t,1:N),CS);
    end

    % step2: past time
    [CS,EV_finish_charging] = CS.past_time(15/60); % 15 min pre time slot
    % step3: construct EV_out
    % EV_out 包括没充电的EV和充好电的EV
    [~,num_EV_out] = size(EV_finish_charging);
    EV_out(2,t,1:num_EV_out) = EV_finish_charging;
    % step4: 更新统计数据
    for j=1:N
        if (EV_flow_down(t,j).position ~= 2)
            error("Wrong EV %d at CS 2!", EV_flow_down(t,j).position);
        end
        if (EV_flow_down(t,j).soc > soc_hat(2,t,j))
            num_EV_out = num_EV_out + 1;
            EV_out(2,t,num_EV_out) = EV_flow_down(t,j);
        else
            charging_demand(2,t) = charging_demand(2,t) + EV_flow_down(t,j).batt_volumn * (EV_flow_down(t,j).soc_t - EV_flow_down(t,j).soc);
        end
    end
    % step5: output
    queuing_num(2,t)=CS.get_num_queuing_EVs();
    average_queuing_time(2,t) = CS.get_avg_queuing_time();
end

EV_flow_down = EV_out(2,1:sim_length,1:(max_arrival_rate_1+max_charger_num));
EV_flow_down = reshape(EV_flow_down,[sim_length,max_arrival_rate+max_charger_num]);

%% construct flow
%split
[EV_flow_up,EV_flow_up2down] = EV_split(EV_flow_up,1,2);
[EV_flow_down,EV_flow_down2up] = EV_split(EV_flow_down,2,1);

%% CS 1 to CS 4
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_up(t,:));
    for i=1:N
        EV_flow_up(t,i).soc = EV_flow_up(t,i).soc - dis_matrix(3,4) / EV_flow_up(t,i).d_0;
        EV_flow_up(t,i).position = 4;
        % change dis_next_station
        if EV_flow_up(t,i).destination == 1
            EV_flow_up(t,i).dis_next_cs = dis_matrix(6,6);
        elseif EV_flow_up(t,i).destination == 2
            error("EV(%d,%d) Cannot reach des2!",t,i);
        else
            error("Wrong destination in EV(%d,%d)!",t,i);
        end
    end
end

%% CS 1 to CS 5
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_up2down(t,:));
    for i=1:N
        EV_flow_up2down(t,i).soc = EV_flow_up2down(t,i).soc - dis_matrix(3,5) / EV_flow_up2down(t,i).d_0;
        EV_flow_up2down(t,i).position = 5;
        % change dis_next_station
        if EV_flow_up2down(t,i).destination == 2
            EV_flow_up2down(t,i).dis_next_cs = dis_matrix(7,7);
        elseif EV_flow_up2down(t,i).destination == 1
            error("EV(%d,%d) Cannot reach des!",t,i);
        else
            error("Wrong destination in EV(%d,%d)!",t,i);
        end
    end
end

%% CS 2 to CS 5
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_down(t,:));
    for i=1:N
        EV_flow_down(t,i).soc = EV_flow_down(t,i).soc - dis_matrix(4,5) / EV_flow_down(t,i).d_0;
        EV_flow_down(t,i).position = 5;
        % change dis_next_station
        if EV_flow_down(t,i).destination == 2
            EV_flow_down(t,i).dis_next_cs = dis_matrix(7,7);
        elseif EV_flow_down(t,i).destination == 1
            error("EV(%d,%d) Cannot reach des1!",t,i);
        else
            error("Wrong destination in EV(%d,%d)!",t,i);
        end
    end
end


%% CS 2 to CS 3
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_down2up(t,:));
    for i=1:N
        EV_flow_down2up(t,i).soc = EV_flow_down2up(t,i).soc - dis_matrix(4,3) / EV_flow_down2up(t,i).d_0;
        EV_flow_down2up(t,i).position = 3;
        % change dis_next_station
        if EV_flow_down2up(t,i).destination == 1
            EV_flow_down2up(t,i).dis_next_cs = dis_matrix(5,4);
        elseif EV_flow_down2up(t,i).destination == 2
            error("EV(%d,%d) Cannot reach des2!",t,i);
        else
            error("Wrong destination in EV(%d,%d), des %d!",t,i, EV_flow_down2up(t,i).destination);
        end
    end
end

%% CS 3
CS = CSs(3);
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_down2up(t,:));
    % step1: cal soc_hat
    switch method
        case 0
            [soc_hat(3,t,1:N),CS] = solve_decision_points_traffic(EV_flow_down2up(t,1:N),CS);
        case 1
            [soc_hat(3,t,1:N),CS] = solve_decision_points_residual(EV_flow_down2up(t,1:N),CS);
        case 2
            [soc_hat(3,t,1:N),CS] = solve_decision_points_o_CPT(EV_flow_down2up(t,1:N),CS);
        case 3
            [soc_hat(3,t,1:N),CS] = solve_decision_points_nra(EV_flow_down2up(t,1:N),CS);
    end
    % step2: past time
    [CS,EV_finish_charging] = CS.past_time(15/60); % 15 min pre time slot
    % step3: construct EV_out
    % EV_out 包括没充电的EV和充好电的EV
    [~,num_EV_out] = size(EV_finish_charging);
    EV_out(3,t,1:num_EV_out) = EV_finish_charging;
    % step4: 更新统计数据
    for j=1:N
        if (EV_flow_down2up(t,j).position ~= 3)
            error("Wrong EV %d at CS 3!", EV_flow_down2up(t,j).position);
        end
        if (EV_flow_down2up(t,j).soc > soc_hat(3,t,j))
            num_EV_out = num_EV_out + 1;
            EV_out(3,t,num_EV_out) = EV_flow_down2up(t,j);
        else
            charging_demand(3,t) = charging_demand(3,t) + EV_flow_down2up(t,j).batt_volumn * (EV_flow_down2up(t,j).soc_t - EV_flow_down2up(t,j).soc);
        end
    end
    % step5: output
    queuing_num(3,t)=CS.get_num_queuing_EVs();
    average_queuing_time(3,t) = CS.get_avg_queuing_time();
end
EV_flow_down2up = EV_out(3,1:sim_length,1:(max_arrival_rate_1+max_charger_num));
EV_flow_down2up = reshape(EV_flow_down2up,[sim_length,max_arrival_rate+max_charger_num]);

%% CS 3 to CS 4
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_down2up(t,:));
    for i=1:N
        EV_flow_down2up(t,i).soc = EV_flow_down2up(t,i).soc - dis_matrix(5,4) / EV_flow_down2up(t,i).d_0;
        EV_flow_down2up(t,i).position = 4;
        % change dis_next_station
        if EV_flow_down2up(t,i).destination == 1
            EV_flow_down2up(t,i).dis_next_cs = dis_matrix(6,6);
        elseif EV_flow_down2up(t,i).destination == 2
            error("EV(%d,%d) Cannot reach des2!",t,i);
        else
            error("Wrong destination in EV(%d,%d), des %d!",t,i, EV_flow_down2up(t,i).destination);
        end
    end
end

% merge
EV_flow_up = EV_merge(EV_flow_up,EV_flow_down2up);
EV_flow_down = EV_merge(EV_flow_down,EV_flow_up2down);

%% CS 4
CS = CSs(4);
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_up(t,:));
    % step1: cal soc_hat
    switch method
        case 0
            [soc_hat(4,t,1:N),CS] = solve_decision_points_traffic(EV_flow_up(t,1:N),CS);
        case 1
            [soc_hat(4,t,1:N),CS] = solve_decision_points_residual(EV_flow_up(t,1:N),CS);
        case 2
            [soc_hat(4,t,1:N),CS] = solve_decision_points_o_CPT(EV_flow_up(t,1:N),CS);
        case 3
            [soc_hat(4,t,1:N),CS] = solve_decision_points_nra(EV_flow_up(t,1:N),CS);
    end
    % step2: past time
    [CS,EV_finish_charging] = CS.past_time(15/60); % 15 min pre time slot
    % step3: construct EV_out
    % EV_out 包括没充电的EV和充好电的EV
    [~,num_EV_out] = size(EV_finish_charging);
    EV_out(4,t,1:num_EV_out) = EV_finish_charging;
    % step4: 更新统计数据
    for j=1:N
        if (EV_flow_up(t,j).position ~= 4)
            error("Wrong EV %d at CS 4!", EV_flow_up(t,j).position);
        end
        if (EV_flow_up(t,j).soc > soc_hat(4,t,j))
            num_EV_out = num_EV_out + 1;
            EV_out(4,t,num_EV_out) = EV_flow_up(t,j);
        else
            charging_demand(4,t) = charging_demand(4,t) + EV_flow_up(t,j).batt_volumn * (EV_flow_up(t,j).soc_t - EV_flow_up(t,j).soc);
        end
    end
    % step5: output
    queuing_num(4,t)=CS.get_num_queuing_EVs();
    average_queuing_time(4,t) = CS.get_avg_queuing_time();
end
EV_flow_up = EV_out(4,1:sim_length,1:(max_arrival_rate_1+max_charger_num));
EV_flow_up = reshape(EV_flow_up,[sim_length,max_arrival_rate+max_charger_num]);

%% CS 5
CS = CSs(5);
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_down(t,:));
    % step1: cal soc_hat
    switch method
        case 0
            [soc_hat(5,t,1:N),CS] = solve_decision_points_traffic(EV_flow_down(t,1:N),CS);
        case 1
            [soc_hat(5,t,1:N),CS] = solve_decision_points_residual(EV_flow_down(t,1:N),CS);
        case 2
            [soc_hat(5,t,1:N),CS] = solve_decision_points_o_CPT(EV_flow_down(t,1:N),CS);
        case 3
            [soc_hat(5,t,1:N),CS] = solve_decision_points_nra(EV_flow_down(t,1:N),CS);
    end

    % step2: past time
    [CS,EV_finish_charging] = CS.past_time(15/60); % 15 min pre time slot
    % step3: construct EV_out
    % EV_out 包括没充电的EV和充好电的EV
    [~,num_EV_out] = size(EV_finish_charging);
    EV_out(5,t,1:num_EV_out) = EV_finish_charging;
    % step4: 更新统计数据
    for j=1:N
        if (EV_flow_down(t,j).position ~= 5)
            error("Wrong EV %d at CS 5!", EV_flow_down(t,j).position);
        end
        if (EV_flow_down(t,j).soc > soc_hat(5,t,j))
            num_EV_out = num_EV_out + 1;
            EV_out(5,t,num_EV_out) = EV_flow_down(t,j);
        else
            charging_demand(5,t) = charging_demand(5,t) + EV_flow_down(t,j).batt_volumn * (EV_flow_down(t,j).soc_t - EV_flow_down(t,j).soc);
        end
    end
    % step5: output
    queuing_num(5,t)=CS.get_num_queuing_EVs();
    average_queuing_time(5,t) = CS.get_avg_queuing_time();
end
EV_flow_down = EV_out(5,1:sim_length,1:(max_arrival_rate_1+max_charger_num));
EV_flow_down = reshape(EV_flow_down,[sim_length,max_arrival_rate+max_charger_num]);

%% CS 4 to exit 1
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_up(t,:));
    for i=1:N
        EV_flow_up(t,i).soc = EV_flow_up(t,i).soc - dis_matrix(4,3) / EV_flow_up(t,i).d_0;
        EV_flow_up(t,i).position = -1;
        % change dis_next_station
        if EV_flow_up(t,i).destination == 1
            EV_flow_up(t,i).dis_next_cs = 0;
        elseif EV_flow_up(t,i).destination == 2
            error("EV(%d,%d) Cannot reach des2!",t,i);
        else
            error("Wrong destination in EV(%d,%d)!",t,i);
        end
    end
end

%% CS 5 to exit 2
for t = 1:sim_length
    N=get_non_zero_element(EV_flow_down(t,:));
    for i=1:N
        EV_flow_down(t,i).soc = EV_flow_down(t,i).soc - dis_matrix(4,3) / EV_flow_down(t,i).d_0;
        EV_flow_down(t,i).position = -1;
        % change dis_next_station
        if EV_flow_down(t,i).destination == 2
            EV_flow_down(t,i).dis_next_cs = 0;
        elseif EV_flow_down(t,i).destination == 1
            error("EV(%d,%d) Cannot reach des1!",t,i);
        else
            error("Wrong destination in EV(%d,%d)!",t,i);
        end
    end
end

%% output
EV_out_up = EV_flow_up;
EV_out_down = EV_flow_down;




end

function [flow1,flow2] = EV_split(flow, des1, des2)
% input: flow size sim_length * max_arrival_rate (EV)

[sim_length,max_arrival_rate] = size(flow);
flow1(1:sim_length,1:max_arrival_rate) = EV(0,0,0,0,0,0,0,0);
flow2(1:sim_length,1:max_arrival_rate) = EV(0,0,0,0,0,0,0,0);

for t = 1:sim_length
    N=get_non_zero_element(flow(t,:));
    des1_cnt = 0;
    des2_cnt = 0;
    for i = 1:N
        if flow(t,i).destination == des1
            des1_cnt = des1_cnt + 1;
            flow1(t,des1_cnt) = flow(t,i);
        elseif flow(t,i).destination == des2
            des2_cnt = des2_cnt + 1;
            flow2(t,des2_cnt) = flow(t,i);
        else
            warning("Des neither %d nor %d",des1 ,des2);
        end
    end
end
end

function flow = EV_merge(flow1, flow2)
% size 不处理，统一为最大用空EV填充，不会越界
[sim_length,max_arrival_rate] = size(flow1);
flow(1:sim_length,1:max_arrival_rate) = EV(0,0,0,0,0,0,0,0);
for t=1:sim_length
    N1 = get_non_zero_element(flow1(t,:));
    N2 = get_non_zero_element(flow2(t,:));
    flow(t,1:N1+N2) = [flow1(t,1:N1),flow2(t,1:N2)];
end
end