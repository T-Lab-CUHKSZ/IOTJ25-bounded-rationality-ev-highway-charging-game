classdef highway_charging_station
    %   a class for a highway charging station
    %   此处提供详细说明

    properties
        num_charging_pile = 0;
        charging_power = 40;
        charging_price = 3.0;
        EV_queue = EV(0,0,0,0,0,0,0,0);
        charging_demand = 0;
        storage_level = 0.0;
        storage_max;
        storage_charging_power;
    end

    methods
        function obj = highway_charging_station(num_charging_pile,charging_power,charging_price)
            %   contructor for highway_charging_station
            %   此处提供详细说明
            obj.num_charging_pile = num_charging_pile;
            obj.charging_power = charging_power;
            obj.charging_price = charging_price;
            obj.EV_queue = EV(0,0,0,0,0,0,0,0);
            obj.EV_queue(1) = []; % 确定类型
            obj.storage_level = 0.0;
            obj.storage_max = 5*1.4e3; % 1.4 Mwh
            obj.storage_charging_power = 1000*0.25; % 1 Mw, 1/4 h
        end

        function num_queuing_EVs = get_num_queuing_EVs(obj)
            %   get the number of queuing EVs
            num_queuing_EVs = size(obj.EV_queue,2); % including under service
            if num_queuing_EVs < obj.num_charging_pile
                num_queuing_EVs = 0;
            else
                num_queuing_EVs = num_queuing_EVs - obj.num_charging_pile;
            end
        end

        function queuing_time = get_queuing_time(obj)
            %   get the total queuing time for new customer

            % 如果有人排对，则加上排对人的充电时间
            % 如果充电桩全满，则加上最快结束的那个人的结束时间
            % 若不满，则为0

            num_queuing_EVs = obj.get_num_queuing_EVs;
            queuing_time = 0;
            for i=1:num_queuing_EVs
                queuing_time = queuing_time + obj.EV_queue(i).get_charging_amount() / obj.charging_power; % total time
            end

            if size(obj.EV_queue,2) == obj.num_charging_pile
                min_service_time = 1e5;

                for i=1:obj.num_charging_pile
                    service_time = obj.EV_queue(i).get_charging_amount() / obj.charging_power;
                    if service_time > min_service_time
                        min_service_time = service_time;
                    end
                end
                queuing_time = queuing_time + min_service_time;
            end

        end

        function avg_queuing_time = get_avg_queuing_time(obj)
            %   get the average queuing time for EVs in the queue
            % num_queuing_EVs = size(obj.EV_queue,2);
            num_queuing_EVs = obj.get_num_queuing_EVs();
            if num_queuing_EVs == 0
                avg_queuing_time = 0; % 避免除0
                return;
            end
            avg_queuing_time = 0;
            for i=1:num_queuing_EVs % 计算第i辆车的等待时间
                for j=1:i
                    avg_queuing_time = avg_queuing_time + obj.EV_queue(j).get_charging_amount() / obj.charging_power;
                end
            end
            avg_queuing_time = avg_queuing_time / num_queuing_EVs;
        end


        function obj = add_new_queuing_EVs(obj,new_EV_queue)
            %   add_new queuing EVs
            obj.EV_queue = [obj.EV_queue,new_EV_queue];
        end


        function [obj,EV_finish_charging] = past_time(obj,time)
            %   默认EV_queue(1) 对应 charger_1
            %       EV_queue(k) 对应 charger_k
            %       EV_queue(k+1) 对应 第一个queuing的EV
            EV_finish_charging = EV(0,0,0,0,0,0,0,0);
            EV_finish_charging(1)=[]; % 确定类型
 
            mark_flag = 0;

            for charger_index = 1:obj.num_charging_pile
                if size(obj.EV_queue,2) < charger_index
                    continue; % 该charger闲置
                end

                t = time;
                while(t > 0)
                    t_finish = (obj.EV_queue(charger_index).soc_t - obj.EV_queue(charger_index).soc) * obj.EV_queue(charger_index).batt_volumn / obj.charging_power;
                    if (t < t_finish) % 如果t内充不完,更新信息，结束循环
                        obj.EV_queue(charger_index).soc = obj.EV_queue(charger_index).soc + t * obj.charging_power / obj.EV_queue(charger_index).batt_volumn;
                        t = -1;
                    else % 如果能充完
                        EV_finish_charging = [EV_finish_charging,obj.EV_queue(charger_index)];
                        t = t - t_finish;
                        if size(obj.EV_queue,2) >= obj.num_charging_pile + 1 % 后面有EV在排队
                            obj.EV_queue(charger_index) = obj.EV_queue(obj.num_charging_pile + 1); % 排队的进入充电
                            obj.EV_queue(obj.num_charging_pile + 1) = []; % 出队
                        else % 如果没有EV在排队,结束循环
                            obj.EV_queue(charger_index) = EV(0,0,0,0,0,0,0,0); % 标记为完成，待去掉
                            mark_flag = 1;
                            t = -1;
                        end
                    end
                end
            end

            % 去掉标记为已完成的EV
            if mark_flag == 1
                check_index = obj.num_charging_pile;
                if check_index > size(obj.EV_queue,2)
                    check_index = size(obj.EV_queue,2);
                end

                index = 1;
                while (index <= check_index)
                    if obj.EV_queue(index).is_empty_EV == 1
                        obj.EV_queue(index) = []; % pop，后续自动向前因此index不加一
                        check_index = check_index - 1;
                    else % 不是已完成的
                        index = index + 1;
                    end
                end
            end
        end


    end
end