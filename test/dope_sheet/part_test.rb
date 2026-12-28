# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class PartTest < Minitest::Test
  include DopeSheet

  HALF = Clock.new(speed: 0.5)
  CARD = Track.new(steps: [:face]).key(0.0, x: 0.0, face: :down).key(4.0, x: 40.0, face: :up)

  # Every kind of part that DopeSheet has.
  PARTS = [
    CARD,
    CARD[:x],
    CARD[:face],
    Dial.steady(1.0).turn(3.0, at: 1.0, over: 1.0),
    Tween.new(from: 0.0, to: 8.0, duration: 2.0, ease: :smooth),
    Fade.new(start: 1.0, finish: 3.0, fade_in: 1.0),
    Timeline.of(hook: 1.5, pour: 2.0),
  ].freeze

  # A part of a caller's, which answers how far a wheel has turned.
  Wheel = Struct.new(:turns) do
    include Part

    def at(time) = turns * time
  end

  def test_every_part_can_go_on_a_clock = PARTS.each do |part|
    times = [-1.0, 0.0, 2.2, 3.0, 7.9, 60.0]

    assert_equal times.map { part.at(it / 2) }, times.map { part.on(HALF).at(it) }, part.class
  end

  def test_a_part_on_a_clock_changes_when_the_clock_gets_there = assert_equal %i[down up], [7.9, 8.0].map { CARD.on(HALF).at(it)[:face] }

  def test_a_part_on_a_clock_is_somewhere_forever_ago_and_ever_after = assert_equal [40.0, 0.0], [Float::INFINITY, -Float::INFINITY].map { CARD[:x].on(HALF).at(it) }

  def test_a_part_on_a_clock_can_go_on_another = assert_equal CARD.at(1.0), CARD.on(HALF).on(HALF).at(4.0)

  def test_a_part_of_yours_can_go_on_a_clock = assert_equal 6.0, Wheel.new(3.0).on(HALF).at(4.0)

  def test_a_part_on_a_clock_can_tell_another_clock_the_time
    back = Clock.new(time: CARD[:x].on(Clock.new(speed: Dial.steady(1.0).turn(-1.0, at: 3.0, over: 0.0))))

    assert_equal [30.0, 20.0], [3.0, 4.0].map { back.at(it) }
    assert_in_delta(-10.0, back.elapsed(1.0, 6.0), 0.000_1)
  end

  def test_says_which_part_is_on_which_clock = assert_equal [CARD, HALF], [CARD.on(HALF).part, CARD.on(HALF).clock]
end
