# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'

class Day07 < Solution
  def initialize
    super
    @rule_id = 0
  end

  def solve
    locate('SHOVEL').join(',')
  end

  def solve2
    locate('CFBNGG').join(',')
  end

  private

  def locations
    @locations ||= {}.tap do |locations|
      INP.lines.each do |line|
        add_rule = lambda do |name, rule|
          rule[:id] = new_rule_id
          locations[name] ||= []
          locations[name] << rule.freeze
        end
        words = line.split
        name = words.first
        if line.include?('at')
          add_rule.call(name, { kind: :coords, coords: words.last.split(',').map(&:to_i).freeze })
        elsif line.include?('from')
          delta = words[2].split(',').map(&:to_i).freeze
          add_rule.call(name, { kind: :relative, delta:, basis: words.last })
          add_rule.call(words.last, { kind: :relative, delta: [-delta.first, -delta.last].freeze, basis: name })
        else
          left = words[3]
          right = words[5]

          add_rule.call(name, { kind: :midpoint, locations: [left, right].freeze })
          add_rule.call(left, { kind: :extension, locations: [right, name].freeze })
          add_rule.call(right, { kind: :extension, locations: [left, name].freeze })
        end
      end
    end.freeze
  end

  def new_rule_id
    @rule_id += 1
  end

  # random ideas:
  # - memoization (mentioned)
  # - a "seen" set of rules to catch & prevent these loops
  # - we can invert the "relative" rules to get solid information
  # - should we be tracking multiple rules per location name?

  # no memoization to start… will add when/if needed
  def locate(name, callstack = [])
    p name
    entry = locations[name].find { !callstack.include?(it[:id]) }
    callstack += [entry[:id]]
    case entry[:kind]
    when :coords
      entry[:coords]
    when :relative
      basis = locate(entry[:basis], callstack)
      [basis.first + entry[:delta].first, basis.last + entry[:delta].last].freeze
    when :midpoint
      a, b = entry[:locations].map { locate(it, callstack) }
      [(a.first + b.first) / 2, (a.last + b.last) / 2].freeze
    when :extension
      first, second = entry[:locations].map { locate(it, callstack) }
      [(2 * second.first) - first.first, (2 * second.last) - first.last].freeze
    else
      raise "Unknown entry kind #{entry[:kind]} for #{name}"
    end
  end
end

Day07.new.execute
