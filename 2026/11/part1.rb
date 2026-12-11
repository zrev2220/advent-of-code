acc = 2026

loop do
  line = gets&.chomp
  break if line == nil

  def handle_if(condition, acc)
    return true if condition == nil
    case condition
    in /\A if acc < (-?\d+)\z/
      return acc < $1.to_i
    in /\A if acc > (-?\d+)\z/
      return acc > $1.to_i
    else
      raise "how did we get here"
    end
  end

  case line
  in /\Aacc = acc \+ (-?\d+)( if.*)?\z/
    acc += $1.to_i if handle_if($2, acc)
  in /\Aacc = (-?\d+) - acc( if.*)?\z/
    acc = $1.to_i - acc if handle_if($2, acc)
  else
    raise "how did we get here"
  end
end

puts acc
