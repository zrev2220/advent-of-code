seed = gets.chomp.split(": ")[-1]
start = gets.chomp.split(": ")[-1].to_i
len = gets.chomp.split(": ")[-1].to_i

OFFSET = 100_000_000_000_000
start += OFFSET

define_method(:recurse) do |i|
  return seed[i] if i < seed.length

  # let i be the length of the string at step n (minus 1 'cuz 0-based)
  # i = seed.length + (n(n+1))/2
  # solve for n to get this formula:
  step_float = -0.5 + Math.sqrt(0.25 - 2 * (seed.length - (i + 1)))
  step = step_float.ceil
  step_i = (((step_float % 1) * step).floor + step - 1) % step
  step_i_reversed = step - step_i - 1
  global_i = step - 1 + step_i_reversed
  return recurse(global_i)
end

ans = ((start - 1)...(start - 1 + len)).map { |i| recurse(i) }.join
puts ans
