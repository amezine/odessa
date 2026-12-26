function tree = baax_uct_budget(costs, budget, reward_fn, n_play, c, allow_repeat)
% BAAX_UCT_BUDGET Variable-cost budget-aware UCT / UCB1 tree search.
%
% Extends octave/baax_uct.m to support heterogeneous experiment costs
% (e.g., DREAM7 credits: 400 fluorescence, 500/1000 microarray, 1600 gel-shift)
% and optional sampling without replacement.
%
% Syntax
%   tree = baax_uct_budget(costs, budget, reward_fn, n_play, c, allow_repeat)
%
% Inputs
%   costs        : 1 x N_actions vector of positive experiment costs
%   budget       : total available credit budget
%   reward_fn    : @(exp_seq) returning scalar reward for a sequence of action indices
%   n_play       : number of UCT rollouts
%   c            : UCB1 exploration constant (default 0.5, matching Baax.m)
%   allow_repeat : false (default) = each experiment at most once; true = with replacement
%
% Output
%   tree : struct with nodes, parents, nround, nvisit, score, best_sequence, best_cost, best_reward

if nargin < 5 || isempty(c), c = 0.5; end
if nargin < 6 || isempty(allow_repeat), allow_repeat = false; end

costs = costs(:)';
n_actions = numel(costs);

tree = struct();
tree.n_actions = n_actions;
tree.costs = costs;
tree.budget = budget;
tree.c = c;
tree.allow_repeat = allow_repeat;
tree.nodes = 0;
tree.parents = 0;
tree.nround = 0;
tree.nvisit = zeros(n_actions, 1);
tree.score = zeros(n_actions, 1);
tree.last_action = 0;

for iplay = 1:n_play
  selected_nodes = [];
  exp_seq = [];
  spent = 0;
  nd = 1;

  while true
    remaining = budget - spent;
    eligible = find(costs <= remaining);
    if ~allow_repeat && ~isempty(exp_seq)
      eligible = setdiff(eligible, exp_seq);
    end
    if isempty(eligible)
      break;
    end

    [tree, action] = ucb_decision_eligible(tree, nd, eligible);
    selected_nodes(end + 1) = nd;
    exp_seq(end + 1) = action;
    spent = spent + costs(action);

    if (budget - spent) < min(costs)
      break;
    end
    [tree, nd] = ensure_node(tree, exp_seq);
  end

  if isempty(exp_seq)
    continue;
  end

  payoff = reward_fn(exp_seq);
  for k = 1:numel(selected_nodes)
    nidx = selected_nodes(k);
    a = tree.last_action(nidx);
    tree.nvisit(a, nidx) = tree.nvisit(a, nidx) + 1;
    tree.score(a, nidx) = tree.score(a, nidx) + payoff;
    tree.nround(nidx) = tree.nround(nidx) + 1;
  end
end

% Extract best sequence by highest visit count among eligible actions at each depth
best_seq = [];
spent = 0;
nd = 1;
while true
  remaining = budget - spent;
  eligible = find(costs <= remaining);
  if ~allow_repeat && ~isempty(best_seq)
    eligible = setdiff(eligible, best_seq);
  end
  if isempty(eligible)
    break;
  end

  visits = tree.nvisit(eligible, nd);
  if all(visits == 0)
    break;
  end
  m = max(visits);
  I = eligible(visits == m);
  a = I(1 + floor(numel(I) * rand()));
  best_seq(end + 1) = a;
  spent = spent + costs(a);

  child = find_node(tree, best_seq);
  if isempty(child)
    break;
  end
  nd = child;
end

tree.best_sequence = best_seq;
tree.best_cost = spent;
if ~isempty(best_seq)
  tree.best_reward = reward_fn(best_seq);
else
  tree.best_reward = 0;
end

end

function [tree, action] = ucb_decision_eligible(tree, node, eligible)
visits = tree.nvisit(eligible, node);
unvisited = find(visits == 0, 1);
if ~isempty(unvisited)
  action = eligible(unvisited);
else
  mean_r = tree.score(eligible, node) ./ visits;
  ucb = mean_r + sqrt(tree.c * log(max(tree.nround(node), 1)) ./ visits);
  m = max(ucb);
  I = eligible(ucb == m);
  action = I(1 + floor(numel(I) * rand()));
end
tree.last_action(node) = action;
end

function idx = find_node(tree, path)
idx = 1;
for j = 1:numel(path)
  matches = find(tree.nodes == path(j) & tree.parents == idx);
  if isempty(matches)
    idx = [];
    return;
  end
  idx = matches(1);
end
end

function [tree, idx] = ensure_node(tree, path)
idx = 1;
for j = 1:numel(path)
  parent_idx = idx;
  matches = find(tree.nodes == path(j) & tree.parents == parent_idx);
  if isempty(matches)
    tree.nodes(end + 1) = path(j);
    tree.parents(end + 1) = parent_idx;
    idx = numel(tree.nodes);
    tree.nround(1, idx) = 0;
    tree.nvisit(:, idx) = zeros(tree.n_actions, 1);
    tree.score(:, idx) = zeros(tree.n_actions, 1);
    tree.last_action(1, idx) = 0;
  else
    idx = matches(1);
  end
end
end
