# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"
require "asked"

class SheetLatestTest < Minitest::Test
  Clock = DopeSheet::Clock
  Sheet = DopeSheet::Sheet

  # Someone who walks, and hums.
  WALK = Sheet.new
    .cue(2.0, :land, foot: :left)
    .cue(4.1, :land, foot: :right)
    .cue(5.0, :hum)
    .cue(6.22, :land, foot: :left)
    .cue(8.0, :land, foot: :right)
  HALF = Clock.new(speed: DopeSheet::Dial.steady(0.5))

  # A performer of a caller's, who counts how often someone asks for his cues.
  Drummer = Struct.new(:beats, :asked) do
    include DopeSheet::Part

    def self.drumming(times) = new(times.map { DopeSheet::Cue.new(time: it, name: :beat) }, [])

    def at(time) = time % 1.0

    def cues_in(range) = beats.select { range.cover?(it.time) }.tap { asked << range }
  end

  def test_says_how_long_ago_a_cue_fell = assert_equal [0.18, 1.4, 0.0], [WALK.since(:land, 6.4), WALK.since(:hum, 6.4), WALK.since(:land, 8.0)]

  def test_answers_the_cue_itself = assert_equal [6.22, { foot: :left }], WALK.latest(:land, 6.4).then { [it.time, it.details] }

  def test_before_the_first_there_is_none = assert_equal [nil, nil, nil], [WALK.latest(:land, 0.0), WALK.since(:land, 0.0), WALK.since(:hum, 4.9)]

  # As Floats, 0.1 + 0.2 comes after 0.3.
  def test_a_cue_at_that_very_time_has_fallen
    sheet = Sheet.new.cue(0.1 + 0.2, :land).cue(0.4, :land)

    assert_equal [0.0, 0.0, 0.099_998, nil], [0.3, 0.299_999_1, 0.399_998, 0.299_998].map { sheet.since(:land, it) }
  end

  def test_of_cues_at_one_time_it_answers_the_last
    sheet = Sheet.new.cue(1.0, :land, foot: :left).cue(1.0, :land, foot: :right).cue(1.0, :hum)

    assert_equal :right, sheet.latest(:land, 1.0).details[:foot]
    assert_equal :right, Sheet.new.put(:walk, sheet).put(:late, WALK, at: 1.0).latest(:land, 1.0).details[:foot]
  end

  # Cued the other way round, and within a microsecond, so they stay as they were
  # cued. Only the earlier has fallen by then.
  def test_a_cue_has_fallen_though_one_before_it_on_the_sheet_has_not = assert_equal :early, Sheet.new.cue(1.000_000_8, :land, was: :late).cue(1.0, :land, was: :early).latest(:land, 0.999_999_5).details[:was]

  def test_a_name_that_no_cue_has_is_an_error = [WALK, Sheet.new, Sheet.new.put(:walk, WALK).on(HALF), Sheet.new.put(:drummer, Drummer.drumming([1.0]))].each do |sheet|
    [:latest, :since].each { |ask| assert_equal "no cue named :lnad", assert_raises(KeyError) { sheet.public_send(ask, :lnad, 6.4) }.message }
  end

  def test_the_cues_of_a_scene_count_at_the_film_s_times
    film = Sheet.new.put(:walk, WALK).put(:chase, WALK, at: 10.0).put(:drummer, Drummer.drumming([1.0, 2.0]), at: 20.0).cue(12.5, :land, foot: :both)

    assert_equal [[8.0, :right], [12.0, :left], [12.5, :both], [18.0, :right]], [11.0, 12.0, 13.0, 30.0].map { film.latest(:land, it).then { |cue| [cue.time, cue.details[:foot]] } }
    assert_equal [nil, 0.25, 8.0], [20.5, 21.25, 30.0].map { film.since(:beat, it) }
  end

  def test_a_cue_falls_each_time_a_clock_passes_it
    back = WALK.on(Clock.new(speed: DopeSheet::Dial.steady(1.0).turn(-1.0, at: 3.0, over: 0.0)))

    assert_equal [[2.0, :forward], [2.0, :forward], [4.0, :backward]], [2.5, 3.9, 9.0].map { back.latest(:land, it).then { |cue| [cue.time, cue.direction] } }
    assert_equal [nil, 1.0, 0.8], [3.9, 5.0, 9.0].map { WALK.on(HALF).since(:land, it) }
  end

  def test_a_cue_that_a_clock_never_gets_to_has_not_fallen = assert_nil WALK.on(Clock.new(speed: DopeSheet::Dial.steady(1.0).turn(0.0, at: 1.0, over: 0.0))).since(:hum, 60.0)

  # A scene that loops every 3 seconds, forever, beside one that doesn't.
  def test_a_scene_without_end_only_keeps_its_own_names_from_an_answer
    film = Sheet.new.put(:walk, WALK).put(:loop, Sheet.new.cue(1.0, :drip).on(Clock.new(time: Struct.new(:lap) { def at(time) = time % lap }.new(3.0))))

    assert_equal 0.18, film.since(:land, 6.4)
    assert_equal "the part that tells this clock may never stop, so ask about a range with two ends", assert_raises(ArgumentError) { film.since(:drip, 6.4) }.message
  end

  # On sheets of every kind, against a search of everything that has fallen.
  def test_agrees_with_a_search_of_the_whole_sheet = 20.times do |seed|
    random = Random.new(seed)
    scene = -> { 30.times.reduce(Sheet.new) { |sheet, index| sheet.cue((random.rand(0..100) / 10.0) + random.rand(-0.000_000_9..0.000_000_9), %i[land hum].sample(random:), index:) } }
    clock = Clock.new(speed: DopeSheet::Dial.steady(1.0).turn(random.rand(-1.0..1.0), at: 5.0, over: 1.0))
    film = scene.().put(:one, scene.(), at: random.rand(9.0)).put(:other, scene.().on(clock)).put(:drummer, Drummer.drumming([1.0, 2.0]))

    [film, film.on(clock), Sheet.new.put(:film, Sheet.new.put(:film, film, at: random.rand(3.0)), at: random.rand(3.0))].each do |sheet|
      all = Sheet.new(cues: sheet.cues)
      [*Array.new(20) { random.rand(-1.0..25.0) }, *Array.new(20) { random.rand(0..200) / 10.0 }].each do |time|
        assert_equal [all.cues_in(..time).select { it.name == :land }.last], [sheet.latest(:land, time)], [seed, time]
      end
    end
  end

  # How many comparisons of a cue's time with another an answer takes.
  def test_a_sheet_with_thousands_of_cues_answers_as_quickly_as_one_with_ten = [10, 10_000].each do |size|
    times = Array.new(size) { Asked.new(it.to_f) }
    sheet = Sheet.new(cues: times.each_with_index.map { |time, index| DopeSheet::Cue.new(time:, name: (index == 3) ? :hum : :land) })
    film = Sheet.new.put(:walk, sheet, at: 1.0)
    before = times.sum(&:comparisons)

    assert_equal [size - 1.0, 3.0, 3.0], [sheet.latest(:land, 1e6).time.to_f, sheet.latest(:hum, 1e6).time.to_f, film.latest(:hum, 1e6).time - 1.0]
    assert_operator times.sum(&:comparisons) - before, :<, 40, size
  end

  def test_what_a_clock_or_a_part_of_yours_gives_is_worked_out_once
    asked = 0
    curve = -> (progress) { (asked += 1) && progress }
    drummer = Drummer.drumming([1.0, 2.0])
    clock = Clock.new(time: DopeSheet::Track.new.key(0.0, time: 0.0).move(0.0, over: 9.0, ease: curve, time: 9.0)[:time])
    film = Sheet.new.put(:walk, WALK.on(clock)).put(:drummer, drummer)
    film.since(:land, 6.4)
    before = [asked, drummer.asked.size]

    assert_equal [0.18, 4.4], [film.since(:land, 6.4), film.since(:beat, 6.4)]
    assert_equal before, [asked, drummer.asked.size]
  end

  def test_a_sheet_can_be_saved_and_loaded_once_it_s_been_asked
    film = Sheet.new.put(:walk, WALK, at: 1.0).put(:drummer, Drummer.drumming([1.0])).cue(1.0, :hum).on(HALF)
    ago = film.since(:beat, 6.4)
    loaded = Marshal.load(Marshal.dump(film))

    assert_equal [ago, film.cues], [loaded.since(:beat, 6.4), loaded.cues]
  end
end
