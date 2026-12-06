# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'

class Day06 < Solution
  def solve
    grid = {}
    seen = Set.new
    origin = connections.find { |_, conns| conns.length == 2 }.first
    grid[[0, 0]] = origin
    seen.add(origin)

    # Perimeter
    light = connections[origin].first
    loc = [1, 0]
    dir = [1, 0].freeze
    loop do
      seen.add(light)
      grid[loc.freeze] = light

      light = connections[light].reject { seen.include?(it) }.filter { connections[it].length < 4 }.first
      break if light.nil? # reached origin

      loc = [loc.first + dir.first, loc.last + dir.last]
      if connections[light].length == 2
        # [1, 0] -> [0, 1] -> [-1, 0] -> [0, -1]
        dir = [-dir.last, dir.first].freeze
      end
    end

    # Interior
    max_point_coord = grid.keys.map(&:last).max
    (1...max_point_coord).each do |y|
      (1...max_point_coord).each do |x|
        above = grid[[x, y - 1]]
        me = connections[above].reject { seen.include?(it) }.first
        grid[[x, y].freeze] = me
        seen.add(me)
      end
    end

    grid[[max_point_coord / 2, max_point_coord / 2]]
  end

  def solve2; end

  private

  def connections
    @connections ||= begin
      conns = {}
      INP.lines.each do |line|
        light, others = line.split('-')
        light = light.to_i
        others = others.split(',').map(&:to_i)
        conns[light] ||= Set.new
        conns[light].merge(others)
        others.each do |other|
          conns[other] ||= Set.new
          conns[other].add(light)
        end
      end
      conns.each_value(&:freeze)
      conns.freeze
    end
  end
end

Day06.new.execute
