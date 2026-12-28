# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class MomentTest < Minitest::Test
  Moment = DopeSheet.const_get(:Moment)

  FOREVER = Float::INFINITY

  def test_a_moment_has_come_at_its_time_and_after_it = assert_equal [true, true, false], [2.0, 9.0, 1.0].map { Moment.come?(2.0, it) }

  def test_a_time_within_a_microsecond_counts_as_the_moment = assert_equal [true, true], [Moment.come?(0.1 + 0.2, 0.3), Moment.come?(1000.0, 999.9999991)]

  def test_a_time_exactly_a_microsecond_before_counts_as_the_moment = assert Moment.come?(Moment::GRAIN, 0.0)

  def test_a_time_more_than_a_microsecond_before_the_moment_does_not = assert_equal [false, false], [Moment.come?(2.0, 1.9999989), Moment.come?(1000.0, 999.9999989)]

  # As Floats, 3.000001 is a hair more than a microsecond after 3.0, and adding a
  # microsecond to 3.0 rounds to it.
  def test_a_hair_more_than_a_microsecond_is_too_far = assert_equal [3.000001, true], [3.0 + Moment::GRAIN, Moment.to_come?(3.000001, 3.0)]

  def test_a_moment_is_either_to_come_or_has_come = [1.0, 1.9999989, 1.9999991, 2.0, 3.0].each { refute_equal Moment.come?(2.0, it), Moment.to_come?(2.0, it) }

  def test_what_was_forever_ago_has_come_at_every_time = assert_equal [true, true], [Moment.come?(-FOREVER, 0.0), Moment.come?(-FOREVER, -FOREVER)]

  def test_what_never_comes_is_always_to_come = assert_equal [true, false], [Moment.to_come?(FOREVER, 1e9), Moment.to_come?(FOREVER, FOREVER)]
end
