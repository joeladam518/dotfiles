#!/usr/bin/env ruby
# frozen_string_literal: true

# Checks that the agent files load in Antigravity, Codex and Claude Code.

require 'yaml'

TRIGGERS = %w[always_on glob manual model_decision].freeze

Dir.chdir(File.expand_path('../../../..', __dir__))

def front_matter(file)
  match = File.read(file).match(/\A---\n(.*?)\n---\n/m)
  data = match && YAML.safe_load(match[1])
  data.is_a?(Hash) ? data : {}
rescue Psych::Exception
  {}
end

def blank?(value)
  !value.is_a?(String) || value.strip.empty?
end

errors = []
index = File.read('AGENTS.md')

%w[rules skills].each do |name|
  link = ".claude/#{name}"
  target = "../.agents/#{name}"
  errors << "#{link}: must be a symlink to #{target}" unless File.symlink?(link) && File.readlink(link) == target
end

errors << 'CLAUDE.md: must import @AGENTS.md' unless File.read('CLAUDE.md').match?(/^@AGENTS\.md$/)

Dir.glob('.agents/rules/**/*.md').sort.each do |file|
  data = front_matter(file)
  errors << "#{file}: must be directly in .agents/rules" unless File.dirname(file) == '.agents/rules'
  errors << "#{file}: missing or invalid trigger" unless TRIGGERS.include?(data['trigger'])
  errors << "#{file}: missing description" if blank?(data['description'])
  errors << "#{file}: not listed in AGENTS.md" unless index.include?("`#{File.basename(file)}`")

  if data['trigger'] == 'glob'
    globs = data['globs'].to_s.split(',').map(&:strip)
    paths = Array(data['paths']).map { |path| "**/#{path}" }
    errors << "#{file}: globs must not use {a,b} groups" if data['globs'].to_s.include?('{')
    errors << "#{file}: globs and paths must cover the same files" if globs.empty? || globs.sort != paths.sort
  elsif data['trigger'] == 'always_on' && data.key?('paths')
    errors << "#{file}: an always_on rule must not have paths"
  end
end

Dir.glob('.agents/skills/*').sort.each do |dir|
  file = "#{dir}/SKILL.md"
  name = File.basename(dir)

  unless File.file?(file)
    errors << "#{dir}: missing SKILL.md"
    next
  end

  data = front_matter(file)
  errors << "#{file}: name must be #{name}" unless data['name'] == name
  errors << "#{file}: missing description" if blank?(data['description'])
  errors << "#{file}: only name and description are allowed" unless (data.keys - %w[name description]).empty?
  errors << "#{file}: not listed in AGENTS.md" unless index.include?("`#{name}`")
end

abort(errors.join("\n")) unless errors.empty?
puts 'Agent config OK'
