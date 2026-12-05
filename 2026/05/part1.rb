buttons = gets.chomp.split(" ")
              .map { |button| button[1...-1] }

nums = Set.new

# @type [String] value
# @type [Integer] depth
define_method(:recurse) do |value, depth|
  value_i = value.to_i
  nums.add(value_i)
  return if depth >= 3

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
    recurse(new_value, depth + 1)
  end
end

recurse("0", 0)
puts nums.sum
