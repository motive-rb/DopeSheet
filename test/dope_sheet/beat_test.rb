# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class BeatTest < Minitest::Test
  Beat = DopeSheet::Beat

  # A twelve-frame beat at 24 frames a second.
  HALF_SECOND = Beat.new(length: 0.5)

  def test_says_when_a_count_of_beats_falls = assert_equal [0.0, 1.5, 1.75], [HALF_SECOND.at(0), HALF_SECOND.at(3), HALF_SECOND.at(3.5)]

  def test_says_which_beat_a_time_is_on = assert_equal [0.0, 6.0, 6.5, -1.0], [0.0, 3.0, 3.25, -0.5].map { HALF_SECOND.count(it) }

  def test_every_time_can_be_a_whole_number = assert_equal 1.5, Beat.new(length: 2, origin: 4).count(7)

  def test_whole_numbers_get_the_answers_that_floats_get
    answers = [[2, 4, 7], [2.0, 4.0, 7.0]].map do |length, origin, time|
      beat = Beat.new(length:, origin:, bar: 4)
      [beat, beat.at(3), beat.count(time), beat.time(bar: 2), beat.position(time), beat.nearest(time), beat.within(origin..time)].inspect
    end

    assert_equal(*answers)
  end

  def test_counting_is_the_way_back_from_when_a_beat_falls = [HALF_SECOND, Beat.new(length: 0.1), Beat.new(length: 60 / 130.0, origin: 1.7)].product((-40..400).map { it / 4.0 }) do |beat, count|
    assert_in_delta count, beat.count(beat.at(count)), 0.000_001, [beat, count]
  end

  # As Floats, 0.3 / 0.1 is a hair less than 3.
  def test_a_time_within_a_microsecond_of_a_beat_is_on_it = assert_equal [3.0, 3.0, 3.0], [0.3, 0.2999991, 0.3000009].map { Beat.new(length: 0.1).count(it) }

  def test_a_time_further_from_a_beat_is_not_on_it = assert_operator Beat.new(length: 0.1).count(0.299998), :<, 3

  def test_finds_the_nearest_beat_to_a_time = assert_equal [7.5, 8.0], [HALF_SECOND.nearest(7.7), HALF_SECOND.nearest(7.8)]

  def test_lists_the_beats_that_fall_in_a_span = assert_equal [1.0, 1.5, 2.0, 2.5], HALF_SECOND.within(0.75...3.0)

  def test_a_span_that_ends_on_a_beat_includes_it_when_closed = assert_equal [2.0, 2.5, 3.0], HALF_SECOND.within(2.0..3.0)

  # At 60 frames a second, beats every 10 frames from frame 6, half of which fall
  # a hair before their frames.
  def test_each_frame_gives_the_beat_that_falls_on_it_and_no_other_does
    beats = Beat.new(length: 10 / 60.0, origin: 0.1)
    frames = (0..1000).flat_map { |frame| beats.within((frame / 60.0)...((frame + 1) / 60.0)).map { frame } }

    assert_equal 6.step(1000, 10).to_a, frames
  end

  def test_a_closed_span_ends_with_a_beat_within_a_microsecond_of_its_end = assert_equal [0.2, 0.1 + 0.2], Beat.new(length: 0.1).within(0.15..0.3)

  def test_a_span_between_beats_has_none = assert_empty HALF_SECOND.within(1.1..1.4)

  def test_beats_can_count_from_another_time_than_0
    bars = Beat.new(length: 2.0, origin: 19.5)

    assert_equal [19.5, 21.5, 23.5], bars.within(19.5...25.0)
    assert_equal [23.5, 17.5], [bars.at(2), bars.nearest(17.0)]
  end

  # Four beats of half a second to a bar, from 1 second on.
  MARCH = Beat.new(length: 0.5, origin: 1.0, bar: 4)

  def test_says_when_a_beat_of_a_bar_falls = assert_equal [1.0, 9.0, 10.0, 10.25], [MARCH.time(bar: 1), MARCH.time(bar: 5), MARCH.time(bar: 5, beat: 3), MARCH.time(bar: 5, beat: 3.5)]

  def test_says_which_beat_of_which_bar_a_time_is_on
    assert_equal [[1, 1.0], [5, 3.0], [5, 3.1], [5, 4.9]], places(1.0, 10.0, 10.05, 10.95)
    assert_equal [[2, 1.0], [2, 1.0]], places(3.0, 2.9999995)
  end

  def test_an_upbeat_has_a_place_before_the_first_bar
    assert_equal [[0, 4.0], [0, 1.0], [-1, 4.0]], places(0.5, -1.0, -1.5)
    assert_equal 0.5, MARCH.time(bar: 0, beat: 4)
  end

  def test_a_position_reads_as_musicians_say_it = assert_equal ["bar 5, beat 3", "bar 5, beat 3.1"], [10.0, 10.05].map { MARCH.position(it).to_s }

  def test_a_beat_that_the_bar_does_not_have_is_an_error = [5, 0, 0.9].each do |beat|
    assert_equal "there's no beat #{beat} in a bar of 4", assert_raises(ArgumentError) { MARCH.time(bar: 2, beat:) }.message
  end

  def test_a_bar_is_a_whole_number_of_beats = [0, -4, 3.5, "4", false].each do |bar|
    assert_equal "bar: is a whole number of beats, 1 or more, not #{bar.inspect}", assert_raises(ArgumentError) { Beat.new(length: 0.5, bar:) }.message
  end

  def test_bars_need_to_know_how_many_beats_are_in_one = [-> { HALF_SECOND.time(bar: 1) }, -> { HALF_SECOND.position(1.0) }].each do |ask|
    assert_equal "this beat wasn't told how many beats are in a bar, so give Beat.new a bar:, such as bar: 4", assert_raises(ArgumentError, &ask).message
  end

  def test_a_beat_that_starts_later_keeps_its_bars = assert_equal 11.0, MARCH.later(2.0).time(bar: 5)

  private def places(*times) = times.map { MARCH.position(it) }.map { [it.bar, it.beat] }
end
