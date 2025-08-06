clc;
clear;

global_init();
% 
% % use local data
% arrival_rate = [
% 25
% 31
% 38
% 50
% 31
% 38
% 33
% 32
% 32
% 20
% 17
% 19
% 21
% 21
% 16
% 15
% 17
% 24
% 18
% 16
% 24
% 22
% 29
% 24
% 43
% 51
% 32
% 32
% 34
% 44
% 24
% 47
% 55
% 57
% 50
% 94
% 88
% 115
% 139
% 158
% 155
% 203
% 236
% 241
% 272
% 300
% 298
% 341
% 338
% 311
% 379
% 402
% 418
% 425
% 377
% 453
% 410
% 395
% 387
% 434
% 408
% 394
% 381
% 406
% 422
% 366
% 349
% 338
% 371
% 346
% 446
% 375
% 322
% 294
% 267
% 254
% 205
% 243
% 240
% 253
% 233
% 220
% 208
% 175
% 171
% 156
% 143
% 119
% 97
% 98
% 75
% 73
% 71
% 61
% 49
% 51];
% 
% arrival_rate = transpose(arrival_rate);
% 
% start_time = datenum('00:00:00');
% end_time = datenum('23:59:59');
% time = linspace(start_time,end_time,24*4);
% 
% fig1 = figure(1);
% plot(time,arrival_rate,'linewidth',10,'Marker','o','LineStyle','-');
% datetick('x','HH:MM');
% xlabel('Time of Day');
% ylabel('Arrival Rate');
% grid on;
% set(gca,'FontSize',45);
% fig1.WindowState = 'maximized';
% 
% global save_flag;
% global path;
% 
% save_flag = 0 % !!!!!! 真的要覆盖之前的图片吗？？？？？？
% 
% if save_flag == 1
%     saveas(fig1, [path,'\figures\arrival'],'jpg');
%     saveas(fig1, [path,'\figures\original\arrival'],'fig');
% end

filename = 'D:\Users\Yanhuanyu\Desktop\Research\PT on highway charging\Journal_v1.1\MIDAS Site -  10285 at A1 northbound between B6474 (south) and B6474 (north) (200127568).xlsx';
data = readtable(filename);

data = data(:,[1,5]);

start_date = datetime('2023-01-01', 'InputFormat', 'yyyy-MM-dd');
end_date = datetime('2023-01-31', 'InputFormat', 'yyyy-MM-dd');

data = data(data.LocalDate >= start_date & data.LocalDate <= end_date,:);

%data.LocalDate = days(data.LocalDate - start_date) + 1;

data_matrix = table2array(data(:,2));

%% reshaping 一行4*24个数据，31行

data_matrix = reshape(data_matrix,[4*24,31])';

start_time = datetime('00:00','InputFormat','HH:mm');
end_time = datetime('23:59','InputFormat','HH:mm');
% time = linspace(start_time,end_time,24*4);

t=start_time:minutes(15):end_time;   % create datetime to match times given
t.Format = 'HH:mm';
Labels=cellstr(repmat(' ',length(data_matrix),1));            % make an empty labels array for boxplot
Labels(1:4*3:end)=cellstr(t(1:4*3:end));              % fill every second with a time string
close

fig1 = figure(1);
boxplot(data_matrix,'PlotStyle','compact','Labels',Labels,'LabelOrientation','horizontal');
%xticks(0:12:max(time));
xlabel('Time of Day');
ylabel('Arrival Rate');
grid on;
set(gca,'FontSize',55);
% xt = get(gca, 'XTick'); % 获取当前的X轴刻度
% set(gca, 'XTick', xt(1:4:end)); % 设置每4个日期显示一次
fig1.WindowState = 'maximized';

global save_flag;
global path;

save_flag = 0 % !!!!!! 真的要覆盖之前的图片吗？？？？？？

if save_flag == 1
    saveas(fig1, [path,'\figures\arrival_Jan'],'jpg');
    saveas(fig1, [path,'\figures\original\arrival_Jan'],'fig');
end
