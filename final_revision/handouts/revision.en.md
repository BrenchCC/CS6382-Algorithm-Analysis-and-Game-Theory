---
title: "CS 6382 Algorithm Design and Game Theory: Final Revision"
author: "Adapted from the course revision by Ruilong Zhang"
date: "Fall 2026"
papersize: a4
geometry: margin=2.2cm
fontsize: 11pt
---

# Exam and preparation

The final exam is on Wednesday, 16 December 2026, 14:00–16:00. It is open book; reference notes must be in hard copy.

| Question | Topic | Marks |
|---|---|---:|
| 1 | Online algorithms | 20 |
| 2 | Game theory basics and cooperative games | 25 |
| 3 | Fair division | 25 |
| 4 | Approximation algorithms | 30 |
| | Total | 100 |

Questions 1–3 test basic concepts. Study the lecture slides on online algorithms, game theory (weeks 8 and 9), and fair division. Question 4 asks you to analyze a new approximation algorithm. Review approximation proofs in lectures, tutorials, assignments, and the midterm, and identify the step that gives the approximation ratio in each proof.

## Exam lookup

Circle the **requested result** first, then identify the structure in the data. For example, a worst-case ratio with an unknown future calls for an offline benchmark. Finding one equilibrium and proving that a list contains all equilibria call for different amounts of checking.

| Signal in the question | Where to look |
|---|---|
| Arriving jobs, machine loads, makespan | §1.1 Scheduling |
| Fixed rivals, changing a bid, winner payment | §1.2 Best responses and own-bid payment, §4.3 Second-lowest payment |
| Nonadjacent vertices, capacity and value, an endpoint for each edge | §2.1 Independent set, §2.2 Knapsack, §2.3 Vertex cover |
| Daily rental or one purchase, unknown duration | §3 Ski rental |
| Payoff matrix, equilibrium or improvement | §4.1 Nash and Pareto |
| Coalition values, marginal contributions, blocking | §4.2 Shapley and the core |
| Taking turns, comparing bundles, removing an item | §5.1 Round robin, §5.2 EF1 |

**For an unfamiliar approximation algorithm**, state whether the objective is minimized or maximized and show why the output is feasible. For minimization, derive a lower bound on $OPT$ and show $ALG\le\alpha OPT$. For maximization, derive an upper bound on $OPT$ and show $ALG\ge OPT/\alpha$. If there is an LP, state which way relaxation bounds $OPT$, then bound the effect of rounding.

# 1. Scheduling and strategic behavior

## 1.1 Schedules, approximation, and competition

There are $m\ge2$ identical machines. A machine runs one whole job at a time. The makespan is the last completion time; $OPT$ is the smallest possible makespan. Consider $m(m-1)$ unit jobs and one job of size $m$. For $m=3$, place the long job on one machine and three short jobs on each other machine. All finish at 3. The long job itself needs 3, so $OPT=3$.

If the six short jobs are assigned first to a least-loaded machine, every machine has load 2. The last job raises one load to 5, so this input has ratio $5/3$. For a minimization problem, an $\alpha$-approximation runs in polynomial time and produces a solution of cost at most $\alpha OPT$ on every input.

Assign each online job as soon as it arrives. Future jobs are unknown, and past assignments cannot change. If the sequence stops after six short jobs, load 2 is optimal. If a job of size 3 arrives next, online greedy finishes at 5 while an offline planner who knows the whole sequence finishes at 3. The competitive ratio bounds online cost divided by the offline optimum on the same sequence, over all arrival sequences.

**Schedule diagram and general case.** Each row starts at time zero. Numbers give job durations in execution order.

| Machine | Greedy, short jobs first | Offline optimum |
|---|---|---|
| A | $1,1,3$ (finishes at 5) | $3$ (finishes at 3) |
| B | $1,1$ (finishes at 2) | $1,1,1$ (finishes at 3) |
| C | $1,1$ (finishes at 2) | $1,1,1$ (finishes at 3) |

For general $m$, the short jobs give every machine load $m-1$, then the long job raises the greedy makespan to $2m-1$. The offline optimum is $m$, achieved by placing the long job alone and giving each other machine $m$ short jobs.

**General upper bound.** Let the last job on a machine that finishes last have duration $p$ and start time $s$. Let $W$ be the total processing time. When greedy assigned that job, each machine had load at least $s$, so $ms\le W-p$. Since $W/m\le OPT$ and $p\le OPT$, we get $s+p\le W/m+(1-1/m)p\le(2-1/m)OPT$. The example reaches this greedy rule's worst-case guarantee.

### Recognize and start · Least-loaded scheduling

**Look for.** Identical machines, job lengths, and a question about makespan or a worst-case ratio.

**Start with.** Let $W$ be the total processing time and $p_{\max}$ the longest job. Then $OPT\ge\max\{W/m,p_{\max}\}$.

**Next.** For an instance, update loads in arrival order and give a schedule meeting the lower bound. For a general bound, use the last job to finish and the minimum load at its assignment.

### Model answer · Three-machine scheduling

**(a) Greedy schedule.** After the six short jobs, each machine has load 2. Add the job of length 3. The loads are $(5,2,2)$, so $ALG=5$.

**(b) Best schedule and ratio.** The long job needs 3 units of time, so $OPT\ge3$. Put it on one machine by itself. Put three short jobs on each of the other two machines. The loads are $(3,3,3)$, so $OPT=3$. The ratio on this input is $5/3$.

If we stop after the six short jobs, the average load is $6/3=2$. Greedy meets this lower bound.

## 1.2 Private times, best responses, and incentives

One job and two machines: there are no payments, and the lowest reported time wins the job. The true times are 2 and 5. Under reports $(2,5)$, machine 1 receives the job. If it reports 6 instead, the profile is $(6,5)$: its actual cost drops from 2 to 0, while completion time rises from 2 to 5. The owners are players, reports are strategies, and utility is minus actual work cost.

Fix the other report at 5. Reporting 2 gives owner 1 utility $-2$; reporting 6 gives 0, so 6 is a best response. A pure Nash equilibrium is a profile where no player can gain by changing alone. The profile $(6,5)$ is not an equilibrium: owner 2 can report 7 and avoid the job. Reporting 6 loses against 5 but wins against 7. A weakly dominant strategy must be a best response to every report by the others.

Suppose the winner is paid its own report, and true costs are 3 and 5. Fix the other report at 5. Reporting 3 wins and gives utility $3-3=0$; reporting 4 still wins and gives $4-3=1$. This rule does not guarantee truthful reporting. Mechanism design asks how to design allocation and payment rules so that truthful reporting is a best response regardless of the others' reports.

### Recognize and start · Best response and unilateral deviation

**Look for.** The question asks whether a report is optimal or a strategy profile is a pure Nash equilibrium.

**Start with.** Fix the other reports. With no payments, machine $i$ gets $-c_i$ if it wins and zero otherwise.

**Next.** Vary only the player under consideration. One change that improves the payoff refutes equilibrium. To prove equilibrium, check every player.

### Model answer · Private reports and unilateral deviations

**(a) Best response.** Hold machine 2's report at 5. Machine 1 wins with a report of 2 and gets $-2$. It loses with a report of 6 and gets 0. With no payment, 0 is the best it can get. So 6 is a best response to 5.

**(b) Pure Nash equilibrium.** At $(6,5)$, machine 2 can change its report to 7. It then loses and gets 0 instead of $-5$. So $(6,5)$ is not a pure Nash equilibrium.

**(c) Weak dominance.** If machine 2 reports 7, machine 1 gets $-2$ with a report of 6 and 0 with a report of 8. So report 6 is not weakly dominant.

### Recognize and start · Own-bid payment

**Look for.** The lowest bid wins and the winner is paid its own bid. The question asks whether bidding truthfully is optimal.

**Start with.** Fix the lowest rival bid $t$. If $b_i\lt t$, then $u_i=b_i-c_i$.

**Next.** Find a bid above true cost but below the threshold. Compare the two winning utilities. One strict counterexample suffices.

### Model answer · Paying the winner its own bid

Hold the other bid at 5. Machine 1 has cost 3. Both bids 3 and 4 win. The payoffs are $3-3=0$ and $4-3=1$. Bid 4 gives a higher payoff, so a truthful bid is not weakly dominant.

# 2. Approximation algorithms

## 2.1 Maximum independent set

An independent set has no adjacent vertices. Greedy repeatedly picks any remaining vertex, selects it, and removes it and all its remaining neighbors. The output is independent because the neighbors of each selected vertex are removed.

On the six-vertex path $a-b-c-d-e-f$, selecting $b$ removes $\{a,b,c\}$; selecting $e$ removes $\{d,e,f\}$. Greedy returns $\{b,e\}$. The optimum has size 3, attained by $\{a,c,e\}$. Pair vertices along $ab,cd,ef$: an independent set takes at most one per pair.

For a graph with $n$ vertices and maximum degree $\Delta$, let $S$ be the greedy set and $OPT$ the largest independent-set size. Let $D_v$ be the vertices removed when $v$ is selected. These sets partition all vertices and each has size at most $\Delta+1$. Hence

```math
n=\sum_{v\in S}|D_v|\le(\Delta+1)|S|,\qquad OPT\le n.
```

Therefore $|S|\ge OPT/(\Delta+1)$, a guarantee for this maximization problem.

### Recognize and start · Maximum independent set

**Look for.** Pick as many pairwise nonadjacent vertices as possible, or analyze greedy with a maximum degree bound.

**Start with.** Each chosen vertex removes itself and its remaining neighbors, at most $\Delta+1$ vertices.

**Next.** On a specific graph, list the selections and deletions, then give a bound and an independent set attaining it. For the general proof, count deletions by round to show greedy reaches at least $1/(\Delta+1)$ of optimum.

### Model answer · Maximum independent set on the six-vertex path

**(a) Greedy set.** Pick $b$ and remove $a,b,c$. The path $d-e-f$ is left. Pick $e$ and remove $d,e,f$. The greedy set is $\{b,e\}$, of size 2.

**(b) Best size.** Group the vertices into the three pairs $ab,cd,ef$. An independent set can take at most one vertex from each pair, so $OPT\le3$. The set $\{a,c,e\}$ has size 3 and is independent. Thus $OPT=3$, and greedy gets $2/3$ of it on this input.

## 2.2 Knapsack: fractional relaxation and a 2-approximation

The capacity is $B$; item $i$ has size $s_i\gt 0$ and value $v_i\gt 0$. Discard items larger than the capacity first. Whole-item solutions have $x_i\in\{0,1\}$; the linear programming relaxation uses $0\le x_i\le1$:

```math
\max\sum_i v_ix_i\quad\text{subject to}\quad \sum_i s_ix_i\le B,\qquad 0\le x_i\le1.
```

Every whole-item solution remains feasible with the same value, so $OPT\le OPT_{LP}$. Let $d_i=v_i/s_i$ be the density. Sort with the highest density first. Take whole items until the first item $k$ that does not fit; take just the fraction that fills the bag, then stop. If all items fit, take them all.

Let $P$ be the whole prefix, with total size $s(P)$ and value $v(P)$. Then

```math
\theta=\frac{B-s(P)}{s_k}\in[0,1),\qquad OPT_{LP}=v(P)+\theta v_k.
```

**Example:** capacity 6, sizes $(4,3,3)$ and values $(7,5,5)$; densities are $7/4,5/3,5/3$. Break the tie in favor of item 2. Then $P=\{1\}$, $k=2$, $\theta=2/3$, and the fractional value is $7+(2/3)5=31/3$. The prefix alone has value 7 and item 2 alone has value 5; return the former. The best whole-item packing is items 2 and 3, value 10.

The example maximizes $7x_1+5x_2+5x_3$ under $4x_1+3x_2+3x_3\le6$. Taking item 1 leaves only two units of capacity, so neither other whole item fits. Omitting item 1 allows items 2 and 3, worth 10. In the fractional packing diagram, item 1 fills $[0,4]$ and part of item 2 fills $[4,6]$ on the capacity axis.

**Rounding algorithm:** return the more valuable of $P$ and $\{k\}$. Both fit: the prefix by construction, and $k$ because oversized items were discarded. Sorting and scanning take $O(n\log n)$. If all items fit, return all of them. For algorithm value $ALG$,

```math
OPT\le OPT_{LP}=v(P)+\theta v_k\le v(P)+v_k\le2\max\{v(P),v_k\}=2ALG.
```

Thus $ALG\ge OPT/2$. The crucial step bounds the fractional item by its full value and compares the sum with twice the better of the two candidates.

**Exchange proof of fractional optimality:** if items exceed capacity, every LP optimum fills the bag because densities are positive. Let $i$ be the first item not taken fully and let some later item $j$ be used. Move $\delta$ units of occupied space from $j$ to $i$. The value change is $\delta(d_i-d_j)\ge0$. Each swap fills $i$ or empties $j$; repeating yields the density-greedy packing without decreasing value, so it is LP-optimal.

Choose $\delta=\min\{s_i(1-x_i),s_jx_j\}$ so both fractions stay in $[0,1]$ and the total occupied space stays fixed. Once no item after the first item taken less than fully is used, the full packing consists of the whole prefix and at most one fractional item.

### Recognize and start · Knapsack and fractional relaxation

**Look for.** Items have sizes and values, there is a capacity limit, and the question asks about fractional optimum, rounding, or approximation.

**Start with.** Sort by decreasing density $d_i=v_i/s_i$. Every integer solution remains feasible in the fractional relaxation, so $OPT\le OPT_{LP}$.

**Next.** Find the full prefix and the first item that does not fit. For the fractional value, divide remaining capacity by that item’s size. For integer approximation, compare the prefix with that item alone and bound the optimum by the sum of their values.

### Model answer · Knapsack with capacity 6

**(a) Fractional answer.** The values per unit of size are $7/4,5/3,5/3$. Break the tie by taking item 2 before item 3. Item 1 leaves 2 units of space. Take $2/3$ of item 2. By the fractional greedy rule,

```math
OPT_{LP}=7+5(2/3)=31/3.
```

**(b) Rounded answer.** The full prefix $\{1\}$ is worth 7. The first item that does not fit, $\{2\}$, is worth 5 by itself. Both choices fit on their own. Take $\{1\}$, so $ALG=7$.

**(c) Best whole-item answer.** If we take item 1, no other whole item fits. If we leave out item 1, items 2 and 3 fit exactly and are worth 10. So $OPT=10$, and the rounded answer gets $7/10$ of it.

## 2.3 Weighted vertex cover by LP rounding

Each vertex has weight $w_v\ge0$. Find a minimum-weight set meeting every edge. The relaxation is

```math
\min\sum_{v\in V}w_vx_v\quad\text{subject to}\quad x_u+x_v\ge1\;(uv\in E),\qquad 0\le x_v\le1.
```

Solve for $x^*$ and return $C=\{v:x_v^*\ge1/2\}$. Each edge has an endpoint with LP value at least $1/2$, so $C$ is a cover. Each selected vertex satisfies $w_v\le2w_vx_v^*$; therefore

```math
w(C)=\sum_{v\in C}w_v\le2\sum_{v\in V}w_vx_v^*=2OPT_{LP}\le2OPT.
```

For a triangle with $w_a=w_b=1,w_c=2$, the all-half solution costs 2. The constraints for $ac$ and $bc$ sum to the objective and give a lower bound of 2, so this solution is LP-optimal. Threshold rounding selects all three vertices at cost 4; the integer optimum $\{a,b\}$ costs 2, exactly half as much.

### Recognize and start · Weighted vertex cover

**Look for.** Every edge needs a selected endpoint, vertices have costs, and the question asks about the LP or rounding at one half.

**Start with.** Let $x_v$ indicate whether vertex $v$ is selected. Require $x_u+x_v\ge1$ for each edge. Round with $C=\{v:x_v\ge1/2\}$.

**Next.** First show every edge has a selected endpoint, then sum $w_v\le2w_vx_v$ over selected vertices. To prove a fractional solution optimal, find a matching lower bound.

### Model answer · Weighted vertex cover on the triangle

**(a) Best LP cost.** Add the constraints for $ac$ and $bc$ to get $x_a+x_b+2x_c\ge2$. The left side is the cost. Setting each variable to $1/2$ meets all three edge constraints and costs 2. So $OPT_{LP}=2$.

**(b) Rounding and best integer cost.** Round this LP answer by taking every vertex with $x_v\ge1/2$. We take all three and pay 4. The cover $\{a,b\}$ meets all three edges and costs 2. It meets the LP lower bound, so $OPT=2$. The ratio for this rounding is $4/2=2$.

# 3. Online algorithms: ski rental

At the start of each skiing day, rent for 1 or buy for 4. Buying covers that day and every later day. The online skier does not know whether another day will occur; the offline skier knows the total $T$:

```math
OPT(T)=\min\{T,4\}.
```

**Buy on day 4:** rent on the first three days, then buy at the start of day 4 if it occurs. At $T=2$, both costs are 2. At $T=4$ or 6, online cost is $3+4=7$ and offline cost is 4. In general the ratio is 1 for $1\le T\le3$, and $7/4$ for $T\ge4$. The competitive ratio is $7/4$, attained by every trip of at least four days.

**Buy on day 5:** rent on the first four days and buy at the start of day 5. For $1\le T\le4$, both costs equal $T$. For $T\ge5$, online cost is $4+4=8$ and offline cost is 4. The competitive ratio is 2, attained by every trip of at least five days.

**Why buy on day 4?** Each continuing trip reveals the same daily information, so a deterministic policy is specified by its first purchase day $k$. If $k\le4$, the trip $T=k$ gives ratio $(k+3)/k\ge7/4$. If $k\ge5$, the same choice gives $(k+3)/4\ge2$. Renting forever has an unbounded ratio as $T$ grows. Buying on day 4 reaches the optimal deterministic competitive ratio of $7/4$.

### Recognize and start · Ski rental

**Look for.** The duration is unknown. Each day you can rent or pay once to buy.

**Start with.** Let $r$ be the rental rate, $B$ the buy price, and $T$ the duration. Then $OPT(T)=\min\{rT,B\}$.

**Next.** If buying on day $k$, split at $T\lt k$ and $T\ge k$. The costs are $rT$ and $r(k-1)+B$. Divide by the offline optimum, then find and give a trip length that reaches it.

### Model answer · Competitive ratios for ski rental

**(a) Offline optimum.** The trip lasts $T$ days. Renting every day costs $T$. Buying on day 1 costs 4. Buying later adds rent, so $OPT(T)=\min\{T,4\}$.

**(b) Buy on day 4.** If $T\le3$, we only rent, so the ratio is 1. If $T\ge4$, we rent for three days and then buy. The ratio is $(3+4)/4=7/4$. The largest ratio is $7/4$, reached at $T=4$.

**(c) Buy on day 5.** If $T\le4$, the ratio is 1. If $T\ge5$, the ratio is $(4+4)/4=2$. The largest ratio is 2, reached at $T=5$.

# 4. Game theory and cooperative games

## 4.1 Nash equilibrium and Pareto efficiency

Alice and Bob independently choose the library $L$ or cafe $C$. Payoffs are ordered (Alice, Bob):

| Alice / Bob | $L$ | $C$ |
|---|---|---|
| $L$ | $(3,3)$ | $(0,0)$ |
| $C$ | $(0,0)$ | $(2,2)$ |

Both $(L,L)$ and $(C,C)$ are pure Nash equilibria: a unilateral change lowers the mover's payoff. A Pareto improvement makes at least one player better off without making anyone worse off. From $(C,C)$, moving together to $(L,L)$ raises both payoffs from 2 to 3. Both mismatches give $(0,0)$. Only $(L,L)$ is Pareto efficient, since each player already receives their maximum payoff 3. Nash stability and Pareto efficiency are different concepts.

### Recognize and start · Nash equilibrium and Pareto efficiency

**Look for.** A payoff matrix is given and the question asks about stable outcomes or joint improvements.

**Start with.** Hold the column fixed when comparing the row player's payoffs, and hold the row fixed when comparing the column player's payoffs.

**Next.** Mark both players’ best responses and take their intersections for pure Nash equilibria. For Pareto efficiency, compare whole payoff pairs and look for an outcome with no loss for either player and a gain for at least one.

### Model answer · Equilibrium and Pareto efficiency in the meeting game

**(a) Best responses and pure Nash equilibria.** If the other player picks $L$, picking $L$ gives 3 and picking $C$ gives 0. If the other player picks $C$, picking $C$ gives 2 and picking $L$ gives 0. This holds for both players. The only outcomes where both play a best response are $(L,L)$ and $(C,C)$.

**(b) Pareto efficiency.** At $(L,L)$, both players get 3. Every other outcome gives both players less. Neither can get more than 3, so $(L,L)$ is the only Pareto-efficient outcome.

## 4.2 Ice cream, Shapley value, and the core

A 600 g tub costs $7. Alice has $4, Bob $3, and Carl $3. A coalition pools its money and may divide the ice cream freely; $v(S)$ is the number of grams coalition $S$ can buy. A coalition containing Alice and at least one other person, or the grand coalition, has value 600. Singletons, the empty coalition, and $\{Bob,Carl\}$ have value 0.

If $S$ has already arrived, player $i$ contributes $v(S\cup\{i\})-v(S)$. The Shapley value averages each person's contribution over all six equally likely arrival orders:

| Arrival order | Alice | Bob | Carl |
|---|---:|---:|---:|
| Alice, Bob, Carl | 0 | 600 | 0 |
| Alice, Carl, Bob | 0 | 0 | 600 |
| Bob, Alice, Carl | 600 | 0 | 0 |
| Bob, Carl, Alice | 600 | 0 | 0 |
| Carl, Alice, Bob | 600 | 0 | 0 |
| Carl, Bob, Alice | 600 | 0 | 0 |
| Average (g) | 400 | 100 | 100 |

For example, when Bob, Carl, Alice arrive in that order, funds are $3, $6, and $10, coalition values are 0, 0, and 600 g, and contributions are 0, 0, and 600 g. The Shapley division $(400,100,100)$ is blocked by Alice and Bob: together they have $7 and can buy and divide the tub as $(450,150)$, gaining 50 g each. A coalition blocks a division if it can leave and make every member strictly better off.

The core consists of divisions of all 600 g that no coalition can block. The division $(600,0,0)$ belongs to the core: any coalition containing Alice already receives 600 g together and can get at most 600 g; a coalition without her can buy 0 g. No coalition can make all its members strictly better off. A Shapley division need not belong to the core.

This example also gives the entire core. Each player can leave alone and obtain zero, so every core share is nonnegative. If Alice and Bob receive less than 600 g combined, they can buy the tub and make both strictly better off. They must therefore receive at least 600 g together, leaving Carl zero. The same constraint for Alice and Carl forces Bob's share to zero, so the core consists only of $(600,0,0)$.

### Recognize and start · Shapley value and the core

**Look for.** Coalition values or a pooling rule are given, and the question asks about contributions, blocking, or the core.

**Start with.** Start with $v(S)$. For Shapley, write the marginal contribution $v(S\cup\{i\})-v(S)$. For the core, impose $\sum_{i\in N}x_i=v(N)$ and $\sum_{i\in S}x_i\ge v(S)$.

**Next.** For Shapley, average over arrival orders. For the core, start with binding coalition constraints, then verify the remaining coalitions. To refute core membership, exhibit a blocking coalition.

### Model answer · Shapley value and core for the ice cream game

**(a) Coalition values and Shapley value.** Only $AB,AC,ABC$ can raise 7 dollars. They have value 600. All other coalitions have value 0. In each order, the player who brings the total to 7 dollars or more adds 600. This happens 4 times for $A$, once for $B$, and once for $C$. The Shapley value is

```math
\frac{600}{6}(4,1,1)=(400,100,100).
```

**(b) Blocking.** Players $A$ and $B$ get 500 g together, but can get 600 g on their own. With the split $(450,150)$, each gets 50 g more. So $AB$ blocks the Shapley allocation.

**(c) Core.** Shares are nonnegative and sum to 600. The bound $x_A+x_B\ge600$ gives $x_C=0$. The bound $x_A+x_C\ge600$ gives $x_B=0$. At $(600,0,0)$, every coalition with $A$ gets 600 g. Every coalition without $A$ has value 0. No coalition can block this split, so it is the only split in the core.

## 4.3 Truthful scheduling: second-lowest payment

The lowest report wins the job and the winner receives the second-lowest report. Three machines have true costs and truthful reports 2, 3, 4. Fix the rival reports at 3 and 4. Owner 1 receives 3 whenever it wins. Reporting the true cost 2 wins and gives utility $3-2=1$; reporting 1 also wins and gives 1; reporting 5 loses and gives 0.

In general, the lowest rival report is the payment threshold. If it exceeds the true cost, truthful reporting wins with nonnegative utility. If it is below the true cost, truthful reporting loses and avoids negative utility. At equality either outcome gives zero utility. Thus truthful reporting is weakly dominant.

The argument assumes a single job, with the winner incurring its true processing cost and losers receiving zero utility. A fixed rule can break ties.

### Recognize and start · Second-lowest payment

**Look for.** The lowest bid wins, but payment is determined by rival bids, and the question asks for truthfulness.

**Start with.** Fix the rival bids and let $t$ be their minimum. Winning gives $t-c$ and losing gives zero.

**Next.** Split into $c\lt t$, $c=t$, and $c\gt t$. Show that the truthful bid always reaches the larger utility.

### Model answer · Second-lowest bids and truthful reporting

**(a) Given bids.** The lowest rival bid is 3 and the true cost is 2. A bid of 2 or 1 wins and gives $3-2=1$. A bid of 5 loses and gives 0.

**(b) General proof.** Fix the other bids. Let their lowest bid be $t$ and let our cost be $c$. Winning gives $t-c$. Losing gives 0. If $c\lt t$, telling the truth wins and gives a positive payoff. If $c\gt t$, telling the truth loses and gives 0. If $c=t$, both results give 0. So a truthful bid is a best response to any fixed set of rival bids.

# 5. Fair division and EF1

## 5.1 Round-robin allocation of seven fruits

Repeat the order Alice, Bob, Carol. Each player takes a favorite remaining fruit; values are additive.

| Evaluator / fruit | Apple | Banana | Orange | Pear | Peach | Plum | Mango |
|---|---:|---:|---:|---:|---:|---:|---:|
| Alice | 7 | 4 | 3 | 6 | 2 | 1 | 5 |
| Bob | 7 | 6 | 2 | 5 | 4 | 1 | 3 |
| Carol | 7 | 6 | 5 | 4 | 3 | 2 | 1 |
| Owner | Alice | Bob | Carol | Alice | Bob | Carol | Alice |

Round 1: Alice chooses apple, Bob banana, and Carol orange. Round 2: Alice chooses pear, Bob peach, and Carol chooses plum over mango ($2\gt 1$). Round 3: Alice takes the remaining mango. Alice gets three fruits; Bob and Carol get two each.

Use each evaluator's own values for all three bundles:

| Evaluator | Alice: apple, pear, mango | Bob: banana, peach | Carol: orange, plum |
|---|---|---|---|
| Alice | $7+6+5=18$ | $4+2=6$ | $3+1=4$ |
| Bob | $7+5+3=15$ | $6+4=10$ | $2+1=3$ |
| Carol | $7+4+1=12$ | $6+3=9$ | $5+2=7$ |

A person envies another when they value the other's bundle more than their own. Alice envies nobody; Bob envies Alice; Carol envies Alice and Bob.

### Recognize and start · Round-robin picking

**Look for.** A personal valuation table and picking order are given, and the question asks for the allocation or envy pairs.

**Start with.** Let $X_i$ denote player $i$’s bundle. On $i$’s turn, find a highest-valued item for that player among the remaining items.

**Next.** Cross off each picked item and record the picks by round. To compare bundles, use one evaluator’s row for both sums.

### Model answer · Writing the round-robin allocation

**(a) Picks and final bundles.**

| Round | Alice | Bob | Carol |
|---|---|---|---|
| 1 | Apple | Banana | Orange |
| 2 | Pear | Peach | Plum |
| 3 | Mango | No goods left | No goods left |

Read the bundles down the columns. Alice gets apple, pear, and mango. Bob gets banana and peach. Carol gets orange and plum.

**(b) Values and envy pairs.** Use each player's own row to add up the values. Alice's 18 is higher than 6 and 4. Bob's 10 is lower than 15 but higher than 3. Carol's 7 is lower than 12 and 9. The envy pairs are $(B,A),(C,A),(C,B)$.

## 5.2 Check EF1 for every envy pair

An allocation is envy-free up to one good (EF1) if each envy can be eliminated by setting aside one good from the envied bundle for the comparison. The good is not actually transferred:

- Bob versus Alice: his bundle is worth 10 to him. Set aside Alice's apple; her pear and mango are worth $5+3=8\le10$ to Bob.
- Carol versus Alice: her own bundle is worth 7 to her. Set aside Alice's apple; the pear and mango are worth $4+1=5\le7$ to Carol.
- Carol versus Bob: set aside Bob's banana; his peach is worth $3\le7$ to Carol.

Every envy pair passes, so the allocation is EF1. Each owner keeps every fruit they picked.

### Recognize and start · Checking EF1

**Look for.** An allocation is given and the question asks whether removing at most one item can remove envy.

**Start with.** For each ordered envy pair $(i,j)$, seek $g\in X_j$ such that $v_i(X_i)\ge v_i(X_j\setminus\{g\})$.

**Next.** For nonnegative additive valuations, try removing the item in $X_j$ most valuable to $i$. If that fails, no other single removal can help, so this pair disproves EF1.

### Model answer · Verifying EF1 with valuation inequalities

Yes, this allocation is EF1. Use the first player's values for each of the three envy pairs.

| Player who envies | Item left out for the check | Other bundle left vs. own bundle |
|---|---|---|
| Bob | Alice's apple | $5+3=8\le10$ |
| Carol | Alice's apple | $4+1=5\le7$ |
| Carol | Bob's banana | $3\le7$ |

Leaving out one item removes envy in all three pairs. There is no other envy. Before the check, Bob still envies Alice because his 10 is below 15, so the allocation is not fully envy-free.
