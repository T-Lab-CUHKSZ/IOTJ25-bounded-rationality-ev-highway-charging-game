function cost = cal_EV_cost(EV,CS,chargeFlag,true_N,true_soc_hat)

if chargeFlag == 0
    cost = cal_anxiety(EV.soc,EV);
else
    cost = cal_charging_cost(EV.soc,EV,CS) + cal_queuing_cost(true_N,true_soc_hat,EV,CS);
end

end