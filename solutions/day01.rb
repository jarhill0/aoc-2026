# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'
require 'set'

class Day01 < Solution
  def solve
    count(INP.lines).map { |id, ct| [ct, id] }.sort.reverse.take(3).reduce(1) { |acc, elem| acc * elem[1].to_i }
  end

  def solve2
    count(INP.lines).map { |id, ct| [ct, id] }.sort.take(3).reduce(1) { |acc, elem| acc * elem[1].to_i }
  end

  private

  def count(lines)
    counter = {}
    lines.each do |id|
      counter[id] ||= 0
      counter[id] += 1
    end
    counter
  end
end

Day01.new.execute
