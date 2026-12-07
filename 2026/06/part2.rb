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

IS_EXAMPLE = adj_list.size == 9
anchor_coords = IS_EXAMPLE ? {
  "1" => [11, 20],
  "2" => [10, 22],
  "3" => [12, 20],
} :
  {
  "1" => [47, 30],
  "2" => [29, 59],
  "3" => [56, 35],
}
TARGET = if IS_EXAMPLE
    # modify as needed for testing
    "7"
  else
    "2026"
  end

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

# get the distances from the target to each anchor
# then graph the results and find the answer(s) manually:
# https://www.desmos.com/calculator/6lq2gpwwam

# @type [Hash{String => Integer}]
dist = {}
bfs(TARGET, dist)

puts "Locating #{TARGET}"
anchor_coords.each_key { |anchor| puts "Distance to #{anchor}: #{dist[anchor]}" }
