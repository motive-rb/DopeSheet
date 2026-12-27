# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "tmpdir"
require_relative "git_hook"

module Gate
  class Site
    IDENTITY = %w[AUTHOR COMMITTER].to_h { ["GIT_#{it}_NAME", "rake site"] }.merge(%w[AUTHOR COMMITTER].to_h { ["GIT_#{it}_EMAIL", "rake-site@example.invalid"] }).freeze

    def initialize(root, command: %w[rdoculous build])
      @root = root
      @command = command
    end

    def run = Dir.mktmpdir("dope_sheet-site-") { build(it, snapshot(it)) }

    # A commit of the working tree, on no branch, made in an index of its own.
    private def snapshot(folder)
      index = { "GIT_INDEX_FILE" => File.join(folder, "index") }
      git(%w[add --all], env: index)
      tree = git(%w[write-tree], env: index)
      git(["commit-tree", "--no-gpg-sign", "-m", "The working tree", *parent, tree], env: IDENTITY)
    end

    # A repository without a commit, as the folder of rake staged is, has no
    # HEAD.
    private def parent
      head = capture(%w[rev-parse --verify --quiet HEAD])
      head ? ["-p", head] : []
    end

    private def build(folder, commit)
      checkout = File.join(folder, "checkout")
      check_out(commit, checkout)
      system(GitHook::VARIABLES, *@command, "--output", File.join(folder, "site"), chdir: checkout) == true
    end

    # A fetch rather than a clone, which warns of a repository without a
    # commit.
    private def check_out(commit, checkout)
      git(["init", "--quiet", checkout])
      git(["-C", checkout, "fetch", "--quiet", File.expand_path(@root), "+refs/tags/*:refs/tags/*", commit])
      git(["-C", checkout, "checkout", "--quiet", "--detach", commit])
    end

    private def git(arguments, env: {}) = capture(arguments, env:) || raise("git #{arguments.first} failed")

    private def capture(arguments, env: {})
      output = IO.popen(GitHook::VARIABLES.merge(env), ["git", *arguments], chdir: @root) { it.read.chomp }
      output if $?.to_i.zero?
    end
  end
end
