# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class TimelineTest < Minitest::Test
  Timeline = DopeSheet::Timeline
  Seconds = Timeline::Seconds

  FILM = Timeline.of(opening: 3.5, ending: 2.0)

  def test_scenes_follow_one_another_from_0
    assert_equal [0.0, 3.5, 5.5], [FILM.start_of(:opening), FILM.start_of(:ending), FILM.finish]
    assert_equal Timeline::Span.new(start: 3.5, length: 2.0), FILM[:ending]
  end

  def test_each_scene_ends_where_the_next_starts = assert_equal [3.5, 5.5], [FILM.end_of(:opening), FILM.end_of(:ending)]

  def test_says_which_scene_a_time_falls_in_and_how_far_into_it = assert_equal [[:opening, 3.4], [:ending, 0.0]], [FILM.at(3.4), FILM.at(3.5)]

  def test_time_into_a_scene_is_counted_to_the_microsecond = assert_equal [:ending, 0.1], FILM.at(3.6)

  # Scenes of whole numbers of frames, whose lengths add up to a hair before or
  # after the frame that each cut is on.
  def test_a_cut_on_a_frame_is_never_a_frame_late = [24, 30, 60].each do |rate|
    random = Random.new(rate)
    frames = (:a..:z).to_h { [it, random.rand(1..200)] }
    film = Timeline.of(**frames.transform_values { it.fdiv(rate) })
    cuts = frames.values.each_with_index.map { |_, scenes| frames.values.first(scenes).sum.fdiv(rate) }

    assert_equal frames.keys.map { [it, 0.0] }, cuts.map { film.at(it) }, rate
    assert_equal frames.keys.map { [it, 0.0] }, cuts.map { film.at(it.round(6)) }, rate
  end

  def test_a_scene_has_not_started_more_than_a_microsecond_before_it = assert_equal [[:opening, 3.499998], [:ending, 0.0]], [FILM.at(3.499998), FILM.at(3.4999991)]

  def test_the_last_scene_goes_on = assert_equal [:ending, 6.5], FILM.at(10.0)

  def test_before_the_first_scene_there_is_none = assert_nil FILM.at(-1.0)

  def test_a_timeline_without_scenes_finishes_at_0 = assert_equal 0.0, Timeline.of.finish

  def test_an_unknown_name_is_an_error = assert_raises(KeyError) { FILM.end_of(:middle) }

  def test_lines_share_the_time_between_two_times_by_their_shares
    script = Timeline.sharing({ a: 1, b: 3 }, from: 2.0, to: 10.0)

    assert_equal [2.0, 4.0, 10.0], [script.start_of(:a), script.start_of(:b), script.end_of(:b)]
  end

  def test_a_line_held_for_seconds_keeps_its_length_and_the_rest_share_what_is_left
    script = Timeline.sharing({ a: 1, b: Seconds.new(3.0), c: 1 }, from: 0.0, to: 10.0)

    assert_equal [3.5, 6.5], [script.start_of(:b), script.end_of(:b)]
  end
end
