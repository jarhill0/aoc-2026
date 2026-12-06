# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'

class Day05 < Solution
  def solve
    reachable_in.sum
  end

  def solve2 = reachable_with_screen_limit.sum

  private

  def buttons
    # something is suspicious in my input. the actual operations feel very constrained…
    @buttons ||= INP.content.split.map do |b|
      if b == '[bksp]'
        Backspace.new
      elsif b == '[oct]'
        Octal.new
      elsif b[1] == '*'
        Multiply.new(b[2...-1].to_i)
      elsif b[1] == '/'
        Divide.new(b[2...-1].to_i)
      elsif b.include?('->')
        Translate.new(*b[1...-1].split('->').map(&:to_i))
      else
        Digit.new(b[1...-1].to_i)
      end
    end
  end

  def reachable_in(steps = 3)
    reachable = Set.new([0])
    last_reached = reachable
    steps.times do
      reached = reach_from(last_reached).reject { reachable.include?(it) }
      reachable.merge(reached)
      last_reached = reached
    end
    reachable
  end

  def reachable_with_screen_limit
    reachable = Set.new([0])
    last_reached = reachable
    while last_reached.length.positive?
      reached = reach_from(last_reached).reject { reachable.include?(it) }.reject { it > 9999 }
      reachable.merge(reached)
      last_reached = reached
    end
    reachable
  end

  def reach_from(start)
    Set.new(
      start.flat_map do |v|
        buttons.map { |b| b.apply(v) }
      end,
    )
  end

  class Operation
    def apply(val)
      raise NotImplementedError
    end
  end

  class Backspace < Operation
    def apply(val)
      val / 10
    end
  end

  class Octal < Operation
    def apply(val)
      out = 0
      digit_pos = 1
      while val != 0
        out += (val & 0x7) * digit_pos
        val >>= 3
        digit_pos *= 10
      end
      out
    end
  end

  class Multiply < Operation
    def initialize(multiplicand)
      super()
      @m = multiplicand
    end

    attr_reader :m

    def apply(val)
      val * m
    end
  end

  class Divide < Operation
    def initialize(divisor)
      super()
      @d = divisor
    end

    attr_reader :d

    def apply(val)
      val / d
    end
  end

  class Translate < Operation
    def initialize(from, to)
      super()
      @from = from.to_s
      @to = to.to_s
    end

    attr_reader :from, :to

    def apply(val)
      val.to_s.tr(from, to).to_i
    end
  end

  class Digit < Operation
    def initialize(digit)
      super()
      @d = digit
    end

    attr_reader :d

    def apply(val)
      (val * 10) + d
    end
  end
end

Day05.new.execute
