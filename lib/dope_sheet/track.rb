# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track < Data.define(:steps, :rig)
    def initialize(steps: [], rig: Rig.new) = super

    def key(time, ease: :linear, **changes) = with(rig: rig.key(time, Move.all(changes, ease:, steps:)))

    def hold(time) = key(time)

    def before(time) = begun(time) { with(rig: rig.before(time)) } || Track.new(steps:)

    def from(time) = begun(time) { with(rig: rig.stopped(time)) } || self

    def at(time) = begun(time) { rig.at(time) }

    def last = at(Float::INFINITY)

    def keys = rig.keys

    def start = rig.start

    def finish = rig.finish

    private def begun(time) = rig.begun?(time) ? yield : nil
  end
end
