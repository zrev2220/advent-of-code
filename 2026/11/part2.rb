program = File.read("input.txt")

define_method(:run_program) do |initial_acc|
  acc = initial_acc
  eval(program)
  return acc
end

define_method(:test) { |acc| puts "#{acc},#{run_program(acc)}" }

if !true
  loop do
    print "Input acc value: "
    x = gets&.chomp
    exit if x == nil
    puts run_program(eval(x))
  end
else

  # i = -461903
  # loop do
  #   puts "#{i},#{run_program(i)}"
  #   i -= 1
  # end

  hi = -179889138469512
  lo = -214194435049094
  test(lo)
  test(hi)
  puts
  ans = (lo...hi).bsearch do |i|
    test(i)
    result = run_program(i)
    result == 2026
  end
  puts
  [ans + 1, ans, ans - 1].each { |i| test(i) }

  # boundaries I've found
  # in: 4176719146
  # out: 4176719145
  # out: -179889138469512
  # in: -179889138469511
  # out: -214194435049094
  # in: -214194435049093
end

# TODO
# - 2026s seem to come in chunks, but there's multiple
# - just binary search over and over to find the chunks in a gigantic range?
# - might be helpful if I configure my program to use argv to enter interactive mode or not
