# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rbs"

module Gate
  class Declaration < Data.define(:member, :outer)
    def names
      written = type_name
      written ? from(full(written)) : []
    end

    # Interfaces and type aliases have names too, but no constants.
    private def type_name = case member
      when RBS::AST::Declarations::Class, RBS::AST::Declarations::Module, RBS::AST::Declarations::Constant then member.name
      when RBS::AST::Declarations::ClassAlias, RBS::AST::Declarations::ModuleAlias then member.new_name
    end

    private def from(name) = [name, *members.flat_map { Declaration.new(member: it, outer: name).names }]

    private def members = case member
      when RBS::AST::Declarations::Class, RBS::AST::Declarations::Module then member.members
      else [] #: Array[untyped]
    end

    private def full(name) = [outer, name.to_s.delete_prefix("::")].compact.join("::")
  end
end
