info = {}
adj_list = Hash.new { |h, k| h[k] = Set.new }
nodes = Set.new
loop do
  line = gets&.chomp
  break if line == nil

  case line
  in /\A(\w+) is at (\d+),(\d+)\z/
    node = $1
    x = $2.to_i
    y = $3.to_i
    info[node] = {
      type: :fixed,
      coords: [x, y],
    }
    nodes << node
    adj_list[node] << node
  in /\A(\w+) is \+?(-?\d+),\+?(-?\d+) from (\w+)\z/
    node = $1
    dx = $2.to_i
    dy = $3.to_i
    other = $4
    info[node] = {
      type: :offset,
      offset: [dx, dy],
      other: other,
    }
    nodes << node << other
    adj_list[node] << other
  in /\A(\w+) is between (\w+) and (\w+)\z/
    node, a, b = $~.captures
    info[node] = {
      type: :between,
      a: a,
      b: b,
    }
    nodes << node << a << b
    adj_list[node] << a << b
  else
    raise "Unsupported case: #{line}"
  end
end

cache = {}

define_method(:recurse) do |node|
  return cache[node] if cache.include?(node)
  unless info.include?(node)
    cache[node] = nil
    return nil
  end

  ans = nil
  node_info = info[node]
  case node_info[:type]
  when :fixed
    ans = node_info[:coords]
  when :offset
    dx, dy = node_info[:offset]
    coords = recurse(node_info[:other])
    unless coords == nil
      x, y = coords
      ans = [x + dx, y + dy]
    end
  when :between
    a = recurse(node_info[:a])
    b = recurse(node_info[:b])
    unless a == nil or b == nil
      ax, ay = a
      bx, by = b
      ans = [
        (ax + bx) / 2,
        (ay + by) / 2,
      ]
    end
  else
    raise "Unexpected type #{node_info[:type]}"
  end
  cache[node] = ans
  return ans
end

# nodes.each do |node|
#   coords = recurse(node)
#   # puts coords.join(",") unless coords == nil
#   puts "#{node},#{coords == nil ? "nil," : coords.join(",")}"
# end

adj_list.each { |k, v| puts "#{k},#{v.join(",")}" }

# TODO
# - a lot of nodes don't have *direct* location info
# - info may appear more than once for a given node
