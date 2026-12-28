# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

# Times that are meant to be the same, and round to a hair apart: 0.3, and the
# sum of 0.1 and 0.2, which is LATE by comparison.
class TrackMomentsTest < Minitest::Test
  Track = DopeSheet::Track

  LATE = 0.1 + 0.2
  STILL = Track.new.key(0.0, x: 0.0, y: 0.0)

  def test_a_track_has_begun_from_a_microsecond_before_its_first_key = assert_equal [nil, { x: 1.0 }], [0.299_998, 0.3].map { Track.new.key(LATE, x: 1.0).at(it) }

  def test_a_move_can_start_a_microsecond_before_the_first_key = assert_equal [1.0, 2.0], [0.3, 1.3].map { Track.new.key(LATE, x: 1.0).move(0.3, over: 1.0, x: 2.0).at(it)[:x] }

  def test_a_move_has_arrived_from_a_microsecond_before_its_end = assert_equal [10.0, 10.0], [0.3, 9.0].map { STILL.move(0.1, over: 0.2, x: 10.0).at(it)[:x] }

  def test_a_cut_comes_from_a_microsecond_before_its_time = assert_equal [0.0, 7.0], [0.299_998, 0.3].map { STILL.move(LATE, over: 0.0, x: 7.0).at(it)[:x] }

  def test_an_amount_adds_to_the_move_that_starts_with_it = [[0.3, LATE], [LATE, 0.3]].each do |move, amount|
    one = STILL.move(move, over: 1.0, x: 10.0).move_by(amount, over: 0.5, x: 5.0)
    other = STILL.move_by(amount, over: 0.5, x: 5.0).move(move, over: 1.0, x: 10.0)

    assert_equal [15.0, 15.0], [one.last[:x], other.last[:x]]
  end

  def test_of_two_moves_that_start_together_the_one_added_later_takes_over = [[0.3, LATE], [LATE, 0.3]].each do |first, second|
    track = STILL.move(first, over: 0.5, x: 10.0).move(second, over: 1.0, ease: :smooth, x: 4.0)

    assert_equal [0.0, 4.0], [track.at(0.3)[:x], track.last[:x]]
    assert_in_delta STILL.move(0.3, over: 1.0, ease: :smooth, x: 4.0).at(0.8)[:x], track.at(0.8)[:x]
  end

  def test_a_key_that_arrives_when_another_channel_does_leaves_when_the_track_last_arrived_before_that = assert_equal [0.5, 1.0], [0.15, 0.3].map { STILL.move(0.1, over: 0.2, x: 1.0).key(0.3, y: 1.0).at(it)[:y].round(9) }

  def test_a_key_at_the_time_of_a_hold_is_a_cut = assert_equal [0.0, 1.0], [0.299_998, 0.3].map { STILL.hold(LATE).key(0.3, y: 1.0).at(it)[:y] }

  def test_a_key_at_the_time_of_a_cut_of_its_channel_takes_its_place = assert_equal [0.0, 1.0], [0.299_998, 0.3].map { STILL.move(LATE, over: 0.0, x: 7.0).key(0.3, x: 1.0).at(it)[:x] }

  def test_a_key_among_others_ends_on_the_later_of_two_keys_at_one_time = assert_equal [5.0, 5.0], [0.3, 9.0].map { STILL.key(LATE, x: 10.0).key(0.3, x: 5.0).at(it)[:x] }

  def test_before_keeps_what_starts_within_a_microsecond_after_it = assert_equal [2.0, 0.0], [0.3, 0.299_998].map { STILL.move(LATE, over: 1.0, x: 2.0).before(it).last[:x] }

  def test_before_keeps_a_key_whose_move_leaves_within_a_microsecond_after_it
    track = STILL.hold(LATE).key(1.0, x: 2.0).before(0.3)

    assert_equal [[0.0, LATE, 1.0], 2.0], [track.keys.map(&:time), track.last[:x]]
  end

  def test_from_takes_the_place_of_a_key_at_that_time = assert_equal [[0.0, LATE]] * 2, [0.3, LATE].map { STILL.key(it, x: 1.0).from(LATE).keys.map(&:time) }

  def test_from_stops_a_channel_as_a_cut_comes = assert_equal [7.0, 0.0], [0.3, 0.299_998].map { STILL.move(LATE, over: 0.0, x: 7.0).from(it).last[:x] }

  # Any plan of moves, amounts, and keys on tenths of a second gives the same
  # answers on a tenth when each time in it, and the one asked about, is up to
  # 0.4 microseconds off. The steepest curve goes 60 in a tenth of a second.
  def test_a_time_that_is_off_by_less_than_a_microsecond_changes_no_answer = 300.times do |seed|
    plan = Plan.new(Random.new(seed))
    exact = plan.track { it }
    rough = plan.track { it + plan.random.rand(-0.000_000_4..0.000_000_4) }

    assert_equal exact.keys.map(&:time), rough.keys.map { it.time.round(5) }, seed
    (0..30).each do |tenth|
      time = tenth / 10.0
      asked = time + plan.random.rand(-0.000_000_4..0.000_000_4)

      exact.at(time).each { |channel, number| assert_in_delta number, rough.at(asked)[channel], 0.05, [seed, time, channel, plan.steps] }
    end
  end

  # A random plan, which can be carried out with other times.
  class Plan
    WAYS = %i[key move move_by hold before from].freeze
    CURVES = %i[linear smooth out_cubic out_back in_out_sine].freeze

    attr_reader :random, :steps

    def initialize(random)
      @random = random
      @steps = Array.new(6) { [WAYS.sample(random:), random.rand(20) / 10.0, random.rand(6) / 10.0, CURVES.sample(random:), %i[x y].sample(random:), random.rand(-20..20)] }
    end

    def track(&) = steps.reduce(STILL) { |track, step| add(track, *step, &) }

    private def add(track, way, tenth, over, ease, channel, number)
      time = yield tenth
      case way
      when :hold, :before, :from then track.public_send(way, time)
      when :key then track.key(time, ease:, **{ channel => number })
      else track.public_send(way, time, over:, ease:, **{ channel => number })
      end
    end
  end
  private_constant :Plan
end
