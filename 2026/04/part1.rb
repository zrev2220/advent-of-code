# @param [String] line
# @param [String] prefix
# @param [Integer] maxlen
# @return [Boolean]
def explore_prefix(line, prefix, maxlen)
  # prefix built, test it
  return check_prefix(line, prefix) if prefix.length >= maxlen

  # build prefix(es)
  next_c = line[prefix.length]
  (next_c == "?") ?
    get_available_chars(line).any? { |c| explore_prefix(line, prefix + c, maxlen) } :
    explore_prefix(line, prefix + next_c, maxlen)
end

# @param [String] line
# @param [String] prefix
def check_prefix(line, prefix)
  expanded_prefix = prefix * (line.length.ceildiv(prefix.length))
  line.each_char.with_index.all? { |c, i| c == expanded_prefix[i] || c == "?" }
end

_get_available_chars_cache = {}

define_method(:get_available_chars) do |line|
  cache_hit = _get_available_chars_cache[line]
  return cache_hit if cache_hit != nil

  result = Set.new(line.chars.select { |c| c != "?" })
  result.add("a") if result.empty?
  _get_available_chars_cache[line] = result
  return result
end

# -----------

ans = 0
loop do
  line = gets&.chomp
  break if line == nil

  valid = false
  (1..line.length).each do |len|
    if explore_prefix(line, "", len)
      ans += len
      valid = true
      break
    end
  end

  raise "Failed to find answer for #{line}" unless valid
end
puts ans
