# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

# Channels that hold a value until it changes, such as a mood or a drawing.
class TrackStepsTest < Minitest::Test
  Track = DopeSheet::Track
  Move = Track::Move

  FACE = Track.new(steps: [:mood])
    .key(0.0, mood: :calm, tilt: 0.0)
    .key(2.0, mood: :worried)
    .move(3.0, over: 0.5, mood: :relieved, tilt: 8.0)

  def test_a_held_channel_changes_when_a_key_arrives = assert_equal %i[calm calm worried], [0.0, 1.9999, 2.0].map { FACE.at(it)[:mood] }

  def test_a_held_channel_changes_when_a_move_starts_while_the_others_ease = assert_equal [{ mood: :worried, tilt: 0.0 }, { mood: :relieved, tilt: 4.0 }, { mood: :relieved, tilt: 8.0 }], [2.9999, 3.25, 3.5].map { FACE.at(it) }

  def test_a_held_channel_holds_any_value
    drawing = Object.new
    values = ["a word", drawing, nil, false, [1, 2], 3]
    track = values.each_with_index.reduce(Track.new(steps: [:cel]).key(0.0, cel: :first)) { |held, (value, second)| second.even? ? held.key(second + 1.0, cel: value) : held.move(second + 1.0, over: 0.5, cel: value) }

    assert_equal [:first, *values], (0..6).map { track.at(it + 0.75)[:cel] }
    assert_same drawing, track.at(2.0)[:cel]
  end

  def test_a_held_channel_is_a_part = assert_equal [{ face: :calm }, { face: :worried }], [-1.0, 2.5].map { DopeSheet::Sheet.new.put(:face, FACE[:mood]).at(it) }

  def test_a_held_channel_changes_from_a_microsecond_before_the_time = assert_equal %i[calm worried worried], [0.299_998, 0.3, 0.4].map { Track.new(steps: [:mood]).key(0.0, mood: :calm).key(0.1 + 0.2, mood: :worried).at(it)[:mood] }

  # Keys, moves, holds, and stops, on half seconds and in any order: the mood is
  # the one written for the latest time, whatever the tilt does meanwhile.
  def test_a_held_channel_has_what_was_written_for_the_latest_time = 300.times do |seed|
    random = Random.new(seed)
    written = [[0.0, 0]]
    track = (1..8).reduce(Track.new(steps: [:mood]).key(0.0, mood: 0, tilt: 0.0)) { |held, mood| write(held, written, random.rand(12) / 2.0, mood, random) }

    (0..14).each { assert_equal latest(written, it / 2.0), track.at(it / 2.0)[:mood], [seed, it / 2.0, written] }
  end

  def test_before_lets_a_key_that_is_on_its_way_change_a_held_channel
    track = Track.new(steps: [:mood]).key(0.0, mood: :calm, tilt: 0.0).key(2.0, mood: :worried, tilt: 8.0).key(3.0, mood: :angry)

    assert_equal [{ mood: :calm, tilt: 4.0 }, { mood: :worried, tilt: 8.0 }], [track.before(1.0).at(1.0), track.before(1.0).last]
  end

  def test_before_forgets_a_change_that_has_not_come = assert_equal %i[worried relieved], [2.9, 3.0].map { FACE.before(it).last[:mood] }

  def test_from_holds_what_a_held_channel_has = assert_equal %i[calm worried], [1.0, 2.0].map { FACE.from(it).last[:mood] }

  def test_a_move_of_held_channels_has_arrived_once_it_starts = assert_equal [3.0, 3.5], [Track.new(steps: [:mood]).key(0.0, mood: :calm).move(3.0, over: 0.5, mood: :worried).finish, FACE.finish]

  def test_a_held_channel_changes_to_what_a_move_is_to_whatever_its_curve = assert_equal %i[calm worried], [1.9, 2.0].map { Track.new(steps: [:mood]).key(0.0, mood: :calm).key(2.0, mood: Move.new(to: :worried, ease: :out_cubic)).at(it)[:mood] }

  def test_an_amount_for_a_held_channel_is_an_error
    error = assert_raises(ArgumentError) { FACE.move_by(1.0, over: 1.0, mood: 1.0, tilt: 1.0) }

    assert_equal "can't move [:mood] by an amount, since the track's steps hold a value until it changes", error.message
  end

  def test_anything_but_a_number_for_a_channel_that_moves_is_an_error
    adding = [
      -> { FACE.key(4.0, tilt: :calm) },
      -> { FACE.move(4.0, over: 1.0, tilt: :calm) },
      -> { FACE.move_by(4.0, over: 1.0, tilt: :calm) },
      -> { Track.new(steps: [:mood]).key(0.0, tilt: :calm) },
      -> { FACE.key(4.0, tilt: Move.new(to: :calm)) },
      -> { FACE.key(4.0, tilt: Move.new(to: 1.0, bend: :calm)) },
      -> { FACE.key(4.0, tilt: Move.new(to: :calm, bend: 1.0)) },
    ]

    assert_equal ["channel :tilt takes a number, not :calm, since it isn't in steps: [:mood]"], adding.map { assert_raises(TypeError, &it).message }.uniq
  end

  def test_nothing_is_not_a_number_either = assert_raises(TypeError) { FACE.key(4.0, tilt: nil) }

  # Of the moods written for one time, the last one written.
  private def latest(written, time) = written.select { |at, _| at <= time }.max_by.with_index { |(at, _), order| [at, order] }.last

  # `written` gets each mood and the time it's written for. A stop writes the mood
  # that there is then, and takes back those for later.
  private def write(track, written, time, mood, random)
    way = %i[key move tilt hold from].sample(random:)
    written.replace([*written.select { |at, _| at <= time }, [time, latest(written, time)]]) if way == :from
    written << [time, mood] if %i[key move].include?(way)
    case way
    when :key then track.key(time, mood:)
    when :move then track.move(time, over: 0.75, mood:)
    when :tilt then track.move(time, over: 0.75, tilt: mood)
    else track.public_send(way, time)
    end
  end
end
