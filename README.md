# Number-Guessing-Game
Write down a number and take a wild guess！

# Number Guessing Game Strategy Simulator  
# 四位数猜数游戏策略模拟器

A small but interesting MATLAB project about a 4-digit number guessing game.  
一个轻松但很有意思的 MATLAB 小项目，研究的是一个四位数猜数游戏。

Instead of only asking *"Can I guess the answer?"*, this project asks a more interesting question:  
这个项目不只是问“我能不能猜中答案”，而是进一步问了一个更有意思的问题：

**What kind of guessing strategy is actually better?**  
**到底什么样的猜法策略更好？**

---

## Project Idea  
## 项目想法

In this game, one player writes down a 4-digit number, and the other player keeps guessing.  
在这个游戏里，一个人先写下一个四位数，另一个人不断去猜。

After each guess, the only feedback is:  
每次猜完以后，得到的反馈只有一个：

**How many positions are exactly correct.**  
**有多少个位置上的数字完全正确。**

For example:  
例如：

- Secret: `1234`  
- Guess: `4321`  
- Correct positions: `0`

- Secret: `1234`  
- Guess: `1235`  
- Correct positions: `3`

Digits are allowed to repeat, and leading zeros are allowed.  
数字允许重复，第一位也允许是 0。

So numbers like `0000`, `0112`, and `9090` are all valid.  
所以像 `0000`、`0112`、`9090` 这样的数都是合法的。

---

## Why This Project Is Interesting  
## 为什么这个项目有意思

At first glance, this looks like a simple guessing game.  
第一眼看上去，这只是一个普通的猜数字游戏。

But once you think about it more carefully, it becomes a strategy problem:  
但只要稍微多想一步，它就会变成一个策略问题：

- Should we guess the number that looks most likely?  
  我们应该去猜“最像答案”的那个数吗？

- Or should we guess the number that helps us eliminate the most possibilities?  
  还是应该去猜“最能排除其他可能性”的那个数？

This project compares different guessing strategies and studies their performance using simulation.  
这个项目会比较不同的猜测策略，并用仿真来研究它们的表现。

---

## Strategies Compared  
## 比较的策略

This project mainly compares two ideas:  
这个项目主要比较两种思路：

### Strategy A: Best Lucky Case  
### 策略 A：最好运时排除最多

Choose the next guess that can eliminate the largest number of candidates in the **luckiest** case.  
每一步都选一个猜法，让它在**最幸运**的情况下能排除最多候选答案。

This strategy is aggressive and optimistic.  
这种策略更激进，也更乐观。

It is basically saying:  
它本质上是在说：

> “If I get the most favorable feedback, I can cut down the search space a lot.”  
> “只要我拿到最有利的反馈，就能一下砍掉很多可能性。”

---

### Strategy B: Best Worst Case  
### 策略 B：最坏情况下最稳

Choose the next guess that makes the **worst-case** remaining candidates as small as possible.  
每一步都选一个猜法，让它在**最坏情况**下剩余的候选数尽可能少。

This is the classic minimax-style idea.  
这就是经典的 minimax 风格思路。

It is more conservative, but usually more reliable.  
它更保守，但通常也更可靠。

It is basically saying:  
它本质上是在说：

> “Even if I get the most annoying feedback, I still don’t want to be left with too many possibilities.”  
> “就算我拿到最烦人的那个反馈，我也不想让自己剩下太多可能性。”

---

## Main Question  
## 核心问题

Which idea actually performs better in practice?  
到底哪一种思路在实际中表现更好？

To answer that, this project uses Monte Carlo simulation.  
为了回答这个问题，这个项目使用了蒙特卡洛仿真。

---

## Monte Carlo Simulation  
## 蒙特卡洛仿真

The program randomly generates many secret numbers and lets different strategies play the game repeatedly.  
程序会随机生成很多组真实答案，然后让不同策略反复去玩这个游戏。

For each strategy, it records:  
对每种策略，程序都会记录：

- how many steps are needed to guess the answer  
  猜中答案需要多少步

- the average number of steps over many trials  
  多次实验下的平均步数

- how the running average changes as the number of trials grows  
  随着实验次数增加，运行平均值如何变化

This allows us to visually observe the law of large numbers.  
这样就可以直观看到大数定律的效果。

As the number of simulations increases, the average performance gradually becomes stable.  
随着仿真次数增加，平均表现会逐渐稳定下来。

---

## What This Project Contains  
## 项目内容

This repository may include:  
这个仓库可能包含以下内容：

- `monte_carlo_compare_A_B.m`  
  Main MATLAB script for comparing Strategy A and Strategy B  
  用于比较策略 A 和策略 B 的 MATLAB 主程序

- `guess_helper.m`  
  An interactive helper that suggests the next guess based on your previous guesses and feedback  
  一个交互式辅助程序，你输入历史猜测和反馈后，它会推荐下一步该猜什么

- simulation plots  
  仿真结果图

- this README  
  本说明文件

---

## How to Run  
## 如何运行

Open MATLAB and run the main script:  
打开 MATLAB，运行主程序：

```matlab
monte_carlo_compare_A_B
