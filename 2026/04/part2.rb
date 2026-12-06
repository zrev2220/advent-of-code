line = gets(nil).gsub(/\n/, "")

# referenced this r/adventofcode post for this O(n^2) solution
# https://www.reddit.com/r/adventofcode/comments/1ye2c7h/2026_day_4_c_an_interesting_efficient_solution/
(1..line.length).each do |len|
  solution = Array.new(len)
  impossible = false
  line.each_char.with_index do |c, i|
    next if c == "?"

    li = i % len
    if solution[li] == nil
      solution[li] = c
    elsif solution[li] != c
      impossible = true
      break
    end
  end
  unless impossible
    puts len
    exit
  end
end
