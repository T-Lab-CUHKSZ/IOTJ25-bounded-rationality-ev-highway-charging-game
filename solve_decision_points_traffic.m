function [soc_hats,CS] = solve_decision_points_traffic(EVs,CS)
%解单个system model
%   input:  EVs:    vector of EV class in segment, 1*N, where the first one
%                   is the knowledgeable driver
%           CS:     target charging station
%   output: soc_hats:    result of system, size 1*N
%           CS:         updated CS

global mu_q;
global mu_a;

%% get EV num and destination num
% get EV number
N=size(EVs,2);
tol = 1e-4;

% get destination number (type)
EV_destinations = containers.Map('KeyType', 'int32', 'ValueType', 'double');
for i = 1:N
    destination = EVs(i).destination;
    if isKey(EV_destinations, destination)
        EV_destinations(destination) = EV_destinations(destination) + 1;
    else
        EV_destinations(destination) = 1;
    end
end
K = EV_destinations.Count;

%% cal soc_hats
soc_hats = zeros(1,N);

for i=1:N
    %l = EVs(i).dis_next_cs / EVs(i).d_0;
    l = 0;
    r = 1;
    while(r-l > tol)
        m = (l+r)/2;
        h_m = cal_h_traffic(N,EVs(i),CS,EV_destinations,m);
        h_l = cal_h_traffic(N,EVs(i),CS,EV_destinations,l);
        h_r = cal_h_traffic(N,EVs(i),CS,EV_destinations,r);

        if (h_r*h_l > 0)
            disp("Same sign in binary search!");
        end
        
        if (h_m == 0)
            break;
        end
        if (h_m * h_l <= 0)
            r = m;
            continue;
        end
        if (h_m * h_r <= 0)
            l = m;
            continue;
        end
        disp("Should not go here.");
    end
    soc_hats(i) = (l+r)/2;
end

%% update CS
for i=1:N
    if (EVs(i).soc<soc_hats(i))
        CS = CS.add_new_queuing_EVs(EVs(i));
    end
end



end

function h_value = cal_h_traffic(N,EV,CS,EV_destinations,soc)
K = EV_destinations.Count;
global mu_q;
soc_hat_k = zeros(1,K);
for k=1:K
    soc_hat_k(k) = solve_equation(EV,CS,soc);
end

ECN = 1;
keys = EV_destinations.keys;
for k=1:K
    key = keys{k};
    value = EV_destinations(key);
    if (key == EV.destination)
        ECN = ECN + (value-1)*soc_hat_k(k);
    else
        ECN = ECN + value*soc_hat_k(k);
    end
end
%Et = 1/ (2*CS.num_charging_pile)*(ECN-1)*EV.batt_volumn*(EV.soc_t - 0.5)/CS.charging_power + CS.get_queuing_time();
h_value = -cal_anxiety(soc,EV) - (-cal_charging_cost(soc,EV,CS) - cal_queuing_cost(N,soc,EV,CS,ECN));
end

function solution = solve_equation(EV,CS,soc_k)
% binary search
% in interval [l,r],let m = (l+r)/2
% if f(l)*f(m) < 0, let r = m
% if f(r)*f(m) < 0, let l = m
tol = 1e-6;
l=EV.dis_next_cs / EV.d_0;
r=1;
constant = cal_anxiety(soc_k,EV) - cal_charging_cost(soc_k,EV,CS);
while(r-l > tol)
    m = (l+r)/2;
    v_m = cal_anxiety(m,EV) - cal_charging_cost(m,EV,CS); % 随soc单减
    v_l = cal_anxiety(l,EV) - cal_charging_cost(l,EV,CS);
    v_r = cal_anxiety(r,EV) - cal_charging_cost(r,EV,CS);
    if (v_r - constant) * (v_l - constant) > 0 
        % 有可能无解，说明解没在0-1之间
        if r == 1
            solution = 1;
            return;
        else
            disp("same sign in binary search!");
        end

    end
    if v_m == constant
        break;
    end
    if (v_r - constant) * (v_l - constant) <= 0
        l = m;
        continue;
    end
    if (v_l - constant) * (v_r - constant) <= 0
        r = m;
        continue;
    end
    disp("Something wrong if goes here");
end
solution = (l+r)/2;
end



