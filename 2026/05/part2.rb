buttons = gets.chomp.split(" ")
              .map { |button| button[1...-1] }

nums = {}

# @type [String] value
# @type [Integer] depth
define_method(:recurse) do |value, depth, presses|
  value_i = value.to_i
  return if nums.include?(value_i)
  nums[value_i] = presses

  buttons.each do |button|
    case button
    in /\Abksp\z/
      new_value = value.length == 1 ? "0" : value[0...-1]
    in /\Aoct\z/
      new_value = value_i.to_s(8)
    in /\A(\d)\z/
      op = $1.to_i
      new_value = value == "0" ? "#{op}" : "#{value}#{op}"
    in /\A\*(\d)\z/
      op = $1.to_i
      new_value = (value_i * op).to_s
    in /\A\/(\d)\z/
      op = $1.to_i
      new_value = (value_i / op).to_s
    in /\A(?<a>\d)->(?<b>\d)\z/
      a = $1
      b = $2
      new_value = value.gsub(a, b)
    else
      raise "Unrecognized button [#{button}]"
    end

    return if new_value.length > 4
    recurse(new_value, depth + 1, presses + [button])
  end
end

recurse("0", 0, [])

nums.sort { |a, b| a[0] <=> b[0] }
    .each do |k, v|
  presses_s = v.length == 0 ? "nil" :
    v.map { |press| "[#{press}]" }.join
  puts format("%4d | %s", k, presses_s)
end

puts nums.keys.sum

# TODO output doesn't match expected answer for the example
# mine:     7603140
# correct: 35332647
