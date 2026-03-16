function guess_helper()
clc; clear;

fprintf('==============================\n');
fprintf(' 四位数猜测助手（允许重复，首位可为0）\n');
fprintf(' 规则：输入你刚猜的四位数，以及反馈的正确位数(0~4)\n');
fprintf(' 程序会自动筛选候选，并推荐下一步猜测\n');
fprintf(' 输入 q 可退出\n');
fprintf('==============================\n\n');

% 生成所有可能答案 0000~9999
codes = generate_all_codes();
N = size(codes, 1);

% 当前候选集合，初始为全部
candidateMask = true(N, 1);

step = 1;

while true
    candidateIdx = find(candidateMask);
    numCandidates = numel(candidateIdx);

    fprintf('\n----------------------------------\n');
    fprintf('当前剩余可能答案数: %d\n', numCandidates);

    % 如果只剩一个，直接给出答案
    if numCandidates == 1
        finalAnswer = candidateIdx - 1;
        fprintf('唯一可能答案就是：%04d\n', finalAnswer);
        break;
    end

    % 推荐下一步猜测
    fprintf('正在计算推荐猜测...\n');
    bestGuessIdx = choose_best_guess(candidateIdx, codes);
    fprintf('推荐下一步猜测：%04d\n', bestGuessIdx - 1);

    % 如果候选数量不多，顺便展示前几个可能答案
    if numCandidates <= 20
        fprintf('当前所有可能答案为：\n');
        for i = 1:numCandidates
            fprintf('%04d ', candidateIdx(i)-1);
            if mod(i,10)==0
                fprintf('\n');
            end
        end
        fprintf('\n');
    end

    % 用户输入本轮实际猜测
    guessStr = input('\n请输入你实际猜测的四位数（如 0123），输入 q 退出: ', 's');
    if strcmpi(strtrim(guessStr), 'q')
        fprintf('程序结束。\n');
        break;
    end

    if ~is_valid_guess(guessStr)
        fprintf('输入格式错误，请输入恰好4位数字，例如 0123。\n');
        continue;
    end

    guessDigits = uint8(guessStr - '0');

    % 用户输入反馈
    feedback = input('请输入这次反馈的正确位数（0~4）: ');
    if isempty(feedback) || ~isscalar(feedback) || feedback < 0 || feedback > 4 || floor(feedback) ~= feedback
        fprintf('反馈必须是 0,1,2,3,4 之一。\n');
        continue;
    end

    % 更新候选集合：只保留与本次反馈一致的答案
    scores = sum(codes(candidateMask, :) == guessDigits, 2);
    candidateMask(candidateMask) = (scores == feedback);

    % 检查是否矛盾
    if ~any(candidateMask)
        fprintf('\n你输入的信息彼此矛盾，当前没有任何可能答案。\n');
        fprintf('请检查之前输入的猜测和反馈是否有误。\n');
        break;
    end

    % 如果已经猜中
    if feedback == 4
        fprintf('\n恭喜，答案就是：%s\n', guessStr);
        break;
    end

    step = step + 1;
end

end

%% =========================
function codes = generate_all_codes()
% 生成 0000~9999 所有四位数，每行一个四位数组
codes = zeros(10000, 4, 'uint8');
for x = 0:9999
    s = sprintf('%04d', x);
    codes(x+1, :) = uint8(s - '0');
end
end

%% =========================
function tf = is_valid_guess(guessStr)
tf = ischar(guessStr) || isstring(guessStr);
if ~tf
    tf = false;
    return;
end
guessStr = char(guessStr);
tf = numel(guessStr) == 4 && all(guessStr >= '0' & guessStr <= '9');
end

%% =========================
function bestGuessIdx = choose_best_guess(candidateIdx, codes)
% 选择一个最优下一猜：
% 对每个候选猜测 g，统计它把当前候选分成反馈 0~4 五组后的最大组大小
% 取"最大组最小"的那个 g

numCandidates = numel(candidateIdx);

% 为了兼顾速度，这里分两种情况：
% 候选很多时，只从候选集中抽样一部分来评估
% 候选较少时，从全部当前候选里精确搜索
if numCandidates > 300
    sampleSize = min(300, numCandidates);
    rp = randperm(numCandidates, sampleSize);
    guessPool = candidateIdx(rp);
else
    guessPool = candidateIdx;
end

candidateCodes = codes(candidateIdx, :);

bestWorstCase = inf;
bestGuessIdx = guessPool(1);

for k = 1:numel(guessPool)
    gIdx = guessPool(k);
    g = codes(gIdx, :);

    % 计算这个猜法对所有当前候选的反馈
    scores = sum(candidateCodes == g, 2);   % 每个候选与 g 的相同位置数

    % 统计五种反馈各有多少候选
    cnt = zeros(1,5);
    for r = 0:4
        cnt(r+1) = sum(scores == r);
    end

    worstCase = max(cnt);

    % minimax: 选最坏情况最小的
    if worstCase < bestWorstCase
        bestWorstCase = worstCase;
        bestGuessIdx = gIdx;
    end
end
end