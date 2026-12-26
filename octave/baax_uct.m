function tree = baax_uct(n_actions, horizon, reward_fn, n_play, c)
% BAAX_UCT Standalone struct-based UCT / UCB1 tree search ported from src/design/@Baax/Baax.m.
%
% Avoids Entity, dynamicprops, events, and Workbar dependencies.
%
% Syntax
%   tree = baax_uct(n_actions, horizon, reward_fn, n_play, c)
%
% Inputs
%   n_actions : number of candidate experiments per step
%   horizon   : maximum sequence length (budget / min cost)
%   reward_fn : @(exp_seq) returning scalar reward for a sequence of action indices
%   n_play    : number of UCT rollouts
%   c         : UCB1 exploration constant (default 0.5, matching Baax.m)
%
% Output
%   tree : struct containing nodes, parents, nround, nvisit, score, best_sequence

if nargin < 5 || isempty(c)
  c = 0.5;
end

tree = struct();
tree.n_actions = n_actions;
tree.horizon = horizon;
tree.c = c;
tree.nodes = 0;       % root id marker
tree.parents = 0;     % parent index of each node
tree.nround = 0;
tree.nvisit = zeros(n_actions, 1);
tree.score = zeros(n_actions, 1);
tree.last_action = zeros(1, 1);

for iplay = 1:n_play
  selected_nodes = zeros(1, horizon);
  exp_seq = zeros(1, horizon);

  selected_nodes(1) = 1;
  [tree, exp_seq(1)] = ucb_decision(tree, 1);

  for k = 2:horizon
    [tree, nk] = ensure_node(tree, exp_seq(1:(k - 1)));
    selected_nodes(k) = nk;
    [tree, exp_seq(k)] = ucb_decision(tree, nk);
  end

  payoff = reward_fn(exp_seq);
  for k = 1:horizon
    nd = selected_nodes(k);
    a = tree.last_action(nd);
    tree.nvisit(a, nd) = tree.nvisit(a, nd) + 1;
    tree.score(a, nd) = tree.score(a, nd) + payoff;
    tree.nround(nd) = tree.nround(nd) + 1;
  end
end

% Extract greedy sequence by visit count (matches Baax.choose)
best_seq = zeros(1, horizon);
nd = 1;
for k = 1:horizon
  visits = tree.nvisit(:, nd);
  m = max(visits);
  I = find(visits == m);
  a = I(1 + floor(numel(I) * rand()));
  best_seq(k) = a;
  if k < horizon
    child = find_node(tree, best_seq(1:k));
    if isempty(child)
      break;
    end
    nd = child;
  end
end
tree.best_sequence = best_seq;

end

function [tree, action] = ucb_decision(tree, node)
unvisited = find(tree.nvisit(:, node) == 0, 1);
if ~isempty(unvisited)
  action = unvisited;
else
  mean_r = tree.score(:, node) ./ tree.nvisit(:, node);
  ucb = mean_r + sqrt(tree.c * log(tree.nround(node)) ./ tree.nvisit(:, node));
  m = max(ucb);
  I = find(ucb == m);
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
