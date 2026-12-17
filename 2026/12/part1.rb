require "algorithms"

data = {}

loop do
  room_id = gets.chomp.match(/Room "([0-9A-Za-z]+)":/)[1]

  gets
  recursive_grid = [gets.chomp.chars]
  (recursive_grid[0].length - 1).times { recursive_grid << gets.chomp.chars }

  gets
  mundane_grid = [gets.chomp.chars]
  (mundane_grid[0].length - 1).times { mundane_grid << gets.chomp.chars }

  data[room_id] = {
    recursive: recursive_grid,
    mundane: mundane_grid,
  }

  gets
  line = gets
  break if line == nil
end

W = data.values[0][:mundane][0].length
H = data.values[0][:mundane].length

define_method(:in_bounds) { |coords| (0...H).include?(coords[0]) && (0...W).include?(coords[1]) }

MAX_RECURSION = 8

# memo table params: layer, room_id, start, goal
memo = Hash.new { |h, k|
  h[k] = Hash.new { |h, k|
    h[k] = Hash.new { |h, k| h[k] = Hash.new }
  }
}

dirs = {
  left: [0, -1],
  top: [-1, 0],
  right: [0, 1],
  bottom: [1, 0],
}
opposite_side = {
  left: :right,
  top: :bottom,
  right: :left,
  bottom: :top,
}

def get_mundane_side_coords(side)
  case side
  when :left then [H / 2, 0]
  when :top then [0, W / 2]
  when :right then [H / 2, W - 1]
  when :bottom then [H - 1, W / 2]
  else raise "Unsupported side #{side}"
  end
end

define_method(:dp_mundane_layer) do
  # for each room, bfs the mundane grid normally for each from-to side pair
  data.each do |room_id, grids|
    grid = grids[:mundane]
    dirs.keys[0...-1].each_with_index do |side_a, side_a_idx| dirs.keys[side_a_idx + 1..-1].each do |side_b|
      start = get_mundane_side_coords(side_a)
      goal = get_mundane_side_coords(side_b)
      dist = { start => 0 }
      q = [start]
      until q.empty?
        i, j = q.shift
        new_dist = dist[[i, j]] + 1
        dirs.each_value do |di, dj|
          neighbor = [i + di, j + dj]
          if in_bounds(neighbor) && grid[neighbor[0]][neighbor[1]] == "." && (dist[neighbor] == nil || new_dist < dist[neighbor])
            dist[neighbor] = new_dist
            break if neighbor == goal
            q << neighbor
          end
        end
      end
      # puts "Room #{room_id}: Shortest path from #{side_a} to #{side_b}: #{dist[goal] || "_"}"
      memo[0][room_id][side_a][side_b] = dist[goal]
      memo[0][room_id][side_b][side_a] = dist[goal]
    end     end
  end
end

define_method(:dijkstra) do |q, dist, layer, room_we_are_in|
  until q.empty?
    current_dist, coords = q.pop
    i, j, current_side = coords
    room = data[room_we_are_in][:recursive][i][j]

    next if current_dist > dist[coords] # current_dist is stale

    neighbors = []
    # travel option 1: travel within this room
    dirs.each_key do |new_side|
      travel_dist = memo[layer - 1][room][current_side][new_side]
      next if travel_dist == nil || # cannot travel from current_side to new_side
              new_side == current_side # we are going nowhere
      neighbors << [[i, j, new_side], travel_dist]
    end
    # travel option 2: cross into the next room
    i2 = i + dirs[current_side][0]
    j2 = j + dirs[current_side][1]
    neighbors << [[i2, j2, opposite_side[current_side]], 1] if in_bounds([i2, j2])
    puts neighbors.to_s if layer == 2

    neighbors.each do |neighbor, travel_dist|
      new_dist = current_dist + travel_dist
      if dist[neighbor] == nil || new_dist < dist[neighbor]
        q << [new_dist, neighbor]
        dist[neighbor] = new_dist
      end
    end
  end
end

# fill the memo table
dp_mundane_layer
(1...2).each do |layer|
  data.each_key do |room_id|
    dirs.each_key do |side|
      q = Containers::Heap.new { |a, b| (a[0] <=> b[0]) == -1 }
      start_coords = get_mundane_side_coords(side)
      start_coords_with_side = [start_coords[0], start_coords[1], side]
      q << [0, start_coords_with_side]
      dist = { start_coords_with_side => 0 }
      dijkstra(q, dist, layer, room_id)

      puts "=== #{room_id} / #{layer} / from #{side} ==="
      puts dist.to_s
      dirs.each_key do |other_side|
        next if other_side == side
        other_side_coords = get_mundane_side_coords(other_side)
        memo[layer][room_id][side][other_side] = dist[other_side_coords]
      end
    end
  end
end
# dp_mundane_layer(0) # TODO remove
puts "----------"

# with memo table filled, get shortest path on top layer from left to right side
q = Containers::Heap.new { |a, b| (a[0] <=> b[0]) == -1 }
dist = {}
(0...H).each do |i|
  coords = [i, 0, :left]
  q << [0, coords]
  dist[coords] = 0
end

ROOT_ROOM = "T"
dijkstra(q, dist, 2, ROOT_ROOM)

(0...H).each do |i|
  j = W - 1
  puts "Fastest path to #{i},#{j},:right is #{dist[[i, j, :right]] || "_"}"
end

puts memo[1]["T"][:left][:right]

# TODO
# just running on layer 2 of example, no result
#   nothing has any neighbors??
# my starting location logic may be wrong..
#   it may not be enough to just start with each room in recursive grid
#   may have to start with each room in the *expanded* recursive grid :'-(
# I may need to write a program that expands the grid so I can see what's happening
