trace_costs = {
  "|" => 2,
  "-" => 3,
  "F" => 5,
  "7" => 7,
  "L" => 11,
  "J" => 13,
}

grid = gets(nil)
  .chomp
  .split("\n")
W = grid[0].length
H = grid.length

define_method(:in_bounds?) do |i, j|
  (0...H).include?(i) and (0...W).include?(j)
end

offsets = [
  [-1, 0], # up
  [0, 1], # right
  [1, 0], # down
  [0, -1], # left
]

define_method(:can_connect) do |i, j, off_i, allow_dot|
  cell = grid[i][j]
  return true if allow_dot && cell == "."
  case off_i
  when 0 # up
    %w[F 7 |].include?(cell)
  when 1 # right
    %w[J 7 -].include?(cell)
  when 2 # down
    %w[J L |].include?(cell)
  when 3 # left
    %w[L F -].include?(cell)
  else
    raise "Unsupported off_i: #{off_i}"
  end
end

define_method(:get_connection) do |i, j, allow_dot|
  connections = [false] * 4
  offsets.each_with_index do |(di, dj), off_i|
    i2 = i + di
    j2 = j + dj
    connections[off_i] = in_bounds?(i2, j2) && can_connect(i2, j2, off_i, allow_dot)
  end
  return "|" if connections[0] && connections[2]
  return "-" if connections[1] && connections[3]
  return "F" if connections[1] && connections[2]
  return "7" if connections[2] && connections[3]
  return "L" if connections[0] && connections[1]
  return "J" if connections[0] && connections[3]
  grid.each { |row| $stderr.puts row }
  raise "No connection found at #{i},#{j}"
end

define_method(:fill_q) do
  q = []
  (0...H).each do |i| (0...W).each do |j| [false, true].each do |allow_dot|
    # find cells with only two connection options
    next unless grid[i][j] == "."
    options = 0
    offsets.each_with_index do |(di, dj), off_i|
      i2 = i + di
      j2 = j + dj
      options += 1 if in_bounds?(i2, j2) && can_connect(i2, j2, off_i, allow_dot)
    end
    q << [i, j, allow_dot] if options == 2
  end   end   end
  return q
end

q = fill_q
until q.empty?
  q.each { |(i, j, allow_dot)| grid[i][j] = get_connection(i, j, allow_dot) }
  q = fill_q
end

# score the grid
score = 0
(0...H).each do |i| (0...W).each do |j|
  cell = grid[i][j]
  next unless trace_costs.include?(cell)
  position_factor = i + 1 + j * 1000
  score += trace_costs[cell] * position_factor
end end
puts score
