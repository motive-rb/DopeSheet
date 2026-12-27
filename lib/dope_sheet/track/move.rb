# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Move < Data.define(:to, :ease, :bend)
      def initialize(to:, ease: nil, bend: nil) = super

      def self.all(changes, ease:, steps:) = changes.to_h { |name, change| [name, (steps.include?(name) ? Cut : Move).along(ease, change)] }

      def self.along(ease, change) = change.is_a?(Move) ? new(to: change.to, ease: change.ease || ease, bend: change.bend) : new(to: change, ease:)

      def call(value, progress) = (progress < 1) ? between(value, Ease.call(ease || :linear, progress)) : to

      private def between(value, eased) = (bend ? Bend.new(bend, eased) : Slide.new(eased)).call(value, to)
    end

    class Cut < Move
      private def between(value, eased) = (eased < 0.5) ? value : to
    end
  end
end
