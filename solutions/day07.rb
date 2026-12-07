# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'

class Day07 < Solution
  def solve
    locate('SHOVEL').join(',')
  end

  def solve2; end

  private

  def locations
    @locations ||= INP.lines.map do |line|
      words = line.split
      name = words.first
      location =
        if line.include?('at')
          { kind: :coords, coords: words.last.split(',').map(&:to_i).freeze }
        elsif line.include?('from')
          { kind: :relative, delta: words[2].split(',').map(&:to_i).freeze, basis: words.last }
        else
          { kind: :midpoint, locations: [words[3], words[5]].freeze }
        end
      [name, location.freeze]
    end.to_h.freeze
  end

  # no memoization to start… will add when/if needed
  def locate(name)
    entry = locations[name]
    case entry[:kind]
    when :coords
      entry[:coords]
    when :relative
      basis = locate(entry[:basis])
      [basis.first + entry[:delta].first, basis.last + entry[:delta].last].freeze
    when :midpoint
      a, b = entry[:locations].map { locate(it) }
      [(a.first + b.first) / 2, (a.last + b.last) / 2].freeze
    else
      raise "Unknown entry kind #{entry[:kind]}"
    end
  end
end

Day07.new.execute
