require "io/console"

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
W_RANGE = (0...W)
H_RANGE = (0...H)

TRAVERSABLE_CELLS = W * H - grid.sum { |row| row.chars.sum { |c| c == "#" ? 1 : 0 } }

define_method(:in_bounds?) do |i, j|
  H_RANGE.include?(i) and W_RANGE.include?(j)
end

offsets = [
  [-1, 0], # up
  [0, 1], # right
  [1, 0], # down
  [0, -1], # left
]

UP = 0b0001
RIGHT = 0b0010
DOWN = 0b0100
LEFT = 0b1000

def opposite(x) = ((x << 2) | (x >> 2)) & 0b1111

outs_by_trace = {
  "|" => UP | DOWN,
  "-" => LEFT | RIGHT,
  "F" => RIGHT | DOWN,
  "7" => LEFT | DOWN,
  "L" => RIGHT | UP,
  "J" => LEFT | UP,
}

define_method(:can_connect) do |grid, i, j, off_i, allow_dot|
  return false unless in_bounds?(i, j)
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

define_method(:get_connection) do |grid, i, j, allow_dot|
  connections = 0
  offsets.each_with_index do |(di, dj), off_i|
    i2 = i + di
    j2 = j + dj
    connections |= 1 << off_i if can_connect(grid, i2, j2, off_i, allow_dot)
  end
  result = outs_by_trace.find { |k, v| v == connections }
  return result[0] unless result == nil

  grid.each { |row| $stderr.puts row }
  raise "No connection found at #{i},#{j}"
end

define_method(:fill_q) do |grid|
  q = []
  H_RANGE.each do |i| W_RANGE.each do |j| [false, true].each do |allow_dot|
    # find cells with only two connection options
    next unless grid[i][j] == "."
    options = 0
    offsets.each_with_index do |(di, dj), off_i|
      i2 = i + di
      j2 = j + dj
      options += 1 if can_connect(grid, i2, j2, off_i, allow_dot)
    end
    q << [i, j, allow_dot] if options == 2
  end   end   end
  return q
end

define_method(:deduce_traces) do |grid|
  q = fill_q(grid)
  until q.empty?
    q.each { |(i, j, allow_dot)| grid[i][j] = get_connection(grid, i, j, allow_dot) }
    q = fill_q(grid)
  end
end

deduce_traces(grid)

define_method(:check_grid) do |grid|
  # check the grid for a hamiltonian cycle
  # puts "-- check_grid --" # TODO
  # grid.each { |row| puts row } # TODO
  visited = Set.new
  H_RANGE.each do |test_i| W_RANGE.each do |test_j|
    test_coords = [test_i, test_j]
    cell = grid[test_i][test_j]
    next unless trace_costs.include?(cell) && !visited.include?(test_coords)
    # dfs from here looking for cycles
    stack = [test_coords]
    until stack.empty?
      coords = stack.pop
      i, j = coords
      visited << coords
      neighbors = []
      offsets.each_with_index do |(di, dj), off_i|
        neighbor = [i + di, j + dj]
        neighbors << neighbor if can_connect(grid, neighbor[0], neighbor[1], off_i, false)
      end
      next_neighbors = neighbors.filter { |n| !visited.include?(n) }
      if next_neighbors.length == 0 && neighbors.length >= 2
        # all neighbors visited and we have more than one
        # unless we've visited the whole grid, this cycle is too small
        # puts "check_grid terminating: #{coords.to_s}, #{visited.size}" # TODO
        # puts visited.to_s # TODO
        return visited.size == TRAVERSABLE_CELLS ? :success : :failure
      end
      stack.push(*next_neighbors)
    end
  end   end
  return :unsure
end

loop do
  puts "-----"
  grid.each { |row| puts row }
  check = check_grid(grid)
  break if check == :success
  raise "check_grid returned :failure" if check == :failure

  restart = false

  H_RANGE.each do |i| W_RANGE.each do |j|
    break if restart
    cell = grid[i][j]
    next unless cell == "."

    # get options for this cell
    options = outs_by_trace.filter_map do |trace, outs|
      compatible_in_all_dirs = offsets.each_with_index.all? do |(di, dj), off_i|
        direction_bit = 1 << off_i
        i2 = i + di
        j2 = j + dj
        neighbor = in_bounds?(i2, j2) ? grid[i2][j2] : nil

        can_connect_to_neighbor = neighbor != nil && neighbor != "#" && (outs_by_trace[neighbor] & opposite(direction_bit)) != 0
        trace_exits_this_direction = outs & direction_bit != 0
        neighbor == "." || trace_exits_this_direction == can_connect_to_neighbor
      end
      compatible_in_all_dirs ? trace : nil
    end

    puts "#{i},#{j}: #{cell}: options=#{options}"

    # assert there isn't exactly one option (deduction should handle such cases)
    if options.length == 1
      $stderr.puts "Unexpected: Exactly 1 option for #{i},#{j}: #{options.to_s}"
      grid.each { |row| $stderr.puts row }
      exit 1
    end

    # if two options, try both, deduce for each, look for loops, keep the one with no premature loops
    if options.length == 2
      grid_a, grid_b = options.map do |option|
        grid_copy = Marshal.load(Marshal.dump(grid))
        grid_copy[i][j] = option
        deduce_traces(grid_copy)
        grid_copy
      end
      check_a = check_grid(grid_a)
      check_b = check_grid(grid_b)
      if (check_a == :failure || check_b == :failure) && check_a != check_b
        restart = true
        if check_a == :failure
          grid = grid_b
        elsif check_b == :failure
          grid = grid_a
        end
      end
    end
  end   end
end

# sanity check
# TODO I don't think we need this
if check_grid(grid) != :success
  $stderr.puts "Grid is not valid!"
  grid.each { |row| $stderr.puts row }
  exit 1
end

# score the grid
score = 0
H_RANGE.each do |i| W_RANGE.each do |j|
  cell = grid[i][j]
  next unless trace_costs.include?(cell)
  position_factor = i + 1 + j * 1000
  score += trace_costs[cell] * position_factor
end end
puts score

# TODO
# the dfs strat takes *way too long*
# New Plan:
# - Look over the whole grid for cells with only two options
# - Try both, deduce the rest of the grid, check for premature cycles, narrow down to one option
# - Repeat till the grid is full?
