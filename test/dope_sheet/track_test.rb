# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "asked"
require "dope_sheet"

class TrackTest < Minitest::Test
  Track = DopeSheet::Track
  Move = Track::Move

  # A card dealt from the pile at the left to a hand at the right: lifted at
  # 1 second, across by 2, and turned face up on the way.
  DEAL = Track.new(steps: %i[layer])
    .key(1.0, x: 100.0, y: 500.0, flip: 0.0, layer: 1)
    .key(2.0, ease: :out_cubic, x: 900.0, flip: Move.new(to: 1.0, ease: :in_out_cubic), layer: 9)

  def test_is_nowhere_before_its_first_key = assert_nil DEAL.at(0.5)

  def test_is_at_a_key_at_its_time = assert_equal({ x: 100.0, y: 500.0, flip: 0.0, layer: 1 }, DEAL.at(1.0))

  def test_holds_its_last_key_after_it = assert_equal({ x: 900.0, y: 500.0, flip: 1.0, layer: 9 }, DEAL.at(3.0))

  def test_moves_to_each_key_along_that_keys_curve = assert_equal 800.0, DEAL.at(1.5)[:x]

  def test_a_channel_can_move_along_a_curve_of_its_own = assert_equal 0.5, DEAL.at(1.5)[:flip]

  def test_a_stepped_channel_cuts_to_its_next_value_halfway_along_the_eased_motion = assert_equal [1, 9], [DEAL.at(1.2)[:layer], DEAL.at(1.25)[:layer]]

  def test_a_channel_can_bend_toward_a_point_on_the_way
    arc = Track.new.key(0.0, x: 0.0).key(1.0, x: Move.new(to: 100.0, bend: 100.0))

    assert_equal [75.0, 100.0], [arc.at(0.5)[:x], arc.at(1.0)[:x]]
  end

  def test_times_can_be_whole_numbers = assert_equal 5.0, Track.new.key(0, x: 0).key(2, x: 10).at(1)[:x]

  def test_a_key_changes_only_the_channels_it_names = assert_equal 500.0, DEAL.at(1.5)[:y]

  def test_a_channel_goes_on_through_a_key_that_does_not_name_it = assert_equal [0.5, 1.0], [DEAL.key(1.5, x: 300.0).at(1.5)[:flip], DEAL.key(1.5, x: 300.0).at(2.0)[:flip]]

  def test_a_key_can_change_only_the_channels_of_the_first
    error = assert_raises(KeyError) { DEAL.key(4.0, z: 1.0) }

    assert_equal "no channel :z among [:x, :y, :flip, :layer]", error.message
  end

  def test_holds_still_until_a_hold = assert_equal 900.0, DEAL.hold(2.5).key(3.5, x: 0.0).at(2.5)[:x]

  def test_a_hold_leaves_the_channels_under_way_alone = assert_equal DEAL.at(1.5), DEAL.hold(1.5).at(1.5)

  def test_keys_take_their_places_by_time
    track = DEAL.key(1.5, x: 300.0)

    assert_equal [1.0, 1.5, 2.0], track.keys.map(&:time)
    assert_equal [200.0, 300.0, 825.0, 900.0], [1.25, 1.5, 1.75, 2.0].map { track.at(it)[:x] }
  end

  def test_a_key_among_others_leaves_from_where_the_track_was
    leap = DEAL.key(3.0, ease: -> (_progress) { 1.0 }, x: 0.0).key(2.5, x: 800.0)

    assert_equal [850.0, 0.0], [leap.at(2.25)[:x], leap.at(2.75)[:x]]
  end

  # x sets off for 10 when y was going to arrive, at 3.5, but then y is sent
  # somewhere else, so when a key at 3.8 is added, the last arrival is at 3.
  def test_a_key_on_the_way_to_a_later_one_arrives_whenever_that_way_began
    track = Track.new.key(0.0, x: 0.0, y: 0.0).key(3.0, x: 3.0).move(3.0, over: 0.5, y: 1.0).key(6.0, x: 10.0).move(3.2, over: 1.0, y: 5.0)
    stopping = track.key(3.8, x: 7.0)

    assert_equal [3.0, 7.0, 10.0], [3.5, 3.8, 6.0].map { stopping.at(it)[:x] }
  end

  def test_a_key_among_others_changes_nothing_before_its_move_leaves
    track = DEAL.key(1.25, y: 0.0).key(1.5, x: 300.0)

    assert_equal DEAL.at(1.125)[:x], track.at(1.125)[:x]
    assert_equal [300.0, 900.0], [track.at(1.5)[:x], track.at(2.0)[:x]]
  end

  def test_a_key_before_the_first_starts_the_track_there
    track = Track.new.key(1.0, ease: :in_quad, x: 10.0, y: 5.0).key(3.0, x: 20.0).key(0.0, x: 0.0)

    assert_equal [0.0, 3.0], [track.start, track.finish]
    assert_equal [{ x: 0.0, y: 5.0 }, { x: 2.5, y: 5.0 }, { x: 15.0, y: 5.0 }], [0.0, 0.5, 2.0].map { track.at(it) }
  end

  def test_a_key_before_the_first_can_name_only_its_channels = assert_raises(KeyError) { DEAL.key(0.0, z: 1.0) }

  def test_of_two_keys_at_one_time_the_later_added_counts_from_then_on
    track = DEAL.key(2.0, x: 50.0)

    assert_equal [1.0, 2.0, 2.0], track.keys.map(&:time)
    assert_equal [800.0, 50.0], [track.at(1.5)[:x], track.at(2.0)[:x]]
  end

  def test_a_key_has_the_number_in_each_channel_then = assert_equal({ x: 300.0, y: 500.0, flip: 0.5, layer: 9 }, DEAL.key(1.5, x: 300.0).keys.fetch(1).values)

  def test_before_forgets_the_moves_that_have_not_started
    track = DEAL.key(3.0, x: 0.0)

    assert_equal [1.0, 2.0], track.before(1.5).keys.map(&:time)
    assert_equal [2.0, DEAL.last], [track.before(1.5).finish, track.before(1.5).last]
  end

  def test_before_lets_a_move_under_way_finish = assert_equal [DEAL.at(1.75), DEAL.at(2.0)], [DEAL.before(1.5).at(1.75), DEAL.before(1.5).at(2.0)]

  def test_a_move_that_starts_at_the_time_has_started_by_then = assert_equal DEAL, DEAL.before(1.0)

  def test_before_the_first_key_forgets_the_whole_track = assert_equal Track.new(steps: %i[layer]), DEAL.before(0.5)

  def test_before_lets_a_hold_run_out = assert_equal [2.0, 5.0], [DEAL.hold(5.0).before(1.5).finish, DEAL.hold(5.0).before(3.0).finish]

  def test_from_starts_over_where_the_motion_is
    track = DEAL.from(1.5).key(2.5, x: 0.0)

    assert_equal [1.0, 1.5, 2.5], track.keys.map(&:time)
    assert_equal 400.0, track.at(2.0)[:x]
  end

  def test_from_stops_every_channel_and_forgets_the_rest = assert_equal [DEAL.at(1.25)] * 2, [DEAL.key(3.0, y: 0.0).from(1.25).at(1.25), DEAL.key(3.0, y: 0.0).from(1.25).at(9.0)]

  def test_from_leaves_the_time_before_it_as_it_was = assert_equal [DEAL.at(1.1), DEAL.at(1.4)], [DEAL.from(1.5).at(1.1), DEAL.from(1.5).at(1.4)]

  def test_from_a_time_before_the_first_key_changes_nothing = assert_equal DEAL, DEAL.from(0.0)

  def test_thousands_of_finished_moves_take_no_longer_to_ask
    track = (1..2000).reduce(Track.new.key(0.0, x: 0.0, y: 0.0)) { |long, second| long.key(second.to_f, x: second * 10.0) }

    { 1.5 => 15.0, 1999.5 => 19_995.0 }.each do |time, x|
      asked = Asked.new(time)

      assert_equal({ x:, y: 0.0 }, track.at(asked))
      assert_operator asked.comparisons, :<, 40
    end
  end

  def test_one_channel_answers_the_number_that_the_whole_track_has_for_it = (10..30).each do |tenths|
    assert_equal DEAL.at(tenths / 10.0), DEAL.at(1.0).keys.to_h { |name| [name, DEAL[name].at(tenths / 10.0)] }
  end

  def test_one_channel_has_the_first_keys_number_before_it = assert_equal [500.0, 500.0], [DEAL[:y].at(0.5), DEAL[:y].at(-Float::INFINITY)]

  def test_one_channel_waits_at_its_first_number_when_an_earlier_key_does_not_name_it = assert_equal [500.0, 0.0], [DEAL.key(0.0, x: 0.0)[:y].at(-1.0), DEAL.key(0.0, x: 0.0)[:x].at(-1.0)]

  def test_asking_for_a_channel_the_track_does_not_have_is_an_error
    error = assert_raises(KeyError) { DEAL[:z] }

    assert_equal "no channel :z among [:x, :y, :flip, :layer]", error.message
    assert_raises(KeyError) { Track.new[:x] }
  end

  def test_starts_and_finishes_with_its_first_and_last_keys = assert_equal [1.0, 2.0], [DEAL.start, DEAL.finish]

  def test_an_empty_track_starts_and_finishes_at_0_and_is_nowhere = assert_equal [0.0, 0.0, nil, nil], [Track.new.start, Track.new.finish, Track.new.last, Track.new.at(0.0)]
end
