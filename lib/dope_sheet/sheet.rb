# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Cue < Data.define(:time, :name, :details, :direction)
    OTHER = { forward: :backward, backward: :forward }.freeze
    private_constant :OTHER

    def initialize(time:, name:, details: {}, direction: :forward) = super

    def replayed(time, way) = with(time:, direction: way.negative? ? OTHER.fetch(direction) : direction)
  end

  class Sheet < Data.define(:parts, :cues, :beat)
    include Part

    alias cue_list cues

    def initialize(parts: {}, cues: [], beat: nil)
      cues = CueList.of(cues)
      super
    end

    def cues = cue_list.cues

    def put(name, part) = with(parts: parts.merge(name => part))

    def [](name) = parts.fetch(name)

    def at(time) = parts.transform_values { it.at(time) }

    def cue(time, name, **details) = with(cues: cue_list.add(Cue.new(time:, name:, details:)))

    def cues_in(range) = cue_list.cues_in(range)

    def on(clock) = with(parts: parts.transform_values { Clocked.of(it, clock) }, cues: cue_list.on(clock), beat: nil)
  end
end
