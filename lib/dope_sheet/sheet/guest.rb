# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class Guest < Data.define(:part)
      include Known

      # A clock has to run for every part that may have cues, so it doesn't for these.
      SILENT = [Dial, Fade, Timeline, Track, Track::Channel, Tween].freeze
      private_constant :SILENT

      def self.of(part) = sounds?(part) ? new(part:) : CueList::NONE

      private_class_method def self.sounds?(part) = defined?(part.cues_in) && !SILENT.include?(part.class)

      def initialize(part:)
        @known = {}
        super
      end

      def given(range) = part.cues_in(Moment.around(range))

      def rows(name) = known.rows(name)
    end
    private_constant :Guest
  end
end
