program = File.read("input.txt").split("\n").reverse

class Range
  def add(delta) = ((self.begin + delta)..(self.end + delta))
  def subtract_from(delta) = ((delta - self.end)..(delta - self.begin))
end

# @param [Array<Range>] ranges
def merge_ranges(ranges)
  return [] if ranges.empty?
  sorted_ranges = ranges.sort { |a, b| a.begin <=> b.begin }
  merged = [sorted_ranges[0]]
  sorted_ranges[1..-1].each do |range|
    last_end = merged[-1].end
    # assume we're working with integers, so merge 1..1+2..2 into 1..2
    if range.begin <= last_end + 1
      merged[-1] = (merged[-1].begin..[last_end, range.end].max)
    else
      merged << range
    end
  end

  merged
end

def handle_operation(ranges, op_s)
  case op_s
  in /\Aacc \+ (-?\d+)\z/
    operand = $1.to_i
    ranges.map { |r| r.add(-operand) }
  in /\A(-?\d+) - acc\z/
    operand = $1.to_i
    ranges.map { |r| r.subtract_from(operand) }
  else
    raise "how did we get here"
  end
end

def flip_sign(sign)
  case sign
  when "<" then ">="
  when ">" then "<="
  else
    raise "how did we get here"
  end
end

def enforce_condition(ranges, sign, operand)
  ranges
    .map do |range|
    min = range.begin
    max = range.end
    case sign
    when "<"
      max = operand - 1
    when ">"
      min = operand + 1
    when "<="
      max = operand
    when ">="
      min = operand
    else
      raise "how did we get here"
    end
    ([range.begin, min].max)..([range.end, max].min)
  end
    .filter { |range| range.size > 0 }
end

define_method(:process) do |ranges, instruction|
  operation, condition = instruction.scan(/\Aacc = (.+?)( if .+)?\z/)[0]
  return handle_operation(ranges, operation) if condition == nil

  sign, operand_s = condition.scan(/\A if acc ([<>]) (-?\d+)\z/)[0]
  operand = operand_s.to_i

  merge_ranges(
    enforce_condition(handle_operation(ranges, operation), sign, operand) +
      enforce_condition(ranges, flip_sign(sign), operand)
  )
end

ranges = program.reduce([2026..2026]) { |acc, instruction| process(acc, instruction) }
puts ranges.sum { |r| r.size }
