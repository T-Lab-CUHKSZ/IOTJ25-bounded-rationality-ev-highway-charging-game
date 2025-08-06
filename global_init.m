function [] = global_init()
%% project parameters

global path;
%% laptop
% path = 'D:\Users\Yan huanyu\Desktop\Research\PT on highway charging\Journal_v1.1';
%% office
% path = 'D:\User\Desktop\Research\PT on highway charging\Journal_v1.3 IOTJ';
%% home
path = 'D:\Users\Yanhuanyu\Desktop\Research\PT on highway charging\Journal_v1.1';

global init_mark;
init_mark = 1;

global save_flag;
save_flag = 0;

global seed; % to make random variable repeatable
seed = 1;

%% charging station parameters
global P;
P = 1.5;

%% EV parameters
global V_list;
V_list = [40,60,80,100];

%! 待重构
global f_soc; % density function for EV soc
f_soc = @(soc) 1; % uniform between 0-1
%@(x) exp(-x.^2).*log(x).^2;

global arrival_rate_A1;
global arrival_rate_A2;
% England A1 arrival on 1/1/2023
arrival_rate_A1 = [
25
31
38
50
31
38
33
32
32
20
17
19
21
21
16
15
17
24
18
16
24
22
29
24
43
51
32
32
34
44
24
47
55
57
50
94
88
115
139
158
155
203
236
241
272
300
298
341
338
311
379
402
418
425
377
453
410
395
387
434
408
394
381
406
422
366
349
338
371
346
446
375
322
294
267
254
205
243
240
253
233
220
208
175
171
156
143
119
97
98
75
73
71
61
49
51];

% England A1 arrival on 1/9/2023
% arrival_rate_A1 = [
% 43
% 46
% 36
% 18
% 24
% 27
% 15
% 17
% 14
% 15
% 23
% 19
% 26
% 29
% 28
% 30
% 33
% 46
% 59
% 61
% 107
% 186
% 238
% 235
% 281
% 397
% 461
% 493
% 492
% 559
% 514
% 420
% 414
% 441
% 412
% 498
% 326
% 329
% 309
% 329
% 299
% 302
% 317
% 283
% 334
% 334
% 333
% 324
% 334
% 346
% 355
% 310
% 312
% 321
% 362
% 338
% 345
% 396
% 372
% 384
% 360
% 381
% 370
% 385
% 394
% 442
% 421
% 425
% 387
% 402
% 452
% 386
% 359
% 330
% 253
% 202
% 184
% 200
% 182
% 151
% 142
% 157
% 109
% 101
% 104
% 124
% 92
% 77
% 95
% 72
% 64
% 44
% 46
% 28
% 31
% 38];


% England A2 arrival on 1/1/2023
arrival_rate_A2 = [
15
28
62
69
57
32
33
30
13
16
21
27
15
21
8
15
16
11
15
13
11
9
15
8
13
15
18
15
16
20
22
17
17
25
26
20
31
50
47
54
65
84
94
94
101
112
114
113
116
113
91
113
123
136
136
147
106
152
141
116
123
124
109
96
111
105
93
114
89
119
69
76
79
67
86
77
61
80
60
46
45
32
47
46
36
43
46
38
34
25
18
21
19
14
14
17
];

% England A2 arrival on 1/9/2023
% arrival_rate_A2 = [
% 6
% 7
% 8
% 11
% 6
% 6
% 2
% 2
% 5
% 3
% 4
% 1
% 6
% 6
% 8
% 11
% 16
% 9
% 25
% 28
% 49
% 91
% 111
% 93
% 103
% 106
% 125
% 126
% 140
% 186
% 186
% 155
% 166
% 182
% 178
% 203
% 149
% 146
% 142
% 125
% 132
% 111
% 123
% 109
% 117
% 106
% 135
% 125
% 110
% 104
% 127
% 127
% 108
% 118
% 92
% 120
% 116
% 111
% 119
% 115
% 112
% 140
% 136
% 142
% 138
% 121
% 121
% 112
% 139
% 161
% 113
% 155
% 122
% 115
% 105
% 114
% 98
% 68
% 75
% 62
% 56
% 67
% 40
% 52
% 41
% 34
% 53
% 52
% 38
% 20
% 16
% 20
% 12
% 14
% 12
% 12];

arrival_rate_A1 = transpose(arrival_rate_A1);
arrival_rate_A2 = transpose(arrival_rate_A2);
% assumption
EV_rate = 0.02;
arrival_rate_A1 = round(EV_rate*arrival_rate_A1);
arrival_rate_A2 = round(EV_rate*arrival_rate_A2);

%% queuing parameters
global eta;
global mu_q;
eta = 80; % charging power (speed) 80 kWh
mu_q = 30; % CNY per hour

global t_0;
t_0=0;

%% PT parameters
global Ed_0;
global Ed_s;
Ed_0=600;
Ed_s=400;


global lambda;
global alpha;
global mu_a;
lambda = 1.2;
mu_a= 3000;
alpha = 1.5;

global dis_matrix;
dis_matrix = [45,-1,-1,-1,-1,-1,-1;
  -1,53,-1,-1,-1,-1,-1;
  0,-1,-1,200,235,-1,-1;
  -1,0,95,-1,160,-1,-1;
  -1,-1,0,145,-1,-1,-1;
  -1,-1,-1,-1,-1,155,-1;
  -1,-1,-1,-1,-1,-1,150];

global Pe;
% original data, from Singapure VCP of July 8 2024
Pe = [99.65, 92.26, 87.22, 87.87, 88.26, 83.23, ...
      81.35, 80.54, 81.36, 83.16, 88.26, 92.1, ...
      84.01, 94.06,92.97,95.34,103.75,126.47, ...
      126.28,128.96, 126.35,96.39,96.36,88.32, ...
      83.54,88.83, 111.82,129.49,129.37,92, ...
      103.06,128.98, 129.52,129.5,121.91,103.69, ...
      103.63,103.45, 115.05,116.6,108.52,108.79, ...
      94.72,83.94, 83.54,83.24,83.27, 83.31];

% resize to 1*96
Pe = repmat(Pe, 2, 1); % 将矩阵 A 重复两次
Pe = Pe(:)';
% 换算为kWh和人民币
Pe = Pe * 5.48 / 1000;
end

