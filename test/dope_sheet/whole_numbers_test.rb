# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

# Each test gives the same numbers as Integers and as Floats, and compares what
# the answers print, since 1 equals 1.0.
class WholeNumbersTest < Minitest::Test
  Track = DopeSheet::Track
  Dial = DopeSheet::Dial
  Timeline = DopeSheet::Timeline
  Fade = DopeSheet::Fade
  Typist = DopeSheet::Typist
  Cue = DopeSheet::Cue
  Sheet = DopeSheet::Sheet
  Tween = DopeSheet::Tween
  Clock = DopeSheet::Clock

  # A part of a caller's that answers what it's asked, to show what it was given.
  class Echo
    def at(time) = time
  end
  ECHO = Echo.new

  def test_a_track = assert_the_same_for_whole_numbers do |n|
    track = Track.new.key(n[0], x: n[0], y: n[4]).key(n[3], x: n[9]).move(n[4], over: n[3], y: Track::Move.new(to: n[1], bend: n[8])).move_by(n[5], over: n[1], x: n[2]).hold(n[9])
    [track.at(n[2]), track.at(n[20]), track.keys.map(&:to_h), track.last, track.start, track.finish, track.before(n[5]).at(n[9]), track[:x].at(n[9]), track[:y].crossings(of: n[3], within: (n[0])..(n[20])), Track::Key.new(time: n[1], values: {})]
  end

  def test_a_channel_that_s_in_steps_keeps_the_whole_number_it_s_given
    track = Track.new(steps: [:frame]).key(0, frame: 1).move(1, over: 0, frame: Track::Move.new(to: 2))

    assert_equal "[{frame: 1}, {frame: 2}]", [track.at(0), track.at(1)].inspect
  end

  def test_a_dial = assert_the_same_for_whole_numbers do |n|
    dial = Dial.steady(n[1]).turn(n[5], at: n[2], over: n[4])
    [dial.setting, dial.at(n[1]), dial.at(n[3]), dial.at(n[9]), dial.crossings(of: n[3], within: (n[0])..(n[9]))]
  end

  def test_a_timeline_and_its_spans = assert_the_same_for_whole_numbers do |n|
    film = Timeline.of(hook: n[2], pour: n[3])
    lines = Timeline.sharing({ one: 1, two: Timeline::Seconds.new(count: n[2]) }, from: n[1], to: n[9])
    [film, film.at(n[3]), film.end_of(:pour), film[:pour].since(n[5]), lines, lines.at(n[9]), Timeline.new(spans: {}, finish: n[0]), Timeline::Span.new(start: n[1], length: n[2])]
  end

  def test_a_fade = assert_the_same_for_whole_numbers do |n|
    fade = Fade.new(start: n[1], finish: n[9], fade_in: n[2], fade_out: n[4])
    [fade, fade.at(n[2]), fade.at(n[7]), fade.crossings(of: n[1], within: (n[0])..(n[9]))]
  end

  def test_typing = assert_the_same_for_whole_numbers do |n|
    typing = Typist.new(per_second: 2, seed: 5).type("hi", at: n[1])
    [typing, typing.shown_at(n[1]), DopeSheet::Typing.new(string: "a", times: [n[1]])]
  end

  def test_the_values_that_someone_reads = assert_the_same_for_whole_numbers do |n|
    [Cue.new(time: n[1], name: :slam), DopeSheet::Crossing.new(time: n[1], mark: n[2], rising: true), DopeSheet::Beat::Position.new(bar: 2, beat: n[3])]
  end

  def test_a_sheet = assert_the_same_for_whole_numbers do |n|
    scene = Sheet.new.put(:door, Tween.new(from: 0, to: 9, duration: 3)).cue(n[1], :creak)
    sheet = Sheet.new.put(:echo, ECHO).put(:scene, scene, at: n[2]).put(:late, ECHO, at: n[2]).cue(n[4], :slam)
    [sheet.at(n[3]), sheet[:late].at(n[9]), sheet.cues, sheet.cues_in((n[0])..(n[3])), sheet.since(:slam, n[9]), sheet.latest(:creak, n[9])]
  end

  def test_a_clock = assert_the_same_for_whole_numbers do |n|
    half = Clock.new(speed: n[2])
    told = Clock.new(time: ECHO)
    scene = Sheet.new.put(:echo, ECHO).cue(n[4], :slam)
    [half.speed, half.at(n[3]), half.at(-3), half.elapsed(n[1], n[4]), told.at(n[3]), told.elapsed(n[1], n[4]), scene.on(half).at(n[3]), scene.on(half).cues_in((n[0])..(n[9])), scene.on(told).at(n[3]), ECHO.then { Sheet.new.put(:e, it).on(told)[:e].at(n[3]) }]
  end

  def test_a_curve_squeezed_into_part_of_the_way = assert_equal 0.5, DopeSheet::Ease.done_by(:linear, 2).call(1)

  private def assert_the_same_for_whole_numbers = assert_equal(yield(lambda(&:to_f)).inspect, yield(-> (number) { number }).inspect)
end
