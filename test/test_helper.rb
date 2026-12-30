require "minitest/autorun"
require "nokogiri"
require "yaml"
require "tmpdir"
require "fileutils"
require "open3"

# Builds throwaway copies of the site with config overrides and fixture files.
module Site
  ROOT = File.expand_path("..", __dir__)
  SKIP = %w[. .. .git _site .jekyll-cache vendor].freeze
  # Published content that exists only on the game-day and clues branches, or once real art
  # lands. Fixture builds drop it so tests see only what they supply through files:.
  PUBLISHED = %w[_clues assets/manual.pdf assets/art].freeze
  @builds = {}
  Minitest.after_run { @builds.each_value { FileUtils.rm_rf(File.dirname(_1)) } }

  # Returns the absolute path of the built _site. Memoized per [config, files, real].
  # real: true keeps the repo's own clues, Manual, and art (the as-committed site).
  def self.build(config: {}, files: {}, real: false)
    @builds[[config, files, real]] ||= begin
      # realpath: macOS tmp lives under the /var -> /private/var symlink, and safe mode
      # refuses includes whose real path is outside the (unresolved) source dir.
      copy = File.realpath(Dir.mktmpdir("gac-site-"))
      (Dir.children(ROOT) - SKIP).each { FileUtils.cp_r(File.join(ROOT, _1), copy) }
      PUBLISHED.each { FileUtils.rm_rf(File.join(copy, _1)) } unless real
      files.each do |rel, content|
        path = File.join(copy, rel)
        FileUtils.mkdir_p(File.dirname(path))
        File.write(path, content)
      end
      File.write(File.join(copy, "_test_overrides.yml"), config.to_yaml)
      dest = File.join(copy, "_site")
      cmd = %W[bundle exec jekyll build --quiet --source #{copy} --destination #{dest}
               --config #{copy}/_config.yml,#{copy}/_test_overrides.yml]
      out, status = Open3.capture2e(*cmd, chdir: ROOT)
      raise "jekyll build failed (#{config.inspect}, #{files.keys.inspect}):\n#{out}" unless status.success?
      dest
    end
  end

  # "/faq/" => <dest>/faq/index.html, "/" => <dest>/index.html
  def self.html(dest, url_path)
    rel = url_path.end_with?("/") ? "#{url_path}index.html" : url_path
    Nokogiri::HTML(File.read(File.join(dest, rel)))
  end
end
