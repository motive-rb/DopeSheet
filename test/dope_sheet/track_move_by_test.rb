# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "asked"
require "dope_sheet"

# Moves by an amount, which add to whatever else a channel does.
class TrackMoveByTest < Minitest::Test
  Track = DopeSheet::Track
  Ease = DopeSheet::Ease

  # A glass that drains, and a gulp that comes off the top.
  DRAIN = Track.new.key(0.0, level: 100.0).move(0.0, over: 6.0, level: 40.0)
  GLASS = DRAIN.move_by(2.0, over: 0.5, level: -8.0)

  def test_an_amount_adds_to_a_move_under_way = assert_equal [80.0, 73.5, 67.0, 42.0, 32.0], [2.0, 2.25, 2.5, 5.0, 6.0].map { GLASS.at(it)[:level] }

  def test_an_amount_adds_to_moves_and_keys_that_come_after_it
    refilled = GLASS.move(7.0, over: 1.0, level: 100.0)

    assert_equal [32.0, 62.0, 92.0], [7.0, 7.5, 8.0].map { refilled.at(it)[:level] }
    assert_equal 92.0, GLASS.key(9.0, level: 100.0).last[:level]
  end

  def test_an_amount_is_what_the_channel_would_have_done_and_more
    busy = DRAIN.move(1.0, over: 3.0, ease: :smooth, level: 10.0).key(8.0, level: 60.0)
    shaken = busy.move_by(0.5, over: 4.0, ease: :smooth, level: 6.0)

    (0..90).each { assert_in_delta busy.at(it / 10.0)[:level] + (6.0 * Ease.call(:smooth, ((it / 10.0) - 0.5) / 4.0)), shaken.at(it / 10.0)[:level], 1e-12 }
  end

  def test_it_does_not_matter_which_is_added_first = assert_equal DRAIN.move_by(2.0, over: 0.5, level: -8.0).move_by(1.0, over: 3.0, level: 5.0).at(2.25), DRAIN.move_by(1.0, over: 3.0, level: 5.0).move_by(2.0, over: 0.5, level: -8.0).at(2.25)

  def test_a_move_in_the_middle_of_a_shake_still_arrives
    shaken = Track.new.key(0.0, x: 0.0).move_by(1.0, over: 0.1, x: 5.0).move_by(1.1, over: 0.1, x: -5.0).move(1.05, over: 1.0, x: 80.0)

    assert_equal 80.0, shaken.last[:x]
  end

  def test_an_amount_can_bend_out_and_back
    hop = Track.new.key(0.0, x: 0.0, y: 10.0).move(0.0, over: 1.0, x: 50.0).move_by(0.0, over: 1.0, y: Track::Move.new(to: 0.0, bend: -40.0))

    assert_equal [{ x: 25.0, y: -10.0 }, { x: 50.0, y: 10.0 }], [0.5, 1.0].map { hop.at(it) }
  end

  def test_an_amount_leaves_other_channels_alone = assert_equal({ level: 100.0, tilt: 3.0 }, Track.new.key(0.0, level: 100.0, tilt: 1.0).move_by(1.0, over: 1.0, tilt: 2.0).last)

  def test_a_key_leaves_when_an_amount_has_been_added = assert_equal [92.0, 46.0], [2.5, 3.0].map { Track.new.key(0.0, level: 100.0).move_by(2.0, over: 0.5, level: -8.0).key(3.5, level: 8.0).at(it)[:level] }

  def test_a_key_during_an_amount_leaves_when_the_track_last_arrived
    track = Track.new.key(0.0, x: 0.0, y: 0.0).move_by(1.0, over: 2.0, x: 1.0).move_by(1.5, over: 0.5, x: 1.0).move_by(5.0, over: 9.0, x: 1.0)

    assert_equal [5.0, 5.0, 5.0], { 1.5 => 0.75, 2.5 => 2.25, 6.0 => 4.5 }.map { |time, halfway| track.key(time, y: 10.0).at(halfway)[:y] }
  end

  def test_from_stops_an_amount_and_the_next_move_goes_where_it_says
    stopped = GLASS.from(2.25)

    assert_equal [80.0, 73.5, 73.5], [2.0, 2.25, 9.0].map { stopped.at(it)[:level] }
    assert_equal 100.0, stopped.move(3.0, over: 1.0, level: 100.0).last[:level]
  end

  def test_before_lets_an_amount_finish_and_forgets_one_that_has_not_started = assert_equal [32.0, 40.0], [GLASS.before(2.25).last[:level], GLASS.before(1.0).last[:level]]

  def test_adding_an_amount_never_changes_an_earlier_answer = assert_equal (0..30).map { DRAIN.at(it / 10.0) }, (0..30).map { DRAIN.move_by(3.0, over: 1.0, level: 9.0).at(it / 10.0) }

  def test_an_amount_for_a_stepped_channel_is_an_error
    error = assert_raises(ArgumentError) { Track.new(steps: %i[layer]).key(0.0, x: 0.0, layer: 1).move_by(1.0, over: 1.0, x: 1.0, layer: 1) }

    assert_equal "can't move [:layer] by an amount, since the track's steps cut from one number to the next", error.message
  end

  def test_an_amount_for_a_channel_the_track_does_not_have_is_an_error = assert_raises(KeyError) { GLASS.move_by(1.0, over: 1.0, tilt: 1.0) }

  def test_an_amount_before_the_first_key_or_that_takes_less_than_no_time_is_an_error
    assert_raises(ArgumentError) { GLASS.move_by(-1.0, over: 5.0, level: 1.0) }
    assert_raises(ArgumentError) { GLASS.move_by(1.0, over: -5.0, level: 1.0) }
  end

  # One long move by an amount is under way behind thousands that are over.
  def test_thousands_of_finished_amounts_take_no_longer_to_ask
    start = Track.new.key(0.0, x: 0.0).move_by(0.0, over: 10_000.0, x: 10_000.0)
    track = (1..2000).reduce(start) { |plan, second| plan.move_by(second.to_f, over: 0.5, x: 1.0) }
    asked = Asked.new(2000.125)

    # The long one is at 2000.125, 1999 are over, and the last is a quarter done.
    assert_equal 2000.125 + 1999 + 0.25, track.at(asked)[:x]
    assert_operator asked.comparisons, :<, 60
  end
end
