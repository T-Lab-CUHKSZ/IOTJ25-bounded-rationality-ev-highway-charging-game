function [soc_hat_knowledgeable,CS,E_cx_list,soc_opt] = solve_decision_points_knowledgeable(EVs,CS)
%解单个system model
%   input:  EVs:    vector of EV class in segment, 1*N, where the first one
%                   is the knowledgeable driver
%           CS:     target charging station
%   output: soc_hat:    result of system, size 1*N
%           CS:         updated CS

% get EV number
N=size(EVs,2);

EVs_knowledgeable = EVs;

global seed;

for i=1:size(EVs,2)
    rng(seed+i);
    EVs_knowledgeable(i).d_0 = EVs_knowledgeable(i).d_0 + randi([-50,50],1);
    EVs_knowledgeable(i).d_s = EVs_knowledgeable(i).d_s + randi([-50,50],1);
end

[soc_hat_normal,~] = solve_decision_points_normal(EVs,CS);

[soc_hat_knowledgeable,~] = solve_decision_points_normal(EVs_knowledgeable,CS);

E_cx_real = sum(soc_hat_normal) - soc_hat_normal(1) + 1; % +1 due to X_i=1

E_cx_knowledgeable = sum(soc_hat_knowledgeable) - soc_hat_knowledgeable(1) + 1;

E_cx_normal = soc_hat_normal(1) * (N-1) + 1;

E_cx_list = [E_cx_normal,E_cx_knowledgeable,E_cx_real];

%% calculate soc_hat for knowledgeable driver

soc_hat_knowledgeable(1) = cal_soc_hat_knowledgeable(CS,EVs(1),E_cx_knowledgeable);

%soc_hat_real(1) = cal_soc_hat_knowledgeable(CS,EVs(1),E_cx_real);

soc_opt = cal_soc_hat_knowledgeable(CS,EVs(1),E_cx_real);

%% update CS

for i=1:N
    if (EVs(i).soc<soc_hat_knowledgeable(i))
        CS = CS.add_new_queuing_EVs(EVs(i));
    end
end

end

function [soc_hat] = cal_soc_hat_knowledgeable(CS,EV,E_cx)

global V_list;
E_soc = 0.5;
E_V = mean(V_list);

if CS.get_num_queuing_EVs() == 0
    t_0 = 0;
else
    t_0 = (CS.get_num_queuing_EVs() +0.5) * E_V*(EV.soc_t-E_soc)/CS.charging_power; % +0.5 正在充电的算半个
end
t = 1/(2*CS.num_charging_pile)*(E_cx-1)*E_V*(EV.soc_t-E_soc)/CS.charging_power + t_0;

global mu_q;
congestion_cost_knowledge = mu_q * t;

%% check soc_d

soc_s = CS.dis_next_server / EV.d_s;
soc_d = CS.dis_next_server / EV.d_0;

pi_c=-congestion_cost_knowledge-cal_charging_price(soc_d,EV,CS);
pi_nc=-cal_anxiety(soc_d,CS.dis_next_server,EV);

if pi_nc > pi_c
    %fprintf("Dominent! anxiety < charging price+congestion*soc_d");
    soc_hat=soc_d;
    return;
else
    %% binary search
    tol = 1e-6;

    left = soc_d; % should L > R
    right = 1; % should  L < R
    while(1)
        mid = (left+right)/2;

        %prob_EV_charge = cal_prob_EV_charge(mid);
        %cx_distribution=cal_cx_distribution(N,prob_EV_charge);
        pi_c=congestion_cost_knowledge+cal_charging_price(mid,EV,CS);
        pi_nc=cal_anxiety(mid,CS.dis_next_server,EV);

        f_mid = pi_nc - pi_c;

        if(abs(f_mid)<tol)
            soc_hat=mid;
            return;
        end

        if(f_mid>0) % L > R
            left = mid;
        else % L < R
            right = mid;
        end
    end
end
end



% function [p_tilde] = cal_p_tilde(mu_ds,sigma_ds,mu_d0,sigma_d0,soc_hat,lambda,alpha,soc_t,N,cs)
% % input the prob of p under distribution
% 
% sim_norm = 8;
% 
% % 拟合正态分布
% % 0-1 sigma 34.1
% % 1-2 sigma 13.6
% % 2-3 sigma 2.6
% % > 3 sigma 0.1
% 
% prob_list = [0.1,2.6,13.6,34.2,34.2,13.6,2.6,0.1] / 100;
% value_list_ds = [mu_ds-3.5*sigma_ds,mu_ds-2.5*sigma_ds,mu_ds-1.5*sigma_ds,mu_ds-0.5*sigma_ds,mu_ds+0.5*sigma_ds,...
%     mu_ds+1.5*sigma_ds,mu_ds+2.5*sigma_ds,mu_ds+3.5*sigma_ds];
% 
% value_list_d0 = [mu_d0-3.5*sigma_d0,mu_d0-2.5*sigma_d0,mu_d0-1.5*sigma_d0,mu_d0-0.5*sigma_d0,mu_d0+0.5*sigma_d0,...
%     mu_d0+1.5*sigma_d0,mu_d0+2.5*sigma_d0,mu_d0+3.5*sigma_d0];
% 
% global V_list;
% % assume V_list has equal prob
% 
% p = 0;
% for i=1:size(V_list,2)
%     for j = 1:sim_norm
%         for k = 1:sim_norm
%             prob = prob_list(j)*prob_list(k)*1/size(V_list,2);
%             EV_temp = EV(V_list(i),0,lambda,alpha,value_list_d0(j),value_list_ds(k),soc_t);
%             value = cal_soc_hat(N,EV_temp,cs);
%             p = p + prob * value;
%         end
%     end
% end
% 
% p_tilde = p;
% 
% end

% function [congestion] = cal_queuing_cost(N,soc_hat,ev,cs)
% % calculate the queuing cost
% % input:    N:      EV number
% %           soc_hat:decision point (iterating)
% %           ev:     target EV
% %           cs:     the station statics
% 
% global V_list;
% global mu_q;
% 
% % uniform among 0-1
% p = (soc_hat - 0) / 1;
% E_soc = 0.5;
% 
% E_cx = (N-1)*p;
% 
% 
% 
% E_V = mean(V_list);
% 
% % t_0,
% % 若调用CS.get_queuing_time，则为真实等待时间
% % 若调用CS.get_num_queuing_EVs 乘上 Et，则为预估等待时间
% 
% if cs.get_num_queuing_EVs() == 0
%     t_0 = 0;
% else
%     t_0 = (cs.get_num_queuing_EVs() +0.5) * E_V*(ev.soc_t-E_soc)/cs.charging_power; % +0.5 正在充电的算半个
% end
% 
% t = 1/(2*cs.num_charging_pile)*(E_cx-1)*E_V*(ev.soc_t-E_soc)/cs.charging_power + t_0;
% 
% 
% congestion = mu_q * t;
% 
% end



