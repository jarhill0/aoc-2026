# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'

class Day07 < Solution
  def solve
    locate('SHOVEL').join(',')
  end

  def solve2
    all_locations = build_locations
    puts all_locations.count # currently 390
    all_locations['X'].join(',')
  end

  private

  def locations
    @locations ||= all_rules.to_h.freeze
  end

  def all_rules
    @all_rules ||= INP.lines.map do |line|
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
    end.freeze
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

  def build_locations
    locs = {}
    rules = collapse_equivalencies(all_rules)
    rules.each do |name, entry|
      next unless entry[:kind] == :coords

      locs[name] = entry[:coords].freeze
    end
    applied_anything = true
    while applied_anything
      applied_anything = false

      rules.each do |name, entry|
        next if entry[:kind] == :coords

        if entry[:kind] == :relative
          next if locs.key?(name) && locs.key?(entry[:basis])

          delta = entry[:delta]
          if locs.key?(name)
            locs[entry[:basis]] = [locs[name].first - delta.first, locs[name].last - delta.last].freeze
            applied_anything = true
          end
          if locs.key?(entry[:basis])
            locs[name] = [locs[entry[:basis]].first + delta.first, locs[entry[:basis]].last + delta.last].freeze
            applied_anything = true
          end
        else # midpoint
          left, right = entry[:locations]
          left_loc = locs[left]
          right_loc = locs[right]
          name_loc = locs[name]
          next if left_loc && right_loc && name_loc

          if left_loc && right_loc
            locs[name] = [(left_loc.first + right_loc.first) / 2, (left_loc.last + right_loc.last) / 2].freeze
            applied_anything = true
          end
          if left_loc && name_loc
            locs[right] = [(2 * name_loc.first) - left_loc.first, (2 * name_loc.last) - left_loc.last]
            applied_anything = true
          end
          if right_loc && name_loc
            locs[left] = [(2 * name_loc.first) - right_loc.first, (2 * name_loc.last) - right_loc.last]
            applied_anything = true
          end
        end
      end
    end
    locs
  end

  def collapse_equivalencies(rules)
    while (equivalent_pair = find_equivalent_pair(rules))
      from, to = equivalent_pair
      from, to = to, from if from == 'X'
      puts "Replacing #{from} with #{to}"

      replace_rules(rules, from, to)
    end
    rules
  end

  # (B is between A and C) ^ (D is between A and C) => B = D, symbolically
  # likewise,
  # (B is between A and C) ^ (B is between X and C) => A = X, symbolically
  def find_equivalent_pair(rules)
    rules.each do |name, entry|
      next unless entry[:kind] == :midpoint

      match = rules.find do |n2, e2|
        n2 != name && e2[:kind] == :midpoint && Set.new(entry[:locations]) == Set.new(e2[:locations])
      end

      return [name, match.first] if match

      left, right = entry[:locations]

      left_match = rules.find do |n2, e2|
        n2 == name && e2[:kind] == :midpoint && e2[:locations].include?(right) && !e2[:locations].include?(left)
      end

      return [left, left_match.last[:locations].reject { it == right }.first] if left_match

      right_match = rules.find do |n2, e2|
        n2 == name && e2[:kind] == :midpoint && e2[:locations].include?(left) && !e2[:locations].include?(right)
      end

      return [right, right_match.last[:locations].reject { it == left }.first] if right_match
    end
    nil
  end

  def replace_rules(rules, from, to)
    rules.each_with_index do |pair, i|
      name, entry = pair
      rules[i][0] = to if name == from
      case entry[:kind]
      when :relative
        next unless entry[:basis] == from

        rules[i][1] = entry.merge(basis: to)
      when :midpoint
        a, b = entry[:locations]
        rules[i][1] = entry.merge(locations: [to, b].freeze) if a == from
        rules[i][1] = entry.merge(locations: [a, to].freeze) if b == from
      else # rubocop:disable Style/EmptyElse
        # no-op
      end
    end
  end
end

Day07.new.execute
