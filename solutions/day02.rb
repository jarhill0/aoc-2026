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

  def solve2; end

  private

  def distance(from, to)
    d = (((to % COLORS.length) - (from % COLORS.length) + COLORS.length) % COLORS.length)
    d.zero? ? COLORS.length : d
  end

  def program
    INP.content.chars.map { |c| COLORS.index(c) }
  end
end

Day02.new.execute
