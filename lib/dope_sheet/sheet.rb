# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Cue < Data.define(:time, :name, :details)
    def initialize(time:, name:, details: {}) = super
  end

  class Sheet < Data.define(:parts, :cues, :beat)
    alias cue_list cues

    def initialize(parts: {}, cues: [], beat: nil)
      cues = CueList.of(cues)
      super
    end

    def cues = cues_in(nil..)

    def put(name, part) = with(parts: parts.merge(name => part))

    def [](name) = parts.fetch(name)

    def at(time) = parts.transform_values { it.at(time) }

    def cue(time, name, **details) = with(cues: cue_list.add(Cue.new(time:, name:, details:)))

    def cues_in(range) = cue_list.cues_in(range)
  end
end
