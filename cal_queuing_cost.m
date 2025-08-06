function [congestion] = cal_queuing_cost(N,soc_hat,ev,cs,E_cx)
% calculate the queuing cost
% input:    N:      EV number
%           soc_hat:decision point (iterating)
%           ev:     target EV
%           cs:     the station statics
%           E_cx: (optimal) E_cx to handle the traffic information

global V_list;
global mu_q;

if nargin == 4
    E_cx = 0; % 不需要ECN的类型
end

E_soc = 0.5;
if E_cx == 0
    % uniform among 0-1
    p = (soc_hat - 0) / 1;
    E_cx = (N-1)*p + 1; % +1 x_i=1
end

E_V = mean(V_list);

% t_0, 
% 若调用CS.get_queuing_time，则为真实等待时间
% 若调用CS.get_num_queuing_EVs 乘上 Et，则为预估等待时间

if cs.get_num_queuing_EVs() == 0
    t_0 = 0;
else
    t_0 = (cs.get_num_queuing_EVs() +0.5) * E_V*(ev.soc_t-E_soc)/cs.charging_power; % +0.5 正在充电的算半个
end

t = 1/(2*cs.num_charging_pile)*(E_cx-1)*E_V*(ev.soc_t-E_soc)/cs.charging_power + t_0;


congestion = mu_q * t;

end
