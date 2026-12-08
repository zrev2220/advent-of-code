seed = gets.chomp.split(": ")[-1]
start = gets.chomp.split(": ")[-1].to_i
len = gets.chomp.split(": ")[-1].to_i

step = 1
while seed.length < start + len
  addition = seed[step - 1, step].reverse
  seed += addition
  step += 1
end
puts seed[start - 1, len]
