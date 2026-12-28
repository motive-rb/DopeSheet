# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Gate
  module PublicNames
    def self.of(owner) = [owner.name, *owner.constants(false).flat_map { named(owner, it) }]

    private_class_method def self.named(owner, constant) = beneath("#{owner.name}::#{constant}", owner.const_get(constant))

    # A constant that names a module from somewhere else is another name for it,
    # and nothing to look inside.
    private_class_method def self.beneath(full, value) = (value.is_a?(Module) && value.name == full) ? of(value) : full
  end
end
