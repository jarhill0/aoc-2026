# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'

class Day06 < Solution
  def solve
    light_grid[[max_point_coord / 2, max_point_coord / 2]]
  end

  def light_grid
    @light_grid ||= begin
      grid = {}
      @light_locations = {}
      origin = connections.find { |_, conns| conns.length == 2 }.first
      grid[[0, 0]] = origin
      @light_locations[origin] = [0, 0].freeze

      # Perimeter
      light = connections[origin].first
      loc = [1, 0]
      dir = [1, 0].freeze
      loop do
        @light_locations[light] = loc.freeze
        grid[loc.freeze] = light

        light = connections[light].reject { @light_locations.key?(it) }.filter { connections[it].length < 4 }.first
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
          me = connections[above].reject { @light_locations.key?(it) }.first
          grid[[x, y].freeze] = me
          @light_locations[me] = [x, y].freeze
        end
      end

      grid
    end
  end

  DESIRED_LOCS = {
    1 => [47, 30].freeze,
    2 => [29, 59].freeze,
    3 => [56, 35].freeze,
  }.freeze
  def solve2
    desired1 = DESIRED_LOCS[1]
    actual1 = light_locations[1]
    translation = [desired1.first - actual1.first, desired1.last - actual1.last].freeze

    translate = lambda do |pt|
      [pt.first + translation.first, pt.last + translation.last]
    end

    # Got so lucky (??) with my input; I only need to translate to match all three locations. No ro
    translate.call(light_locations[2026]).join(',')
  end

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

  def max_point_coord
    @max_point_coord ||= light_grid.keys.map(&:last).max
  end

  attr_reader :light_locations
end

Day06.new.execute
