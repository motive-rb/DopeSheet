# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class ClockTest < Minitest::Test
  Clock = DopeSheet::Clock
  Dial = DopeSheet::Dial
  Ease = DopeSheet::Ease
  Track = DopeSheet::Track

  # What a clock is right to within: a tenth of a millisecond.
  CLOSE = 0.000_1

  # Full speed for 4 seconds, then slow motion.
  RAMP = Clock.new(speed: Dial.steady(1.0).turn(0.1, at: 4.0, over: 0.5))

  # A shot of 5 seconds that cuts back to its second 2, and plays on from there.
  REPLAY = Clock.new(time: Track.new.key(0.0, time: 0.0).key(5.0, time: 5.0).move(5.0, over: 0.0, time: 2.0).move(5.0, over: 3.0, time: 5.0)[:time])

  # How far each curve has gone in all by `p` of the way: its integral from 0.
  TURN = 20 * Math::PI / 3
  FADE = 10 * Math.log(2)
  WAVE = -> (p) { Math.exp(-FADE * p) * ((FADE * Math.cos(TURN * p)) - (TURN * Math.sin(TURN * p))) / ((FADE ** 2) + (TURN ** 2)) }
  GONE = {
    linear: -> (p) { (p ** 2) / 2 },
    in_quad: -> (p) { (p ** 3) / 3 },
    out_quad: -> (p) { p - ((1 - ((1 - p) ** 3)) / 3) },
    in_cubic: -> (p) { (p ** 4) / 4 },
    out_cubic: -> (p) { p - ((1 - ((1 - p) ** 4)) / 4) },
    out_quint: -> (p) { p - ((1 - ((1 - p) ** 6)) / 6) },
    in_out_cubic: -> (p) { (p < 0.5) ? p ** 4 : p - 0.5 + ((1 - p) ** 4) },
    in_out_sine: -> (p) { (p - (Math.sin(Math::PI * p) / Math::PI)) / 2 },
    smooth: -> (p) { (p ** 3) - ((p ** 4) / 2) },
    out_back: -> (p) { p - (2.70158 * (1 - ((1 - p) ** 4)) / 4) + (1.70158 * (1 - ((1 - p) ** 3)) / 3) },
    out_elastic: -> (p) { p + WAVE.call(p) - WAVE.call(0.0) },
  }.freeze

  # A part of a caller's: anything that answers `at`.
  Own = Struct.new(:curve) { def at(time) = curve.call(time) }

  def test_says_what_time_it_is_in_the_scene = assert_equal [2.0, 4.0, 4.275, 4.425], [2.0, 4.0, 4.5, 6.0].map { RAMP.at(it).round(12) }

  def test_a_clock_at_full_speed_says_exactly_the_time_it_is_asked_about = [-3.7, 0.0, 0.1, 0.3, 9.1].each { assert_equal it, Clock.new(speed: Dial.steady(1.0)).at(it) }

  def test_a_number_is_a_speed_that_never_changes
    half = Clock.new(speed: 0.5)

    assert_equal [-1.0, 0.0, 1.5], [-2.0, 0.0, 3.0].map { half.at(it) }
    assert_equal [1.0, 3.0, 0.0], [half.elapsed(2.0, 4.0), Clock.new(speed: 1).elapsed(1.0, 4.0), Clock.new(speed: 0).at(9.0)]
    assert_equal [0.5, Clock.new(speed: 0.5)], [half.speed, half]
  end

  def test_a_clock_starts_at_0_when_the_film_does = Ease::CURVES.each_key { |ease| assert_equal 0.0, Clock.new(speed: Dial.steady(3.0, ease:).turn(-1.0, at: -0.4, over: 1.3)).at(0.0) }

  def test_a_clock_runs_before_the_film_starts_too = assert_equal [-1.0, -2.5], [-2.0, -4.0].map { Clock.new(speed: Dial.steady(1.0).turn(0.5, at: -3.0, over: 0.0)).at(it) }

  def test_a_clock_told_the_time_says_what_it_is_told = assert_equal [0.0, 1.5, 2.0, 5.0, 5.0], [-1.0, 1.5, 5.0, 8.0, 99.0].map { REPLAY.at(it) }

  def test_as_much_of_the_scene_goes_by_as_each_curve_lets = Ease::CURVES.keys.product([0.0, 700.0], [0.05, 1.0, 8.0]).each do |ease, start, over|
    clock = Clock.new(speed: Dial.steady(0.0, ease:).turn(2.0, at: start, over:))

    [0.0, 0.1, 0.5, 0.77, 1.0].each { |share| assert_in_delta 2 * over * GONE.fetch(ease).call(share), clock.elapsed(start, start + (over * share)), CLOSE, [ease, start, over, share] }
  end

  def test_the_time_told_goes_by_as_each_curve_lets_it = Ease::CURVES.each_key do |ease|
    told = Track.new.key(0.0, time: 0.0).move(1.0, over: 2.0, ease:, time: 6.0)[:time]

    assert_in_delta told.at(2.2) - told.at(1.3), Clock.new(time: told).elapsed(1.3, 2.2), CLOSE, ease
  end

  # Speeding up to 300 in a second, and sent back to 0 halfway. The dial coasts on
  # toward 300, braking evenly over the second in which the later turn takes hold.
  def test_a_turn_that_takes_over_from_another_counts_as_the_dial_moves
    clock = Clock.new(speed: Dial.steady(0.0).turn(300.0, at: 0.0, over: 1.0).turn(0.0, at: 0.5, over: 1.0))

    assert_in_delta 37.5, clock.elapsed(0.0, 0.5), CLOSE
    assert_in_delta 112.5, clock.elapsed(0.5, 1.5), CLOSE
  end

  # Turns as short as a frame and as long as a minute, to speeds as high as 300, that
  # take over from one another.
  def test_a_clock_is_right_whatever_takes_over_from_what = [[0.02, 3.0], [2.0, 300.0], [60.0, 3.0]].each_with_index do |(over, high), seed|
    random = Random.new(seed)

    6.times do
      dial = Ease::CURVES.keys.sample(5, random:).reduce(Dial.steady(1.0)) { |so_far, ease| so_far.with(ease:).turn(random.rand(-high..high), at: random.rand(over), over: random.rand(over)) }
      clock = Clock.new(speed: dial)
      stops = [*dial.corners.select(&:finite?), *Array.new(20) { random.rand(2 * over) }].select(&:positive?).sort

      [0.0, *stops].each_cons(2).reduce(0.0) { |gone, (from, to)| (gone + gauss(dial, from, to)).tap { assert_in_delta it, clock.at(to), CLOSE, [dial, to] } }
    end
  end

  # The speed bends, and is nudged by amounts, while one move takes over from another.
  def test_one_channel_of_a_track_can_say_how_fast_time_runs
    speed = Ease::CURVES.keys.each_slice(2).with_index.reduce(Track.new.key(0.0, speed: 1.0)) do |track, ((ease, other), start)|
      track.move(start + 0.2, over: 1.4, ease:, speed: Track::Move.new(to: 2.0 - start, bend: 3.0)).move_by(start + 0.4, over: 0.8, ease: other || ease, speed: 0.5)
    end[:speed]
    clock = Clock.new(speed:)

    (0...70).each { |tenth| assert_in_delta gauss(speed, tenth / 10.0, (tenth + 1) / 10.0), clock.elapsed(tenth / 10.0, (tenth + 1) / 10.0), CLOSE, tenth }
  end

  def test_time_that_runs_backward_goes_by_less_than_nothing
    back = Clock.new(speed: Dial.steady(1.0).turn(-2.0, at: 1.0, over: 0.0))

    assert_equal [1.0, -2.0, -1.0], [back.elapsed(0.0, 1.0), back.elapsed(1.0, 2.0), back.elapsed(0.0, 2.0)]
    assert_equal(-3.0, back.at(3.0))
  end

  def test_from_a_later_time_to_an_earlier_one_is_as_far_the_other_way = [[4.2, 6.0], [-1.0, 5.0], [4.1, 4.2]].each { |from, to| assert_equal(-RAMP.elapsed(from, to), RAMP.elapsed(to, from)) }

  def test_two_stretches_add_up_to_both_together = Ease::CURVES.each_key do |ease|
    clock = Clock.new(speed: Dial.steady(1.0, ease:).turn(-2.0, at: 0.7, over: 1.9).turn(3.0, at: 1.6, over: 0.8))

    [0.0, 0.9, 1.1, 1.6, 2.3, 2.31, 5.0].each_cons(3) { |from, between, to| assert_in_delta clock.elapsed(from, to), clock.elapsed(from, between) + clock.elapsed(between, to), 1e-9, [ease, between] }
    [0.0, 0.9, 1.1, 1.6, 2.3, 2.31, 5.0].each_cons(2) { |from, to| assert_in_delta clock.at(to) - clock.at(from), clock.elapsed(from, to), 1e-9, [ease, to] }
  end

  # In a replay, the shot runs forward twice. Nothing ran backward when it cut.
  def test_none_of_the_time_that_a_jump_passes_over_goes_by
    assert_in_delta 2.0, REPLAY.elapsed(4.0, 6.0), CLOSE
    assert_in_delta 8.0, REPLAY.elapsed(-1.0, 9.0), CLOSE
  end

  def test_a_time_a_hair_before_a_jump_is_before_it = assert_in_delta 0.9999995, REPLAY.elapsed(4.0, 4.9999995), CLOSE

  # Five seconds of the scene in 2 milliseconds, and two cuts within 2 microseconds.
  def test_a_clock_keeps_up_with_moves_that_are_shorter_than_a_frame
    fast = Track.new.key(0.0, time: 0.0).move(1.0, over: 0.002, ease: :in_quad, time: 5.0).move(3.0, over: 0.0, time: 1.0).move(3.000_002, over: 0.0, time: 9.0).move(4.0, over: 1.0, time: 7.0)

    assert_in_delta 5.0, Clock.new(time: fast[:time]).elapsed(0.5, 3.5), CLOSE
    assert_in_delta 3.0, Clock.new(time: fast[:time]).elapsed(0.5, 6.0), CLOSE
  end

  def test_a_channel_in_steps_can_tell_the_time
    twos = (0..8).reduce(Track.new(steps: [:time])) { |track, pose| track.key(pose / 12.0, time: pose / 12.0) }[:time]
    clock = Clock.new(time: twos)

    assert_equal [2 / 12.0, 0.0], [clock.at(0.2), clock.elapsed(0.0, 0.6)]
  end

  def test_a_tween_and_a_fade_can_tell_a_clock_how_fast_time_runs
    assert_in_delta 1.0, Clock.new(speed: DopeSheet::Tween.new(from: 0.0, to: 2.0, duration: 1.0, ease: :in_out_cubic, start: 3.0)).elapsed(3.0, 4.0), CLOSE
    assert_in_delta 1.25, Clock.new(speed: DopeSheet::Fade.new(start: 1.0, finish: 3.0, fade_in: 0.5, fade_out: 1.0)).at(5.0), CLOSE
    assert_in_delta 1.0 / 6, Clock.new(speed: DopeSheet::Fade.new(start: 0.0, finish: 1.0, fade_in: 1.0, fade_out: 2.0)).at(5.0), CLOSE
  end

  # Curves of a caller's: one that starts at an endless speed, one with corners, and
  # one that's drawn on fours.
  def test_a_curve_of_yours_counts_corners_and_jumps_and_all
    round = -> (progress) { Math.sqrt(1 - ((progress - 1) ** 2)) }
    bounce = -> (progress) { (1 - ((progress * 5) % 1)).abs }
    fours = -> (progress) { (progress * 4).floor / 4.0 }

    { round => Math::PI / 4, bounce => 0.5, fours => 0.375 }.each do |ease, gone|
      assert_in_delta gone, Clock.new(speed: Dial.steady(0.0, ease:).turn(1.0, at: 1.0, over: 1.0)).elapsed(1.0, 2.0), CLOSE
    end
  end

  # A curve that goes there, back, and there again, with a corner at each third.
  def test_a_curve_of_yours_with_corners_counts_all_along_its_way
    bounce = -> (progress) { 1 - (((progress * 3) % 2) - 1).abs }
    clock = Clock.new(speed: Dial.steady(0.0, ease: bounce).turn(1.0, at: 1.0, over: 1.0))

    (0..60).each { |step| assert_in_delta gauss(clock.speed, 1.0, 1 + (step / 60.0)), clock.at(1 + (step / 60.0)), CLOSE, step }
  end

  # Time stops for a 32nd of a move, or for a 64th of a second.
  def test_a_clock_misses_nothing_that_lasts_as_long_as_it_says
    stops = -> (from, till) { -> (at) { at.between?(from, till) ? 0.0 : 1.0 } }

    (0..189).map { (it + 0.9) / 200 }.each do |from|
      assert_in_delta 31 / 32.0, Clock.new(speed: Dial.steady(0.0, ease: stops.call(from, from + (1 / 32.0))).turn(1.0, at: 1.0, over: 1.0)).elapsed(1.0, 2.0), CLOSE, from
      assert_in_delta 63 / 64.0, Clock.new(speed: Own.new(stops.call(from, from + (1 / 64.0)))).at(1.0), CLOSE, from
    end
  end

  def test_a_part_of_yours_can_say_how_fast_time_runs
    clock = Clock.new(speed: Own.new(-> (time) { Math.cos(time) }))

    [-7.3, -0.1, 0.0, 0.2, 5.0, 61.7].each { assert_in_delta Math.sin(it), clock.at(it), CLOSE }
  end

  def test_a_part_of_yours_can_say_what_time_it_is
    looped = Clock.new(time: Own.new(-> (time) { time % 1.5 }))

    assert_equal 0.5, looped.at(2.0)
    assert_in_delta 10.0, looped.elapsed(-2.0, 8.0), CLOSE
  end

  def test_the_order_of_the_questions_changes_no_answer
    speed = Own.new(-> (time) { Math.sin(time * 3) + ((time * 7).floor % 3) })
    times = (-20..20).map { it * 0.37 }
    dial = Dial.steady(1.0, ease: :out_elastic).turn(3.0, at: 1.0, over: 2.0).turn(-1.0, at: 2.0, over: 2.0)

    [speed, dial].each do |part|
      in_order = Clock.new(speed: part)
      shuffled = Clock.new(speed: part)
      later = times.shuffle(random: Random.new(3)).to_h { [it, shuffled.at(it)] }

      assert_equal times.to_h { [it, in_order.at(it)] }, later.sort.to_h
      assert_equal shuffled.at(2.2), shuffled.at(2.2)
    end
  end

  # A game turns its clock's speed as things happen, for hours, and asks how much
  # time went by in each frame.
  def test_a_frame_after_thousands_of_turns_takes_no_longer_to_ask_about
    asked = 0
    curve = -> (progress) { (asked += 1) && progress }
    speed = (1..2000).reduce(Dial.steady(1.0, ease: curve)) { |dial, blow| dial.turn(blow.odd? ? 0.0 : 1.0, at: blow.to_f, over: 0.2) }
    asked = 0
    Clock.new(speed:).elapsed(1900.05, 1900.07)

    assert_operator asked, :<, 100
  end

  # Drawn on twos, the scene stands still 12 times a second.
  def test_a_clock_soon_finds_the_jumps_of_a_part_of_yours
    asked = 0
    twos = Own.new(-> (time) { (asked += 1) && ((time * 12).floor / 12.0) })
    clock = Clock.new(speed: twos)

    assert_in_delta 59.5 / 12, clock.at(10.0) / 10, CLOSE
    assert_operator asked, :<, 120 * 200
  end

  def test_two_clocks_that_are_told_the_same_are_equal
    same = Clock.new(speed: Dial.steady(1.0).turn(0.1, at: 4.0, over: 0.5))

    assert_equal [true, true, 1], [RAMP == same, RAMP.eql?(same), [RAMP, same].uniq.size]
    refute_equal RAMP, Clock.new(time: RAMP.speed)
    refute_equal RAMP, RAMP.speed
  end

  def test_says_what_it_is_told_by = assert_equal ["DopeSheet::Dial", nil, nil, "DopeSheet::Track::Channel"], [RAMP.speed.class.name, RAMP.time, REPLAY.speed, REPLAY.time.class.name]

  def test_a_clock_can_be_saved_and_loaded = assert_equal RAMP.at(6.0), Marshal.load(Marshal.dump(RAMP)).at(6.0)

  def test_a_clock_that_is_told_nothing_or_both_is_an_error = [{}, { speed: RAMP.speed, time: REPLAY.time }].each do |told|
    error = assert_raises(ArgumentError) { Clock.new(**told) }

    assert_equal "tell a clock either its speed: or its time:", error.message
  end

  def test_a_part_that_answers_anything_but_a_number_is_an_error
    error = assert_raises(TypeError) { Clock.new(time: Track.new.key(0.0, time: 0.0)) }

    assert_equal "expected a part that answers a number, and this one answers {time: 0.0}", error.message
  end

  # The time that goes by from `from` to `to`, by Gauss's rule for two points on
  # sixtieths of it.
  private def gauss(speed, from, to)
    step = (to - from) / 60
    speeds = (0...60).flat_map { |index| [-1, 1].map { speed.at(from + (step * (index + 0.5 + (it / Math.sqrt(12))))) } }
    speeds.sum * step / 2
  end
end
