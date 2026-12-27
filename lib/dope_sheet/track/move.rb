# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Move < Data.define(:to, :ease, :bend)
      def initialize(to:, ease: nil, bend: nil) = super

      def self.all(steps, ease: :linear, **changes) = changes.to_h { |name, change| [name, (steps.include?(name) ? Cut : Move).along(ease, change)] }

      def self.along(ease, change) = change.is_a?(Move) ? like(change, change.ease || ease) : new(to: change, ease: known(ease))

      private_class_method def self.like(move, ease) = new(to: move.to, ease: known(ease), bend: move.bend)

      # Raises for a name that isn't a curve's while the caller who gave it is
      # still there to see, rather than when someone asks about the move.
      private_class_method def self.known(ease) = Ease[ease] && ease

      def call(value, progress) = (progress < 1) ? between(value, Ease.call(ease || :linear, progress)) : to

      def kept(progress) = call(1.0, progress) - call(0.0, progress)

      def scaled(share) = with(to: to * share, bend: bend && (bend * share))

      private def between(value, eased) = (bend ? Bend.new(bend, eased) : Slide.new(eased)).call(value, to)
    end

    class Cut < Move
      private def between(value, eased) = (eased < 0.5) ? value : to
    end
  end
end
