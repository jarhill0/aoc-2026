# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'
require 'set'

class Day02 < Solution
  COLORS = 'roygbv'

  def solve
    program.reduce(0) do |pos, color|
      pos + distance(pos % COLORS.length, color)
    end
  end

  def solve2
    pos = 0
    colors_available = program_count
    until colors_available.empty?
      furthest_color = colors_available.keys.max_by { |c| distance(pos, c) }
      pos += distance(pos, furthest_color) + (COLORS.length * (colors_available.delete(furthest_color) - 1))
    end
    pos
  end

  private

  def distance(from, to)
    d = (((to % COLORS.length) - (from % COLORS.length) + COLORS.length) % COLORS.length)
    d.zero? ? COLORS.length : d
  end

  def program
    INP.content.chars.map { |c| COLORS.index(c) }
  end

  def program_count
    {}.tap do |count|
      program.each do |c|
        count[c] ||= 0
        count[c] += 1
      end
    end
  end
end

Day02.new.execute
