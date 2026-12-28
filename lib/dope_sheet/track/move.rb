# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Move < Data.define(:to, :ease, :bend)
      def initialize(to:, ease: nil, bend: nil) = super

      def self.along(ease, change) = change.is_a?(Move) ? like(change, change.ease || ease) : new(to: change, ease: known(ease))

      private_class_method def self.like(move, ease) = new(to: move.to, ease: known(ease), bend: move.bend)

      # Raises for a name that isn't a curve's while the caller who gave it is
      # still there to see, rather than when someone asks about the move.
      private_class_method def self.known(ease) = Ease[ease] && ease

      def others = [to, bend || to].grep_v(Numeric)

      def trip(timing) = Trip.new(timing:, move: self)

      def arrival(timing) = Arrival.new(timing:, move: self)

      def call(value, progress) = (progress < 1) ? between(value, Ease.call(ease || :linear, progress)) : Floating.of(to)

      def kept(progress) = call(1.0, progress) - call(0.0, progress)

      def scaled(share) = with(to: to * share, bend: bend && (bend * share))

      private def between(value, eased) = (bend ? Bend.new(bend, eased) : Slide.new(eased)).call(value, to)
    end
  end
end
