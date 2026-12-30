# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.16.4] - 2026-12-30

### Added

- DopeSheet is on RubyGems.org: run `gem install dope_sheet`, or `bundle add dope_sheet` in a project with a `Gemfile`.

## [0.16.3] - 2026-12-28

### Fixed

- A `Timeline` and its spans, a `Fade`, a `Typist`, a `Clock`, a `Sheet`, a `Cue`, and `crossings` take an Integer wherever they take a time, a length, or a number, and answer as they do with Floats. A part of yours that a sheet or a clock asks is handed a Float. `_Part#at` is typed to take any time, so a type checker accepts `sheet[:door].at(1)`, and a part of yours whose signature takes a Float.

## [0.16.2] - 2026-12-28

### Fixed

- A `Track` and a `Dial` given whole numbers answer in Floats, as they do when given Floats, and their signatures take an Integer. A channel in `steps` still holds the value that you give it.

## [0.16.1] - 2026-12-28

### Fixed

- A `Tween` and a `Beat` given whole numbers answer as they do with Floats, and their signatures take an Integer. A tween of 2 seconds stood still until it was over, and a beat of 2 seconds counted 1 where 1.5 had gone by.

## [0.16.0] - 2026-12-28

### Changed

- **Breaking:** A key at the time when a move ends, or when another channel arrives, no longer makes its channels jump there. They're on their way from when the track last arrived before that. If you want the jump, put a hold there first: `track.hold(3.0).key(3.0, sway: 9.0)`.

## [0.15.0] - 2026-12-28

### Changed

- **Breaking:** A key and a move of the same channel no longer cancel each other. A key in the middle of a move is a stop on its way: the channel is at the key's number at the key's time, and goes on to the move's number by the move's end. A key that arrives after a move still arrives, where the move took its place before. If you want the channel to stay at the key's number instead, cut to that number at the key's time too: `track.key(3.0, sway: 9.0).move(3.0, over: 0.0, sway: 9.0)`.

## [0.14.0] - 2026-12-28

### Removed

- **Breaking:** The inner workings of DopeSheet are private, so code that names one of them breaks. What's left to name is `Track`, `Tween`, `Dial`, `Fade`, `Timeline`, `Typist`, `Ease`, `Beat`, `Clock`, `Sheet`, `Cue`, `Track::Key`, `Track::Move`, `Timeline::Span`, `Timeline::Seconds`, `Typing`, `Part`, the interface `_Part`, `Crossing`, and `Beat::Position`. A part of yours that included `Cornered` includes `Part` instead, and a `Clock` looks at it as it does at any part of yours. `track[:x]` and `on` answer a part, as `Part` describes it.

## [0.13.0] - 2026-12-28

### Removed

- **Breaking:** The classes that `DopeSheet::Track` works with inside, such as `Track::Channel` and `Track::Rig`, are private. `Track::Key` and `Track::Move` stay, and `track[:x]` answers what it did: a part.

## [0.12.0] - 2026-12-28

### Removed

- **Breaking:** The classes that `DopeSheet::Clock` works with inside, such as `Clock::Reel` and `Clock::Path`, are private.
- **Breaking:** The classes that `DopeSheet::Sheet` works with inside, such as `Sheet::Row` and `Sheet::Start`, are private, and so are `Clocked`, `Recall`, and `Remembering`. In place of `Clocked.new(part:, clock:)`, write `DopeSheet::Sheet.new.put(:x, part).on(clock)[:x]`.

## [0.11.0] - 2026-12-28

### Removed

- **Breaking:** The classes that find crossings, such as `Crossing::Search` and `Crossing::Mark`, are private. `Crossing` stays.

## [0.10.0] - 2026-12-28

### Removed

- **Breaking:** The signatures and the reference no longer have the methods that are there only for other parts of DopeSheet, such as `Dial.new`, a track's `rig`, a sheet's `rows`, and `corners`. A type checker rejects a call to one. Make a dial with `Dial.steady`.

## [0.9.0] - 2026-12-28

### Removed

- **Breaking:** The classes that `DopeSheet::Beat`, `DopeSheet::Fade`, and `DopeSheet::Timeline` work with inside are private: `Beat::Counting`, `Beat::Meter`, `Beat::Unmetered`, `Fade::In`, `Fade::Out`, and `Timeline::Shares`. `Beat::Position`, `Timeline::Span`, and `Timeline::Seconds` stay.

## [0.8.5] - 2026-12-28

### Added

- `DopeSheet::Beat` counts bars when you tell it how many beats are in one, as in `DopeSheet::Beat.new(length: 0.5, bar: 4)`. `beat.time(bar: 5, beat: 3)` says when that beat falls, and `beat.position(9.0)` says which bar and beat a time is on. Bars, and the beats in a bar, count from 1.

## [0.8.4] - 2026-12-28

### Added

- `DopeSheet::Beat#count` says which beat a time is on, counted from the beat's `origin`, with a fraction between beats. It's the way back from `at`.

## [0.8.3] - 2026-12-28

### Added

- `crossings` takes `every:` in place of `of:`, for each multiple of a number, below 0 as well as above it. `belt.crossings(every: 118.0, within: 0.0...12.0)` says when a wheel that goes round once in 118 pixels squeaks.

### Fixed

- `crossings` answers when a number arrives at a mark and stops there on a `DopeSheet::Clock`. When it slowed down to get there, the answer could be several milliseconds late.

## [0.8.2] - 2026-12-28

### Added

- Every part that answers a number, such as one channel of a `DopeSheet::Track`, a `DopeSheet::Tween`, or a `DopeSheet::Dial`, has `crossings`, which says when the number gets to a mark. `lift.crossings(of: 40.0, within: 0.0...4.0)` answers a list of `DopeSheet::Crossing`s, earliest first, each with its `time`, its `mark`, and `rising?`. A part of yours has it too when it includes `DopeSheet::Part`.

## [0.8.1] - 2026-12-28

### Changed

- A `DopeSheet::Clock` looks at a curve of yours 32 times in each move, and at a part of yours 64 times a second, evenly apart. So it can miss a dip that's shorter than a 32nd of the move, or than a 64th of a second, where it used to be a 20th and a 40th.

## [0.8.0] - 2026-12-28

### Changed

- **Breaking:** `DopeSheet::Clock` is right to within a tenth of a millisecond, along every curve that `DopeSheet::Ease` has, whatever takes over from what. The answers of `elapsed`, and of a clock that's told its `speed:`, used to be exact but for how a `Float` rounds. If your code or your tests compare them with `==`, allow a difference of `0.0001`.

## [0.7.4] - 2026-12-28

### Added

- `DopeSheet::Clock.new` takes a number as its `speed:`, for a scene that runs at one speed from start to finish, such as `DopeSheet::Clock.new(speed: 0.5)` for half speed.

## [0.7.3] - 2026-12-28

### Fixed

- A part of yours that answers `cues_in` brings its cues along on a `DopeSheet::Sheet` and on a `DopeSheet::Clock`, whatever its class includes. The cues used to be left out unless the class included `DopeSheet::Part`. If your code cues them on the sheet as well, take that out, or each comes twice.

## [0.7.2] - 2026-12-28

### Added

- `DopeSheet::Sheet#since` says how many seconds ago the last cue of a name fell, so a lamp can flare when it's lit, or a camera can shake less and less after a blow. `DopeSheet::Sheet#latest` answers that cue itself, with its details. Both answer `nil` before the first, and raise a `KeyError` for a name that no cue on the sheet has.

## [0.7.1] - 2026-12-27

### Fixed

- `DopeSheet::Sheet.new` puts the `cues` you give it in order of time. Given out of order, they used to stay so, and a cue that you added afterward could end up in the wrong place.

## [0.7.0] - 2026-12-27

### Added

- `DopeSheet::Sheet#put` takes `at:`, the time when the part's own time starts. So a scene's sheet can go on a film's sheet wherever the scene starts, as deep as you like, and whoever writes the scene counts from its start.
- Something of yours that both moves and sounds, such as a performer, can go on a `DopeSheet::Sheet` in one step. Include `DopeSheet::Part` in its class, and define `cues_in`.

### Changed

- **Breaking:** When you put a `DopeSheet::Sheet` on another, the outer sheet's `cues` and `cues_in` give its cues too, in place of only those that you cued on the outer sheet. If your code cues them on the outer sheet as well, take that out, or each comes twice. If you don't want them at all, put `scene.with(cues: [])` on the outer sheet.

## [0.6.3] - 2026-12-27

### Added

- `DopeSheet::Sheet#on` puts a whole scene on a `DopeSheet::Clock`, and its cues follow. Each comes when the clock gets to it, with the details it had, and comes again when the clock passes it again, as in a replay. The cues that a jump passes over don't come.
- `DopeSheet::Cue#direction` says which way time was running when the cue came: `:forward` or `:backward`.

## [0.6.2] - 2026-12-27

### Added

- Every part, such as a track, one channel of a track, or a dial, has `on`, which puts it on a clock, to slow it down, stop it, run it backward, or play it again. A part of yours has it too when it includes `DopeSheet::Part`.

## [0.6.1] - 2026-12-27

### Added

- `DopeSheet::Clock` says what time it is in a scene at any time in a film, so you can ask the scene where everything is in slow motion, backward, or in a replay. Tell it how fast time runs with `speed:`, such as a `DopeSheet::Dial`, or what time it is with `time:`, such as one channel of a `DopeSheet::Track`. Its `elapsed` says how much of the scene's time goes by between two times in the film.

## [0.6.0] - 2026-12-27

### Added

- A channel in the `steps` of a `DopeSheet::Track` can hold any value until it changes, such as a Symbol, a String, or an object of yours.

### Changed

- **Breaking:** A channel in the `steps` of a `DopeSheet::Track` changes when a key arrives or when a move starts, where it used to change halfway along the curve. If you want the change halfway through a move of other channels, give the channel a move of its own there.
- **Breaking:** A move of a channel in `steps` has arrived as soon as it starts, whatever its `over`, so `finish` and the keys that you add after it don't wait for it. It doesn't take over from a key that arrives later, so that key now changes the channel too. If you don't want that change, leave the channel out of the key.
- **Breaking:** `DopeSheet::Track#key`, `move`, and `move_by` raise a `TypeError` that names the channel when you give anything but a number to a channel that isn't in `steps`. List the channel in `steps` if it's to hold something else.

## [0.5.5] - 2026-12-27

### Fixed

- A key that you add to a `DopeSheet::Track` on a channel's way to a later key arrives at the number you give it. It missed the number when the channel had set off for the later key at the time that another channel's move was going to arrive, and you had since sent that other channel somewhere else.

## [0.5.4] - 2026-12-27

### Fixed

- `DopeSheet::Track` and `DopeSheet::Dial` count two times within a microsecond of each other as one, where times that round, such as `0.1 + 0.2` and `0.3`, used to count as different. A track had no numbers at the time of its first key, and a move that started there raised an `ArgumentError`. A cut came one frame late. An amount that started with a move was gone once the move arrived. Of two moves that started together, the one added first could win.

## [0.5.3] - 2026-12-27

### Fixed

- `DopeSheet::Typing`, `DopeSheet::Tween`, and `DopeSheet::Fade` count a time up to a microsecond before a key falls, a tween ends, or a fade cuts or ends as that moment. A tween from `0.1` for `0.2` seconds wasn't done at `0.3`, and a key typed at `0.1 + 0.2` hadn't been typed by then.

## [0.5.2] - 2026-12-27

### Fixed

- `DopeSheet::Sheet#cues_in` and `DopeSheet::Beat#within` count a cue or a beat that falls within a microsecond of either end of the range as one that falls at that end. A cue whose time rounded to a hair before its frame came one frame early, and `0.0..0.3` left out a cue at `0.1 + 0.2`. Ranges that meet still give each cue and each beat once.
- `DopeSheet::Sheet#cues` keeps cues that fall within a microsecond of each other in the order you cued them, as it does those that fall at one time.

## [0.5.1] - 2026-12-27

### Fixed

- `DopeSheet::Timeline#at` answers the scene that starts at a time, even when the scene's start, the sum of the lengths before it, rounds to a hair after that time. A cut that was meant to land on a frame could land one frame late. A scene counts as started from a microsecond before its start.

## [0.5.0] - 2026-12-27

### Added

- `DopeSheet::Track#[]` answers one channel of a track as a part, such as `camera[:zoom]`. Its `at` answers a number, and it can go on a `DopeSheet::Sheet` like any other part. Before the track's first key, it's already at the channel's first number.

### Changed

- **Breaking:** When one turn of a `DopeSheet::Dial` takes over from another, the dial goes on from the speed it had, by the same rule as `DopeSheet::Track#move`, where it used to stop dead. It still arrives where and when the later turn ends. If you need the stop, make the dial one channel of a `DopeSheet::Track`, and stop it with `from`.
- `DopeSheet::Dial#at` answers exactly the setting once a turn is over. It used to answer a number that could differ from it in the last bit of a `Float`.
- `DopeSheet::Dial#turn` raises a `KeyError` for a curve that `DopeSheet::Ease` doesn't have, where `at` used to raise it during the turn. It raises an `ArgumentError` for a negative `over`, which used to set the dial at once.

### Removed

- **Breaking:** `DopeSheet::Dial#turns`, and the `setting:` and `turns:` of `DopeSheet::Dial.new`. A turn that takes over from another doesn't move as a `DopeSheet::Tween` does. Start with `DopeSheet::Dial.steady`, and add each turn with `turn`.

### Fixed

- When you turn a `DopeSheet::Dial` at a time before a turn that it already has, the later turn starts from where the dial has got to by then. The dial used to jump to where it would have been without the turn you added.

## [0.4.0] - 2026-12-27

### Changed

- **Breaking:** A move or a key that leaves after an amount was added with `DopeSheet::Track#move_by` arrives exactly at the number you give it, where it used to arrive that amount away from it. If you allowed for the amount in the numbers of later moves, give them the numbers you mean. If you stopped the track with `from` only to be rid of the amount, you don't need to. An amount still adds to the move that's under way when it starts, and stays added to that move.
- When a move starts before the whole of an amount has been added to its channel, `DopeSheet::Track#finish` and the keys you add go by when the move arrives, and not by when the amount would have.

## [0.3.1] - 2026-12-27

### Added

- `DopeSheet::Track#move_by` moves channels by an amount, from wherever they would have been, so it adds to a move that's under way and to those that come after it.

## [0.3.0] - 2026-12-27

### Added

- `DopeSheet::Track#move` starts a move at the time you give it, for as long as you say, so moves in different channels can overlap. A move that starts while another is moving the same channel takes over from it, at the speed the channel has.

### Changed

- **Breaking:** `DopeSheet::Track#before` lets a hold that has begun run out, as it lets a move finish, so a key added after it doesn't leave before the hold is over. It used to forget the hold.
- `DopeSheet::Track#key` raises a `KeyError` for a curve that `DopeSheet::Ease` doesn't have. It used to accept one, and `at` raised the error during the move.

## [0.2.0] - 2026-12-27

### Changed

- **Breaking:** A key on a `DopeSheet::Track` pins only the channels you give it, where it used to pin every channel at the number it had. A move under way in another channel goes on through the key. To pin a channel at a key, give the key its number.
- **Breaking:** `DopeSheet::Track#before` lets a move that's under way finish, where it used to cut it off. To stop the track in the middle of a move, use `from`.
- **Breaking:** `DopeSheet::Track#from` leaves the move that it cuts as it was before the cut, where it used to straighten it.
- A track with thousands of finished moves answers as quickly as one with ten.

### Removed

- `DopeSheet::Track.new` doesn't take `keys:`. Add each key with `key`.
- A `DopeSheet::Track::Key` has a time and values. It doesn't have `ease`, `moves`, `curve`, or `bend`, since the channels that arrive at a key can each get there in a different way.
- `DopeSheet::Track::Segment`, `DopeSheet::Track::Step`, `DopeSheet::Track::Move.in`, and `DopeSheet::Track::Move.ends`, which were parts of how `Track` worked.

### Fixed

- A track moves between keys whose times are whole numbers, such as `key(0, x: 0)` and `key(2, x: 10)`. It used to stay at the first and jump to the second.

## [0.1.1] - 2026-12-27

### Changed

- The gem's homepage is `https://github.com/motive-rb/DopeSheet`, where the project's source, releases, and security reports are.

## [0.1.0] - 2026-12-22

### Added

- `DopeSheet::Sheet` holds a scene's parts, cues, and beat, and says where every part is at any time and which cues fall in a span. `DopeSheet::Cue` is a moment with a name and details.
- `DopeSheet::Track` moves named channels between keyframes, each along the key's curve or one of its own, bent toward a point, or cutting halfway.
- `DopeSheet::Tween` moves one number from one value to another over a duration.
- `DopeSheet::Dial` turns a number to new settings over time, each turn taking over from wherever the number is.
- `DopeSheet::Fade` says how much of something shows as it fades in and out.
- `DopeSheet::Beat` says where beats of a given length fall, and which beat is nearest a time.
- `DopeSheet::Timeline` lays named spans end to end, as scenes of given lengths or as lines that share the time between two times.
- `DopeSheet::Typist` says when each key of a string falls as someone types it, in a rhythm that a seed repeats.
- `DopeSheet::Ease` has Robert Penner's easing curves by name, and takes any lambda as a curve.

[Unreleased]: https://github.com/motive-rb/DopeSheet/compare/v0.16.4...HEAD
[0.16.4]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.16.4
[0.16.3]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.16.3
[0.16.2]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.16.2
[0.16.1]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.16.1
[0.16.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.16.0
[0.15.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.15.0
[0.14.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.14.0
[0.13.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.13.0
[0.12.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.12.0
[0.11.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.11.0
[0.10.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.10.0
[0.9.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.9.0
[0.8.5]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.8.5
[0.8.4]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.8.4
[0.8.3]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.8.3
[0.8.2]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.8.2
[0.8.1]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.8.1
[0.8.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.8.0
[0.7.4]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.7.4
[0.7.3]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.7.3
[0.7.2]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.7.2
[0.7.1]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.7.1
[0.7.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.7.0
[0.6.3]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.6.3
[0.6.2]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.6.2
[0.6.1]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.6.1
[0.6.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.6.0
[0.5.5]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.5.5
[0.5.4]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.5.4
[0.5.3]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.5.3
[0.5.2]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.5.2
[0.5.1]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.5.1
[0.5.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.5.0
[0.4.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.4.0
[0.3.1]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.3.1
[0.3.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.3.0
[0.2.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.2.0
[0.1.1]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.1.1
[0.1.0]: https://github.com/motive-rb/DopeSheet/releases/tag/v0.1.0
