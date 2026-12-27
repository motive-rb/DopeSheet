# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class SheetTest < Minitest::Test
  # A splash screen: a mark that fades in and out, and a click on each of
  # three half-second beats.
  BEAT = DopeSheet::Beat.new(length: 0.5)
  SPLASH = DopeSheet::Sheet.new(beat: BEAT)
    .put(:mark, DopeSheet::Fade.new(start: 0.0, finish: 2.0, fade_in: 0.25, fade_out: 0.5))
    .put(:card, DopeSheet::Track.new.key(0.0, x: 0.0).key(1.0, x: 10.0))
    .cue(BEAT.at(2), :click, pitch: 0.9)
    .cue(BEAT.at(0), :click, pitch: 1.2)
    .cue(BEAT.at(1), :click, pitch: 1.0)

  def test_says_where_each_part_is_at_a_time = assert_equal({ mark: 1.0, card: { x: 5.0 } }, SPLASH.at(0.5))

  def test_one_channel_of_a_track_is_a_part_like_any_other = assert_equal({ mark: 1.0, card: { x: 5.0 }, pitch: 5.0 }, SPLASH.put(:pitch, SPLASH[:card][:x]).at(0.5))

  def test_a_part_is_found_by_name = assert_instance_of DopeSheet::Fade, SPLASH[:mark]

  def test_keeps_its_cues_in_order_of_time = assert_equal [0.0, 0.5, 1.0], SPLASH.cues.map(&:time)

  def test_puts_the_cues_it_s_made_with_in_order
    cues = [2.0, 1.0, 1.0].zip(%i[late early next]).map { |time, name| DopeSheet::Cue.new(time:, name:) }

    assert_equal %i[early next middle late], DopeSheet::Sheet.new(cues:).cue(1.5, :middle).cues.map(&:name)
  end

  def test_lists_the_cues_that_fall_in_a_span
    assert_equal [1.2], SPLASH.cues_in(0.0...0.5).map { it.details[:pitch] }
    assert_equal [1.2, 1.0], SPLASH.cues_in(0.0..0.5).map { it.details[:pitch] }
    assert_equal [1.0, 0.9], SPLASH.cues_in(0.25..).map { it.details[:pitch] }
  end

  def test_of_cues_at_one_time_the_one_cued_first_comes_first
    sheet = SPLASH.cue(0.5, :flash)

    assert_equal %i[click flash], sheet.cues_in(0.5..0.5).map(&:name)
  end

  # Each cue is less than a microsecond before or after its frame, as adding up
  # times can leave it. A game asks for the cues of one frame after another.
  def test_each_frame_gives_the_cues_that_fall_on_it_and_no_other_does
    random = Random.new(7)
    sheet = (1..300).reduce(DopeSheet::Sheet.new) { |cued, frame| cued.cue((frame / 60.0) + random.rand(-0.000_000_9..0.000_000_9), :step, frame:) }
    given = (0..300).flat_map { |frame| sheet.cues_in((frame / 60.0)...((frame + 1) / 60.0)).map { [frame, it.details[:frame]] } }

    assert_equal (1..300).map { [it, it] }, given
  end

  def test_a_range_starts_and_ends_with_the_cues_within_a_microsecond_of_its_ends
    sheet = DopeSheet::Sheet.new.cue(0.3, :early).cue(0.1 + 0.2, :late)
    ranges = [(0.1 + 0.2).., (0.1 + 0.2)..0.3, 0.0..0.3, ..0.299_999_1, 0.0...(0.1 + 0.2), ...0.300_000_9, 0.300_001_9.., 0.0..0.299_998_1]

    assert_equal [2, 2, 2, 2, 0, 0, 0, 0], ranges.map { sheet.cues_in(it).size }
  end

  def test_of_cues_within_a_microsecond_the_one_cued_first_comes_first = assert_equal %i[stop start later], DopeSheet::Sheet.new.cue(0.300_002, :later).cue(0.1 + 0.2, :stop).cue(0.3, :start).cues.map(&:name)

  def test_a_cue_has_a_time_a_name_and_details = assert_equal({}, DopeSheet::Cue.new(time: 1.0, name: :thud).details)

  def test_a_sheet_needs_no_beat = assert_nil DopeSheet::Sheet.new.beat

  def test_an_empty_sheet_has_nothing_anywhere = assert_equal [{}, []], [DopeSheet::Sheet.new.at(1.0), DopeSheet::Sheet.new.cues_in(0.0..)]
end
