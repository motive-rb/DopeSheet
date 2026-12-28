# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class CrossingTest < Minitest::Test
  include DopeSheet

  # A lift that goes up 80 in 4 seconds, waits, and comes down in 2.
  LIFT = Track.new.key(0.0, floor: 0.0).move(0.0, over: 4.0, floor: 80.0).move(6.0, over: 2.0, floor: 0.0)[:floor]

  MICROSECOND = 0.000_001

  # A part of a caller's.
  Own = Struct.new(:curve) do
    include Part

    def at(time) = curve.call(time)
  end

  def test_says_when_a_number_gets_to_a_mark_and_which_way
    crossings = LIFT.crossings(of: 40.0, within: 0.0...12.0)

    assert_equal [[2.0, 40.0, true], [7.0, 40.0, false]], (crossings.map { [it.time.round(6), it.mark, it.rising?] })
  end

  def test_a_mark_that_the_number_never_gets_to_is_never_crossed = assert_empty LIFT.crossings(of: 80.1, within: 0.0..)

  def test_a_number_that_rests_on_a_mark_crosses_it_as_it_arrives = assert_equal [[4.0, true]], seen(LIFT, 80.0)

  def test_a_number_that_has_always_been_on_a_mark_crosses_it_only_when_it_comes_back = assert_equal [[8.0, false]], seen(LIFT, 0.0)

  def test_every_multiple_is_a_mark_below_0_as_well_as_above_it
    swing = Track.new.key(0.0, x: 5.0).move(0.0, over: 20.0, x: -15.0).move(20.0, over: 10.0, x: 5.0)[:x]
    crossings = swing.crossings(every: 5.0, within: 0.0..30.0)

    assert_equal [0.0, -5.0, -10.0, -15.0, -10.0, -5.0, 0.0, 5.0], crossings.map(&:mark)
    assert_equal [5.0, 10.0, 15.0, 20.0, 22.5, 25.0, 27.5, 30.0], (crossings.map { it.time.round(6) })
    assert_equal crossings, swing.crossings(every: -5, within: 0.0..30.0)
  end

  # 0.1 * 3 is a hair more than 0.3.
  def test_a_number_that_stops_on_a_multiple_crosses_it = assert_equal [0.1, 0.2, 0.3], Tween.new(from: 0.0, to: 0.3, duration: 1.0, ease: :smooth).crossings(every: 0.1, within: 0.0..2.0).map { it.mark.round(6) }

  def test_a_jump_crosses_the_multiple_that_it_lands_on = assert_equal [300.0], Track.new.key(0.0, x: 50.0).move(1.0, over: 0.0, x: 300.0)[:x].crossings(every: 100, within: 0.0..2.0).map(&:mark)

  def test_marks_that_make_no_sense_are_an_error
    either = "say which marks to look for, with either of: or every:"
    errors = { {} => either, { of: 1.0, every: 1.0 } => either, { every: 0 } => "every: can't be 0, which has no multiples but itself" }

    errors.each { |marks, message| assert_equal message, assert_raises(ArgumentError) { LIFT.crossings(within: 0.0..1.0, **marks) }.message }
  end

  # A curve that's within rounding of its end long before it stops.
  def test_a_slow_arrival_is_when_the_number_stops
    assert_equal [[1.0, true]], seen(Tween.new(from: 0.0, to: 1.0, duration: 1.0, ease: :out_quint), 1.0)
    assert_equal [[2.0, true]], seen(Dial.steady(0.0, ease: :out_cubic).turn(40_000.0, at: 1.0, over: 1.0), 40_000.0)
  end

  def test_a_number_that_touches_a_mark_and_turns_back_crosses_it_once
    hop = Track.new.key(0.0, y: 3.0).move_by(1.0, over: 0.7, y: Track::Move.new(to: 0.0, bend: 2.0))[:y]

    assert_equal [[1.35, true]], seen(hop, 4.0)
    assert_equal [[0.5, true], [1.5, true]], seen(Own.new(-> (time) { Math.sin(Math::PI * time) ** 2 }), 1.0, 0.0...2.0)
  end

  def test_a_number_that_jumps_over_a_mark_does_not_cross_it
    cut = Track.new.key(0.0, x: 0.0).move(1.0, over: 0.0, x: 9.0).move(2.0, over: 0.0, x: 5.0)[:x]

    assert_empty seen(cut, 7.0)
    assert_equal [[2.0, false]], seen(cut, 5.0)
    assert_equal [[1.0, true]], seen(cut, 9.0)
  end

  def test_a_part_of_yours_that_jumps_crosses_only_what_it_lands_on
    looped = Own.new(-> (time) { time % 1.5 })

    assert_equal [[1.0, true], [2.5, true]], seen(looped, 1.0, 0.0...3.0)
    assert_equal [[1.5, false]], seen(looped, 0.0, 0.1...3.0)
  end

  # Marks that a curve gets to a third of the way along, and a hair from its peaks.
  def test_no_crossing_is_missed_along_any_curve = Ease::CURVES.keys.product([1.0, 40_000.0]).each do |ease, scale|
    part = Tween.new(from: 0.0, to: scale, duration: 1.0, ease:)
    numbers = (0..997).map { part.at(it / 997.0) }

    [part.at(0.33), numbers.max - (scale / 5000), scale * 0.9995].each do |mark|
      times = part.crossings(of: mark, within: 0.0..1.0).map { it.time * 997 }
      sides = numbers.map { it > mark }
      changes = (0...997).select { sides[it] != sides[it + 1] }

      assert_empty changes.reject { |step| times.any? { it.between?(step - 0.01, step + 1.01) } }, [ease, scale, mark]
    end

    assert(part.crossings(of: part.at(0.33), within: 0.0..1.0).any? { (it.time - 0.33).abs <= MICROSECOND }, [ease, scale])
  end

  # Shaken, and sent somewhere else halfway.
  def test_frame_by_frame_gives_each_crossing_once
    shaken = Track.new.key(0.0, x: 0.0).move(0.1, over: 1.0, ease: :out_elastic, x: 1.0).move_by(0.5, over: 0.3, ease: :out_back, x: 0.4).move(0.9, over: 0.5, ease: :smooth, x: 0.0)[:x]

    [shaken, shaken.on(Clock.new(speed: 0.7))].product([0.0, 1.0, 1.1, shaken.at(0.5)]) do |part, mark|
      frames = (0...180).flat_map { part.crossings(of: mark, within: (it / 60.0)...((it + 1) / 60.0)) }

      refute_empty frames
      assert_equal part.crossings(of: mark, within: 0.0...3.0), frames
    end
  end

  def test_a_crossing_on_a_frame_is_that_frames = assert_equal [0, 1, 1], [1.9...2.0, 1.9..2.0, 2.0...2.1].map { LIFT.crossings(of: 40.0, within: it).size }

  def test_a_part_on_a_clock_crosses_when_the_clock_gets_there
    slowed = LIFT.on(Clock.new(speed: Dial.steady(1.0).turn(0.5, at: 1.0, over: 0.0)))

    assert_equal [[3.0, true], [13.0, false]], seen(slowed, 40.0, 0.0...20.0)
  end

  # The clock gets to the end of the move between two of its looks. A tween is done a
  # microsecond early, which takes longer than that at this speed.
  def test_a_slow_arrival_on_a_clock_is_when_the_number_is_there
    clock = Clock.new(speed: 0.7)

    { linear: 2 * MICROSECOND, smooth: 2 * MICROSECOND, out_quint: 0.001 }.each do |ease, close|
      crossings = Tween.new(from: 0.0, to: 1.0, duration: 1.0, ease:).on(clock).crossings(of: 1.0, within: 0.0..4.0)

      assert_equal 1, crossings.size, ease
      assert_in_delta 1 / 0.7, crossings.fetch(0).time, close, ease
    end
  end

  def test_a_frame_after_thousands_of_moves_takes_no_longer_to_ask_about
    asked = 0
    curve = -> (progress) { (asked += 1) && progress }
    dial = (1..2000).reduce(Dial.steady(1.0, ease: curve)) { |so_far, blow| so_far.turn(blow.odd? ? 0.0 : 1.0, at: blow.to_f, over: 0.2) }
    asked = 0

    assert_equal 1, dial.crossings(of: 0.55, within: 1900.08...1900.12).size
    assert_operator asked, :<, 400
  end

  # A belt that passes thousands of marks in one long move.
  def test_a_frame_looks_only_for_the_marks_that_come_in_it
    asked = 0
    belt = Tween.new(from: 0.0, to: 1_000_000.0, duration: 3600.0, ease: -> (progress) { (asked += 1) && progress })

    assert_equal [277_800.0], belt.crossings(every: 100.0, within: 1000.0...1000.2).map(&:mark)
    assert_operator asked, :<, 400
  end

  def test_a_part_that_answers_anything_but_a_number_is_an_error
    error = assert_raises(TypeError) { Track.new.key(0.0, x: 1.0).crossings(of: 1.0, within: 0.5..1.0) }

    assert_equal "expected a part that answers a number, and this one answers {x: 1.0}", error.message
  end

  def test_a_part_that_may_never_stop_needs_a_range_with_two_ends = [Own.new(-> (time) { time }), LIFT.on(Clock.new(speed: 1.0))].each do |part|
    error = assert_raises(ArgumentError) { part.crossings(of: 1.0, within: 0.0..) }

    assert_equal "the part may never stop, so ask about a range with two ends", error.message
  end

  private def seen(part, mark, range = 0.0...10.0) = part.crossings(of: mark, within: range).map { [it.time.round(6), it.rising?] }
end
