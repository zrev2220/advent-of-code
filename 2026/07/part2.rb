info = []
var_columns = {}

define_method(:add_nodes) do |nodes|
  nodes.each { |node| var_columns[node] = var_columns.size unless var_columns.include?(node) }
end

loop do
  line = gets&.chomp
  break if line == nil

  case line
  in /\A(\w+) is at (\d+),(\d+)\z/
    node = $1
    x = $2.to_i
    y = $3.to_i
    info << {
      node: node,
      type: :fixed,
      coords: [x, y],
    }
    add_nodes([node])
  in /\A(\w+) is \+?(-?\d+),\+?(-?\d+) from (\w+)\z/
    node = $1
    dx = $2.to_i
    dy = $3.to_i
    other = $4
    info << {
      node: node,
      type: :offset,
      offset: [dx, dy],
      other: other,
    }
    add_nodes([node, other])
  in /\A(\w+) is between (\w+) and (\w+)\z/
    node, a, b = $~.captures
    info << {
      node: node,
      type: :between,
      a: a,
      b: b,
    }
    add_nodes([node, a, b])
  else
    raise "Unsupported case: #{line}"
  end
end

xmat = []
ymat = []

def new_row = Array.new(var_columns.size + 1, 0)

ANS_I = var_columns.size

info.each do |node_info|
  node = node_info[:node]
  node_i = var_columns[node]
  xrow = new_row
  yrow = new_row

  case node_info[:type]
  when :fixed
    x, y = node_info[:coords]
    xrow[node_i] = 1
    xrow[ANS_I] = x
    yrow[node_i] = 1
    yrow[ANS_I] = y
  when :offset
    other = node_info[:other]
    other_i = var_columns[other]
    dx, dy = node_info[:offset]
    xrow[node_i] = 1
    xrow[other_i] = -1
    xrow[ANS_I] = dx
    yrow[node_i] = 1
    yrow[other_i] = -1
    yrow[ANS_I] = dy
  when :between
    a = node_info[:a]
    ai = var_columns[a]
    b = node_info[:b]
    bi = var_columns[b]
    xrow[ai] = 0.5
    xrow[bi] = 0.5
    xrow[node_i] = -1
    yrow[ai] = 0.5
    yrow[bi] = 0.5
    yrow[node_i] = -1
  else
    raise "Unexpected type #{node_info[:type]}"
  end
end

# TODO gaussian elimination on the matrix

# TODO
# - a lot of nodes don't have *direct* location info
# - info may appear more than once for a given node
