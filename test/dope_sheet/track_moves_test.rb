# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

# Moves that say when they start, and what happens when they overlap.
class TrackMovesTest < Minitest::Test
  Track = DopeSheet::Track
  Ease = DopeSheet::Ease

  # A face whose brow lifts while the body is still swaying.
  FACE = Track.new
    .key(0.0, sway: 0.0, brow: 0.0)
    .move(1.0, over: 2.0, ease: :smooth, sway: 10.0)
    .move(1.4, over: 0.2, brow: 1.0)

  # A cart that rolls to 100 in a second.
  ROLL = Track.new.key(0.0, x: 0.0).move(0.0, over: 1.0, x: 100.0)

  def test_a_move_starts_when_it_says_and_takes_as_long_as_it_says = assert_equal [0.0, 0.0, 5.0, 10.0, 10.0], [0.5, 1.0, 2.0, 3.0, 9.0].map { FACE.at(it)[:sway] }

  def test_moves_in_two_channels_overlap = assert_equal({ sway: 1.5625, brow: 0.5 }, FACE.at(1.5).transform_values { it.round(9) })

  def test_a_move_without_a_length_is_a_cut = assert_equal [0.0, 7.0], [FACE.move(0.5, over: 0.0, sway: 7.0).at(0.4)[:sway], FACE.move(0.5, over: 0, sway: 7.0).at(0.5)[:sway]]

  def test_a_move_can_bend = assert_equal 75.0, Track.new.key(0.0, x: 0.0).move(1.0, over: 1.0, x: Track::Move.new(to: 100.0, bend: 100.0)).at(1.5)[:x]

  def test_a_key_leaves_when_the_last_move_arrives = assert_equal [10.0, 5.0], [FACE.key(4.0, sway: 0.0).at(3.0)[:sway], FACE.key(4.0, sway: 0.0).at(3.5)[:sway]]

  def test_a_key_during_a_move_leaves_when_the_track_last_arrived = assert_equal 0.5, FACE.key(1.3, brow: 1.0).at(0.65)[:brow]

  # Whether or not the brow has lifted in the meantime.
  def test_a_key_in_the_middle_of_a_move_of_its_channel_arrives_at_its_number
    sway = Track.new.key(0.0, sway: 0.0, brow: 0.0).move(1.0, over: 3.0, sway: 3.0)

    assert_equal [9.0, 9.0], [sway, sway.move(1.2, over: 0.2, brow: 1.0)].map { it.key(3.0, sway: 9.0).at(3.0)[:sway] }
  end

  def test_a_move_goes_on_from_a_key_in_the_middle_of_it = assert_equal [0.0, 1.5625, 10.0, 10.0], [2.5, 2.625, 3.0, 9.0].map { FACE.key(2.5, sway: 0.0).at(it)[:sway] }

  def test_a_key_in_the_middle_of_a_move_is_listed_with_the_number_that_the_track_has = assert_equal [[0.0, 0.0], [2.5, 7.0]], FACE.key(2.5, sway: 7.0).keys.map { [it.time, it.values[:sway]] }

  def test_a_key_when_a_move_of_its_channel_ends_takes_the_place_of_its_number
    key_first = Track.new.key(0.0, sway: 0.0).key(3.0, sway: 9.0).move(1.0, over: 2.0, sway: 3.0)
    move_first = Track.new.key(0.0, sway: 0.0).move(1.0, over: 2.0, sway: 3.0).key(3.0, sway: 9.0)

    assert_equal [[4.5, 9.0, 9.0]] * 2, [key_first, move_first].map { |track| [1.5, 3.0, 9.0].map { track.at(it)[:sway] } }
  end

  def test_two_keys_at_one_time_move_their_channels_side_by_side_whichever_comes_first = [%i[sway brow], %i[brow sway]].each do |first, second|
    pose = Track.new.key(0.0, sway: 0.0, brow: 0.0).key(2.0, first => 1.0).key(2.0, second => 1.0)

    assert_equal [{ sway: 0.5, brow: 0.5 }, { sway: 1.0, brow: 1.0 }], [1.0, 2.0].map { pose.at(it) }
  end

  def test_a_second_key_of_a_channel_at_one_time_is_a_cut_in_the_middle_of_a_move_too = assert_equal [0.0, 4.0, 10.0], [2.499, 2.5, 3.0].map { FACE.key(2.5, sway: 0.0).key(2.5, sway: 4.0).at(it)[:sway].round(1) }

  def test_a_key_when_a_move_starts_is_where_that_move_leaves_from = assert_equal [6.0, 8.0, 10.0], [1.0, 2.0, 3.0].map { FACE.key(1.0, sway: 6.0).at(it)[:sway] }

  def test_only_the_times_of_keys_and_moves_decide_and_not_what_was_written_first
    changes = [[:move, 1.0, 3.0, 3.0], [:key, 3.0, 9.0], [:key, 3.5, 5.0], [:move, 5.0, 1.0, 0.0], [:move_by, 3.6, 1.0, 2.0]]
    answers = changes.permutation.map do |order|
      track = order.reduce(Track.new.key(0.0, x: 0.0)) { |plan, (way, time, *over, x)| (way == :key) ? plan.key(time, x:) : plan.public_send(way, time, over: over.fetch(0), x:) }
      (0..70).map { track.at(it / 10.0)[:x].round(9) }
    end

    assert_equal 1, answers.uniq.size
  end

  # The second move is over before the key, so it has taken the place of the rest
  # of the first one.
  def test_a_move_that_another_took_over_from_does_not_come_back_after_a_key
    track = ROLL.key(0.8, x: 5.0).move(0.2, over: 0.2, x: 40.0)

    assert_equal [40.0, 5.0, 5.0], [0.4, 0.8, 9.0].map { track.at(it)[:x] }
  end

  def test_before_keeps_a_key_in_the_middle_of_a_move_under_way_and_where_the_move_ends = assert_equal [7.0, 10.0], [2.5, 9.0].map { FACE.key(2.5, sway: 7.0).before(1.7).at(it)[:sway] }

  def test_from_forgets_a_key_in_the_middle_of_a_move_and_where_the_move_ends = assert_equal [5.0, 5.0], [2.5, 9.0].map { FACE.from(2.0).at(it)[:sway] }

  def test_a_move_that_never_arrived_is_not_when_the_track_last_arrived
    track = ROLL.move(0.5, over: 0.25, x: 0.0).key(1.75, x: 10.0)

    assert_in_delta 5.0, track.at(1.25)[:x]
  end

  def test_a_move_takes_over_from_where_the_channel_is_and_lands_where_and_when_it_says
    track = ROLL.move(0.5, over: 1.0, ease: :smooth, x: 20.0)

    assert_equal [50.0, 20.0, 20.0], [0.5, 1.5, 9.0].map { track.at(it)[:x] }
  end

  # From every curve, onward and back, for a quicker move and a slower one: the
  # speed changes no faster than in the first move alone and in a smooth one
  # alone, neither when the second takes over nor later, such as when the first
  # would have arrived.
  def test_nobody_can_see_where_a_move_took_over = Ease::CURVES.each_key do |ease|
    first = Track.new.key(0.0, x: 0.0).move(0.0, over: 1.0, ease:, x: 100.0)

    [20.0, 300.0].product([1.0, 4.0]).each do |to, over|
      alone = jolt(first, 0.5..0.7) + jolt(Track.new.key(0.0, x: 0.0).move(0.0, over:, ease: :smooth, x: 300.0), 0.0..over)

      assert_operator jolt(first.move(0.6, over:, ease: :smooth, x: to), 0.5..(0.7 + over)), :<, alone + 2, [ease, to, over]
    end
  end

  # The same, for a channel that's also being moved by an amount all the while.
  def test_nobody_can_see_where_a_move_took_over_from_one_with_an_amount_under_way
    drift = Track.new.key(0.0, x: 0.0).move(0.0, over: 1.0, ease: :smooth, x: 100.0).move_by(0.2, over: 2.0, ease: :smooth, x: 60.0)
    pan = drift.move(0.6, over: 1.0, ease: :smooth, x: -40.0)

    [0.7, 1.0, 1.4].each { |time| assert_operator jolt(pan.move(time, over: 1.0, ease: :smooth, x: 200.0), 0.3..3.0), :<, 25, time }
  end

  def test_a_channel_sent_back_coasts_a_little_first_and_never_past_where_it_was_going = [0.5, 5.0].each do |over|
    xs = (0..100).map { ROLL.move(0.8, over:, ease: :smooth, x: 0.0).at(0.8 + (over * it / 100.0))[:x] }

    assert_operator xs.max, :>, 81.0
    assert_operator xs.max, :<=, 100.0
  end

  def test_a_channel_sent_back_again_while_it_coasts_goes_on_without_a_jolt
    track = ROLL.move(0.8, over: 1.0, ease: :smooth, x: 0.0).move(0.85, over: 1.0, ease: :smooth, x: 50.0)

    assert_operator jolt(track, 0.7..2.0), :<, 15
    assert_operator (70..200).map { track.at(it / 100.0)[:x] }.max, :<=, 100.0
  end

  # Drawn on fours, a cart stands still but for the moment it jumps.
  def test_a_move_that_takes_over_as_a_curve_jumps_starts_from_rest
    jumping = Track.new.key(0.0, x: 0.0).move(0.0, over: 1.0, ease: -> (progress) { (progress * 4).floor / 4.0 }, x: 100.0)

    assert_equal 50.0 - (50.0 * Ease.call(:smooth, 0.25)), jumping.move(0.5, over: 1.0, ease: :smooth, x: 0.0).at(0.75)[:x]
  end

  def test_a_move_that_starts_when_another_arrives_starts_from_rest = assert_equal 100.0 - (100.0 * Ease.call(:smooth, 0.25)), ROLL.move(1.0, over: 1.0, ease: :smooth, x: 0.0).at(1.25)[:x]

  def test_a_move_that_starts_when_another_does_takes_its_place = assert_equal ROLL.at(0.5), Track.new.key(0.0, x: 0.0).move(0.0, over: 3.0, x: -50.0).move(0.0, over: 1.0, x: 100.0).at(0.5)

  def test_taking_over_leaves_later_moves_as_they_were
    track = ROLL.move(3.0, over: 1.0, x: 0.0).move(0.5, over: 1.0, x: 40.0)

    assert_equal [40.0, 20.0, 0.0], [2.0, 3.5, 4.0].map { track.at(it)[:x] }
  end

  def test_a_key_still_arrives_after_a_move_that_took_over_on_the_way_to_it = assert_equal [30.0, 65.0, 100.0], [1.5, 1.75, 2.0].map { Track.new.key(0.0, x: 0.0).key(2.0, x: 100.0).move(1.0, over: 0.5, x: 30.0).at(it)[:x] }

  def test_adding_a_move_never_changes_an_earlier_answer
    random = Random.new(5)
    40.times do
      track = 6.times.reduce(Track.new.key(0.0, x: 0.0, y: 0.0)) { |plan, _| add_any(plan, random) }
      time = random.rand(8.0)
      earlier = Array.new(20) { random.rand(time) }

      assert_equal earlier.map { track.at(it) }, earlier.map { track.move(time, over: random.rand(3.0), ease: :smooth, x: 9.0, y: 9.0).at(it) }
    end
  end

  def test_from_stops_a_move_and_the_next_starts_from_rest
    caught = ROLL.move(3.0, over: 1.0, x: 0.0).from(0.5)
    sent = caught.move(0.5, over: 1.0, ease: :smooth, x: 100.0)

    assert_equal [25.0, 50.0, 50.0], [0.25, 0.5, 9.0].map { caught.at(it)[:x] }
    assert_equal 50.0 + (50.0 * Ease.call(:smooth, 0.25)), sent.at(0.75)[:x]
  end

  def test_before_forgets_the_moves_that_have_not_started_and_lets_the_others_finish = assert_equal({ sway: 10.0, brow: 0.0 }, FACE.before(1.2).last)

  def test_a_move_of_a_channel_the_track_does_not_have_is_an_error
    error = assert_raises(KeyError) { FACE.move(1.0, over: 1.0, ears: 1.0) }

    assert_equal "no channel :ears among [:sway, :brow]", error.message
  end

  def test_a_curve_that_does_not_exist_is_an_error_when_the_move_is_added
    assert_raises(KeyError) { FACE.move(1.0, over: 1.0, ease: :smoooth, sway: 1.0) }
    assert_raises(KeyError) { FACE.move(1.0, over: 1.0, sway: Track::Move.new(to: 1.0, ease: :smoooth)) }
    assert_raises(KeyError) { FACE.key(5.0, ease: :smoooth, sway: 1.0) }
  end

  def test_a_move_before_the_first_key_is_an_error = [Track.new, FACE].each do |track|
    error = assert_raises(ArgumentError) { track.move(-1.0, over: 5.0, sway: 1.0) }

    assert_equal "a move can't start at -1.0, before the track's first key", error.message
  end

  def test_a_move_that_takes_less_than_no_time_is_an_error
    error = assert_raises(ArgumentError) { FACE.move(1.0, over: -0.5, sway: 1.0) }

    assert_equal "a move can't take -0.5 seconds", error.message
  end

  # How often a curve is worked out for one answer, after thousands of moves
  # that each cut the one before short.
  def test_a_channel_that_is_always_interrupted_takes_no_longer_to_ask
    asked = 0
    curve = -> (progress) { (asked += 1) && progress }
    track = (1..2000).reduce(Track.new.key(0.0, x: 0.0)) { |plan, frame| plan.move(frame / 60.0, over: 0.5, ease: curve, x: frame.to_f) }
    asked = 0
    track.at(33.0)

    assert_equal 1, asked
  end

  # The greatest change in speed from one hundredth of a second to the next.
  private def jolt(track, range)
    xs = range.step(0.01).map { track.at(it)[:x] }
    xs.each_cons(3).map { |a, b, c| (c - b - b + a).abs / 0.01 }.max
  end

  private def add_any(track, random)
    time = random.rand(8.0)
    ease = Ease::CURVES.keys.sample(random:)
    case random.rand(5)
    when 0 then track.key(time, ease:, x: random.rand(50.0))
    when 3 then track.move_by(time, over: random.rand(3.0), ease:, x: random.rand(50.0))
    when 1 then track.before(time)
    when 2 then track.from(time)
    else track.move(time, over: random.rand(3.0), ease:, **{ %i[x y].sample(random:) => random.rand(50.0) })
    end
  end
end
