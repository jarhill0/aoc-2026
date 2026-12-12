# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'

class Day08 < Solution
  def solve
    (password_start...(password_start + password_length)).map { letter_at(it) }.join
  end

  def solve2
    start = password_start + 100_000_000_000_000
    (start...(start + password_length)).map { letter_at(it) }.join
  end

  private

  def seed
    @seed ||= INP.lines.first.split.last
  end

  def password_start
    @password_start ||= INP.lines[1].split.last.to_i
  end

  def password_length
    @password_length ||= INP.lines.last.split.last.to_i
  end

  def letter_at(ind)
    return seed[ind - 1] if ind <= seed.length

    distance_past_seed_end = ind - seed.length
    # additional length after n iterations is n * (n + 1) / 2
    round_added = quadratic_solution(distance_past_seed_end).ceil
    position_in_round = distance_past_seed_end - length_after_round(round_added - 1)

    # sourced from (round_added...round_added), with reversal.
    letter_at(round_added + (round_added - position_in_round))
  end

  def quadratic_solution(len)
    Math.sqrt((2 * len) + 0.25) - 0.5
  end

  def length_after_round(round)
    round * (round + 1) / 2
  end
end

Day08.new.execute
