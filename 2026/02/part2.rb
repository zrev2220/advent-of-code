instruction = gets.chomp
cycle = "roygbv"
indices = cycle.chars.map.with_index { |c, i| [c, i] }
  .to_h
indices_for_sort = cycle.chars
                        .rotate(1)
                        .map.with_index { |c, i| [c, i] }
  .to_h

sorted_instruction = instruction.chars
  .sort { |a, b| indices_for_sort[b] <=> indices_for_sort[a] }

dist = 0
pos = 0
sorted_instruction.each do |c|
  next_pos = indices[c]
  dist += (next_pos + (next_pos <= pos ? cycle.length : 0)) - pos

  pos = next_pos
end

puts dist
