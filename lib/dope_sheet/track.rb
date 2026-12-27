# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track < Data.define(:steps, :rig)
    include Part

    def initialize(steps: [], rig: Rig::BLANK) = super

    def key(time, **changes) = with(rig: rig.key(time, moves(changes)))

    def hold(time) = key(time)

    def move(time, over:, **changes) = add(time, Trip.all(moves(changes), Timing.over(time, over)))

    def move_by(time, over:, **amounts) = add(time, Nudge.all(moves(amounts), Timing.over(time, over)))

    def before(time) = with(rig: rig.by(time).before(time))

    def from(time) = with(rig: rig.by(time).stopped(time))

    def at(time) = rig.by(time).at(time)

    def [](name) = rig.channels[name]

    def last = at(Float::INFINITY)

    def keys = Key.all(rig)

    def start = rig.start

    def finish = rig.finish

    private def add(time, trips) = with(rig: rig.by(time).add(trips))

    private def moves(changes) = Changes.moves(steps, **changes)
  end
end
