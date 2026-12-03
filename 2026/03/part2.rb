input = gets(nil)

grids = input
  .split("\n\n")
  .map { |grid| grid.split("\n") }

grids.each do |grid|
  w = grid[0].length
  h = grid.length

  define_method(:check_squares) do |i, j|
    max_r = [
      h - i,
      w - j,
    ].max
    ans = 0
    # try all manhattan dists `r`
    (1...max_r).each do |r|
      # try all possible rotations
      (1..r).each do |dj|
        di = r - dj.abs

        # check other corners of potential square starting at i,j
        offsets = [
          [0, 0],
          [di, dj],
          [dj, -di],
          [-di, -dj],
        ]

        corners = []
        offsets.each do |offset_i, offset_j|
          prev_i, prev_j = corners[-1] || [i, j]
          newi = prev_i + offset_i
          newj = prev_j + offset_j
          corners << [newi, newj]
        end

        ans += 1 if corners.all? do |i, j|
          (0...w).cover?(i) &&
            (0...h).cover?(j) &&
            grid[i][j] == "#"
        end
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
