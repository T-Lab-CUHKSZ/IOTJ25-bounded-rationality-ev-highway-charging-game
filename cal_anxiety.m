function [anxiety] = cal_anxiety(soc_i,ev)
% input soc_i size 1*1
%       soc_d
%       soc_s
% output size 1*1

anxiety = -1e10;

soc_d = ev.dis_next_cs / ev.d_0;
soc_s = ev.dis_next_cs / ev.d_s;


%% check if global_init() used before this
global init_mark;
if init_mark ~= 1
    print("ERR in cal_anxiety! Use global_init before this!\n");
    return; % return -infinity
end

%% cal anxiety
global mu_a;

if soc_i > soc_s
    anxiety = 0 * mu_a;
    return;
end

if soc_i < soc_d % 不能取=，要算soc_i=soc_d处的值做判断
    anxiety = 1e3*mu_a;
    return;
end

anxiety = ev.lambda * (soc_s - soc_i)^ev.alpha * mu_a; 

end