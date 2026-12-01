ids = Hash.new(0)

loop do
  id = gets&.chomp&.to_i
  if id == nil
    break
  end
  ids[id] += 1
end

output = ids.each.sort { |a, b| a[1] <=> b[1] }
puts output.map { |item| item[0] }
           .slice(0..2)
           .reduce(1) { |acc, item| acc * item }
