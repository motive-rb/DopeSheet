# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  module Recall
    def latest(name, time) = Row.gather(named(name).filter_map { it.latest(time) }).cues.last

    def since(name, time) = latest(name, time)&.then { Moment.since(it.time, time) }

    private def named(name) = rows(name).tap { raise KeyError, "no cue named #{name.inspect}" if it.empty? }
  end
  private_constant :Recall
end
