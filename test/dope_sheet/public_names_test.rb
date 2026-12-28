# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class PublicNamesTest < Minitest::Test
  def test_what_a_beat_a_fade_and_a_timeline_work_with_is_private = assert_equal [[:Position], [], [:Seconds, :Span]], constants(DopeSheet::Beat, DopeSheet::Fade, DopeSheet::Timeline)

  def test_how_crossings_are_found_is_private = assert_empty DopeSheet::Crossing.constants

  private def constants(*owners) = owners.map { it.constants.sort }
end
