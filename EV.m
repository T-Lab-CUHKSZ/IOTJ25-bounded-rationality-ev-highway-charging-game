classdef EV

    properties
        batt_volumn = 60; % set empty if = 0;
        soc
        lambda = 2;
        alpha = 1.2;
        d_0 = 600;
        d_s = 200;
        soc_t = 1;
        entrance = 0;
        destination = 0;
        dis_next_cs;
        position = 0;
    end

    methods
        function obj = EV(V,soc_i,lambda,alpha,d_0,d_s,entrance,destination,soc_t)
            %   constructor
            if nargin == 8
                soc_t = 1;
            end
            obj.batt_volumn = V;
            obj.soc=soc_i;
            obj.lambda=lambda;
            obj.alpha=alpha;
            obj.d_0=d_0;
            obj.d_s=d_s;
            obj.entrance = entrance;
            obj.destination = destination;
            obj.soc_t=soc_t;
        end

        function charging_amount = get_charging_amount(obj)
            %   get charging amount for this EV
            charging_amount = obj.batt_volumn * (obj.soc_t-obj.soc);
        end

        function result = is_empty_EV(obj)
            if obj.batt_volumn == 0 
                result = 1;
            else
                result = 0;
            end
        end

    end
end