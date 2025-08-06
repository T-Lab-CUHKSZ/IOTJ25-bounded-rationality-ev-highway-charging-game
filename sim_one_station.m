function [EV_out,soc_hat,queuing_num,average_queuing_time,charging_demand,cum_cost] = sim_one_station(EVs,CS,method)
%对单站情况进行模拟
%   input: EVs: 每5分钟来的EV数量, size sim_length * max_arrival_rate
%          CS:
%          method: 0 proposed, 1 Residual, 2 o-CPT, 3 Nra
%   output: EV_out:     the out EV flow, size t * (max_arrival_rate +
%                       num_charging_pile)
%           soc_hat:    charging decision of each EV, size t * max(arrival_rate)
%           queuing_num:    queuing number in station, size 1*t
%           average_queuing_time:   average queuing time for EV inside EV
%                                   queue, size 1*t
%           charging_demand:    CS charging demand, size 1*t
%           cum_cost: cumulated cost of drivers.

if nargin == 2
    method = 0;
end

[sim_length, max_arrival_rate] = size(EVs);

soc_hat = zeros(sim_length,max_arrival_rate);
true_soc_hat = zeros(sim_length,max_arrival_rate);

EV_out(1:sim_length,1:(max_arrival_rate+CS.num_charging_pile)) = EV(0,0,0,0,0,0,0,0);

queuing_num = zeros(1,sim_length);
average_queuing_time = zeros(1,sim_length);
charging_demand = zeros(1,sim_length);

cum_cost = zeros(1,sim_length);

for t=1:sim_length

    N=get_non_zero_element(EVs(t,:));

    % if N==0
    %     continue; % bug! DO not skip the 0 EV system, cum_cost still work
    % end

    cum_cost_t = 0;

    %% step2: calculate the system in each 5 min, obtain soc_hat, c(x), queuing soc vector

    switch (method)
        case 0
            [soc_hat(t,1:N),CS] = solve_decision_points(EVs(t,1:N),CS);
            %[soc_hat(t,1:N),CS] = solve_decision_points_traffic(EVs(t,1:N),CS);
        case 1
            [soc_hat(t,1:N),CS] = solve_decision_points_residual(EVs(t,1:N),CS);
        case 2
            [soc_hat(t,1:N),CS] = solve_decision_points_o_CPT(EVs(t,1:N),CS);
        case 3
            [soc_hat(t,1:N),CS] = solve_decision_points_nra(EVs(t,1:N),CS);
    end

    % cal cumulated cost
    [true_soc_hat(t,1:N),~] = solve_decision_points(EVs(t,1:N),CS);
    for j = 1:N
        if (EVs(t,j).soc <= soc_hat(t,j)) % charge
            cum_cost_t = cum_cost_t + cal_EV_cost(EVs(t,j),CS,1,N,true_soc_hat(t,j));
        else
            cum_cost_t = cum_cost_t + cal_EV_cost(EVs(t,j),CS,0,N,true_soc_hat(t,j));
        end
    end

    %% step3: past time

    [CS,EV_finish_charging] = CS.past_time(15/60); % 15 min 模拟

    %% step4: construct EV_out
    % EV_out 包括没充电的EV和充好电的EV

    [~,num_EV_out] = size(EV_finish_charging);
    EV_out(t,1:num_EV_out) = EV_finish_charging;

    for j=1:N
        if (EVs(t,j).soc > soc_hat(t,j))
            num_EV_out = num_EV_out + 1;
            EV_out(t,1:num_EV_out) = [EV_out(t,1:num_EV_out-1),EVs(t,j)];
        else
            charging_demand(t) = charging_demand(t) + EVs(t,j).batt_volumn * (EVs(t,j).soc_t - EVs(t,j).soc);
        end
    end

    %% step5: output

    queuing_num(t)=CS.get_num_queuing_EVs();
    average_queuing_time(t) = CS.get_avg_queuing_time();
    if t == 1
        cum_cost(t) = cum_cost_t;
    else
        cum_cost(t) = cum_cost_t + cum_cost(t-1);
    end
end

end



