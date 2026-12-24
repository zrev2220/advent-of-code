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

define_method(:fill_traces) do |grid|
  q = fill_q(grid)
  until q.empty?
    q.each { |(i, j, allow_dot)| grid[i][j] = get_connection(grid, i, j, allow_dot) }
    q = fill_q(grid)
  end
end

fill_traces(grid)

# now, recurse down each . and try each option (what could go wrong?)
og_grid = Marshal.load(Marshal.dump(grid))

define_method(:check_grid) do |grid|
  # TODO check the grid for a hamiltonian cycle
  grid.each { |row| puts row }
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
        puts "check_grid terminating: #{coords.to_s}, #{visited.size}"
        puts visited.to_s
        return visited.size == W * H ? :success : :failure
      end
      stack.push(*next_neighbors)
    end
  end   end
  return :unsure
end

visited = Set.new
step = 1
define_method(:recurse) do |grid, i, j, dir|
  coords = [i, j]
  return false unless in_bounds?(i, j) && !visited.include?(coords)
  cell = grid[i][j]
  return false if cell == "#"

  # TODO debugging; print the grid
  if true
    $stdout.clear_screen
    H_RANGE.each do |ii|
      W_RANGE.each do |jj|
        _cell = grid[ii][jj]
        if coords == [ii, jj]
          print "\033[31m"
        elsif visited.include?([ii, jj])
          og_grid[ii][jj] == "." ? (print "\033[36m") : (print "\033[34m")
        end
        print "#{_cell}\033[0m"
      end
      puts
    end
    puts "=== #{step} ==="
    step += 1
    sleep 0.01
  end

  visited << coords
  # if not at '.', proceed clockwise from dir
  if cell != "."
    new_dir = outs_by_trace[cell] ^ opposite(dir)
    new_dir &= -new_dir
    off_i = new_dir.bit_length - 1
    di, dj = offsets[off_i]
    valid = recurse(grid, i + di, j + dj, new_dir)
    visited.delete(coords) unless valid
    return valid
  end

  # else at '.', recurse through options
  any_valid = false
  options = outs_by_trace
    .filter do |k, v|
    # does this trace allow coming in from opposite(dir)?
    # e.g. if going UP, trace must be open from DOWN
    next false if v & opposite(dir) == 0
    # does this trace fit with surrounding cells?
    # e.g. can't do 'FL'
    (0...4).all? do |off_i|
      test_dir = 1 << off_i
      # skip the side we're coming from
      next true if opposite(test_dir) == dir
      di, dj = offsets[off_i]
      i2 = i + di
      j2 = j + dj
      i_connect = test_dir & v != 0
      next true if !in_bounds?(i2, j2) || grid[i2][j2] == "." || grid[i2][j2] == "#"
      other_connects = outs_by_trace[grid[i2][j2]] & opposite(test_dir) != 0
      (i_connect && other_connects) || (!i_connect && !other_connects)
    end
  end
  options.each do |k, v|
    grid_copy = Marshal.load(Marshal.dump(grid))
    grid_copy[i][j] = k
    fill_traces(grid_copy)
    check = check_grid(grid_copy)
    return true if check == :success
    return false if check == :failure
    new_dir = v ^ opposite(dir)
    new_dir &= -new_dir
    off_i = new_dir.bit_length - 1
    di, dj = offsets[off_i]
    valid = recurse(grid_copy, i + di, j + dj, new_dir)
    any_valid ||= valid
  end
  visited.delete(coords) unless any_valid
  return any_valid
end

grid.each { |row| puts row }
puts

recurse(grid, 0, 0, RIGHT)

# grid.each { |row| puts row }

# TODO sanity check
raise "Grid is not happy!" if check_grid(grid) != :success
# score the grid
score = 0
H_RANGE.each do |i| W_RANGE.each do |j|
  cell = grid[i][j]
  next unless trace_costs.include?(cell)
  position_factor = i + 1 + j * 1000
  score += trace_costs[cell] * position_factor
end end
puts score

# 1890 '.'s after filling

# TODO
# - I haven't even accounted for completing a cycle
# - or hitting every cell
