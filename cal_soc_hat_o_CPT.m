function soc_hat_o_CPT = cal_soc_hat_o_CPT(N,target_EV,CS)
% N 应该用不到，o-CPT 不考虑车数N

% binary search

soc = target_EV.soc;

soc_s = target_EV.dis_next_cs / target_EV.d_s;
soc_d = target_EV.dis_next_cs / target_EV.d_0;

% first judge soc_d

target_EV.soc = soc_d;
[flag,~] = if_charge_o_CPT(target_EV,CS);

if ~flag % 如果在 soc_d 不充，说明soc_d 后都不充
    soc_hat_o_CPT = soc_d;
    return;
end

% soc_d 充（left）
% soc_s 不充（right）

tol = 1e-4;

left = soc_d;
right = soc_s;
while(1)
    mid = (left+right)/2;
    target_EV.soc = mid;
    [flag, ~] = if_charge_o_CPT(target_EV,CS);
    if(right - left <tol)
        break;
    end

    if(flag) %如果mid充电，在mid和right间
        left = mid;
    else % L < R
        right = mid;
    end
end
soc_hat_o_CPT = (right+left)/2;
target_EV.soc = soc;

end

function [flag,diff] = if_charge_o_CPT(target_EV,  CS)
% N 也不应该使用，该算法不看其他车辆
% 使用论文中公式
% pc > pt charge otherwise not charge

%% pt

h = 1;
l = target_EV.dis_next_cs;
epsion = -5000*2;
pt = 1 / (1 + exp(-epsion*h/l));

%% pc

global mu_q;
global V_list;
E_soc = 0.5;
E_V = mean(V_list);
t_0 = (CS.get_num_queuing_EVs() +0.5) * E_V*(target_EV.soc_t-E_soc)/CS.charging_power;
cost_queue = mu_q * t_0;

pi_c= - cost_queue - cal_charging_cost(target_EV.soc,target_EV,CS);
pi_nc=- cal_anxiety(target_EV.soc,target_EV);

pc = exp(pi_c) / (exp(pi_c) + exp(pi_nc));
%pc = (-pi_c) / ((-pi_c) + (-pi_nc));

% weighting here
% weight function w(p) = p^r / (p^r + (1-p)^r)^(1/r)
r = 0.61; % paper parameter
%r = 1;

w_pc = pc^r / (pc^r + (1-pc)^r)^(1/r);


if (w_pc > pt)
    flag = true;
else
    flag = false;
end

diff = abs(pc - pt);

end
