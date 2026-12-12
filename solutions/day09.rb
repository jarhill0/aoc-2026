# frozen_string_literal: true

require_relative 'input'
require_relative 'solution'

class Day09 < Solution
  OBSTRUCTION = 0
  VERTICAL = 2
  HORIZONTAL = 3
  BOTTOM_RIGHT = 5
  BOTTOM_LEFT = 7
  TOP_RIGHT = 11
  TOP_LEFT = 13
  PARSE_MAPPING = {
    '#' => OBSTRUCTION,
    '|' => VERTICAL,
    '-' => HORIZONTAL,
    'F' => BOTTOM_RIGHT,
    '7' => BOTTOM_LEFT,
    'L' => TOP_RIGHT,
    'J' => TOP_LEFT,
  }.freeze
  TRACE_BY_AVAILABLE_CELLS = {
    # if there are only two places to go at all, then we know how this trace connects
    { l: false, r: false, t: true, b: true } => VERTICAL,
    { l: true, r: true, t: false, b: false } => HORIZONTAL,
    { l: false, r: true, t: false, b: true } => BOTTOM_RIGHT,
    { l: true, r: false, t: false, b: true } => BOTTOM_LEFT,
    { l: false, r: true, t: true, b: false } => TOP_RIGHT,
    { l: true, r: false, t: true, b: false } => TOP_LEFT,
  }.freeze
  TRACE_BY_OPEN_TRACES = {
    # if two neighbors have open traces, then we know how this trace must connect
    { t: true, b: true, r: false, l: false } => VERTICAL,
    { l: true, r: true, t: false, b: false } => HORIZONTAL,
    { r: true, b: true, l: false, t: false } => BOTTOM_RIGHT,
    { l: true, b: true, r: false, t: false } => BOTTOM_LEFT,
    { r: true, t: true, l: false, b: false } => TOP_RIGHT,
    { l: true, t: true, r: false, b: false } => TOP_LEFT,
  }.freeze

  def solve
    total_print_time filled board
  end

  def solve2; end

  private

  def board
    {}.tap do |b|
      INP.lines.each_with_index do |line, r|
        line.chars.each_with_index do |ch, c|
          next if ch == '.'

          b[[r, c]] = PARSE_MAPPING.fetch(ch)
        end
      end
    end
  end

  def row_count
    @row_count ||= INP.lines.length
  end

  def col_count
    @col_count ||= INP.lines.first.length
  end

  def filled(board)
    until (additions = fill_traces(board)).empty?
      board = board.merge(additions)
    end
    # show_preview board
    board
  end

  def fill_traces(board)
    {}.tap do |additions|
      row_count.times do |r|
        col_count.times do |c|
          next if board.key?([r, c])

          addition =
            TRACE_BY_AVAILABLE_CELLS[available_neighbors(board, r, c)] ||
            TRACE_BY_OPEN_TRACES[open_neighbors(board, r, c)]
          additions[[r, c]] = addition unless addition.nil?
        end
      end
    end
  end

  def available_neighbors(board, row, col)
    available = proc do |r, c, allowed|
      0 <= r && r < row_count && 0 <= c && c < col_count && (!board.key?([r, c]) || allowed.include?(board[[r, c]]))
    end
    {
      l: available.call(row, col - 1, [HORIZONTAL, BOTTOM_RIGHT, TOP_RIGHT]),
      r: available.call(row, col + 1, [HORIZONTAL, BOTTOM_LEFT, TOP_LEFT]),
      t: available.call(row - 1, col, [VERTICAL, BOTTOM_LEFT, BOTTOM_RIGHT]),
      b: available.call(row + 1, col, [VERTICAL, TOP_LEFT, TOP_RIGHT]),
    }
  end

  def open_neighbors(board, row, col)
    open_connection = proc { |r, c, allowed| allowed.include?(board[[r, c]]) }
    {
      l: open_connection.call(row, col - 1, [HORIZONTAL, BOTTOM_RIGHT, TOP_RIGHT]),
      r: open_connection.call(row, col + 1, [HORIZONTAL, BOTTOM_LEFT, TOP_LEFT]),
      t: open_connection.call(row - 1, col, [VERTICAL, BOTTOM_LEFT, BOTTOM_RIGHT]),
      b: open_connection.call(row + 1, col, [VERTICAL, TOP_LEFT, TOP_RIGHT]),
    }
  end

  def total_print_time(board)
    board.each_pair.sum do |coords, kind|
      position_factor(*coords) * kind
    end
  end

  def position_factor(row, col)
    1 + row + (1000 * col)
  end

  def show_preview(board)
    preview_mapping = PARSE_MAPPING.invert
    row_count.times do |r|
      puts(col_count.times.map do |c|
        preview_mapping.fetch(board[[r, c]], '.')
      end.join)
    end
  end
end

Day09.new.execute
