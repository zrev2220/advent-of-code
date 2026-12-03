input = gets(nil)

grids = input
  .split("\n\n")
  .map { |grid| grid.split("\n") }

grids.each do |grid|
  w = grid[0].length
  h = grid.length

  define_method(:check_squares) do |i, j|
    max_d = [
      h - i,
      w - j,
    ].min
    ans = 0
    (1...max_d).each do |d|
      di = i + d
      dj = j + d
      if grid[di][dj] == "#" &&
         grid[i][dj] == "#" &&
         grid[di][j] == "#"
        ans += 1
      end
    end

    return ans
  end

  ans = 0
  (0...h - 1).each do |i|
    (0...w - 1).each do |j|
      ans += check_squares(i, j) if grid[i][j] == "#"
    end
  end
  puts(ans)
end
