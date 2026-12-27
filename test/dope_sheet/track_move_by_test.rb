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

  def test_an_amount_is_what_the_move_would_have_done_and_more
    sway = Track.new.key(0.0, x: 0.0).move(0.0, over: 6.0, ease: :smooth, x: 50.0)
    shaken = sway.move_by(0.5, over: 4.0, ease: :smooth, x: 6.0)

    (0..70).each { assert_in_delta sway.at(it / 10.0)[:x] + (6.0 * Ease.call(:smooth, ((it / 10.0) - 0.5) / 4.0)), shaken.at(it / 10.0)[:x], 1e-12 }
  end

  def test_an_amount_stays_added_to_a_keys_move_that_was_under_way = assert_equal [30.0, -20.0, -20.0], [5.0, 10.0, 11.0].map { Track.new.key(0.0, level: 100.0).key(10.0, level: 0.0).move_by(2.0, over: 2.0, level: -20.0).at(it)[:level] }

  def test_a_move_that_starts_later_leaves_from_where_the_channel_is_and_lands_where_it_says = assert_equal [32.0, 66.0, 100.0, 100.0], [7.0, 7.5, 8.0, 9.0].map { GLASS.move(7.0, over: 1.0, level: 100.0).at(it)[:level] }

  def test_a_key_whose_move_leaves_later_lands_where_it_says = assert_equal [32.0, 66.0, 100.0], [6.0, 7.0, 8.0].map { GLASS.key(8.0, level: 100.0).at(it)[:level] }

  # A camera that drifts by 2 a second for 4 seconds, and pans after 2 of them.
  def test_an_amount_under_way_when_a_move_starts_plays_out_on_top_of_it
    camera = Track.new.key(0.0, x: 0.0).move_by(0.0, over: 4.0, x: 8.0).move(2.0, over: 4.0, x: 100.0)

    assert_equal [4.0, 6.0 + (94.0 * 0.25), 8.0 + (92.0 * 0.75), 100.0], [2.0, 3.0, 5.0, 6.0].map { camera.at(it)[:x] }
  end

  def test_an_amount_that_outlasts_a_later_move_does_not_carry_the_channel_away_again
    camera = Track.new.key(0.0, x: 0.0).move_by(0.0, over: 4.0, x: 8.0).move(1.0, over: 1.0, x: 100.0)

    assert_equal [100.0, 100.0, 2.0], [camera.at(2.0)[:x], camera.at(3.0)[:x], camera.finish]
  end

  # A jump of 8 halfway through the amount, at 5, shows how much of it counts by
  # then: half was left when the second move started, and three quarters of that
  # is left a quarter of the way through it.
  def test_an_amount_plays_out_on_top_of_one_move_after_another
    jump = Track.new.key(0.0, x: 0.0).move_by(0.0, over: 10.0, ease: -> (progress) { progress.round.to_f }, x: 8.0)
    camera = jump.move(2.0, over: 4.0, x: 50.0).move(4.0, over: 4.0, x: 20.0)

    assert_in_delta 3.0, camera.at(5.0)[:x] - camera.at(5.0 - 1e-9)[:x], 1e-6
    assert_equal 20.0, camera.last[:x]
  end

  def test_only_the_times_decide_and_not_what_was_added_first
    changes = [[:move, 1.0, 3.0, 80.0], [:move, 2.0, 1.5, 10.0], [:move_by, 0.5, 2.0, 5.0], [:move_by, 2.0, 0.5, -3.0], [:move, 6.0, 1.0, 0.0]]
    answers = changes.permutation.map do |order|
      track = order.reduce(Track.new.key(0.0, x: 0.0)) { |plan, (way, time, over, x)| plan.public_send(way, time, over:, x:) }
      (0..80).map { track.at(it / 10.0) }
    end

    assert_equal 1, answers.uniq.size
    assert_equal [7.0, 0.0], [answers.dig(0, 40, :x), answers.dig(0, 80, :x)]
  end

  def test_a_move_that_starts_in_the_middle_of_a_shake_lands_where_it_says
    shake = 10.times.reduce(Track.new.key(0.0, x: 0.0)) { |track, hop| track.move_by(1.0 + (hop * 0.1), over: 0.1, x: Track::Move.new(to: 0.0, bend: hop.even? ? 10.0 : -10.0)) }
    pan = shake.move(1.05, over: 1.5, x: 90.0)

    assert_in_delta 24.0 + 5.0, pan.at(1.45)[:x]
    assert_equal 90.0, pan.at(2.55)[:x]
  end

  def test_an_amount_can_bend_out_and_back
    hop = Track.new.key(0.0, x: 0.0, y: 10.0).move(0.0, over: 1.0, x: 50.0).move_by(0.0, over: 1.0, y: Track::Move.new(to: 0.0, bend: -40.0))

    assert_equal [{ x: 25.0, y: -10.0 }, { x: 50.0, y: 10.0 }], [0.5, 1.0].map { hop.at(it) }
  end

  def test_an_amount_leaves_other_channels_alone = assert_equal({ level: 100.0, tilt: 3.0 }, Track.new.key(0.0, level: 100.0, tilt: 1.0).move_by(1.0, over: 1.0, tilt: 2.0).last)

  def test_a_key_leaves_when_an_amount_has_been_added = assert_equal [92.0, 50.0], [2.5, 3.0].map { Track.new.key(0.0, level: 100.0).move_by(2.0, over: 0.5, level: -8.0).key(3.5, level: 8.0).at(it)[:level] }

  def test_a_key_during_an_amount_leaves_when_the_track_last_arrived
    track = Track.new.key(0.0, x: 0.0, y: 0.0).move_by(1.0, over: 2.0, x: 1.0).move_by(1.5, over: 0.5, x: 1.0).move_by(5.0, over: 9.0, x: 1.0)

    assert_equal [5.0, 5.0, 5.0], { 1.5 => 0.75, 2.5 => 2.25, 6.0 => 4.5 }.map { |time, halfway| track.key(time, y: 10.0).at(halfway)[:y] }
  end

  def test_from_stops_an_amount_and_the_next_move_goes_where_it_says
    stopped = GLASS.from(2.25)

    assert_equal [80.0, 73.5, 73.5], [2.0, 2.25, 9.0].map { stopped.at(it)[:level] }
    assert_equal 100.0, stopped.move(3.0, over: 1.0, level: 100.0).last[:level]
  end

  def test_from_forgets_an_amount_that_starts_then = assert_equal [80.0, 80.0], [2.0, 9.0].map { GLASS.from(2.0).at(it)[:level] }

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

  # A shake that lasts, under way behind thousands of moves that each cut the
  # one before short.
  def test_a_shaken_channel_that_is_always_interrupted_takes_no_longer_to_ask
    asked = 0
    curve = -> (progress) { (asked += 1) && progress }
    shaken = Track.new.key(0.0, x: 0.0).move_by(0.0, over: 100.0, x: 1.0)
    track = (1..2000).reduce(shaken) { |plan, frame| plan.move(frame / 60.0, over: 0.5, ease: curve, x: frame.to_f) }
    asked = 0
    track.at(33.0)

    assert_equal 1, asked
  end
end
