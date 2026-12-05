buttons = gets.chomp.split(" ")
              .map { |button| button[1...-1] }

nums = Set.new

stack = ["0"]
until stack.empty?
  value = stack.pop
  value_i = value.to_i
  next if nums.include?(value_i)
  nums.add(value_i)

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

    next if new_value.length > 4
    stack.push(new_value)
  end
end

puts nums.sum
