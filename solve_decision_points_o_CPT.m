function [soc_hat,CS] = solve_decision_points_o_CPT(EVs,CS)
%解单个system model
%   input:  EVs:    vector of EV class in segment, 1*N
%           CS:     charging station, one class 
%   output: soc_hat:    decision points, size 1*N
%           CS:         updated class

% get EV number
N=size(EVs,2);

soc_hat = zeros(1,N);

% 先根据CS现状计算decision points
for i=1:N
    soc_hat(i)=cal_soc_hat_o_CPT(N,EVs(i),CS); 
end

% update CS
for i=1:N
    if (EVs(i).soc<soc_hat(i))
        CS = CS.add_new_queuing_EVs(EVs(i)); 
    end
end

end