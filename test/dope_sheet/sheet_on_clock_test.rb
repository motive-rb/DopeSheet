# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class SheetOnClockTest < Minitest::Test
  Clock = DopeSheet::Clock
  Dial = DopeSheet::Dial
  Sheet = DopeSheet::Sheet
  Track = DopeSheet::Track

  # A door that opens in a second and slams at 3, and steps on the way to it.
  DOOR = DopeSheet::Tween.new(from: 0.0, to: 90.0, duration: 1.0)
  SCENE = Sheet.new(beat: DopeSheet::Beat.new(length: 0.5))
    .put(:door, DOOR)
    .cue(0.0, :step, foot: :left)
    .cue(1.0, :step, foot: :right)
    .cue(3.0, :slam, pitch: 0.8)

  # A part of a caller's: anything that answers `at`.
  Own = Struct.new(:curve) { def at(time) = curve.call(time) }

  def test_says_where_each_part_is_by_the_clock = assert_equal [{ door: 45.0 }, { door: 90.0 }], [1.0, 9.0].map { SCENE.on(at_speed(0.5)).at(it) }

  def test_each_cue_comes_when_the_clock_reaches_it = assert_equal [[0.0, :step, { foot: :left }], [2.0, :step, { foot: :right }], [6.0, :slam, { pitch: 0.8 }]], SCENE.on(at_speed(0.5)).cues.map { [it.time, it.name, it.details] }

  def test_a_scene_that_slows_down_is_heard_as_it_is_seen
    slowed = SCENE.on(Clock.new(speed: Dial.steady(1.0, ease: :smooth).turn(0.1, at: 2.0, over: 0.5)))

    assert_equal [0.0, 1.0], slowed.cues_in(0.0...6.0).map(&:time)
    assert_in_delta 2.5 + ((3.0 - 2.275) / 0.1), slowed.cues_in(6.0..).first.time, 0.001
  end

  def test_a_clock_at_full_speed_changes_nothing
    random = Random.new(11)
    scene = (1..300).reduce(Sheet.new) { |sheet, index| sheet.cue((random.rand(0..200) * 0.05) + random.rand(-0.000_000_9..0.000_000_9), :step, index:) }

    assert_equal scene.cues, scene.on(at_speed(1.0)).cues
    assert_equal scene.cues_in(2.0...3.0), scene.on(at_speed(1.0)).cues_in(2.0...3.0)
  end

  def test_a_clock_that_passes_a_cue_again_gives_it_again
    replay = SCENE.on(going([0.0, 0.0], [4.0, 4.0], [4.0, 2.0], [6.0, 4.0]))

    assert_equal [[0.0, :step], [1.0, :step], [3.0, :slam], [5.0, :slam]], replay.cues.map { [it.time, it.name] }
    assert_equal %i[forward] * 4, replay.cues.map(&:direction)
  end

  def test_a_cue_says_that_time_ran_backward
    back = SCENE.on(Clock.new(speed: Dial.steady(1.0).turn(-1.0, at: 2.0, over: 0.0)))

    assert_equal [[0.0, :forward], [1.0, :forward], [3.0, :backward], [4.0, :backward]], back.cues.map { [it.time, it.direction] }
  end

  def test_a_scene_that_runs_backward_twice_runs_forward = assert_equal [[0.0, :forward], [1.0, :forward], [3.0, :forward]], SCENE.on(at_speed(-1.0)).on(at_speed(-1.0)).cues.map { [it.time, it.direction] }

  def test_a_cue_runs_forward_unless_a_clock_turns_it_round = assert_equal [:forward], SCENE.cues.map(&:direction).uniq

  # From 0.5 to 2.0, and from 2.5 to 3.0, where the slam is.
  def test_a_jump_passes_over_what_is_between
    cut = SCENE.on(going([0.0, 0.0], [0.5, 0.5], [0.5, 2.0], [1.0, 2.5], [1.0, 3.0], [2.0, 4.0]))

    assert_equal [[0.0, :step], [1.0, :slam]], cut.cues.map { [it.time, it.name] }
  end

  # Cut at the very moment of the slam, the shot ends before it, as `0.0...3.0` does.
  def test_a_jump_away_from_a_cue_comes_before_it = [0.0, 0.000_000_5, -0.000_000_5].each do |off|
    assert_equal %i[step step], SCENE.on(going([0.0, 0.0], [3.0 + off, 3.0 + off], [3.0 + off, 5.0], [9.0, 6.0])).cues.map(&:name), off
  end

  def test_a_jump_to_a_cue_lands_on_it_whether_time_runs_or_stands = [[4.0, 5.0], [4.0, 3.0], [4.0, 1.5]].each do |after|
    cut = SCENE.on(going([0.0, 0.0], [0.5, 0.5], [0.5, 3.0 + 0.000_000_4], [2.0, 3.0 + 0.000_000_4], after))

    assert_equal [[:step, 0.0], [:slam, 0.5]], cut.cues.first(2).map { [it.name, it.time] }, after
    assert_equal 1, cut.cues.count { it.name == :slam }, after
  end

  # The clock gets to the slam, or to within a hair of it, as rounding can leave it,
  # and stands there before it goes on, goes back, or never moves again.
  def test_a_clock_that_stops_on_a_cue_gives_it_once_on_arrival = [0.0, 1e-13, -1e-13, 4e-7, -4e-7].product([5.0, 3.0, 1.5], DopeSheet::Ease::CURVES.keys - %i[out_back out_elastic]).each do |off, to, ease|
    stops = Track.new.key(0.0, time: 2.0).move(0.0, over: 2.0, ease:, time: 3.0 + off).move(5.0, over: 2.0, ease:, time: to)
    slams = SCENE.on(Clock.new(time: stops[:time])).cues

    assert_equal [[:slam, :forward]], slams.map { [it.name, it.direction] }, [off, to, ease]
    assert_in_delta 2.0, slams.first.time, 1e-6, [off, to, ease] if off.abs < 1e-9
    assert_operator slams.first.time, :<=, 2.0
  end

  def test_a_clock_whose_speed_dies_away_on_a_cue_gives_it_once = %i[linear smooth out_quint in_out_sine].each do |ease|
    reached = Clock.new(speed: Dial.steady(1.0, ease:).turn(0.0, at: 1.0, over: 2.0)).at(3.0)
    scene = Sheet.new.cue(reached, :slam)
    clock = Clock.new(speed: Dial.steady(1.0, ease:).turn(0.0, at: 1.0, over: 2.0).turn(1.0, at: 6.0, over: 1.0))

    assert_equal [3.0], scene.on(clock).cues.map { it.time.round(6) }, ease
  end

  def test_a_clock_that_touches_a_cue_and_turns_back_gives_it_once = [0.0, 9e-7, -9e-7].each do |off|
    touches = Sheet.new.cue(1.5 + off, :touch).on(Clock.new(speed: Dial.steady(1.0).turn(-1.0, at: 1.0, over: 2.0))).cues

    assert_equal [2.0], touches.map { it.time.round(2) }, off
  end

  # Before its first key, a channel has always been at its first number.
  def test_a_clock_that_has_always_stood_on_a_cue_gives_it_when_it_starts
    assert_equal [2.0, 4.0], SCENE.on(going([2.0, 0.0], [4.0, 1.0])).cues.map(&:time)
    assert_equal [2.0], Sheet.new.cue(0.0, :start).on(Clock.new(speed: Dial.steady(0.0).turn(1.0, at: 2.0, over: 1.0))).cues.map(&:time)
    assert_equal [2.0], Sheet.new.cue(0.0, :start).on(Clock.new(time: Own.new(-> (at) { [at - 2.0, 0.0].max }))).cues_in(0.0..9.0).map { it.time.round(6) }
  end

  # Curves of a caller's: one that sets off at an endless speed, and one that goes
  # there, back, and there again, with a corner at each end.
  def test_a_curve_of_yours_gives_every_cue_on_its_way
    round = -> (progress) { Math.sqrt(1 - ((progress - 1) ** 2)) }
    bounce = -> (progress) { 1 - (((progress * 3) % 2) - 1).abs }
    steps = (0..12).reduce(Sheet.new) { |sheet, index| sheet.cue(index / 2.0, :step) }
    rounded, bounced = [round, bounce].map { |ease| steps.on(Clock.new(time: Track.new.key(0.0, time: 0.0).move(1.0, over: 1.0, ease:, time: 6.0)[:time])).cues.map { it.time.round(6) } }

    assert_equal (0..12).map { (2 - Math.sqrt(1 - ((it / 12.0) ** 2))).round(6) }, rounded
    assert_equal (0..36).map { (1 + (it / 36.0)).round(6) }, bounced
  end

  def test_a_jump_can_land_on_a_cue_going_backward = assert_equal [[:step, 0.0, :forward], [:slam, 0.5, :backward], [:step, 2.5, :backward]], SCENE.on(going([0.0, 0.0], [0.5, 0.5], [0.5, 3.0], [3.0, 0.5])).cues.map { [it.name, it.time, it.direction] }

  def test_a_clock_that_never_moves_gives_nothing = assert_empty SCENE.on(at_speed(0.0)).cues

  # A loop of 4 seconds, by a part of a caller's.
  def test_a_part_of_yours_can_play_a_scene_again_and_again
    loops = SCENE.on(Clock.new(time: Own.new(-> (time) { time % 4.0 })))

    assert_equal [0.0, 1.0, 3.0, 4.0, 5.0, 7.0, 8.0], loops.cues_in(0.0..8.0).map { it.time.round(6) }
    assert_equal [403.0], loops.cues_in(402.0..403.5).map { it.time.round(6) }
    assert_equal [-1.0], loops.cues_in(-2.0...0.0).map { it.time.round(6) }
  end

  # A loop of 1.3 seconds, which passes over the slam each time that it starts over.
  def test_a_part_of_yours_can_jump_at_any_time
    laps = SCENE.on(Clock.new(time: Own.new(-> (time) { time % 1.3 }))).cues_in(0.0..4.0)

    assert_equal [[0.0, :left], [1.0, :right], [1.3, :left], [2.3, :right], [2.6, :left], [3.6, :right], [3.9, :left]], laps.map { [it.time.round(5), it.details[:foot]] }
  end

  def test_the_cues_of_a_clock_that_may_never_stop_need_a_range_with_two_ends
    loops = SCENE.on(Clock.new(time: Own.new(-> (time) { time % 4.0 })))

    [-> { loops.cues }, -> { loops.cues_in(1.0..) }, -> { loops.cues_in(..1.0) }, -> { loops.on(at_speed(0.5)).cues }].each do |ask|
      assert_equal "the part that tells this clock may never stop, so ask about a range with two ends", assert_raises(ArgumentError, &ask).message
    end
    assert_equal [0.0, 2.0, 6.0, 8.0], loops.on(at_speed(0.5)).cues_in(0.0..8.0).map { it.time.round(6) }
  end

  # A game asks for the cues of one frame after another, whatever the clock does.
  def test_each_frame_gives_the_cues_that_come_in_it_and_no_other_does = 12.times do |seed|
    random = Random.new(seed)
    scene = (0..60).reduce(Sheet.new) { |sheet, index| sheet.cue((index / 10.0) + random.rand(-0.000_000_9..0.000_000_9), :step, index:) }
    played = scene.on(Clock.new([:speed, :time].sample(random:) => wander(random)))
    frames = (-60...600).flat_map { |frame| played.cues_in((frame / 60.0)...((frame + 1) / 60.0)) }

    assert_equal played.cues_in(-1.0...10.0), frames, seed
  end

  # Against a clock that's read 500 times a second: it's on the other side of a cue
  # each time that the cue has come. Cues near where time turned round, which it can
  # pass twice between two readings, are left out.
  def test_no_cue_is_missed = 12.times do |seed|
    random = Random.new(seed)
    clock = Clock.new(speed: wander(random))
    readings = (0..5000).map { clock.at(it / 500.0) }
    turned = turning(readings)

    (1..20).map { random.rand(-3.0..6.0) }.reject { |cue| turned.any? { (it - cue).abs < 0.01 } }.each do |cue|
      sides = readings.map { it >= cue }

      assert_equal sides.each_cons(2).count { |before, after| before != after }, Sheet.new.cue(cue, :step).on(clock).cues_in(0.0..10.0).size, [seed, cue]
    end
  end

  def test_the_clock_is_at_each_cue_when_it_comes = 12.times do |seed|
    random = Random.new(seed)
    clock = Clock.new([:speed, :time].sample(random:) => wander(random))
    scene = (0..60).reduce(Sheet.new) { |sheet, index| sheet.cue(index / 10.0, :step, due: index / 10.0) }

    scene.on(clock).cues_in(0.0..10.0).each { assert_in_delta it.details[:due], clock.at(it.time), 0.000_1, seed }
  end

  def test_what_is_put_on_the_sheet_afterward_goes_by_the_film
    film = SCENE.on(at_speed(0.5)).put(:title, DopeSheet::Fade.new(start: 4.0)).cue(2.0, :music).cue(0.5, :click)

    assert_equal [0.0, 1.0], [3.9, 4.0].map { film.at(it)[:title] }
    assert_equal [[0.0, :step], [0.5, :click], [2.0, :step], [2.0, :music], [6.0, :slam]], film.cues.map { [it.time, it.name] }
    assert_equal %i[click step music], film.cues_in(0.5..2.0).map(&:name)
  end

  def test_a_sheet_on_a_clock_can_go_on_another = assert_equal [0.0, 1.0, 2.5, 4.0, 11.0, 12.0], SCENE.on(at_speed(0.5)).cue(0.5, :click).on(at_speed(0.5)).cue(11.0, :end).cue(2.5, :snap).cues.map(&:time)

  def test_a_scene_on_a_scenes_sheet_keeps_its_cues = assert_equal [0.0, 2.0, 6.0], Sheet.new.put(:hook, SCENE).on(at_speed(0.5))[:hook].cues.map(&:time)

  def test_a_part_of_yours_on_the_sheet_goes_by_the_clock_too = assert_equal({ dust: 1.5 }, Sheet.new.put(:dust, Own.new(-> (time) { time })).on(at_speed(0.5)).at(3.0))

  # A slowed beat is no longer a length of time.
  def test_a_sheet_on_a_clock_has_no_beat = assert_nil SCENE.on(at_speed(0.5)).beat

  def test_cues_at_one_time_stay_in_the_order_they_were_cued = [1.0, 0.001, -1.0].each do |rate|
    scene = Sheet.new.cue(2.0, :thud).cue(2.0, :dust).cue(1.0, :step)

    assert_equal((rate.positive? ? %i[step thud dust] : %i[thud dust step]), scene.on(at_speed(rate)).cues.map(&:name), rate)
  end

  # How often a curve is worked out for the cues of a frame, after thousands of
  # turns.
  def test_a_frame_after_thousands_of_turns_takes_no_longer
    asked = 0
    curve = -> (progress) { (asked += 1) && progress }
    replays = (1..2000).reduce(Track.new.key(0.0, time: 0.0)) { |track, blow| track.move(blow.to_f, over: 0.5, ease: curve, time: blow.odd? ? 4.0 : 0.0) }
    slams = SCENE.on(Clock.new(time: replays[:time]))
    asked = 0

    assert_equal [1901.375], slams.cues_in(1901.3...1901.4).map { it.time.round(9) }
    assert_operator asked, :<, 1000
  end

  private def at_speed(rate) = Clock.new(speed: rate)

  # A clock that goes from one of `points` to the next, each a time in the film and
  # the scene's time then. Two at one time are a cut.
  private def going(*points)
    film, scene = points.first
    track = points.each_cons(2).reduce(Track.new.key(film, time: scene)) { |so_far, ((from, _), (to, time))| so_far.move(from, over: to - from, time:) }
    Clock.new(time: track[:time])
  end

  # A number that's turned about, by curves of every kind.
  private def wander(random)
    8.times.reduce(Dial.steady(random.rand(-1.0..2.0), ease: DopeSheet::Ease::CURVES.keys.sample(random:))) do |dial, _|
      dial.turn(random.rand(-2.0..3.0), at: random.rand(-1.0..9.0), over: [0.0, 1.0, random.rand(3.0)].sample(random:))
    end
  end

  # Where time turned round, or stood.
  private def turning(readings) = readings.each_cons(3).filter_map { |before, here, after| here if ((here - before) * (after - here)) <= 1e-12 }
end
