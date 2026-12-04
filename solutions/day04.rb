# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'
require 'set'

class Day04 < Solution
  ANY = '?'
  def solve
    INP.lines.map { |line| min_instruction_cost(line) }.sum
  end

  def solve2
    min_instruction_cost(INP.lines.join)
  end

  private

  def min_instruction_cost(line)
    (1..line.length).find do |rpt_len|
      valid_repeat(line, rpt_len)
    end
  end

  def valid_repeat(line, len)
    (0...len).all? do |i|
      chars = Set.new
      while i < line.length
        chars.add(line[i])
        # could validate and short-circuit at this point…
        i += len
      end

      chars.length == 1 || (chars.length == 2 && chars.include?(ANY))
    end
  end
end

Day04.new.execute
