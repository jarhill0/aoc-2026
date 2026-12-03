# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'
require 'set'

class Day03 < Solution
  # hmm, feeling like this iterative check-membership flow will fly for part one but not part 2
  # as an alternative, I could have two hashes with keys being row/col indices and values being arrays of the other…
  def solve
    trees.map { |pt| count_squares_at(pt) }.sum
  end

  def solve2
    trees.map { |pt| count_rotated_squares_at(pt) }.sum
  end

  private

  def trees
    @trees ||= Set.new.tap do |s|
      INP.lines.each_with_index do |l, y|
        l.chars.each_with_index do |c, x|
          s.add([x, y]) if c == '#'
        end
      end
    end
  end

  def max_x
    @max_x ||= trees.map(&:first).max
  end

  def max_y
    @max_y ||= trees.map(&:last).max
  end

  def count_squares_at(point)
    x, y = point
    (1..[max_x - x, max_y - y].min).sum do |w|
      x_r = x + w
      y_r = y + w
      if trees.include?([x_r, y]) && trees.include?([x, y_r]) && trees.include?([x_r, y_r])
        1
      else
        0
      end
    end
  end

  def count_rotated_squares_at(point)
    x, y = point
    (0..(max_x - x)).sum do |w|
      (1..(max_y - y)).sum do |h|
        p2 = [x + w, y + h]
        p3 = [x - h, y + w]
        p4 = [x + w - h, y + w + h]
        if trees.include?(p2) && trees.include?(p3) && trees.include?(p4)
          1
        else
          0
        end
      end
    end
  end
end

Day03.new.execute
