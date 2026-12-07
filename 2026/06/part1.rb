# @type [Hash{String => Set<String>}]
adj_list = Hash.new { |h, k| h[k] = Set.new }

gets(nil)
  .chomp
  .split("\n")
  .each do |line|
  node, connections = line.split("-")
  connections
    .split(",")
    .each do |connection|
    adj_list[node] << connection
    adj_list[connection] << node
  end
end

# find the corners: nodes with only two connections
corners = []
adj_list.each { |k, v| corners << k if v.size == 2 }

# BFS the whole grid from each corner

# @type [String] start_node
# @type [Hash{String => Integer}] dist
define_method(:bfs) do |start_node, dist|
  q = [start_node]
  dist[start_node] = 0
  until q.empty?
    node = q.shift
    raise "#{node} not in adj_list" unless adj_list.include?(node)

    # @type [Set<String>]
    neighbors = adj_list[node]
    neighbors.each do |neighbor|
      next if dist.include?(neighbor)
      dist[neighbor] = dist[node] + 1
      q << neighbor
    end
  end
end

dists_from_corners = {}
corners.each do |corner|
  dists_from_corners[corner] = {}
  bfs(corner, dists_from_corners[corner])
end

# the center is the node that's equally distant from all corners
adj_list.each_key do |node|
  reference = dists_from_corners[corners[0]][node]
  if dists_from_corners.each_value.all? { |dist| dist[node] == reference }
    puts node
    exit
  end
end

raise "Failed to find an answer"
