function [prob_EV_charge] = cal_prob_EV_charge(soc_hat)
%calculate the prob of charge (other EVs) if 
%input: soc_hat
%output: prob_of_charge (other EVs)

global f_soc;

prob_EV_charge=integral(f_soc,0,soc_hat,'ArrayValued',true);

end