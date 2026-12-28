# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Nowhere < Data.define(:rig, :time)
      def at(_time) = nil

      def before(_time) = Rig::BLANK

      def stopped(_time) = rig

      def add(_trips) = raise(ArgumentError, "a move can't start at #{time}, before the track's first key")
    end
    private_constant :Nowhere
  end
end
