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

# now, recurse down each . and try each option (what could go wrong?)
og_grid = Marshal.load(Marshal.dump(grid))
UP = 0b0001
RIGHT = 0b0010
DOWN = 0b0100
LEFT = 0b1000

def opposite(x) = ((x << 2) | (x >> 2)) & 0b1111

outs_by_trace = {
  "|" => 0b0101,
  "-" => 0b1010,
  "F" => 0b0110,
  "7" => 0b1100,
  "L" => 0b0011,
  "J" => 0b1001,
}
visited = Set.new
step = 1
define_method(:recurse) do |i, j, dir|
  return false unless in_bounds?(i, j) && !visited.include?([i, j])
  cell = grid[i][j]
  # unwind if at '#'
  return false if cell == "#"

  if true
    $stdout.clear_screen
    (0...H).each do |ii|
      (0...W).each do |jj|
        _cell = grid[ii][jj]
        if [i, j] == [ii, jj]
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

  visited << [i, j]
  # if not at '.', proceed clockwise from dir
  if cell != "."
    new_dir = outs_by_trace[cell] ^ opposite(dir)
    new_dir &= -new_dir
    off_i = new_dir.bit_length - 1
    di, dj = offsets[off_i]
    valid = recurse(i + di, j + dj, new_dir)
    visited.delete([i, j]) unless valid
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
    grid[i][j] = k
    new_dir = v ^ opposite(dir)
    new_dir &= -new_dir
    off_i = new_dir.bit_length - 1
    di, dj = offsets[off_i]
    valid = recurse(i + di, j + dj, new_dir)
    any_valid ||= valid
    # if we reach an impossibility, return false and undo our change
    grid[i][j] = cell unless valid
  end
  visited.delete([i, j]) unless any_valid
  return any_valid
end

grid.each { |row| puts row }
puts

# start at first non-'#'
started = false
(0...H).each do |i|
  break if started
  (0...W).each do |j|
    next if grid[i][j] == "#"
    started = true
    recurse(i, j, RIGHT)
    break
  end
end

# grid.each { |row| puts row }

# score the grid
score = 0
(0...H).each do |i| (0...W).each do |j|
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
