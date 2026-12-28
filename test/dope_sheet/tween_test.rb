# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class TweenTest < Minitest::Test
  Tween = DopeSheet::Tween

  # A ring's radius growing from 1 to 1.9 in 0.36 seconds, settling as it goes.
  RING = Tween.new(from: 1.0, to: 1.9, duration: 0.36, ease: :out_cubic)

  def test_moves_from_its_first_number_to_its_last
    assert_equal [1.0, 1.9], [RING.at(0), RING.at(0.36)]
    assert_in_delta 1.7875, RING.at(0.18)
  end

  def test_holds_its_ends_before_and_after_it_moves = assert_equal [1.0, 1.9], [RING.at(-1), RING.at(5)]

  def test_without_an_ease_it_moves_steadily = assert_equal 5.0, Tween.new(from: 0, to: 10, duration: 2).at(1)

  def test_every_time_can_be_a_whole_number = assert_equal 5.0, Tween.new(from: 0, to: 10, duration: 2, start: 1).at(2)

  def test_whole_numbers_get_the_answers_that_floats_get
    answers = [[0, 10, 2, 1], [0.0, 10.0, 2.0, 1.0]].map do |from, to, duration, start|
      tween = Tween.new(from:, to:, duration:, start:)
      [tween, tween.at(2), tween.progress(2), tween.done?(3)].inspect
    end

    assert_equal(*answers)
  end

  def test_a_tween_that_starts_later_is_asked_at_the_same_times_as_everything_else
    later = RING.with(start: 2.0)

    assert_equal [1.0, RING.at(0.25), 1.9], [later.at(1.0), later.at(2.25), later.at(3.0)]
  end

  def test_progress_is_eased = assert_equal [0.0, 0.875, 1.0], [RING.progress(0), RING.progress(0.18), RING.progress(0.36)]

  def test_a_tween_with_no_duration_is_already_at_its_end = assert_equal [1.0, 1.9], [Tween.new(from: 1.0, to: 1.9, duration: 0).then { [it.progress(-1), it.at(-1)] }].flatten

  # From 0.1 for 0.2 seconds, which add up to a hair more than 0.3.
  def test_is_done_and_at_its_end_from_a_microsecond_before_it
    slide = Tween.new(from: 0.0, to: 10.0, duration: 0.2, start: 0.1)

    assert_equal [false, true], [slide.done?(0.299_998), slide.done?(0.3)]
    assert_equal [1.0, 10.0], [slide.progress(0.3), slide.at(0.3)]
  end

  def test_is_done_once_its_duration_has_passed = assert_equal [false, true, true], [RING.done?(0.35), RING.done?(0.36), RING.with(start: 1.0).done?(1.36)]
end
