# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

# Each test gives the same numbers as Integers and as Floats, and compares what
# the answers print, since 1 equals 1.0.
class WholeNumbersTest < Minitest::Test
  Track = DopeSheet::Track
  Dial = DopeSheet::Dial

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

  private def assert_the_same_for_whole_numbers = assert_equal(yield(lambda(&:to_f)).inspect, yield(-> (number) { number }).inspect)
end
