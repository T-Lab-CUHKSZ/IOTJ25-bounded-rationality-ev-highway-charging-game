function [soc_hat] = cal_soc_hat(N,ev,cs)
%   Assumption: EV assume the same soc_s and soc_d for all players (non knowledge drivers)
%

soc_d = ev.dis_next_cs / ev.d_0;

%% first cal the value of soc_d

pi_c=-cal_queuing_cost(N,soc_d,ev,cs)-cal_charging_cost(soc_d,ev,cs);
pi_nc=-cal_anxiety(soc_d,ev);

if pi_nc > pi_c
    % 如果soc_d处anxiety小，说明not charge is dominant in [soc_d,1]
    % 只有soc小于soc_d时会充电，soc_hat=soc_d
    
    %fprintf("Dominent! anxiety < charging price+congestion*soc_d");
    soc_hat=soc_d;
    return;
end

%% cal soc_hat using binary search
tol = 1e-6;

left = soc_d; % should L > R
right = 1; % should  L < R
while(right-left>tol)
    mid = (left+right)/2;

    f_mid = cal_anxiety(mid,ev) - (cal_queuing_cost(N,mid,ev,cs)+cal_charging_cost(mid,ev,cs));
    f_left = cal_anxiety(left,ev) - (cal_queuing_cost(N,left,ev,cs)+cal_charging_cost(left,ev,cs));
    f_right = cal_anxiety(right,ev) - (cal_queuing_cost(N,right,ev,cs)+cal_charging_cost(right,ev,cs));
    
    if f_left * f_right > 0
        disp("Same sign in binary search!");
    end

    if f_mid == 0
        break;
    end
    if f_left * f_mid <= 0
        right = mid;
        continue;
    end
    if f_right * f_mid <= 0
        left = mid;
        continue;
    end
    disp("Something wrong if goes here");
end
soc_hat = (left + right)/2;

end
