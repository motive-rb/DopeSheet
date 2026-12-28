# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet < Data.define(:parts, :cues, :beat)
    include Part
    include Recall
    include Remembering

    alias cue_list cues

    attr_reader :heard

    def initialize(parts: {}, cues: [], beat: nil)
      cues = CueList.of(cues)
      @heard = Mix.of(parts.values.map { Voice.of(it) }, cues)
      super
    end

    def cues = heard.cues

    def cues_in(range) = heard.cues_in(range)

    def rows(name) = heard.rows(name)

    def put(name, part, at: 0.0) = with(parts: parts.merge(name => Start.put(part, at)))

    def [](name) = parts.fetch(name)

    def at(time) = Floating.of(time).then { |now| parts.transform_values { it.at(now) } }

    def cue(time, name, **details) = with(cues: cue_list.add(Cue.new(time:, name:, details:)))

    def on(clock) = with(parts: clocked(clock), cues: cue_list.on(clock), beat: clock.beat(beat))

    private def clocked(clock) = parts.transform_values { Clocked.of(it, clock) }
  end
end
