# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "delegate"
require "dope_sheet"

class SheetOnSheetTest < Minitest::Test
  Sheet = DopeSheet::Sheet

  # Two scenes, each with a door of its own: one that slams, and one that lets
  # someone in to pour a drink.
  SLAMMING = DopeSheet::Tween.new(from: 90.0, to: 0.0, duration: 1.2)
  HOOK = Sheet.new.put(:door, SLAMMING).cue(1.2, :slam, pitch: 0.8)
  POUR = Sheet.new(beat: DopeSheet::Beat.new(length: 0.5))
    .put(:door, DopeSheet::Tween.new(from: 0.0, to: 90.0, duration: 1.0))
    .put(:level, DopeSheet::Track.new.key(1.0, x: 0.0).key(3.0, x: 100.0))
    .cue(0.0, :creak)
    .cue(1.0, :splash, side: :left)
    .cue(2.5, :clink)
  FILM = Sheet.new.put(:hook, HOOK).put(:pour, POUR, at: 7.0)
  HALF = DopeSheet::Clock.new(speed: DopeSheet::Dial.steady(0.5))

  # A performer of a caller's, who hops once a second, and lands with a thud.
  # Asked for a range of times, it does what most people would write.
  Hopper = Struct.new(:thuds) do
    include DopeSheet::Part

    def self.hopping(times) = new(times.map { DopeSheet::Cue.new(time: it, name: :thud, details: { due: it }) })

    def at(time) = (time % 1.0) * 10

    def cues_in(range) = thuds.select { range.cover?(it.time) }
  end

  # Another performer, whose class includes nothing of DopeSheet's.
  Tapper = Struct.new(:taps) do
    def at(time) = taps.count { it <= time }

    def cues_in(range) = taps.select { range.cover?(it) }.map { DopeSheet::Cue.new(time: it, name: :tap) }
  end

  # A part that only answers `at`, as any object can.
  Bare = Struct.new(:turns) { def at(time) = turns * time }

  def test_a_scene_s_own_time_starts_when_it_s_put = assert_equal [POUR.at(1.5), HOOK.at(8.5)], FILM.at(8.5).values_at(:pour, :hook)

  def test_two_scenes_can_each_have_a_door = assert_equal [90.0, 45.0], [FILM.at(0.0)[:hook][:door], FILM.at(7.5)[:pour][:door]]

  def test_a_scene_goes_on_before_it_starts = assert_equal({ door: 0.0, level: nil }, FILM.at(5.0)[:pour])

  def test_any_part_can_start_at_a_time
    sheet = Sheet.new.put(:door, SLAMMING, at: 2.0).put(:wheel, Bare.new(3.0), at: 1.0).put(:shot, FILM, at: -7.0)

    assert_equal({ door: 52.5, wheel: 4.5, shot: FILM.at(9.5) }, sheet.at(2.5))
  end

  def test_a_scene_s_cues_are_the_film_s_at_the_film_s_times
    assert_equal [[1.2, :slam, { pitch: 0.8 }], [7.0, :creak, {}], [8.0, :splash, { side: :left }], [9.5, :clink, {}]], FILM.cues.map { [it.time, it.name, it.details] }
    assert_equal %i[slam creak splash], FILM.cues_in(0.0...9.0).map(&:name)
    assert_equal %i[splash], FILM.cues_in(7.5..9.0).map(&:name)
  end

  def test_sheets_go_on_sheets_as_deep_as_you_like
    reel = Sheet.new.put(:film, FILM, at: 10.0)
    festival = Sheet.new.put(:opener, HOOK).put(:reel, reel, at: 100.0)

    assert_equal [1.2, 111.2, 117.0, 118.0, 119.5], festival.cues.map { it.time.round(9) }
    assert_equal POUR.at(1.5), festival.at(118.5)[:reel][:film][:pour]
  end

  def test_a_scene_put_at_another_time_moves_with_its_cues
    recut = FILM.put(:pour, POUR, at: 3.0)

    assert_equal [1.2, 3.0, 4.0, 5.5], recut.cues.map(&:time)
    assert_equal POUR.at(1.5), recut.at(4.5)[:pour]
  end

  def test_a_scene_s_cues_go_when_something_else_takes_its_name = assert_equal [%i[slam], [0.0, 1.0]], FILM.put(:pour, DopeSheet::Fade.new(start: 1.0)).then { |film| [film.cues.map(&:name), [film.at(0.0)[:pour], film.at(1.0)[:pour]]] }

  def test_a_part_that_s_put_at_0_is_the_part_itself = assert_same SLAMMING, Sheet.new.put(:door, SLAMMING, at: 0.0)[:door]

  # So a scene taken off the film can go back on it.
  def test_what_the_film_answers_for_a_part_goes_by_the_film_s_time
    pour = FILM[:pour]

    assert_equal [FILM.at(8.5)[:pour], FILM.at(8.5)[:pour][:door]], [pour.at(8.5), pour[:door].at(8.5)]
    assert_equal [7.0, 8.0, 9.5], pour.cues.map(&:time)
    assert_equal %i[slam creak splash gulp clink], FILM.put(:pour, pour.cue(8.5, :gulp)).cues.map(&:name)
  end

  def test_a_scene_s_beat_starts_with_it = assert_equal [7.2, 0.5, [7.2, 7.7]], Sheet.new.put(:pour, POUR, at: 7.2)[:pour].beat.then { [it.origin, it.length, it.within(7.0...8.0)] }

  def test_a_scene_with_no_beat_has_none_wherever_it_starts = assert_nil Sheet.new.put(:hook, HOOK, at: 7.0)[:hook].beat

  def test_something_that_moves_and_sounds_goes_on_a_sheet_in_one_step
    sheet = Sheet.new.put(:hopper, Hopper.hopping([1.0, 2.0, 3.0]), at: 0.5)

    assert_in_delta 2.5, sheet.at(1.75)[:hopper], 1e-9
    assert_equal [1.5, 2.5, 3.5], sheet.cues.map(&:time)
    assert_equal [2.0], sheet.cues_in(1.6..2.5).map { it.details[:due] }
  end

  def test_whatever_answers_cues_in_brings_its_cues_along
    tapper = Tapper.new([1.0, 2.0])
    late = Sheet.new.put(:tapper, tapper, at: 0.5)

    assert_equal [[1.0, 2.0], [1.5, 2.5], [3.0, 5.0]], [Sheet.new.put(:tapper, tapper), late, late.on(HALF)].map { |sheet| sheet.cues.map(&:time) }
    assert_equal [2.0, 4.0], DopeSheet::Clocked.new(part: tapper, clock: HALF).cues_in(0.0..9.0).map(&:time)
    assert_equal [2.5, { tapper: 2 }], [late.latest(:tap, 3.0).time, late.at(3.0)]
  end

  def test_a_scene_in_a_wrapper_keeps_its_cues = assert_equal [8.2], Sheet.new.put(:hook, SimpleDelegator.new(HOOK), at: 7.0).cues.map(&:time)

  def test_a_part_that_never_said_what_its_cues_are_has_none
    wheel = Struct.new(:turns) do
      include DopeSheet::Part

      def at(time) = turns * time
    end.new(1.0)
    sheet = Sheet.new.put(:door, SLAMMING).put(:wheel, wheel, at: 1.0).put(:bare, Bare.new(1.0)).cue(1.0, :knock)

    assert_equal [%i[knock], %i[knock]], [sheet.cues.map(&:name), sheet.on(HALF).cues.map(&:name)]
    assert_empty [SLAMMING, wheel, wheel.on(HALF), SLAMMING.on(HALF)].flat_map { it.cues_in(0.0..9.0) }
  end

  # Each cue is less than a microsecond off its frame, as adding up times can leave
  # it, and so is each scene's start. The hopper's range includes only what's in it.
  def test_each_frame_gives_the_cues_that_fall_on_it_and_no_other_does = [1, 2, 3].each do |seed|
    random = Random.new(seed)
    near = -> (frame) { (frame / 60.0) + random.rand(-0.000_000_4..0.000_000_4) }
    scene = (0..60).reduce(Sheet.new) { |sheet, frame| sheet.cue(near.(frame), :step, frame:) }
    film = Sheet.new.put(:scene, scene, at: near.(30)).put(:hopper, Hopper.hopping((0..60).map { near.(it) }), at: near.(90))
    given = (0..151).map { |frame| film.cues_in((frame / 60.0)...((frame + 1) / 60.0)).size }

    assert_equal [*[0] * 30, *[1] * 60, 2, *[1] * 60, 0], given
  end

  def test_of_cues_at_one_time_those_of_the_parts_come_first_in_the_order_they_were_put
    knock = Sheet.new.cue(1.0, :knock)
    sheet = Sheet.new.cue(2.0, :music).put(:late, knock, at: 1.0).put(:hopper, Hopper.hopping([2.0])).put(:early, Sheet.new.cue(2.0, :early))

    assert_equal %i[knock thud early music], sheet.cues.map(&:name)
    assert_equal %i[knock thud early music], sheet.cues_in(2.0..2.0).map(&:name)
    assert_equal %i[knock thud early music], sheet.on(HALF).cues.map(&:name)
  end

  def test_a_film_on_a_clock_gives_each_scene_s_cues_once
    slowed = FILM.put(:hopper, Hopper.hopping([1.0]), at: 2.0).cue(0.5, :music).on(HALF)

    assert_equal [[1.0, :music], [2.4, :slam], [6.0, :thud], [14.0, :creak], [16.0, :splash], [19.0, :clink]], slowed.cues.map { [it.time.round(9), it.name] }
    assert_equal POUR.at(1.5), slowed.at(17.0)[:pour]
    assert_equal [14.0, 16.0, 19.0], slowed[:pour].cues.map { it.time.round(9) }
    assert_equal %i[music slam thud], slowed.put(:pour, SLAMMING).cues.map(&:name)
  end

  def test_a_scene_on_a_clock_can_start_at_a_time
    film = Sheet.new.put(:pour, POUR.on(HALF), at: 7.0).cue(8.0, :music)

    assert_equal [[7.0, :creak], [8.0, :music], [9.0, :splash], [12.0, :clink]], film.cues.map { [it.time.round(9), it.name] }
    assert_equal POUR.at(1.5), film.at(10.0)[:pour]
  end

  def test_a_cue_says_which_way_it_runs_wherever_its_scene_starts = assert_equal [:backward], Sheet.new.put(:hook, HOOK.on(DopeSheet::Clock.new(speed: DopeSheet::Dial.steady(-1.0))), at: 7.0).cues.map(&:direction)

  # What moves and sounds keeps its cues on a clock, off a sheet too.
  def test_a_part_of_yours_keeps_its_cues_on_a_clock = assert_equal [[2.0, 4.0], [4.0]], [Hopper.hopping([1.0, 2.0]).on(HALF).cues_in(0.0..9.0), Hopper.hopping([1.0, 2.0]).on(HALF).cues_in(2.1..9.0)].map { |cues| cues.map { it.time.round(9) } }

  # A scene that loops every 2 seconds, forever.
  def test_a_scene_without_end_can_go_on_a_film
    film = FILM.put(:loop, HOOK.on(DopeSheet::Clock.new(time: Struct.new(:lap) { def at(time) = time % lap }.new(2.0))), at: 0.5)

    assert_equal [[1.2, :slam], [1.7, :slam], [3.7, :slam]], film.cues_in(0.0..5.0).map { [it.time.round(6), it.name] }
    assert_raises(ArgumentError) { film.cues }
  end
end
