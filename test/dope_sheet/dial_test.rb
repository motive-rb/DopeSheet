# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class DialTest < Minitest::Test
  Dial = DopeSheet::Dial

  # How fast a game's time flows: at full speed, eased to a stop at 2 seconds
  # over half a second, and eased back to full speed at 4 over a second.
  RATE = Dial.steady(1.0, ease: :in_out_sine).turn(0.0, at: 2.0, over: 0.5).turn(1.0, at: 4.0, over: 1.0)

  def test_stays_where_it_was_set_until_turned = assert_equal [1.0, 1.0], [RATE.at(-100.0), RATE.at(2.0)]

  def test_moves_to_each_new_setting_along_the_turns_curve = assert_in_delta 0.5, RATE.at(2.25)

  def test_every_turn_moves_along_the_dials_curve = assert_in_delta 0.5, RATE.at(4.5)

  def test_rests_on_each_setting_once_the_turn_is_over = assert_equal [0.0, 0.0, 1.0], [RATE.at(2.5), RATE.at(3.9), RATE.at(5.0)]

  def test_a_turn_starts_from_wherever_the_dial_is_then = assert_equal [0.5, 0.0], [0.5, 1.5].map { Dial.steady(0.0).turn(1.0, at: 0.0, over: 1.0).turn(0.0, at: 0.5, over: 1.0).at(it) }

  # A motor sped up to 300 in a second, and sent on to 500, then stopped, while
  # it's still speeding up.
  def test_a_turn_that_takes_over_carries_on_from_the_speed_the_dial_had
    motor = Dial.steady(0.0, ease: :smooth).turn(300.0, at: 0.0, over: 1.0)

    [500.0, 0.0].each do |to|
      before, after = [0.4999, 0.5].map { (motor.turn(to, at: 0.5, over: 2.0).at(it + 0.0001) - motor.turn(to, at: 0.5, over: 2.0).at(it)) / 0.0001 }

      assert_in_delta 450.0, before, 1
      assert_in_delta before, after, 1
    end
  end

  def test_a_turn_follows_the_same_rule_as_a_tracks_move
    turns = [[1.0, 2.0, 80.0], [2.5, 1.0, 10.0], [2.0, 3.0, 45.0], [7.0, 0.5, 0.0]]
    dial = turns.reduce(Dial.steady(5.0, ease: :out_back)) { |turned, (at, over, to)| turned.turn(to, at:, over:) }
    track = turns.reduce(DopeSheet::Track.new.key(0.0, x: 5.0)) { |moved, (at, over, to)| moved.move(at, over:, ease: :out_back, x: to) }

    assert_equal (0..80).map { track.at(it / 10.0)[:x] }, (0..80).map { dial.at(it / 10.0) }
  end

  def test_a_turn_ends_exactly_on_its_setting = assert_equal 0.1, Dial.steady(0.7).turn(0.1, at: 0.5, over: 0.1).at(9.0)

  def test_says_where_it_was_set_before_any_turn = assert_equal [1.0, :in_out_sine], [RATE.setting, RATE.ease]

  def test_a_turn_can_start_before_time_0 = assert_equal [0.0, 1.0, 2.0], [-9.0, -4.0, 0.0].map { Dial.steady(0.0).turn(2.0, at: -5.0, over: 2.0).at(it) }

  def test_a_turn_that_takes_less_than_no_time_is_an_error = assert_raises(ArgumentError) { RATE.turn(1.0, at: 6.0, over: -1.0) }

  def test_a_curve_that_does_not_exist_is_an_error_when_the_dial_is_turned = assert_raises(KeyError) { Dial.steady(1.0, ease: :smoooth).turn(0.0, at: 0.0, over: 1.0) }

  def test_a_turn_with_no_time_to_take_sets_the_dial_at_once = assert_equal 3.0, Dial.steady(0.0).turn(3.0, at: 1.0, over: 0.0).at(1.0)

  def test_turns_take_their_places_by_time
    dial = Dial.steady(0.0).turn(2.0, at: 5.0, over: 1.0).turn(1.0, at: 1.0, over: 1.0)

    assert_equal [1.0, 1.0, 1.5, 2.0], [dial.at(3.0), dial.at(5.0), dial.at(5.5), dial.at(6.0)]
  end

  # A clock looks at the whole dial, and something that asks frame by frame only near
  # the frame.
  def test_says_when_it_turns_a_corner_near_a_frame_as_it_does_for_a_whole_film
    dial = (1..50).reduce(Dial.steady(0.0)) { |so_far, second| so_far.turn(second.to_f, at: second.to_f, over: 1.5) }
    near = dial.corners(30.1..30.2)

    assert_equal dial.corners.select { it.between?(29.0, 31.0) }.uniq, near.select { it.between?(29.0, 31.0) }.uniq
    assert_operator near.size, :<, 40
  end
end
