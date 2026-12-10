require "algorithms"
include Containers

grids = []
grid = []
bot_locations = []
shelter_locations = []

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
    line.each_char.with_index do |c, j|
      bot_locations << [grid.length - 1, j] if c == "@"
      shelter_locations << [grid.length - 1, j] if c == "S"
    end
  else
    # grid is complete
    grids << {
      grid: grid,
      bot_locations: bot_locations,
      shelter_locations: shelter_locations,
    }
    grid = []
    bot_locations = []
    shelter_locations = []
    break if line == nil
  end
end

# solve grids
grids.each do |grid_data|
  grid = grid_data[:grid]
  bot_locations = grid_data[:bot_locations]
  shelter_locations = grid_data[:shelter_locations]

  h = grid.length
  w = grid[0].length
  puts "solving grid #{w}x#{h}"
  define_method(:in_bounds) { |i, j| (0...h).include?(i) && (0...w).include?(j) }

  bfs_dist = {}
  define_method(:bfs) do |start_coords|
    bot = nil
    q = [start_coords]
    dist = { start_coords => 0 }
    until q.empty?
      i, j = q.shift
      offsets.each do |(di, dj)|
        i2 = i + di
        j2 = j + dj
        if in_bounds(i2, j2) && %w[. @].include?(grid[i2][j2]) && !dist.include?([i2, j2])
          dist[[i2, j2]] = dist[[i, j]] + 1
          bot = [i2, j2] if grid[i2][j2] == "@" # we found the bot this S corresponds to
          q << [i2, j2]
        end
      end
    end
    raise "Could not find a bot for #{start_coords.to_s}" if bot == nil
    bfs_dist[bot] = dist
  end

  define_method(:heuristic) do |state|
    state.each_with_index.reduce(0) { |acc, (coords, bot_idx)| [acc, bfs_dist[bot_locations[bot_idx]][coords]].max }
  end

  define_method(:a_star) do |start_state|
    # https://en.wikipedia.org/wiki/A*_search_algorithm#Pseudocode
    g_score = Hash.new { |h, k| h[k] = 1_000_000_000 }
    g_score[start_state] = 0
    f_score = Hash.new { |h, k| h[k] = 1_000_000_000 }
    f_score[start_state] = heuristic(start_state)

    heap = Heap.new { |a, b| (f_score[a] <=> f_score[b]) == -1 }
    heap << start_state

    until heap.empty?
      state = heap.pop
      # if all bots are at S, we're done
      if state.all? { |(i, j)| grid[i][j] == "S" }
        return g_score[state]
      end

      offsets.each do |(di, dj)|
        # move all coords in state
        new_state = state.map do |(i, j)|
          i2 = i + di
          j2 = j + dj
          if in_bounds(i2, j2) && %w[. @ S].include?(grid[i2][j2])
            [i2, j2]
          else
            [i, j]
          end
        end
        new_g_score = g_score[state] + 1
        if new_g_score < g_score[new_state]
          g_score[new_state] = new_g_score
          f_score[new_state] = new_g_score + heuristic(new_state)
          heap << new_state unless heap.has_key?(new_state)
        end
      end
    end
    raise "A* didn't return a result"
  end

  # run BFS from all 'S's to get each bot's distance from its shelter
  # to use as the heuristic for A*
  shelter_locations.each { |shelter| bfs(shelter) }

  # grid analysis
  if true
    states = bfs_dist.each_value.reduce(1) { |acc, dist| acc * dist.size }
    puts "Possible states: #{"%.2e" % states}"
  end

  # now run A* to get the actual answer
  result = a_star(bot_locations)
  puts("result: #{result}")
  ans *= result
end

puts "--------"
puts ans
