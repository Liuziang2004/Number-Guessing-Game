function monte_carlo_compare_A_B()
clc; clear; close all;
rng(1);

%% =========================
% 参数设置
%% =========================
numTrials = 300;          % 蒙特卡洛局数，可先用 100~300 测试
sampleLarge = 150;        % 候选很多时，随机抽多少个猜法来评估
exactThreshold = 80;      % 候选数不超过这个值时，精确搜索全部候选
maxSteps = 20;            % 安全上限，正常一般不会到这里

fprintf('=============================================\n');
fprintf(' 四位数游戏：A / B 策略蒙特卡洛比较\n');
fprintf(' 规则：允许重复，首位可为0\n');
fprintf(' A: 最幸运时最多排除\n');
fprintf(' B: 最倒霉时剩余最少（minimax）\n');
fprintf('=============================================\n\n');

%% =========================
% 生成全部状态 0000~9999
%% =========================
codes = generate_all_codes();   % 10000 x 4
N = size(codes,1);

%% =========================
% 随机生成秘密数
%% =========================
secrets = randi([0,9999], numTrials, 1);

stepsA = zeros(numTrials,1);
stepsB = zeros(numTrials,1);

%% =========================
% 蒙特卡洛仿真
%% =========================
fprintf('开始仿真，共 %d 局...\n', numTrials);

for t = 1:numTrials
    secret = secrets(t);

    stepsA(t) = play_one_game(secret, codes, 'A', sampleLarge, exactThreshold, maxSteps);
    stepsB(t) = play_one_game(secret, codes, 'B', sampleLarge, exactThreshold, maxSteps);

    if mod(t,20)==0 || t==1 || t==numTrials
        fprintf('已完成 %d / %d\n', t, numTrials);
    end
end

fprintf('\n仿真完成。\n\n');

%% =========================
% 统计结果
%% =========================
meanA = mean(stepsA);
meanB = mean(stepsB);
stdA  = std(stepsA);
stdB  = std(stepsB);

fprintf('========== 统计结果 ==========\n');
fprintf('A 策略平均步数 = %.4f, 标准差 = %.4f, 最小 = %d, 最大 = %d\n', ...
    meanA, stdA, min(stepsA), max(stepsA));
fprintf('B 策略平均步数 = %.4f, 标准差 = %.4f, 最小 = %d, 最大 = %d\n', ...
    meanB, stdB, min(stepsB), max(stepsB));

%% =========================
% 大数定律收敛曲线
%% =========================
runningMeanA = cumsum(stepsA) ./ (1:numTrials)';
runningMeanB = cumsum(stepsB) ./ (1:numTrials)';

figure;
plot(1:numTrials, runningMeanA, 'LineWidth', 1.5);
hold on;
plot(1:numTrials, runningMeanB, 'LineWidth', 1.5);
yline(meanA, '--', 'A最终均值', 'LineWidth', 1.0);
yline(meanB, '--', 'B最终均值', 'LineWidth', 1.0);
xlabel('仿真次数');
ylabel('平均猜中步数');
title('A / B 策略平均步数收敛曲线（大数定律）');
legend('A策略运行平均', 'B策略运行平均', 'Location', 'best');
grid on;

%% =========================
% 单局步数曲线
%% =========================
figure;
plot(1:numTrials, stepsA, 'LineWidth', 1.0);
hold on;
plot(1:numTrials, stepsB, 'LineWidth', 1.0);
xlabel('仿真次数');
ylabel('每局猜中步数');
title('A / B 策略每局步数对比');
legend('A策略', 'B策略', 'Location', 'best');
grid on;

%% =========================
% 直方图
%% =========================
maxStepObserved = max([stepsA; stepsB]);
edges = 0.5:1:(maxStepObserved+0.5);

figure;
histogram(stepsA, edges, 'Normalization', 'probability');
hold on;
histogram(stepsB, edges, 'Normalization', 'probability');
xlabel('猜中步数');
ylabel('频率');
title('A / B 策略步数分布直方图');
legend('A策略', 'B策略', 'Location', 'best');
grid on;

%% =========================
% 箱线图
%% =========================
figure;
boxplot([stepsA, stepsB], 'Labels', {'A策略','B策略'});
ylabel('猜中步数');
title('A / B 策略步数箱线图');
grid on;

end

%% =========================================================
function steps = play_one_game(secretNumber, codes, strategyType, sampleLarge, exactThreshold, maxSteps)
% strategyType:
% 'A' -> 最幸运时最多排除
% 'B' -> 最倒霉时剩余最少(minimax)

secretDigits = codes(secretNumber + 1, :);

candidateMask = true(10000,1);
steps = 0;

while true
    steps = steps + 1;

    candidateIdx = find(candidateMask);

    % 只剩一个候选，直接猜它
    if numel(candidateIdx) == 1
        guessIdx = candidateIdx(1);
    else
        guessIdx = choose_guess(candidateIdx, codes, strategyType, sampleLarge, exactThreshold);
    end

    guessDigits = codes(guessIdx, :);

    % 实际反馈：位置正确个数
    feedback = sum(guessDigits == secretDigits);

    if feedback == 4
        break;
    end

    % 更新候选
    scores = sum(codes(candidateMask,:) == guessDigits, 2);
    candidateMask(candidateMask) = (scores == feedback);

    if ~any(candidateMask)
        error('候选集被筛空，程序逻辑有误。');
    end

    if steps >= maxSteps
        warning('达到最大步数上限，提前停止。');
        break;
    end
end
end

%% =========================================================
function guessIdx = choose_guess(candidateIdx, codes, strategyType, sampleLarge, exactThreshold)
numCandidates = numel(candidateIdx);
candidateCodes = codes(candidateIdx,:);

% 猜测池设置
if numCandidates <= exactThreshold
    guessPool = candidateIdx;  % 小规模时精确搜索
else
    s = min(sampleLarge, numCandidates);
    rp = randperm(numCandidates, s);
    guessPool = candidateIdx(rp);  % 大规模时抽样
end

guessIdx = guessPool(1);

switch upper(strategyType)
    case 'A'
        bestValue = -inf;  % A: 最大化"最幸运时最多排除"
    case 'B'
        bestValue = inf;   % B: 最小化"最倒霉时剩余最多"
    otherwise
        error('strategyType 必须是 A 或 B');
end

for k = 1:numel(guessPool)
    gIdx = guessPool(k);
    g = codes(gIdx,:);

    scores = sum(candidateCodes == g, 2);

    cnt = zeros(1,5);
    for r = 0:4
        cnt(r+1) = sum(scores == r);
    end

    switch upper(strategyType)
        case 'A'
            % 最幸运时最多排除 = 当前候选总数 - 最小分组
            value = numCandidates - min(cnt);
            if value > bestValue
                bestValue = value;
                guessIdx = gIdx;
            end

        case 'B'
            % 最倒霉时剩余最少 = 最小化最大分组
            value = max(cnt);
            if value < bestValue
                bestValue = value;
                guessIdx = gIdx;
            end
    end
end
end

%% =========================================================
function codes = generate_all_codes()
codes = zeros(10000, 4, 'uint8');
for x = 0:9999
    s = sprintf('%04d', x);
    codes(x+1,:) = uint8(s - '0');
end
end