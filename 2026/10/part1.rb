grid = []
bot_locations = []

offsets = [
  [-1, 0],
  [0, 1],
  [1, 0],
  [0, -1],
]

ans = 1

loop do
  line = gets&.chomp

  if line != "" && line != nil
    grid << line
    line.each_char.with_index.filter { |(c, i)| c == "@" }
        .each { |(c, j)| bot_locations << [grid.length - 1, j] }
  else
    # solve this grid
    h = grid.length
    w = grid[0].length
    define_method(:in_bounds) { |i, j| (0...h).include?(i) && (0...w).include?(j) }

    define_method(:bfs) do |start_coords|
      q = [start_coords]
      dist = { start_coords => 0 }
      until q.empty?
        i, j = q.shift
        offsets.each do |(di, dj)|
          i2 = i + di
          j2 = j + dj
          if in_bounds(i2, j2) && %w[. S].include?(grid[i2][j2]) && !dist.include?([i2, j2])
            dist[[i2, j2]] = dist[[i, j]] + 1
            return dist[[i2, j2]] if grid[i2][j2] == "S"
            q << [i2, j2]
          end
        end
      end
    end

    ans *= bot_locations.sum { |bot_coords| bfs(bot_coords) }

    # reset for the next one
    break if line == nil
    grid = []
    bot_locations = []
  end
end

puts ans
