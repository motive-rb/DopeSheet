# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class PublicNamesTest < Minitest::Test
  # A class that's added without private_constant shows up here, where someone
  # has to decide that it's part of the contract.
  def test_code_outside_the_gem_can_name_what_a_caller_uses = assert_equal %i[Beat Clock Crossing Cue Dial Ease Fade Part Sheet Timeline Track Tween Typing Typist], DopeSheet.constants.sort

  def test_what_has_no_classes_of_its_own_to_name = assert_equal [[:CURVES], [], [], [], [], [], []], constants(DopeSheet::Ease, DopeSheet::Cue, DopeSheet::Dial, DopeSheet::Tween, DopeSheet::Typist, DopeSheet::Part, DopeSheet::Typing)

  def test_what_a_beat_a_fade_and_a_timeline_work_with_is_private = assert_equal [[:Position], [], [:Seconds, :Span]], constants(DopeSheet::Beat, DopeSheet::Fade, DopeSheet::Timeline)

  def test_how_crossings_are_found_is_private = assert_empty DopeSheet::Crossing.constants

  def test_how_a_clock_works_is_private = assert_empty DopeSheet::Clock.constants

  def test_how_a_sheet_works_is_private = assert_empty DopeSheet::Sheet.constants

  def test_how_a_track_works_is_private = assert_equal [:Key, :Move], DopeSheet::Track.constants.sort

  private def constants(*owners) = owners.map { it.constants.sort }
end
