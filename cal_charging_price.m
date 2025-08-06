function [charging_price] = cal_charging_price(soc_i,ev,cs)

%if (soc_t > soc_i)

charging_price=ev.batt_volumn*(ev.soc_t-soc_i)*cs.charging_price;
end