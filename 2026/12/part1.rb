data = {}

loop do
  room_id = gets.chomp.match(/Room "([0-9A-Za-z]+)":/)[1]

  gets
  recursive_grid = [gets.chomp]
  (recursive_grid[0].length - 1).times { recursive_grid << gets.chomp }

  gets
  mundane_grid = [gets.chomp]
  (mundane_grid[0].length - 1).times { mundane_grid << gets.chomp }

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
memo = {} # TODO init to the full table size
sides = [
  :left,
  :top,
  :right,
  :bottom,
]
dirs = [
  [0, 1],
  [1, 0],
  [0, -1],
  [-1, 0],
]

def get_mundane_side_coords(side)
  case side
  when :left then [H / 2, 0]
  when :top then [0, W / 2]
  when :right then [H / 2, W - 1]
  when :bottom then [H - 1, W / 2]
  else raise "Unsupported side #{side}"
  end
end

define_method(:dp) do |layer|
  if layer == 0
    # for each room, bfs the mundane grid normally for each from-to side pair
    data.each do |room_id, grids|
      grid = grids[:mundane]
      (0...sides.length - 1).each do |side_a_idx| (side_a_idx + 1...sides.length).each do |side_b_idx|
        side_a = sides[side_a_idx]
        side_b = sides[side_b_idx]
        start = get_mundane_side_coords(side_a)
        goal = get_mundane_side_coords(side_b)
        dist = { start => 0 }
        q = [start]
        until q.empty?
          i, j = q.shift
          new_dist = dist[[i, j]] + 1
          dirs.each do |di, dj|
            neighbor = [i + di, j + dj]
            if in_bounds(neighbor) && grid[neighbor[0]][neighbor[1]] == "." && (dist[neighbor] == nil || new_dist < dist[neighbor])
              dist[neighbor] = new_dist
              break if neighbor == goal
              q << neighbor
            end
          end
        end
        puts "Room #{room_id}: Shortest path from #{side_a} to #{side_b}: #{dist[goal] || "_"}"
      end       end
      # TODO write to `dp`
    end
  else raise "dp on layer #{layer} not supported"   end
end

(0..MAX_RECURSION).each do |i|
  if i == 0
    # mundane mode
    # TODO
  end
end

dp(0)
