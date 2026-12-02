instruction = gets.chomp
cycle = "roygbv"
indices = cycle.chars.map.with_index { |c, i| [c, i] }
  .to_h

dist = 0
pos = 0
instruction.chars.each do |c|
  next_pos = indices[c]
  dist += (next_pos + (next_pos <= pos ? cycle.length : 0)) - pos

  pos = next_pos
end

puts dist
