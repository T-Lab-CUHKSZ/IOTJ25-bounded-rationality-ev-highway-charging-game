function [soc_hat,CS] = solve_decision_points_residual(EVs,CS)
%解单个system model
%   input:  EVs:    vector of EV class in segment, 1*N
%           CS:     charging station, one class 
%   output: soc_hat:    decision points, size 1*N
%           CS:         updated class

% get EV number
N=size(EVs,2);

soc_hat = zeros(1,N);

residual = 0.05;

% 先根据CS现状计算decision points
for i=1:N
    %soc_s = EVs(i).dis_next_cs / EVs(i).d_s;
    soc_d = EVs(i).dis_next_cs / EVs(i).d_0;
    soc_hat(i)= soc_d + residual; 
end

% update CS
for i=1:N
    if (EVs(i).soc<soc_hat(i))
        CS = CS.add_new_queuing_EVs(EVs(i)); 
    end
end

end