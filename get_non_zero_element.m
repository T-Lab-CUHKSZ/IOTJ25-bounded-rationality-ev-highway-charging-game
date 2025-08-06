function num_non_zero=get_non_zero_element(EVs)
% 从一个 末尾被0 填充的EV array中拿到num non zero element

num_non_zero = 0;

for i=1:size(EVs,2)
    if EVs(i).is_empty_EV == 0
        num_non_zero = num_non_zero + 1;
    end
end

end