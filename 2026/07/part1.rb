info = {}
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
  in /\A(\w+) is between (\w+) and (\w+)\z/
    node, a, b = $~.captures
    info[node] = {
      type: :between,
      a: a,
      b: b,
    }
  else
    raise "Unsupported case: #{line}"
  end
end

define_method(:recurse) do |node|
  node_info = info[node]
  case node_info[:type]
  when :fixed
    return node_info[:coords]
  when :offset
    dx, dy = node_info[:offset]
    x, y = recurse(node_info[:other])
    return [x + dx, y + dy]
  when :between
    ax, ay = recurse(node_info[:a])
    bx, by = recurse(node_info[:b])
    return [
             (ax + bx) / 2,
             (ay + by) / 2,
           ]
  else
    raise "Unexpected type #{node_info[:type]}"
  end
end

puts recurse("SHOVEL").map { |x| x.to_i }.join(",")
